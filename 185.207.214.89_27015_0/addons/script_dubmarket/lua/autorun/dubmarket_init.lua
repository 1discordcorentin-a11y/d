-- oink.industries
-- lua source: addons/script_dubmarket/lua/autorun/dubmarket_init.lua
IMarket = IMarket or {}
IMarket.Config = IMarket.Config or {}

if SERVER then
	AddCSLuaFile 'dubmarket/sh_config.lua'
	AddCSLuaFile 'dubmarket/sh_serverlots.lua'
	AddCSLuaFile 'dubmarket/cl_market.lua'
end

include 'dubmarket/sh_config.lua'
include 'dubmarket/sh_serverlots.lua'

if CLIENT then
	include 'dubmarket/cl_market.lua'
else
	hook.Add('OnGamemodeLoaded', 'IMarket.Load', function()
		include 'dubmarket/sv_market.lua'
	end)
end

