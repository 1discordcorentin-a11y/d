-- oink.industries
-- lua source: addons/pp_integrations/lua/autorun/pp_pills.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("pp/integrations/modules/pills/sh_pills.lua")
    AddCSLuaFile("pp/integrations/modules/pills/cl_pills.lua")
end
include("pp/integrations/modules/pills/sh_pills.lua")

