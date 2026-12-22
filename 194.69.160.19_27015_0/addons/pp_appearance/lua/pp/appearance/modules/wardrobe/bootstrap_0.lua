-- oink.industries
-- lua source: addons/pp_appearance/lua/pp/appearance/modules/wardrobe/bootstrap.lua
if SERVER then AddCSLuaFile() end
local project = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
project.RequirePhase("characters_client")
local dir = "pp/appearance/modules/wardrobe/"
if SERVER then AddCSLuaFile(dir .. "shared/sh_wardrobe_policy.lua") end
include(dir .. "shared/sh_wardrobe_policy.lua")
if SERVER then
    AddCSLuaFile(dir .. "client/cl_wardrobe.lua")
    AddCSLuaFile(dir .. "client/cl_wardrobe_admin.lua")
    include("pp/integrations/modules/characters/bootstrap.lua")
    include(dir .. "server/sv_wardrobe.lua")
    include(dir .. "server/sv_wardrobe_policy.lua")
else
    include(dir .. "client/cl_wardrobe.lua")
    include(dir .. "client/cl_wardrobe_admin.lua")
end
return true

