-- oink.industries
-- lua source: addons/pp_equipment/lua/autorun/client/cl_pp_shield_visibility.lua
if SERVER then AddCSLuaFile("pp/equipment/bootstrap.lua") end
local dispatch=include("pp/equipment/bootstrap.lua")
if not isfunction(dispatch) then error("PP equipment bootstrap incomplete",0) end
return dispatch("autorun/client/cl_pp_shield_visibility.lua")

