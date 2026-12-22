-- oink.industries
-- lua source: addons/pp_communications/lua/autorun/sh_pathfinder_system.lua
if SERVER then AddCSLuaFile("pp/communications/bootstrap.lua") AddCSLuaFile("pp/communications/modules/navigation/entry_shared.lua") end
local B=include("pp/communications/bootstrap.lua")
return B.Load(1481)

