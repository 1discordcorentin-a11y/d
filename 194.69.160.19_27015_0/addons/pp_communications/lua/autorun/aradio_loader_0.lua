-- oink.industries
-- lua source: addons/pp_communications/lua/autorun/aradio_loader.lua
if SERVER then AddCSLuaFile("pp/communications/bootstrap.lua") AddCSLuaFile("pp/communications/modules/radio/entry_shared.lua") end
local B=include("pp/communications/bootstrap.lua")
return B.Load(419)

