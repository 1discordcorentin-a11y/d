-- oink.industries
-- lua source: addons/pp_interface/lua/autorun/zz_pp_character_intro.lua
if SERVER then AddCSLuaFile("pp/interface/bootstrap.lua") AddCSLuaFile("pp/interface/modules/arrival/entry_shared.lua") end
local B=include("pp/interface/bootstrap.lua")
return B.Load(504)

