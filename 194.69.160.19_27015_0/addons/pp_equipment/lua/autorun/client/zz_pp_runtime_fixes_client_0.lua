-- oink.industries
-- lua source: addons/pp_equipment/lua/autorun/client/zz_pp_runtime_fixes_client.lua
if SERVER then AddCSLuaFile("pp/equipment/bootstrap.lua") end
local dispatch=include("pp/equipment/bootstrap.lua")
if not isfunction(dispatch) then error("PP equipment bootstrap incomplete",0) end
return dispatch("autorun/client/zz_pp_runtime_fixes_client.lua")

