-- oink.industries
-- lua source: addons/pp_consumables/lua/autorun/pp_cooking.lua
if SERVER then AddCSLuaFile("pp/consumables/bootstrap.lua") end
local dispatch=include("pp/consumables/bootstrap.lua")
if not isfunction(dispatch) then error("PP consumables bootstrap incomplete",0) end
return dispatch("autorun/pp_cooking.lua")

