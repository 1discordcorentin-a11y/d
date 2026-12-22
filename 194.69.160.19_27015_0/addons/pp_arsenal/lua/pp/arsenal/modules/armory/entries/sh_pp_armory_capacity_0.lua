-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/entries/sh_pp_armory_capacity.lua
return function(...)
local ppProject = include("darkrp/gamemode/core/bootstrap.lua")
ppProject.RequirePhase("vitals")
if SERVER then PPArmory=PPArmory or {} PPArmory.ExtensionExpected=true end
return true

end

