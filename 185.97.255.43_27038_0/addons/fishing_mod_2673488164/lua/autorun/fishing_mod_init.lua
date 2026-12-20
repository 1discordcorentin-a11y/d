-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/autorun/fishing_mod_init.lua
-- ============================================================================
-- IRONCLAD FISHING MOD V2.0 — RUSSIAN DEDSHOP EDITION
-- ============================================================================
if SERVER then
    AddCSLuaFile("autorun/fishing_mod_init.lua")
    AddCSLuaFile("fishing_mod/sh_init.lua")
    AddCSLuaFile("fishing_mod/cl_init.lua")
    AddCSLuaFile("fishing_mod/cl_networking.lua")
    AddCSLuaFile("fishing_mod/cl_shop_menu.lua")
    include("fishing_mod/sv_init.lua")
    resource.AddFile("sound/fishingrod/reel.wav")
else
    include("fishing_mod/cl_init.lua")
    concommand.Add("fishing_mod_menu", function()
        if fishingmod.OpenMenu then
            fishingmod.OpenMenu()
        end
    end)
end

include("fishing_mod/sh_init.lua")

