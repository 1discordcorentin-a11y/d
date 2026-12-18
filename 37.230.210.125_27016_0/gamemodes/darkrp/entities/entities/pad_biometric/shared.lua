-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/pad_biometric/shared.lua
ENT.Type			= 'anim'
ENT.Base			= 'pad_base'
ENT.Spawnable		= true
ENT.AdminSpawnable	= false

function ENT:SetupDataTables()
	self.BaseClass.SetupDataTables(self)
	self:NetworkVar('String', 0, 'Org')
end

function ENT:CanHack(hacker)
	return true
end


