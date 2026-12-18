-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/media_base/shared.lua
ENT.Type = 'anim'
ENT.Base = 'base_rp'
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar('String', 0, 'URL')
	self:NetworkVar('String', 1, 'Title')
	self:NetworkVar('Int', 0, 'Start')
	self:NetworkVar('Int', 1, 'Time')
end
