-- oink.industries
-- lua source: addons/pp_interface/lua/autorun/thirdperson.lua
if SERVER then AddCSLuaFile("pp/interface/bootstrap.lua") AddCSLuaFile("pp/interface/modules/camera/cl_thirdperson.lua") end
local B=include("pp/interface/bootstrap.lua")
return B.Load(1585)

