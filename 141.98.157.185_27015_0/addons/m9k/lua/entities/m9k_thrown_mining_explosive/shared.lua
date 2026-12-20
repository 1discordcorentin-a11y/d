-- oink.industries
-- lua source: addons/m9k/lua/entities/m9k_thrown_mining_explosive/shared.lua
ENT.Type = "anim"
ENT.PrintName			= "Mining Explosive"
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

		self.Owner = self.Entity.Owner

		self.Entity:SetModel("models/weapons/w_grenade.mdl")
		self.Entity:PhysicsInit( SOLID_VPHYSICS )
		self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
		self.Entity:SetSolid( SOLID_VPHYSICS )
		self.Entity:DrawShadow( false )
		self.Entity:SetCollisionGroup( COLLISION_GROUP_WEAPON )
		
		local phys = self.Entity:GetPhysicsObject()
		if (phys:IsValid()) then
		phys:Wake()
		end
		

		self.timeleft = CurTime() + 3
		self:Think()
		self.CanTool = false
	end

	function ENT:Think()
		if not IsValid(self) then return end
		if not IsValid(self.Entity) then return end
		
		if self.timeleft < CurTime() then
			self:Explosion()	
		end

		self.Entity:NextThink( CurTime() )
		return true
	end

	function ENT:Explosion()

		if not IsValid(self.Owner) then
			self.Entity:Remove()
			return
		end

		local effectdata = EffectData()
			effectdata:SetOrigin(self.Entity:GetPos())
			effectdata:SetEntity(self.Entity)
			effectdata:SetStart(self.Entity:GetPos())
			effectdata:SetNormal(Vector(0,0,1))
			--util.Effect("ManhackSparks", effectdata)
			util.Effect("cball_explode", effectdata)
			util.Effect("Explosion", effectdata)
		
		local thumper = effectdata
			thumper:SetOrigin(self.Entity:GetPos())
			thumper:SetScale(500)
			thumper:SetMagnitude(500)
			util.Effect("ThumperDust", effectdata)
			
		local sparkeffect = effectdata
			sparkeffect:SetMagnitude(3)
			sparkeffect:SetRadius(8)
			sparkeffect:SetScale(5)
			util.Effect("Sparks", sparkeffect)
			
		local scorchstart = self.Entity:GetPos() + ((Vector(0,0,1)) * 5)
		local scorchend = self.Entity:GetPos() + ((Vector(0,0,-1)) * 5)
		
		util.BlastDamage(self.Entity, self.Owner, self.Entity:GetPos() + Vector(0,0,100), 300, 20)
		util.ScreenShake(self.Entity:GetPos(), 500, 500, 1.25, 500)
		self.Entity:Remove()
		util.Decal("Scorch", scorchstart, scorchend)
	end


end

if CLIENT then
	function ENT:Draw()
		self.Entity:DrawModel()
	end
end
