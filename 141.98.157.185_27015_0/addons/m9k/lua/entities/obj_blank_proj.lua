-- oink.industries
-- lua source: addons/m9k/lua/entities/obj_blank_proj.lua
AddCSLuaFile()
ENT.Type 			= "anim"
ENT.Base 			= "base_anim"
ENT.Spawnable 		= false
ENT.AdminSpawnable 	= false

function ENT:Initialize()
	self:SetModel( "models/roller.mdl" )
	self:SetNoDraw(true)
	self:DrawShadow(false)
	self:PhysicsDestroy()
	if SERVER then
		SafeRemoveEntityDelayed(self,0)
	end
	--self:Remove()
end


