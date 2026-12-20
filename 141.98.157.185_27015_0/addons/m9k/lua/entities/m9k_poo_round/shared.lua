-- oink.industries
-- lua source: addons/m9k/lua/entities/m9k_poo_round/shared.lua
 ENT.Type 			= "anim"  
 ENT.PrintName			= "90mm High Explosive"  
 ENT.Author			= "Generic Default"  
 ENT.Contact			= "AIDS"  
 ENT.Purpose			= "SPLODE"  
 ENT.Instructions			= "LAUNCH"  
 
ENT.Spawnable			= false
ENT.AdminOnly = true 
ENT.DoNotDuplicate = true 
ENT.DisableDuplicator = true

local brown = Color(102,51,0)

if SERVER then

	AddCSLuaFile( "shared.lua" )

	function ENT:Initialize()   
		self.CanTool = false

		self.flightvector = self.Entity:GetUp() * ((100*52.5)/66)
		self.timeleft = CurTime() + 10
		self.Owner = self:GetOwner()
		if self.ModelToSet then
			self.Entity:SetModel( self.ModelToSet )
		else
			self.Entity:SetModel( "models/Gibs/HGIBS_spine.mdl" )
			self.Entity:SetMaterial("models/props_pipes/pipeset_metal")
			self.Entity:SetColor(brown)
		end
		self.Entity:PhysicsInit( SOLID_VPHYSICS )      -- Make us work with physics,  	
		self.Entity:SetMoveType( MOVETYPE_NONE )   --after all, gmod is a physics  	
		self.Entity:SetSolid( SOLID_VPHYSICS )        -- CHEESECAKE!    >:3           
	end   

	function ENT:Think()
		
		if not IsValid(self) then return end
		if not IsValid(self.Entity) then return end
		
		if self.timeleft < CurTime() then
			self.Entity:Remove()				
		end

		Table = {} 			//Table name is table name
		Table[1] = self.Owner 		//The person holding the gat
		Table[2] = self.Entity 		//The cap

		local trace = {}
		trace.start = self.Entity:GetPos()
		local min, max = self.Entity:GetCollisionBounds()
		trace.endpos = self.Entity:GetPos() + (self.flightvector *0.75)
		trace.filter = Table
		local tr = util.TraceEntity(trace, self.Entity)
		

		if tr.HitSky || tr.HitWorld then
			self.Entity:Remove()
			return true
		end

		if tr.Hit then
			if not IsValid(self.Owner) then
				self.Entity:Remove()
				return
			end
			self.Entity:Remove()	
			if IsValid(tr.Entity) && tr.Entity:IsPlayer() then
				local dmg = math.random(80, 110)

				if self.InstaKill then
					dmg = 500
				end

				tr.Entity:TakeDamage(dmg, self.Owner, self)
			end
		end

		self.Entity:SetPos(self.Entity:GetPos() + self.flightvector)
		self.flightvector = self.flightvector - (self.flightvector/500) + Vector(math.Rand(-0.1,0.1), math.Rand(-0.1,0.1),math.Rand(-0.05,0.05)) + Vector(0,0,-0.111)
		self.Entity:SetAngles(self.flightvector:Angle() + Angle(90,0,0))
		self.Entity:NextThink( CurTime() + .1 )
		return true
	end
 
end

if CLIENT then
	function ENT:Draw()              
		self.Entity:DrawModel()       // Draw the model.   
	end
	 
	function ENT:Initialize()
		pos = self:GetPos()
	end
	 
	function ENT:Think()
	end
end
