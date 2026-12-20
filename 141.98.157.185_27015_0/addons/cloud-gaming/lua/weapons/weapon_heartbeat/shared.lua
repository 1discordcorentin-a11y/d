-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_heartbeat/shared.lua
if SERVER then
	AddCSLuaFile()
	util.AddNetworkString("Heartbeat.Targets")
end

SWEP.PrintName = "Heartbeat Sensor"
SWEP.Author = "CG"
SWEP.Category = "Government"
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Weight = 1
SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 70
SWEP.ViewModel = "models/vondaram/c_tablet.mdl"
SWEP.WorldModel = "models/vondaram/w_tablet.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

local SCAN_RADIUS = 800
local SCAN_INTERVAL = 0.3

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Active")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.8)

	if SERVER then
		if self:GetActive() then
			self:HB_Deactivate()
		else
			self:HB_Activate()
		end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.8)
	self:PrimaryAttack()
end

function SWEP:Holster()
	if SERVER and self:GetActive() then
		self:HB_Deactivate()
	end
	return true
end

function SWEP:OnRemove()
	if SERVER then
		timer.Remove("HB_" .. self:EntIndex())
	end
end

-- ============================================================
-- SERVER: Activate / Deactivate / Scan
-- ============================================================
if SERVER then

function SWEP:HB_Activate()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if not GAMEMODE.CivilProtection or not GAMEMODE.CivilProtection[owner:Team()] then
		DarkRP.NotifyWithID(owner, "Only government officials can use the heartbeat sensor.", "CP")
		return
	end

	self:SetActive(true)
	owner:EmitSound("buttons/button17.wav")

	timer.Create("HB_" .. self:EntIndex(), SCAN_INTERVAL, 0, function()
		if not IsValid(self) or not self:GetActive() then return end
		self:HB_Scan()
	end)
end

function SWEP:HB_Deactivate()
	self:SetActive(false)
	timer.Remove("HB_" .. self:EntIndex())

	if IsValid(self:GetOwner()) then
		self:GetOwner():EmitSound("buttons/button19.wav")
	end
end

