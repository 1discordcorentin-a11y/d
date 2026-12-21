-- oink.industries
-- lua source: lua/autorun/fishing_mod_init.lua
-- Autorun precedes gamemode initialization; DarkRP and GAMEMODE may not exist yet.
local mode = string.lower(engine.ActiveGamemode())
local name = (mode == "darkrp" or mode == "darkrp-staging") and "darkrp" or "default"
local prefix = "fishing_mod/adapters/" .. name .. "_"
fishingmod = fishingmod or {}
fishingmod.adapter = {name = name}

if SERVER then AddCSLuaFile(prefix .. "game.lua") end
include(prefix .. "game.lua")

if SERVER then
	include(prefix .. "stats.lua")
	include(prefix .. "economy.lua")

	AddCSLuaFile("autorun/fishing_mod_init.lua")
	AddCSLuaFile("fishing_mod/sh_init.lua")
	AddCSLuaFile("fishing_mod/sh_locale.lua")
	AddCSLuaFile("nxlocale/fishingmod.lua")
	AddCSLuaFile("fishing_mod/cl_init.lua")
	AddCSLuaFile("fishing_mod/cl_networking.lua")
	AddCSLuaFile("fishing_mod/cl_shop_menu.lua")
	AddCSLuaFile("fishing_mod/cl_debug_menu.lua")
	AddCSLuaFile("fishing_mod/cl_stove_menu.lua")
	include("fishing_mod/sv_init.lua")
	resource.AddFile("sound/fishingrod/reel.wav")

else

	include("fishing_mod/cl_init.lua")
	concommand.Add("fishing_mod_menu", function()
		fishingmod.UpgradeMenu = vgui.Create("Fishingmod:ShopMenu")
		fishingmod.UpgradeMenu:SetVisible(true)
	end)

end

include("fishing_mod/sh_init.lua")

