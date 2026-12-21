-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/taxi_checkpoint/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Taxi Checkpoint"
ENT.Category = "DarkRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.CanUse = false

ENT.TriggerRadius = 160

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "TargetVehicle")
end

if not CLIENT then return end

function ENT:Initialize()
	local radius = self.TriggerRadius
	local mins, maxs = self:GetModelBounds()
	local scale = Matrix()
	scale:Scale(Vector(radius * 2 / (maxs.x - mins.x), radius * 2 / (maxs.y - mins.y), 8 / (maxs.z - mins.z)))
	self:EnableMatrix("RenderMultiply", scale)
	self:SetRenderBounds(Vector(-radius, -radius, 0), Vector(radius, radius, 8))
	self:DrawShadow(false)
end

function ENT:Draw()
end

function ENT:DrawTranslucent()
	local pl = LocalPlayer()
	local target = self:GetTargetVehicle()

	if not IsValid(pl) or not IsValid(target) then return end

	local vehicle = pl:GetVehicle()

	if not IsValid(vehicle) then return end
	if vehicle ~= target and vehicle:GetParent() ~= target then return end

	self:DrawModel()
end

