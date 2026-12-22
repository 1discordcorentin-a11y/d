-- oink.industries
-- lua source: addons/pp_interface/lua/autorun/sh_pp_center_messages.lua
if SERVER then AddCSLuaFile("pp/interface/bootstrap.lua") AddCSLuaFile("pp/interface/modules/announcements/shared/sh_center_messages.lua") end
local B=include("pp/interface/bootstrap.lua")
return B.Load(611)

