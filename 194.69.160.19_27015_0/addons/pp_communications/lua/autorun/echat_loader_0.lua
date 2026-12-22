-- oink.industries
-- lua source: addons/pp_communications/lua/autorun/echat_loader.lua
if SERVER then AddCSLuaFile("pp/communications/bootstrap.lua") AddCSLuaFile("pp/communications/modules/chat/entry_shared.lua") end
local B=include("pp/communications/bootstrap.lua")
return B.Load(44)

