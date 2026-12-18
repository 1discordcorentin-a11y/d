-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gambling_machine_spinwheel/shared.lua
--[[
gamemodes/rp_base/entities/entities/gambling_machine_spinwheel/shared.lua
--]]
ENT.Type 		= 'anim'
ENT.Base 		= 'gambling_machine_base'
ENT.PrintName 	= 'Spin Wheel'
ENT.Spawnable 	= true
ENT.Category 	= 'RP Machines'
ENT.PressE 		= true

function ENT:SetupDataTables()

	self.BaseClass.SetupDataTables(self)
	
	self:NetworkVar('Entity',1,'owning_ent')
	self:NetworkVar('Int', 1, 'Roll')
end


