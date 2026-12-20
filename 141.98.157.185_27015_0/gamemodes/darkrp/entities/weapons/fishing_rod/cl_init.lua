-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/fishing_rod/cl_init.lua
include('shared.lua')

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
	self:SetHoldType("melee2")
end

function SWEP:SecondaryAttack()
	self:SetHoldType("melee2")
end

local WorldModel = ClientsideModel(SWEP.WorldModel, RENDERGROUP_BOTH)
WorldModel:SetNoDraw(true)
function SWEP:DrawWorldModel()
	local _Owner = self:GetOwner()

	if (IsValid(_Owner)) then
		-- Specify a good position
		local offsetVec = Vector(4, -2, 5)
		local offsetAng = Angle(-180, -180, 0)
		
		local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand") -- Right Hand
		if !boneid then return end

		local matrix = _Owner:GetBoneMatrix(boneid)
		if !matrix then return end

		local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

		WorldModel:SetPos(newPos)
		WorldModel:SetAngles(newAng)

		WorldModel:SetupBones()
	else
		WorldModel:SetPos(self:GetPos())
		WorldModel:SetAngles(self:GetAngles())
	end

	WorldModel:DrawModel()
end

function SWEP:GetMul(cur, start_time, duration, reverse)
	local Mul = 1
	if (start_time > cur - duration) then
		local elapsed = cur - start_time
		if reverse then 
			Mul = Lerp(elapsed / duration, 1, 0)
		else
			Mul = Lerp(elapsed / duration, 0, 1)
		end
	end
	return Mul
end

function SWEP:PrimaryAttack()
	if IsFirstTimePredicted() then
		self.AnimStartTime = CurTime()
		self:SetNextPrimaryFire(CurTime() + 2)
	end
end

local duration = .1
local duration2 = .4
local target_ang = Angle(-40, 0, 0)
function SWEP:GetViewModelPosition(pos, ang)
	local cur = CurTime()
	local Mul
	if self.AnimStartTime then
		local finish_time = self.AnimStartTime + duration
		if finish_time > cur then
			Mul = self:GetMul(cur, self.AnimStartTime, duration)
		elseif finish_time + duration2 > cur then
			Mul = self:GetMul(cur, finish_time, duration2, true)
		end
	end
	if Mul then
		ang:RotateAroundAxis(ang:Right(), target_ang.x * Mul)
		ang:RotateAroundAxis(ang:Up(), target_ang.y * Mul)
		ang:RotateAroundAxis(ang:Forward(), target_ang.z * Mul)
	end
	pos = pos + (ang:Forward() * 20)
	pos = pos - (ang:Up() * 20)
	pos = pos + (ang:Right() * 10)
	return pos, ang
end

local instructions = {
	"LMB - Cast / Strike",
	"RMB - Reel in",
	"Reload - Clear line",
	"Bait - inventory Use on a fish item",
	"Use a different fish item to swap bait",
	"G - Open Targetting",
}

local function isFishingRod(wep)
	if not IsValid(wep) then return false end
	if wep:GetClass() == "fishing_rod" then return true end
	if wep.Base == "fishing_rod" then return true end
	return false
end

function SWEP:Think()
	if self.Owner ~= LocalPlayer() then return end
	if Fishing.CanOpenMenu and not Fishing.CanOpenMenu() then
		if not input.IsKeyDown(KEY_G) then
			self._gWasDown = false
		end
		return
	end

	local pressed = input.IsKeyDown(KEY_G)
	if pressed and not self._gWasDown then
		self._gWasDown = true
		if not isFishingRod(self) then return end
		if Fishing.OpenProgressMenu then
			Fishing.OpenProgressMenu()
		end
	elseif not pressed then
		self._gWasDown = false
	end
end

local pad = 12
local lineHeight = 22
local LEVEL_W, LEVEL_H = 320, 56
local LEVEL_MARGIN = 10
local trackColor = Color(20, 20, 20, 220)
local quietColor = Color(180, 180, 180, 220)

local function drawLevelBox()
	local menuData = Fishing.GetMenuData()
	if not menuData then return end

	local needed = math.max(1, menuData.nextXP - menuData.currentXP)
	local progress = menuData.level >= Fishing.Levels.MaxLevel and 1 or math.Clamp((menuData.xp - menuData.currentXP) / needed, 0, 1)
	local x, y = ScrW() - LEVEL_W - LEVEL_MARGIN, LEVEL_MARGIN

	draw.RoundedBox(0, x, y, LEVEL_W, LEVEL_H, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, LEVEL_W, LEVEL_H)
	draw.SimpleText("Fishing Level " .. menuData.level, "dank_ui.small", x + 10, y + 6, DankUI.TextColor)
	draw.SimpleText("G - fishing menu", "dank_ui.small", x + LEVEL_W - 10, y + 6, quietColor, TEXT_ALIGN_RIGHT)
	draw.RoundedBox(0, x + 10, y + 32, LEVEL_W - 20, 14, trackColor)
	draw.RoundedBox(0, x + 10, y + 32, (LEVEL_W - 20) * progress, 14, DankUI.CloudBlue)
end

function SWEP:DrawHUD()
	local owner = self:GetOwner()
	if owner ~= LocalPlayer() then return end

	local boxW = 340
	local boxH = pad * 2 + lineHeight * (#instructions + 1)
	local x = ScrW() - boxW - 20
	local y = ScrH() - boxH - 120

	surface.SetDrawColor(20, 20, 20, 200)
	surface.DrawRect(x, y, boxW, boxH)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, boxW, boxH)

	draw.SimpleText("Fishing Rod", "dank_ui.medium", x + pad, y + pad - 4, DankUI.TextColor)

	for i, line in ipairs(instructions) do
		draw.SimpleText(line, "dank_ui.small", x + pad, y + pad + lineHeight * i + 4, DankUI.TextColor)
	end

	if not self.HideFishingLevel then
		drawLevelBox()
	end
end
