-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_purge_board/shared.lua
ENT.Base 					= "base_gmodentity"
ENT.Type 					= "anim"

ENT.PrintName				= "Purge Board"
ENT.Author					= "Crap-Head"
ENT.Category 				= "Purge by Crap-Head"

ENT.Spawnable				= true
ENT.AdminSpawnable			= true

ENT.RenderGroup 			= RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance 	= true

function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "MostKills" )
	self:NetworkVar( "String", 1, "MostDeaths" )
	self:NetworkVar( "String", 2, "MostTimeAlive" )
	
	self:NetworkVar( "Int", 0, "MostKillsAmount" )
	self:NetworkVar( "Int", 1, "MostDeathsAmount" )
	self:NetworkVar( "Int", 2, "MostTimeAliveAmount" )
end
