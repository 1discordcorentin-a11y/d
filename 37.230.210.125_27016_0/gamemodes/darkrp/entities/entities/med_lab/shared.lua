-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/med_lab/shared.lua
ENT.Type = 'anim'
ENT.Base = 'base_anim'
ENT.PrintName = 'Medic lab'
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar('Int', 0, 'price')
	self:NetworkVar('Entity', 1, 'owning_ent')
end
