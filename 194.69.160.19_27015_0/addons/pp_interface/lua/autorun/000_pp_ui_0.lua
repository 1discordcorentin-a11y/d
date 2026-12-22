-- oink.industries
-- lua source: addons/pp_interface/lua/autorun/000_pp_ui.lua
if SERVER then AddCSLuaFile("pp/interface/bootstrap.lua") AddCSLuaFile("pp/interface/modules/panels/entry_shared.lua") end
local B=include("pp/interface/bootstrap.lua")
return B.Load(1660)

