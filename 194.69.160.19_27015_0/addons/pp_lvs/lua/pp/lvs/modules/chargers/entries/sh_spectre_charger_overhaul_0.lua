-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/chargers/entries/sh_spectre_charger_overhaul.lua
if SERVER then
    AddCSLuaFile("pp/lvs/modules/chargers/sh_config.lua")
    AddCSLuaFile("pp/lvs/modules/chargers/sh_services.lua")
    AddCSLuaFile("pp/lvs/modules/chargers/cl_presentation.lua")
end
local context={}
include("pp/lvs/modules/chargers/sh_config.lua")(context)
include("pp/lvs/modules/chargers/sh_services.lua")
if SERVER then
    include("pp/lvs/modules/chargers/server/sv_state.lua")(context)
    include("pp/lvs/modules/chargers/server/sv_collision.lua")(context)
    include("pp/lvs/modules/chargers/server/sv_transfer.lua")(context)
    include("pp/lvs/modules/chargers/server/sv_manipulation.lua")(context)
else
    include("pp/lvs/modules/chargers/cl_presentation.lua")(context)
end

return true

