-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/link.lua
if SERVER then
	include("link/link_sv.lua")
	AddCSLuaFile("link/link_cl.lua")
end

if CLIENT then
	include("link/link_cl.lua")
end
