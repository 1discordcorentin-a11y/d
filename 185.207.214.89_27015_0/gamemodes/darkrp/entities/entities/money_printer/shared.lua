-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/money_printer/shared.lua
ENT.Type 		= 'anim'
ENT.Base 		= 'base_rp'
ENT.PrintName 	= 'Денежный принтер'
ENT.Spawnable 	= true
ENT.Category 	= 'RP'
ENT.CanCarry = true

function ENT:SetupDataTables()
	self:NetworkVar('Entity', 1, 'owning_ent')
	self:NetworkVar('Int', 1, 'Ink')
	self:NetworkVar('Int', 2, 'MaxInk')
	self:NetworkVar('Int', 3, 'HP')
	self:NetworkVar('Int', 4, 'LastPrint')
end
