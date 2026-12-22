-- oink.industries
-- lua source: addons/swep_spearthegungir/lua/entities/ent_danmaku_scarlet_medium.lua
AddCSLuaFile()

ENT.Type = "anim"

ENT.Base = "base_gmodentity"
ENT.PrintName = ""
ENT.Spawnable = false

ENT.Author = "Xaxidoro"

ENT.AdminSpawnable = false

if SERVER then 

	ENT.LifeTime = nil
	ENT.dmg = nil

	function ENT:Initialize()
		self.Entity:SetModel("models/Touhou/sphere_2.mdl")
		self.Entity:SetSkin( 6 )

		self.Entity:PhysicsInit(SOLID_VPHYSICS)
		self.Entity:SetMoveType(MOVETYPE_VPHYSICS)
		self.Entity:SetSolid(SOLID_VPHYSICS)
		self.Entity:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		self.Entity:SetTrigger( true )
		self.Entity:DrawShadow( false )

		local phys = self.Entity:GetPhysicsObject()
		if(phys:IsValid()) then 
			--phys:SetMaterial( "gmod_bouncy" )
			phys:SetMass( 1 )
			phys:EnableDrag( false )
			phys:SetDragCoefficient( 0 )
			phys:EnableGravity( false )
			phys:Wake() 
		end
		self.LifeTime = CurTime() + 5
		self.dmg = DamageInfo()
			self.dmg:SetDamage( 20 )
			self.dmg:SetDamageType( DMG_AIRBOAT )
			self.dmg:SetAttacker( self.Owner )
			self.dmg:SetInflictor( self.Entity )
	end

	function ENT:Touch( entity ) 
		if not entity:IsValid() then return end
		if entity == self.Owner then return end
		if string.find(entity:GetClass(), "ent_danmaku_scarlet") then return end
		if string.find(entity:GetClass(), "ent_touhou_points") then return end
		
		self.dmg:SetDamageForce( self.Entity:GetVelocity():GetNormalized() * 10 )
		entity:TakeDamageInfo( self.dmg )
		self:Shock( self.Owner, entity )
	
		if entity:GetOwner():IsValid() then
			if entity:GetOwner() ~= entity then
				entity:GetOwner():TakeDamageInfo(self.dmg)
				self:Shock( self.Owner, entity:GetOwner() )
			end
		end
		
		self:Explosion()
	end
	
	function ENT:Think()
		if self.LifeTime < CurTime() then
			self:Explosion()
		end
	end

	function ENT:Explosion()
		self.Entity:Remove()
	end

	function Pichuun(npc, attacker, inflictor)
		if !attacker:IsValid() or !attacker:IsPlayer() then return end
		
		local Wep = attacker:GetActiveWeapon()
		if !IsValid( Wep ) then return end
		if !Wep:IsWeapon() then return end
		if !Wep.MadCow then return end
		if !( Wep:GetWeaponViewModel() == "models/weapons/c_remilia_spear.mdl" ) then return end
		npc:EmitSound("weapons/remilia/DEAD.wav")
	end
	hook.Add( "OnNPCKilled", "danmaku_scarlet_medium_pichuun", Pichuun );
	
	function ENT:Shock( attacker, entity )
		if entity:IsValid() then
			local effect = EffectData()
			effect:SetEntity(entity)
			effect:SetMagnitude(30)
			effect:SetScale(30)
			effect:SetRadius(30)
			
			local dmginfo = DamageInfo()
				dmginfo:SetAttacker( attacker )
				dmginfo:SetInflictor( attacker )
				dmginfo:SetDamageType( DMG_AIRBOAT )
			
			entity:EmitSound("Weapon_StunStick.Activate")
			for i=0,4 do
				timer.Simple((math.random(8,20)/100) * i, function() 
					if not entity:IsValid() then return end
					util.Effect("TeslaHitBoxes", effect)
					dmginfo:SetDamage(2 + math.Rand(1,3))
					entity:TakeDamageInfo( dmginfo )
				end )
			end
		end
	end
end

if CLIENT then
	function ENT:Initialize()

	end

	function ENT:Draw()
		self.Entity:DrawModel()
	end

	function ENT:Think()

	end
end 
