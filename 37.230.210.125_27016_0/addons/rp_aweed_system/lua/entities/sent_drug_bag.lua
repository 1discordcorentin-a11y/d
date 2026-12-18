-- oink.industries
-- lua source: addons/rp_aweed_system/lua/entities/sent_drug_bag.lua
AddCSLuaFile()
DEFINE_BASECLASS( "base_anim" )

ENT.Base = "sent_base_gonzo"
ENT.Size = Vector(0,30,30)
ENT.PrintName		= "Drug Bag"
ENT.Author			= "Gonzo"
ENT.Spawnable 		= true
ENT.Category		= "Drugs"
ENT.AdminOnly 		= true




function ENT:SpawnFunction( ply, tr, ClassName )

	if ( !tr.Hit ) then return end

	local SpawnPos = tr.HitPos

	local ent = ents.Create( ClassName )
	ent:SetPos( SpawnPos + Vector(0,0,20))
	ent:Spawn()
	ent:Activate()
	ent:SetPersistent()
	ent.Owner = ply

	return ent

end
function ENT:SetLevel(Level)

	if Level == 1 then 
		self.Level = Level
		self:SetModel( "models/gonzo/weedb/bag/bag.mdl" )
	end
	if Level == 2 then 
		self.Level = Level
		self:SetModel( "models/gonzo/weedb/bag/jar.mdl" )
	end
	if Level == 3 then 
		self.Level = Level
		self:SetModel( "models/gonzo/weedb/bag/brick.mdl" )
	end
	self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_VPHYSICS )
    self:SetSolid( SOLID_VPHYSICS )
end 
function ENT:GetLevel()
	return self.Level
end

function ENT:GetLevel()
	return self.Level
end

function ENT:Initialize()
	--self:SetNWInt("Quality",100)
	--self:SetNWInt("Level",3)

 	if SERVER then
 		self:SetLevel(self:GetNWInt("Level",1) or 1)
		self:PhysicsInit( SOLID_VPHYSICS )     
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )        

	    local phys = self:GetPhysicsObject()
		if (phys:IsValid()) then
			phys:Wake()
		end

		self:GetNWInt("Consumable",1)
	end
end

ENT.Touched = false
ENT.NLevel = 0

function ENT:Touch(ent)
	if(ent:GetClass() == self:GetClass() && self:GetNWInt("Consumable",1) >= ent:GetNWInt("Consumable",1) && self.Level == ent.Level && !self.Touched && self.NLevel < CurTime() && self.Level != 3) then
		ent.Touched = true
		self.NLevel = CurTime() + 0.1
		self:SetNWInt("Consumable",ent:GetNWInt("Consumable",1)+self:GetNWInt("Consumable",1))
		ent:Remove()
		if(self:GetNWInt("Consumable",1) >= 3) then
      		self.Level = self.Level + 1
      		self:SetNWInt("Level",self.Level + 1)
      		self:SetNWInt("Quality",(self:GetNWInt("Quality")+ent:GetNWInt("Quality"))/2)
      		self:SetNWInt("Consumable",1)
      		self:SetNWInt("Level",self.Level)
      		if(self.Level == 2) then
        		self:SetModel( "models/gonzo/weedb/bag/jar.mdl" )
      		else
        		self:SetModel( "models/gonzo/weedb/bag/brick.mdl" )
      		end
      		self:PhysicsInit( SOLID_VPHYSICS )
      		self:SetMoveType( MOVETYPE_VPHYSICS )
      		self:SetSolid( SOLID_VPHYSICS )
      		self:SetNWString("PrintName","Weed - "..self:GetNWInt("Quality",0).."%")
		end
	end
end

