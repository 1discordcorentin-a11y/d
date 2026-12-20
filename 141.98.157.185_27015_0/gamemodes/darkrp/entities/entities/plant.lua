-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/plant.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Plant"
ENT.Author = "roast"
ENT.Base = "base_inventory_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.SmallEnt = true
ENT.Model = "models/props_foliage/mall_bigleaves_plant03_dirt.mdl"
ENT.Scale = 0.4

if SERVER then
	function ENT:Initialize()
		self.BaseClass.Initialize(self)
		if (!self:GetPhysicsObject():IsValid()) then
			self:PhysicsInitBox(self:OBBMins(), self:OBBMaxs())
			self:SetSolid(SOLID_BBOX)
			self:GetPhysicsObject():Wake()
		end
	end
end
