-- oink.industries
-- lua source: addons/m9k/lua/entities/m9k_gdcwa_matador_90mm/shared.lua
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

if SERVER then

	AddCSLuaFile( "shared.lua" )

	function ENT:Initialize()   
		print("matador created")
		self.CanTool = false

		self.flightvector = self.Entity:GetUp() * ((250*52.5)/66)
		self.timeleft = CurTime() + 10
		self.Owner = self:GetOwner()
		self.Entity:SetModel( "models/props_junk/garbage_glassbottle001a.mdl" )
		self.Entity:PhysicsInit( SOLID_VPHYSICS )      -- Make us work with physics,  	
		self.Entity:SetMoveType( MOVETYPE_NONE )   --after all, gmod is a physics  	
		self.Entity:SetSolid( SOLID_VPHYSICS )        -- CHEESECAKE!    >:3           
		self.Entity:SetColor(Color(45,55,40,255))

		Glow = ents.Create("env_sprite")
		Glow:SetKeyValue("model", "orangecore2.vmt")
		Glow:SetKeyValue("rendercolor", "255 150 100")
		Glow:SetKeyValue("scale", "0.3")
		Glow:SetPos(self.Entity:GetPos())
		Glow:SetParent(self.Entity)
		Glow:Spawn()
		Glow:Activate()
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
		trace.endpos = self.Entity:GetPos() + self.flightvector
		trace.filter = Table
		local tr = util.TraceLine( trace )
		

				if tr.HitSky then
					self.Entity:Remove()
					return true
				end
		
					if tr.Hit then
						if not IsValid(self.Owner) then
							self.Entity:Remove()
							return
						end
						if SERVER && IsValid(tr.Entity) && tr.Entity:GetClass() == "prop_door_rotating" && DarkRP.BreakDoors[self.Owner:SteamID()] then
							if (!self.Owner.NextDoorBreak || self.Owner.NextDoorBreak <= CurTime()) then
								tr.Entity:DoorBreak()
								self.Owner.NextDoorBreak = CurTime() + 100
							else
								DarkRP.notify(self.Owner, 1, 4, "You can not do this for another " .. math.Round(self.Owner.NextDoorBreak - CurTime()) .. " seconds.")
							end
						end
						util.BlastDamage(self.Entity, self.Owner, tr.HitPos, 280, 105)
						local effectdata = EffectData()
						effectdata:SetOrigin(tr.HitPos)			// Where is hits
						effectdata:SetNormal(tr.HitNormal)		// Direction of particles
						effectdata:SetEntity(self.Entity)		// Who done it?
						effectdata:SetScale(0.5)			// Size of explosion
						effectdata:SetRadius(tr.MatType)		// What texture it hits
						effectdata:SetMagnitude(18)			// Length of explosion trails
						util.Effect( "m9k_gdcw_cinematicboom", effectdata )
						util.Decal("Scorch", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal)
						self.Entity:Remove()	
					end
		
		self.Entity:SetPos(self.Entity:GetPos() + self.flightvector)
		self.flightvector = self.flightvector - (self.flightvector/200) + Vector(math.Rand(-0.1,0.1), math.Rand(-0.1,0.1),math.Rand(-0.05,0.05)) + Vector(0,0,-0.111)
		self.Entity:SetAngles(self.flightvector:Angle() + Angle(90,0,0))
		self.Entity:NextThink( CurTime() + 0.1 )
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
