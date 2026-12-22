-- oink.industries
-- lua source: addons/pp_arsenal/lua/sam/modules/pp_armory.lua
local function register()
	if not sam or not sam.permissions or not sam.permissions.add then return end
	local config = include("pp/arsenal/modules/armory/sh_armory_config.lua")
	sam.permissions.add(config.Permission, "Projet Patate", SERVER and config.Definition.default_role or nil)
	if sam.permissions.set_name then sam.permissions.set_name(config.Permission, config.Definition.label) end
end

hook.Add("SAM.Loaded", "pp/armory/register-sam", register)
register()

