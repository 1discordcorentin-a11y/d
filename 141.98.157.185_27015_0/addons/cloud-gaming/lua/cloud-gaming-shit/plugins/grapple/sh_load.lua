-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/grapple/sh_load.lua
Cloud.Grapple = Cloud.Grapple or {}

if SERVER then
	util.AddNetworkString("Grapple.Upgrades.Request")
	util.AddNetworkString("Grapple.Upgrades.Menu")
end

Cloud.IncludeSH("sh_cfg.lua")
Cloud.IncludeSH("sh_piggyback_models.lua")
Cloud.IncludeSH("sh_piggyback.lua")
Cloud.IncludeSV("sv_upgrades.lua")
Cloud.IncludeSV("sv_piggyback.lua")
Cloud.IncludeCL("cl_upgrades.lua")
Cloud.IncludeCL("cl_piggyback.lua")

