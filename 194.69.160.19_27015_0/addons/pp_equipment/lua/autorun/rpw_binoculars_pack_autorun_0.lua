-- oink.industries
-- lua source: addons/pp_equipment/lua/autorun/rpw_binoculars_pack_autorun.lua
if SERVER then AddCSLuaFile("pp/equipment/bootstrap.lua") end
local dispatch=include("pp/equipment/bootstrap.lua")
if not isfunction(dispatch) then error("PP equipment bootstrap incomplete",0) end
return dispatch("autorun/rpw_binoculars_pack_autorun.lua")

