-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/halloween_ritual_candle/shared.lua
ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Ritual Candle"
ENT.Category = "Cloud"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.CandleModel = "models/props_jorpakko/candle.mdl"
ENT.CandleScale = 3
ENT.RestHeight = 14
ENT.FlameHeight = 8
ENT.ZippoLightTime = 3
ENT.HandLightTime = 10
ENT.PlaceRadius = 48
ENT.CarryRange = 800
ENT.CarryOffset = Vector(18, 0, 40)
ENT.DropDistance = 30

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Ghost")
	self:NetworkVar("Entity", 1, "Carrier")
	self:NetworkVar("Entity", 2, "Lighter")
	self:NetworkVar("Int", 0, "Circle")
	self:NetworkVar("Bool", 0, "Lit")
	self:NetworkVar("Float", 0, "LightStart")
	self:NetworkVar("Float", 1, "LightTime")
end

