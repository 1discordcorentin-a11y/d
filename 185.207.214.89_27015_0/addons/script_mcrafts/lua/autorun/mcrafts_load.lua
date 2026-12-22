-- oink.industries
-- lua source: addons/script_mcrafts/lua/autorun/mcrafts_load.lua
include( "mcrafts/sh_mcrafts.lua" )

if SERVER then
    AddCSLuaFile( "mcrafts/cl_mcrafts.lua" )
    AddCSLuaFile( "mcrafts/cl_menu.lua" )
    AddCSLuaFile( "mcrafts/sh_mcrafts.lua" )

    include( "mcrafts/sv_mcrafts.lua" )
end

if CLIENT then
    include( "mcrafts/cl_mcrafts.lua" )
    include( "mcrafts/cl_menu.lua" )
end

