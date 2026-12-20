-- oink.industries
-- lua source: addons/gluk_swep_weapons_pack_1613963657/lua/entities/launcher_rocket_pulse/cl_init.lua
include('shared.lua')

function ENT:Draw()
	self.Entity:DrawModel()
end

function ENT:IsTranslucent()
	return true
end



