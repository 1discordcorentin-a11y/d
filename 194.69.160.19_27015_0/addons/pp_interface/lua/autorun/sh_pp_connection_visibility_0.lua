-- oink.industries
-- lua source: addons/pp_interface/lua/autorun/sh_pp_connection_visibility.lua
if SERVER then AddCSLuaFile("pp/interface/bootstrap.lua") AddCSLuaFile("pp/interface/modules/hud/shared/sh_pp_connection_visibility.lua") end
local B=include("pp/interface/bootstrap.lua")
return B.Load(632)

