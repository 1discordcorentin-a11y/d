-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cloud_mayor_vault/cl_init.lua
include("shared.lua")

local function vaultFunds()
	return GetGlobalInt("mayor_vault", 0)
end

local raid = nil

net.Receive("MayorVault.Raid", function()
	local ent = net.ReadEntity()
	local active = net.ReadBool()
	local startsAt = net.ReadFloat()
	local endsAt = net.ReadFloat()
	local dist = net.ReadUInt(16)

	if not active then
		raid = nil
		return
	end

	raid = {
		ent = ent,
		startsAt = startsAt,
		endsAt = endsAt,
		dist = dist,
	}
end)

local fontsReady = false
local function ensureFonts()
	if fontsReady then return end
	fontsReady = true
	surface.CreateFont("MayorVault_3D2D_300", {
		font = "Roboto",
		size = 140,
		weight = 600,
		antialias = true,
	})
	surface.CreateFont("MayorVault_3D2D_175", {
		font = "Roboto",
		size = 65,
		weight = 500,
		antialias = true,
	})
end

hook.Add("HUDPaint", "MayorVault.RaidHUD", function()
	if not raid then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if not ply:Alive() then return end
	if not IsValid(raid.ent) then raid = nil return end

	local now = CurTime()
	local dur = math.max(0.1, (raid.endsAt or 0) - (raid.startsAt or 0))
	local pct = math.Clamp((now - (raid.startsAt or 0)) / dur, 0, 1)

	local distOk = true
	local d = tonumber(raid.dist) or 0
	if d > 0 then
		distOk = ply:GetPos():DistToSqr(raid.ent:GetPos()) <= (d * d)
	end

	local cx, cy = ScrW() / 2, ScrH() / 2
	local col = distOk and Color(110, 190, 255, 220) or Color(255, 80, 80, 220)
	-- Use the same arc drawer as DankUI (`dank_ui/util.lua`).
	-- This intentionally renders no text - just the loading circle.
	draw.Arc(cx, cy, 32, 10, 0, pct * 360, 1, col)
end)

function ENT:DrawTranslucent()
	self:DrawModel()
	ensureFonts()

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local maxDist = (Mayor and Mayor.VAULT_3D2D_MAX_DIST) or 400
	if ply:GetPos():DistToSqr(self:GetPos()) >= maxDist * maxDist then return end

	local att = self:GetAttachment(1)
	local pos, ang
	if att then
		ang = att.Ang
		pos = att.Pos
		ang:RotateAroundAxis(ang:Forward(), 90)
	else
		pos = self:GetPos() + self:GetUp() * 42 + self:GetForward() * 14
		ang = self:GetAngles()
		ang:RotateAroundAxis(ang:Up(), 90)
		ang:RotateAroundAxis(ang:Forward(), 90)
	end

	local funds = vaultFunds()

	-- Tuned to sit centered on the safe door.
	local scale = 0.032
	local cx = 350
	cam.Start3D2D(pos, ang, scale)
		draw.SimpleTextOutlined("Mayor safe", "MayorVault_3D2D_300", cx, 110, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4, color_black)
		draw.SimpleTextOutlined("Funds available", "MayorVault_3D2D_175", cx, 240, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4, color_black)
		draw.SimpleTextOutlined(DarkRP.formatMoney(funds), "MayorVault_3D2D_175", cx, 360, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4, color_black)
	cam.End3D2D()
end

