-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/entities/fishing_mod_boat/cl_init.lua
language.Add("fishing_mod_boat","Fishing Boat")

include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end
