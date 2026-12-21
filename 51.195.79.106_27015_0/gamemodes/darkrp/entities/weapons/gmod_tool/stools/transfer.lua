-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/transfer.lua
if SERVER then
	include("transfer/transfer_sv.lua")
	AddCSLuaFile("transfer/transfer_cl.lua")
end

if CLIENT then
	include("transfer/transfer_cl.lua")
end
