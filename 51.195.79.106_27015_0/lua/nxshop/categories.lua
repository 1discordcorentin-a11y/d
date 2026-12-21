-- oink.industries
-- lua source: lua/nxshop/categories.lua
AddCSLuaFile()

include("cats/subs.lua")
include("cats/cars.lua")
include("cats/hats.lua")

local darkrp_only = function(gm) return gm == "darkrp" end
local ttt_only = function(gm) return gm == "terrortown" end
local hidenxshop = function() return not nxshop.hidenxshop end

nxshop.defineCategory("drp_menu", function() return DarkRP and DarkRP.getPhrase("menu") or "menu" end, nil, true, darkrp_only)
nxshop.defineCategory("drp_jobs", function() return DarkRP and DarkRP.getPhrase("jobs") or "jobs" end, nil, true, darkrp_only)
nxshop.defineCategory("drp_rules", function() return DarkRP and DarkRP.getPhrase("rules") or "rules" end, nil, true, darkrp_only)
nxshop.defineCategory("ttt_help", function() return CLIENT and LANG and LANG.GetTranslation("help_tut") or "ttt_help" end, nil, true, ttt_only)
nxshop.defineCategory("ttt_rules", function() return CLIENT and LANG and LANG.GetTranslation("rules") or "ttt_rules" end, nil, true, ttt_only)
nxshop.defineCategory("ttt_settings", function() return CLIENT and LANG and LANG.GetTranslation("help_settings") or "ttt_settings" end, nil, true, ttt_only)
nxshop.defineCategory("subscriptions", nxshop.l.subscriptions, "nxshop.cat.subs", false, function(gm)
	if nxshop.hidenxshop then return false end

	for _, item in ipairs(nxshop.Categories.subscriptions.items) do
		if (not item.gamemode or item.gamemode == gm)
			and (not item.region or table.iHasValue(item.region, server.region.shop))
			and (not item.noSell or nxshop.hasItem(item.class)) then
			return true
		end
	end

	return false
end)
nxshop.defineCategory("cars", nxshop.l.cars, "nxshop.cat.cars", false, function(gm) return gm == "darkrp" and nxcars end)
nxshop.defineCategory("hats", nxshop.l.hats,  "nxshop.cat.hats", false, hidenxshop)
nxshop.defineCategory("weapons", nxshop.l.weapons,  "nxshop.cat.weps", false, ttt_only)

hook.Add("PostGamemodeLoaded", "NxShopCategories", function()
	print("NxShopCategories is called")
end)

