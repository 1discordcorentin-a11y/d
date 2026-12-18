-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_dumpster/shared.lua
ENT.Type 			= 'anim'
ENT.Base 			= 'base_rp'
ENT.PrintName 		= 'Мусорка'
ENT.Spawnable 		= true
ENT.Category 		= 'RP'

function ENT:SetupDataTables()
	self:NetworkVar('Int', 0, 'NextUseDump')
end
