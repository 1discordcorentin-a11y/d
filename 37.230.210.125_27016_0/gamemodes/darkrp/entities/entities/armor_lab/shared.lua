-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/armor_lab/shared.lua
ENT.Type 		= 'anim'
ENT.Base 		= 'base_anim'
ENT.PrintName 	= 'Armor lab'
ENT.Spawnable 	= false

function ENT:SetupDataTables()
	self:NetworkVar('Int', 0, 'price')
end
