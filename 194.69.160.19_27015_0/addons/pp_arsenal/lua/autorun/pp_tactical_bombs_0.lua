-- oink.industries
-- lua source: addons/pp_arsenal/lua/autorun/pp_tactical_bombs.lua
if SERVER then AddCSLuaFile("pp/arsenal/bootstrap.lua") end
local dispatch=include("pp/arsenal/bootstrap.lua")
if not isfunction(dispatch) then error("PP arsenal bootstrap incomplete",0) end
return dispatch("autorun/pp_tactical_bombs.lua")

