-- oink.industries
-- lua source: addons/pp_arsenal/lua/autorun/sh_pp_flamethrower_localization.lua
if SERVER then AddCSLuaFile("pp/arsenal/bootstrap.lua") end
local dispatch=include("pp/arsenal/bootstrap.lua")
if not isfunction(dispatch) then error("PP arsenal bootstrap incomplete",0) end
return dispatch("autorun/sh_pp_flamethrower_localization.lua")

