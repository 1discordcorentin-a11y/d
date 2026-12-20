-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/halloween_printer_ghost/cl_init.lua
include("shared.lua")

local ringMaterial = Material("effects/select_ring")
local sackMaterial = CreateMaterial("halloween_ghost_sack_glow", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow03",
	["$additive"] = "1",
	["$vertexcolor"] = "1",
	["$vertexalpha"] = "1",
})

function ENT:Initialize()
	self:SetRenderBounds(Vector(-300, -300, -300), Vector(300, 300, 120))
end

function ENT:DrawSack()
	local size = 90 * self.GhostScale
	render.SetMaterial(sackMaterial)
	render.DrawSprite(self:GetPos() + Vector(0, 0, self.GhostHullMaxs.z * self.GhostScale * 0.5), size, size, self.SackColor)
end

function ENT:DrawRings()
	local filled = self:GetFilled()
	local size = 56 + math.sin(CurTime() * 4) * 8
	render.SetMaterial(ringMaterial)

	for i = 1, 4 do
		if bit.band(filled, bit.lshift(1, i - 1)) == 0 then
			render.DrawQuadEasy(self:GetCircle(i) + Vector(0, 0, 2), vector_up, size, size, self.RingColor, CurTime() * 30 % 360)
		end
	end
end

function ENT:DrawTranslucent(flags)
	self:DrawModel(flags)

	local state = self:GetState()

	if state == self.STATE_FLEEING then
		self:DrawSack()
	elseif state == self.STATE_HAUNTING then
		self:DrawRings()
	end
end

function ENT:Think()
	local printer = self:GetPrinter()
	local state = self:GetState()
	if !IsValid(printer) || state > self.STATE_HAUNTING then return end

	local brightness = 1.5 + math.sin(CurTime() * 3) * 0.5

	if state == self.STATE_WARNING then
		brightness = util.SharedRandom("Halloween.PrinterFlicker", 0, 1, math.floor(CurTime() * 10)) < 0.35 && 0 || 3
	end

	local light = DynamicLight(self:EntIndex())
	if !light then return end

	light.pos = printer:WorldSpaceCenter() + Vector(0, 0, 24)
	light.r = self.SackColor.r
	light.g = self.SackColor.g
	light.b = self.SackColor.b
	light.brightness = brightness
	light.Decay = 1000
	light.Size = 200
	light.DieTime = CurTime() + 0.1
end

