-- oink.industries
-- lua source: addons/pp_communications/lua/autorun/sh_squadsystem_init.lua
if SERVER then AddCSLuaFile("pp/communications/bootstrap.lua") AddCSLuaFile("pp/communications/modules/squads/entry_shared.lua") end
local B=include("pp/communications/bootstrap.lua")
return B.Load(1600)