function SWEP:HB_Scan()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local ownerPos = owner:GetPos()
	local targets = {}

	for _, ply in ipairs(player.GetAll()) do
		if ply == owner then continue end
		if not IsValid(ply) or not ply:Alive() then continue end
		if ply.IsCloaked and ply:IsCloaked() then continue end

		local dist = ply:GetPos():Distance(ownerPos)
		if dist > SCAN_RADIUS then continue end

		local inSmoke = false
		if CG.SmokeZones then
			for _, zone in ipairs(CG.SmokeZones) do
				if ply:GetPos():Distance(zone.pos) < zone.radius and CurTime() < zone.endTime then
					inSmoke = true
					break
				end
			end
		end
		if inSmoke then continue end

		if CG.IsJammed and CG.IsJammed(ply:GetPos()) then continue end

		table.insert(targets, {
			idx = ply:EntIndex(),
			dist = math.floor(dist),
		})
	end

	table.sort(targets, function(a, b) return a.dist < b.dist end)

	net.Start("Heartbeat.Targets")
		net.WriteUInt(#targets, 8)
		for _, t in ipairs(targets) do
			net.WriteUInt(t.idx, 13)
			net.WriteUInt(t.dist, 13)
		end
	net.Send(owner)
end

end

-- ============================================================
-- CLIENT: Your POV with through-wall player rendering
-- ============================================================
if CLIENT then

local targets = {}

local feedW, feedH = 2048, 1024
local feedRT = nil
local feedMat = nil

local function EnsureFeedTarget()
	if feedMat then return end
	feedRT = GetRenderTarget("CG_Heartbeat_Feed3", feedW, feedH)
	feedMat = CreateMaterial("CG_Heartbeat_FeedMat", "UnlitGeneric", {
		["$basetexture"] = feedRT:GetName(),
		["$translucent"] = 1,
	})
end

local wallhackMat = CreateMaterial("CG_Heartbeat_Wallhack", "VertexLitGeneric", {
	["$basetexture"] = "models/debug/debugwhite",
	["$ignorez"] = 1,
	["$model"] = 1,
	["$halflambert"] = 1,
})

local colBg = Color(26, 26, 26, 230)
local colHeader = Color(34, 34, 34, 255)
local colPanel = Color(30, 30, 30, 249)
local colOutline = Color(0, 0, 0, 200)
local colTopEdge = Color(255, 255, 255, 20)
local colAccent = Color(0, 168, 255)
local colText = Color(248, 248, 252)
local colTextMuted = Color(210, 212, 220)
local colTextDim = Color(166, 166, 166)
local colEnemy = Color(214, 48, 49)
local colCP = Color(0, 168, 255)
local colBar = Color(72, 200, 120, 220)
local colBarBg = Color(40, 42, 52, 220)
local colDivider = Color(180, 185, 200, 50)
local colRowHover = Color(46, 46, 46, 250)

net.Receive("Heartbeat.Targets", function()
	local count = math.Clamp(net.ReadUInt(8), 0, 32)
	targets = {}
	for i = 1, count do
		table.insert(targets, {
			entIdx = math.Clamp(net.ReadUInt(13), 0, 8191),
			dist = math.Clamp(net.ReadUInt(13), 0, 8191),
		})
	end
end)

local function GetDetectedPlayers()
	local plys = {}
	for _, t in ipairs(targets) do
		local ply = Entity(t.entIdx)
		if IsValid(ply) and ply:IsPlayer() then
			table.insert(plys, {ply = ply, dist = t.dist})
		end
	end
	return plys
end

local FEED_FOV = 110

local feedHighlightActive = false

hook.Add("PostDrawTranslucentRenderables", "Heartbeat.FeedHighlights", function(bDrawingDepth, bDrawingSkybox)
	if not feedHighlightActive or bDrawingDepth or bDrawingSkybox then return end

	render.SuppressEngineLighting(true)
	cam.IgnoreZ(true)

	for _, data in ipairs(GetDetectedPlayers()) do
		local ply = data.ply
		if not IsValid(ply) or not ply:Alive() then continue end

		local isCP = GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[ply:Team()]

		render.MaterialOverride(wallhackMat)
		if isCP then
			render.SetColorModulation(0.3, 0.7, 1)
		else
			render.SetColorModulation(1, 0.15, 0.15)
		end
		render.SetBlend(0.9)
		ply:DrawModel()

		render.SetBlend(0.4)
		if isCP then
			render.SetColorModulation(0.5, 0.9, 1)
		else
			render.SetColorModulation(1, 0.4, 0.4)
		end
		ply:DrawModel()

		render.MaterialOverride(nil)
	end

	cam.IgnoreZ(false)
	render.SuppressEngineLighting(false)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
end)

local function RenderFeed()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end

	local eyePos = lp:EyePos()
	local eyeAng = lp:EyeAngles()

	EnsureFeedTarget()

	feedHighlightActive = true
	lp:SetNoDraw(true)
	render.PushRenderTarget(feedRT)
		render.Clear(5, 10, 5, 255)

		render.RenderView({
			origin = eyePos,
			angles = eyeAng,
			x = 0, y = 0,
			w = feedW, h = feedH,
			fov = FEED_FOV,
			drawviewmodel = false,
			drawhud = false,
		})
	render.PopRenderTarget()
	lp:SetNoDraw(false)
	feedHighlightActive = false
end

function SWEP:DrawHUD()
	if not self.GetActive or not self:GetActive() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	RenderFeed()

	local sw, sh = ScrW(), ScrH()
	local font = "dank_ui.small"
	local fontBold = "dank_ui.medium"

	local panelW = math.floor(sw * 0.7)
	local panelH = math.floor(sh * 0.8)
	local panelX = math.floor((sw - panelW) / 2)
	local panelY = math.floor((sh - panelH) / 2)

	draw.RoundedBox(8, panelX - 1, panelY - 1, panelW + 2, panelH + 2, colOutline)
	draw.RoundedBox(8, panelX, panelY, panelW, panelH, colBg)

	draw.RoundedBoxEx(8, panelX, panelY, panelW, 40, colHeader, true, true, false, false)
	surface.SetDrawColor(colTopEdge)
	surface.DrawRect(panelX + 8, panelY, panelW - 16, 1)
	surface.SetDrawColor(colAccent)
	surface.DrawRect(panelX, panelY, 4, 40)

	draw.SimpleText("Heartbeat Sensor", fontBold, panelX + 16, panelY + 10, colText)

	if math.floor(CurTime() * 2) % 2 == 0 then
		surface.SetDrawColor(colEnemy)
		surface.DrawRect(panelX + panelW - 65, panelY + 15, 8, 8)
	end
	draw.SimpleText("LIVE", font, panelX + panelW - 50, panelY + 10, colEnemy)

	draw.SimpleText(#targets .. " detected", font, panelX + panelW / 2, panelY + 10, colTextDim, TEXT_ALIGN_CENTER)

	local feedPad = 12
	local feedX = panelX + feedPad
	local feedY = panelY + 52
	local feedW = panelW - feedPad * 2
	local feedH = math.floor(feedW * 0.5)
	local maxFeedH = panelY + panelH - feedY - 152
	if feedH > maxFeedH then
		feedH = maxFeedH
		feedW = feedH * 2
		feedX = panelX + math.floor((panelW - feedW) / 2)
	end

	draw.RoundedBox(6, feedX, feedY, feedW, feedH, Color(10, 10, 10, 255))

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(feedMat)
	surface.DrawTexturedRect(feedX, feedY, feedW, feedH)

	surface.SetDrawColor(0, 0, 0, 12)
	for y = feedY, feedY + feedH, 3 do
		surface.DrawRect(feedX, y, feedW, 1)
	end

	surface.SetDrawColor(colOutline)
	surface.DrawOutlinedRect(feedX, feedY, feedW, feedH, 1)

	local listY = feedY + feedH + 10
	local listH = panelY + panelH - listY - 10

	draw.RoundedBox(6, panelX + feedPad, listY, panelW - feedPad * 2, listH, colPanel)
	surface.SetDrawColor(colOutline)
	surface.DrawOutlinedRect(panelX + feedPad, listY, panelW - feedPad * 2, listH, 1)

	local headerY = listY + 6
	local lx = panelX + feedPad + 12
	local lw = panelW - feedPad * 2 - 24

	draw.SimpleText("Player", font, lx, headerY, colTextDim)
	draw.SimpleText("Distance", font, lx + lw * 0.45, headerY, colTextDim)
	draw.SimpleText("Health", font, lx + lw * 0.65, headerY, colTextDim)

	surface.SetDrawColor(colDivider)
	surface.DrawRect(lx, headerY + 22, lw, 1)

	local entryH = 32
	local entryY = headerY + 28
	local maxVisible = math.floor((listY + listH - entryY - 8) / entryH)

	for i, t in ipairs(targets) do
		if i > maxVisible then
			draw.SimpleText("+" .. (#targets - maxVisible) .. " more", font, panelX + panelW / 2, entryY, colTextDim, TEXT_ALIGN_CENTER)
			break
		end

		local ply = Entity(t.entIdx)
		if not IsValid(ply) then continue end

		local ey = entryY + (i - 1) * entryH
		local pname = ply:Nick()
		local hp = ply:Health()
		local isCP = GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[ply:Team()]
		local nameCol = isCP and colCP or colEnemy

		draw.RoundedBox(4, lx - 4, ey - 2, lw + 8, entryH - 4, colRowHover)

		surface.SetDrawColor(nameCol)
		surface.DrawRect(lx, ey + 6, 4, 12)

		draw.SimpleText(pname, font, lx + 12, ey + 3, colTextMuted)

		draw.SimpleText(math.Round(t.dist / 52.49) .. "m", font, lx + lw * 0.45, ey + 3, colTextDim)

		local hpBarX = lx + lw * 0.65
		local hpBarW = lw * 0.25
		local hpBarH = 8
		local hpBarY = ey + 8
		local hpFrac = math.Clamp(hp / 100, 0, 1)

		draw.RoundedBox(4, hpBarX, hpBarY, hpBarW, hpBarH, colBarBg)
		draw.RoundedBox(4, hpBarX, hpBarY, hpBarW * hpFrac, hpBarH, hpFrac > 0.3 and colBar or colEnemy)

		draw.SimpleText(hp, font, lx + lw - 2, ey + 3, colTextDim, TEXT_ALIGN_RIGHT)

		if i < #targets and i < maxVisible then
			surface.SetDrawColor(colDivider)
			surface.DrawRect(lx, ey + entryH - 4, lw, 1)
		end
	end
end

end

