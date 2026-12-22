-- oink.industries
-- lua source: addons/pp_communications/lua/autorun/rd_defcon_system_init.lua
if SERVER then AddCSLuaFile("pp/communications/bootstrap.lua") AddCSLuaFile("pp/communications/entries/defcon_shared.lua") end
local B=include("pp/communications/bootstrap.lua")
return B.Load(649)

