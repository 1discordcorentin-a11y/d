-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/security_camera/shared.lua
ENT.Type 		= 'anim'
--ENT.Base 		= 'base_rp'
ENT.PrintName 	= 'Securiy: Camera'
ENT.Author		= 'Velkon'
ENT.Category	= 'RP'
ENT.Spawnable 	= true

  

function ENT:SetupDataTables()
	self:NetworkVar('Bool', 0, 'Status')
end
