-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_item.lua
AddCSLuaFile()

ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Model = "models/props_junk/TrafficCone001a.mdl"
ENT.Skin = 0
ENT.Type = "anim"
ENT.CanPocket = true

if SERVER then

	function ENT:PreInitialize() end
	function ENT:PostInitialize() end

	function ENT:Initialize()
		self:PreInitialize()

		self:SetModel( self.Model )
		self:SetSkin( self.Skin )
		self:SetSolid( SOLID_VPHYSICS )
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetUseType( SIMPLE_USE )
		--self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)
		local physobj = self:GetPhysicsObject()
		if physobj:IsValid() then
			physobj:EnableMotion( true )
			physobj:Wake()
		end
		self:PostInitialize()
	end
end


