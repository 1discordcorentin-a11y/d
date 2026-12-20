-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/base_sleepable/cl_init.lua
include( 'shared.lua' )

function ENT:Sleep()
	self.IsAsleep = true
	self:SetNextClientThink(-1)
end

function ENT:WakeUp()
	self.IsAsleep = false
	self:SetNextClientThink(-1293)
end
