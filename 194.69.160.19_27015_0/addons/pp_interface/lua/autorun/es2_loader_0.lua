-- oink.industries
-- lua source: addons/pp_interface/lua/autorun/es2_loader.lua
if SERVER then AddCSLuaFile("pp/interface/bootstrap.lua") AddCSLuaFile("pp/interface/modules/scoreboard/entry_shared.lua") end
local B=include("pp/interface/bootstrap.lua")
return B.Load(69)

