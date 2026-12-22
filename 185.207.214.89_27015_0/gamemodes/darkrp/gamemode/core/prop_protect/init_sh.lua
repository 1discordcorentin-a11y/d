-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/prop_protect/init_sh.lua
function ENTITY:IsProp()
	return (self:GetClass() == 'prop_physics')
end
