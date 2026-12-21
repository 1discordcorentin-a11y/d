-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_fuelstation/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fuel Station"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.CanUse = false

ENT.TriggerRadius = 96
ENT.TriggerHeight = 128

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Refueling")
	self:NetworkVar("Entity", 0, "MarkerTarget")
	self:NetworkVar("Entity", 1, "PumpEntity")
	-- 0: idle, 1: refueling, 2: full, 3: insufficient funds.
	self:NetworkVar("Int", 0, "MarkerState")

	if SERVER then
		self:NetworkVarNotify("Refueling", function(ent, _, old, new)
			if old == new then return end

			if new then
				ent:InitFuelSound()
				ent.fuelSound:Play()
				return
			end

			if ent.fuelSound then ent.fuelSound:FadeOut(.2) end
		end)
	end
end

if not CLIENT then return end

local colors = {
	[0] = Color(255, 255, 255, 65),
	[1] = Color(255, 160, 32, 65),
	[2] = Color(64, 255, 64, 65),
	[3] = Color(255, 64, 64, 65),
}

function ENT:Initialize()
	local radius = self.TriggerRadius
	local mins, maxs = self:GetModelBounds()
	local scale = Matrix()
	scale:Scale(Vector(radius * 2 / (maxs.x - mins.x), radius * 2 / (maxs.y - mins.y), 8 / (maxs.z - mins.z)))
	self:EnableMatrix("RenderMultiply", scale)
	self:SetRenderBounds(Vector(-radius, -radius, 0), Vector(radius, radius, 8))
	self:SetColor(colors[0])
	self:DrawShadow(false)
end

function ENT:Draw()
end

function ENT:DrawTranslucent()
	local ply = LocalPlayer()

	if not IsValid(ply) then return end

	local weapon = ply:GetActiveWeapon()

	if not ply:InVehicle() and not (IsValid(weapon) and weapon:GetClass() == "nx_fuel") then return end

	local distanceSqr = ply:GetPos():DistToSqr(self:GetPos())

	if distanceSqr >= 600 * 600 then return end

	local recipient = ply:InVehicle() and ply:GetVehicle() or ply

	if IsValid(recipient) and IsValid(recipient:GetParent()) then recipient = recipient:GetParent() end

	local state = self:GetMarkerTarget() == recipient and self:GetMarkerState() or 0
	self:SetColor(colors[state] or colors[0])
	local fade = math.Clamp((600 - math.sqrt(distanceSqr)) / 300, 0, 1)
	render.SetBlend(fade * fade * (3 - 2 * fade))
	self:DrawModel()
	render.SetBlend(1)
end

