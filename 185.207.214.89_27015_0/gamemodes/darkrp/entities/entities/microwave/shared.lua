-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/microwave/shared.lua
ENT.Type 		= 'anim'
ENT.Base 		= 'base_rp'
ENT.PrintName 	= 'Microwave'
ENT.Author 		= ''
ENT.Spawnable 	= false
ENT.PressKeyText = 'Чтобы купить лапшу'

ENT.MinPrice = 500
ENT.MaxPrice = 2000

function ENT:SetupDataTables()
	self:NetworkVar('Int',0,'price')
	self:NetworkVar('Entity',1,'owning_ent')
end
