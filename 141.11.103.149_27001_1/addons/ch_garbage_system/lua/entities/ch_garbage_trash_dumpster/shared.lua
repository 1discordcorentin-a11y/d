-- oink.industries
-- lua source: addons/ch_garbage_system/lua/entities/ch_garbage_trash_dumpster/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Trash Dumpster"
ENT.Author = "Crap-Head"
ENT.Category = "Garbage System by Crap-Head"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
	
	self:NetworkVar( "Int", 0, "MaxWorth" )
	self:NetworkVar( "Int", 1, "CurrentWorth" )
	
	self:NetworkVar( "Bool", 0, "IsFull" )
end

function ENT:UpdateTransmitState()
	return TRANSMIT_ALWAYS
end
