-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/bus_checkpoint/shared.lua
AddCSLuaFile()
ENT.Type = "anim"

ENT.PrintName = "Bus Checkpoint"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.CanUse = false

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "TargetVehicle")
end

function ENT:DrawTranslucent()
	if self:GetTargetVehicle():IsValid() and LocalPlayer():GetVehicle() == self:GetTargetVehicle() then
		self:DrawModel()
	end
end
