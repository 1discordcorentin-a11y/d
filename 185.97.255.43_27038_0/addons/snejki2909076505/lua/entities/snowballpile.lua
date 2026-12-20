-- oink.industries
-- lua source: addons/snejki2909076505/lua/entities/snowballpile.lua
AddCSLuaFile()
DEFINE_BASECLASS( "base_anim" )

ENT.PrintName = "Pile of Snowballs"
ENT.Author = "ESSTX"
ENT.Information = ""
ENT.Category = "Winter"

ENT.Editable = false
ENT.Spawnable = true
ENT.AdminOnly = false
 
function ENT:Initialize()
	if(CLIENT)then return end
	self:SetModel( "models/winterland/snowballpile.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
 
    local phys = self:GetPhysicsObject()
	if (phys:IsValid()) then
		phys:Wake()
	end
	
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	
end
 
function ENT:Use( activator, caller )
	if !activator:IsPlayer() then return end
	activator:Give( "weapon_snowball", false )
	activator:SelectWeapon( "weapon_snowball" )
	local w = activator:GetActiveWeapon()
	w:SetClip1( 5 )
    return
end
 
function ENT:Think()

end
 

if(SERVER) then return end
function ENT:Draw()
    self:DrawModel()
end
