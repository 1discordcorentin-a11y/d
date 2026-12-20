-- oink.industries
-- lua source: addons/fireworks_2026_a_i_fix_3637567990/lua/entities/sent_firework/shared.lua
ENT.Type 			= 'anim'
ENT.Base 			= 'base_anim'
ENT.PrintName		= 'Firework'
ENT.Author			= 'TurtleHx/LinkTwilight'
ENT.Information		= 'A firework'

ENT.Spawnable			= false
ENT.AdminSpawnable		= false

function ENT:SetupDataTables()
	self:NetworkVar( 'Int', 0, 'FuseLevel' );
	self:NetworkVar( 'Vector', 0, 'FlameColor' )
	self:NetworkVar( 'Vector', 1, 'ExplodeColor' )
end
