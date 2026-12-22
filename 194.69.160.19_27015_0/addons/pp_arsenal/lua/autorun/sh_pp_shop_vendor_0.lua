-- oink.industries
-- lua source: addons/pp_arsenal/lua/autorun/sh_pp_shop_vendor.lua
local root = "pp/arsenal/modules/shop/"
local project = include("darkrp/gamemode/core/bootstrap.lua")

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile(root .. "sh_shop.lua")
	AddCSLuaFile(root .. "cl_shop.lua")
	include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project)
	project.RequirePhase("permissions")
	project.RequirePhase("characters_server")
	project.RequirePhase("runtime")
else
	project.RequirePhase("ui")
end

local shop = include(root .. "sh_shop.lua")
if SERVER then
	local catalogue = include(root .. "sv_catalogue.lua")(shop)
	local delivery = include(root .. "sv_delivery.lua")(shop)
	PP_ShopVendor = include(root .. "sv_shop.lua")(shop, catalogue, delivery, project.Permissions)
else
	include(root .. "cl_shop.lua")(shop)
end

