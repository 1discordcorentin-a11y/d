-- oink.industries
-- lua source: addons/m9k/lua/entities/m9k_thrown_nitrox/shared.lua
ENT.Type = "anim"
ENT.PrintName			= "Nitro Glycerine"
ENT.Author			= "Generic Default did most of this, i just modified it"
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

	self.Entity:SetModel("models/weapons/w_nitro.mdl")
	self.Entity:PhysicsInit( SOLID_VPHYSICS )
	self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
	self.Entity:SetSolid( SOLID_VPHYSICS )
	
	self.Entity:DrawShadow( false )
		
	local phys = self.Entity:GetPhysicsObject()
	if (phys:IsValid()) then
	phys:SetMass(5)
	phys:Wake()
	phys:AddAngleVelocity(Vector(0, 500, 0))
	end
	self:Think()
end

 function ENT:Think()
	
	if not IsValid(self) then return end
	if not IsValid(self.Entity) then return end

	self.Entity:NextThink( CurTime() )
	return true
end

/*---------------------------------------------------------
PhysicsCollide
---------------------------------------------------------*/
function ENT:PhysicsCollide(data,phys)
	
	self.Entity:EmitSound(Sound("GlassBottle.Break"))
	
	self:QueueExplosion()
	
end

function ENT:QueueExplosion()

	if self._explosionQueued then return end
	self._explosionQueued = true

	if not IsValid(self.Owner) then
		self.Entity:Remove()
		return
	end

	local pos = self:LocalToWorld(self:OBBCenter())
	local owner = self.Owner
	ParticleEffect("nitro_main_m9k", pos, Angle(0, 0, 0), nil)

	self.Entity:Remove()

	-- Vapor Initialize sets collision group; must not run inside PhysicsCollide / damage callbacks.
	timer.Simple(0, function()
		if not IsValid(owner) then return end
		local vaporize = ents.Create("m9k_nitro_vapor")
		if not IsValid(vaporize) then return end
		vaporize:SetPos(pos)
		vaporize:SetOwner(owner)
		vaporize.Owner = owner
		vaporize:Spawn()
	end)

end

/*---------------------------------------------------------
OnTakeDamage
---------------------------------------------------------*/
function ENT:OnTakeDamage( dmginfo )
	if not IsValid(dmginfo) then return end if not IsValid(dmginfo:GetInflictor()) then return end
	if dmginfo:GetInflictor() == "m9k_released_poison" then return end
	self:QueueExplosion()
	self.Entity:EmitSound(Sound("GlassBottle.Break"))
end

end

if CLIENT then

 function ENT:Draw()             
 self.Entity:DrawModel()       // Draw the model.   
 end

end
