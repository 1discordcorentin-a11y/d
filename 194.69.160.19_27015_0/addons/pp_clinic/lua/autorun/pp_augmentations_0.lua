-- oink.industries
-- lua source: addons/pp_clinic/lua/autorun/pp_augmentations.lua
if SERVER then AddCSLuaFile("pp/clinic/bootstrap.lua") end
local dispatch=include("pp/clinic/bootstrap.lua")
if not isfunction(dispatch) then error("PP clinic bootstrap incomplete",0) end
return dispatch("autorun/pp_augmentations.lua")

