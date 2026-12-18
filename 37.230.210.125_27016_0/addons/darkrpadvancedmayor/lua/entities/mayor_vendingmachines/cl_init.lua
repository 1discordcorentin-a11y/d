-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/entities/mayor_vendingmachines/cl_init.lua
include( "shared.lua" )
ENT.Spawnable			= false
ENT.AdminSpawnable		= false

function ENT:Initialize()
end

function ENT:Draw()
	self:DrawModel()
end

