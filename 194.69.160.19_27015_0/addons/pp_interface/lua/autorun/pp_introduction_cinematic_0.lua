-- oink.industries
-- lua source: addons/pp_interface/lua/autorun/pp_introduction_cinematic.lua
if SERVER then AddCSLuaFile("pp/interface/bootstrap.lua") AddCSLuaFile("pp/interface/modules/cinematic/entry_shared.lua") end
local B=include("pp/interface/bootstrap.lua")
return B.Load(705)

