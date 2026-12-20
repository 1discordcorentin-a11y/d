-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/halloween_ritual_candle/cl_init.lua
include("shared.lua")

local FLAME_COLOR = Color(254, 216, 146)
local HINT_COLOR = Color(120, 255, 140, 150)
local LIGHT_COLOR = Color(255, 113, 9)

local glowMaterial = CreateMaterial("halloween_ritual_glow", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow03",
	["$additive"] = "1",
	["$vertexcolor"] = "1",
	["$vertexalpha"] = "1",
})

function ENT:FlamePos()
	return self:GetPos() + self:GetUp() * self.FlameHeight
end

function ENT:DrawTranslucent(flags)
	self:DrawModel(flags)
	render.SetMaterial(glowMaterial)

	if self:GetLit() then
		local size = 26 + math.sin(CurTime() * 18 + self:EntIndex()) * 3
		render.DrawSprite(self:FlamePos(), size, size, FLAME_COLOR)
	elseif self:GetCircle() == 0 && !IsValid(self:GetCarrier()) then
		local size = 30 + math.sin(CurTime() * 3) * 10
		render.DrawSprite(self:FlamePos(), size, size, HINT_COLOR)
	end
end

function ENT:Think()
	if !self:GetLit() then return end

	local light = DynamicLight(self:EntIndex())
	if !light then return end

	light.pos = self:FlamePos()
	light.r = LIGHT_COLOR.r
	light.g = LIGHT_COLOR.g
	light.b = LIGHT_COLOR.b
	light.brightness = 1
	light.Decay = 1000
	light.Size = 160
	light.DieTime = CurTime() + 0.1
end

