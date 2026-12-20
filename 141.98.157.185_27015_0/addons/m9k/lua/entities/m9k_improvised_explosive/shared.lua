-- oink.industries
-- lua source: addons/m9k/lua/entities/m9k_improvised_explosive/shared.lua
ENT.Type = "anim"
ENT.PrintName			= "IED"
ENT.Author			= ""
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions			= ""

ENT.Spawnable			= false
ENT.AdminOnly = true 
ENT.DoNotDuplicate = true 
ENT.DisableDuplicator = true

if SERVER then
	AddCSLuaFile( "shared.lua" )

	function ENT:Initialize()
		self.CanTool = false

		self.Owner = self.Entity.Owner
		self:CPPISetOwner(self.Owner)

		self.Entity:SetModel("models/props_junk/cardboard_box004a.mdl")
		self.Entity:PhysicsInit( SOLID_VPHYSICS )
		self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
		self.Entity:SetSolid( SOLID_VPHYSICS )
		self.Entity:SetCollisionGroup( COLLISION_GROUP_WEAPON )
		
		local phys = self.Entity:GetPhysicsObject()
		if (phys:IsValid()) then
			phys:Wake()
		end
	end

	function ENT:Explode()
		if not IsValid(self) then return end
		if not IsValid(self.Entity) then return end
		
		self:Explosion()
	end

	function ENT:Explosion()
		if not IsValid(self) then return end
		if not IsValid(self.Owner) then
			self.Entity:Remove()
			return
		end
		
		local effectdata = EffectData()
		effectdata:SetOrigin(self.Entity:GetPos())			// Where is hits
		effectdata:SetNormal(Vector(0,0,1))		// Direction of particles
		effectdata:SetEntity(self.Entity)		// Who done it?
		effectdata:SetScale(1)			// Size of explosion
		effectdata:SetRadius(67)		// What texture it hits
		effectdata:SetMagnitude(18)			// Length of explosion trails
		util.Effect("Explosion", effectdata, true, true)
		util.BlastDamage(self.Entity, self.Owner, self.Entity:GetPos(), 220, 100)
		self.Entity:Remove()
	end

	function ENT:OnTakeDamage( dmginfo )
	end
end
