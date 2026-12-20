-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/sh_load.lua
GiftR = GiftR or {}

local current_season = Cloud.Season

GiftR.Presents = {
	["common"] = {price = 50000, name = "Small"},
	["rare"] = {price = 100000, name = "Normal"},
	["epic"] = {price = 150000, name = "Large"}
}

function GiftR.GetModel()
	return current_season && Cloud.Seasons[current_season].model
end

function GiftR.AddChatText(ply, message)
	net.Start("GiftRChat")
	net.WriteString(message)
	if ply == "all" then
		net.Broadcast()
	else
		net.Send(ply)
	end
end

Cloud.IncludeCL("cl_giftr.lua")
Cloud.IncludeSV("sv_giftr.lua")
Cloud.IncludeCL("gift_shop/cl_gift_shop.lua")
Cloud.IncludeSH("gift_shop/sh_gift_shop.lua")
Cloud.IncludeSV("gift_shop/sv_gift_shop.lua")
Cloud.IncludeSV("halloween/sv_spots.lua")
Cloud.IncludeSV("sv_boss_event.lua")

if current_season == "halloween" then
	Cloud.IncludeCL("halloween/hcp_particles.lua")
	Cloud.IncludeSV("halloween/sv_props.lua")
	Cloud.IncludeCL("halloween/cl_fog.lua")
	Cloud.IncludeCL("halloween/cl_mist.lua")
	Cloud.IncludeCL("halloween/cl_darkness.lua")
	Cloud.IncludeSH("halloween/sh_streetlights.lua")
	Cloud.IncludeSV("halloween/sv_lamps.lua")
	Cloud.IncludeSV("halloween/sv_decor.lua")
	Cloud.IncludeCL("halloween/cl_decor.lua")
	Cloud.IncludeCL("halloween/cl_lamps.lua")
	Cloud.IncludeSV("halloween/sv_boss_memory.lua")
	Cloud.IncludeSV("halloween/sv_event.lua")
	Cloud.IncludeSV("halloween/sv_stalker.lua")
	Cloud.IncludeSV("halloween/sv_axe_keep.lua")
	Cloud.IncludeSV("halloween/sv_haunt.lua")
	Cloud.IncludeSV("halloween/sv_haunted_printers.lua")
	Cloud.IncludeCL("halloween/cl_haunted_printers.lua")
	Cloud.IncludeCL("halloween/cl_sky_decor.lua")
	Cloud.IncludeSV("halloween/sv_garage.lua")
	Cloud.IncludeCL("halloween/cl_garage.lua")
	Cloud.IncludeSH("halloween/sh_tunnel.lua")
	Cloud.IncludeSV("halloween/sv_tunnel.lua")
	Cloud.IncludeCL("halloween/cl_tunnel.lua")
	Cloud.IncludeCL("halloween/cl_raincoat_hands.lua")
	//Cloud.IncludeSV("sv_night.lua")
	//Cloud.IncludeCL("cl_night.lua")
	Cloud.IncludeSH("halloween/sh_progress.lua")
	Cloud.IncludeSV("halloween/sv_progress.lua")
	Cloud.IncludeCL("halloween/cl_progress.lua")
end
if current_season == "christmas" then
	Cloud.IncludeSV("christmas/sv_event.lua")
	Cloud.IncludeSH("christmas/sh_advent.lua")
	Cloud.IncludeSV("christmas/sv_advent.lua")
	Cloud.IncludeCL("christmas/cl_advent.lua")
	Cloud.IncludeSH("christmas/sh_playtime.lua")
	Cloud.IncludeSV("christmas/sv_playtime.lua")
	Cloud.IncludeCL("christmas/cl_playtime.lua")
	Cloud.IncludeSV("christmas/sv_menu.lua")
	Cloud.IncludeCL("christmas/cl_menu.lua")
	Cloud.IncludeSV("christmas/sv_decor.lua")
	Cloud.IncludeCL("christmas/cl_decor.lua")
	Cloud.IncludeCL("christmas/cl_lights.lua")
	Cloud.IncludeCL("christmas/cl_snow.lua")
	Cloud.IncludeSV("christmas/sv_snow.lua")
	Cloud.IncludeCL("christmas/cl_snowfall.lua")
	Cloud.IncludeSV("christmas/sv_snow_layer.lua")
	Cloud.IncludeCL("christmas/cl_snow_layer.lua")
	Cloud.IncludeSH("christmas/sh_ice.lua")
	Cloud.IncludeSV("christmas/sv_ice.lua")
	Cloud.IncludeSH("christmas/sh_storm.lua")
	Cloud.IncludeSV("christmas/sv_storm.lua")
	Cloud.IncludeCL("christmas/cl_storm.lua")
	Cloud.IncludeCL("christmas/cl_snow_steps.lua")
	Cloud.IncludeSV("christmas/sv_grinch.lua")
	Cloud.IncludeCL("christmas/cl_sky_decor.lua")
	if Cloud.TestMode then
		Cloud.IncludeSV("christmas/sv_sky.lua")
	end
	Cloud.IncludeSH("christmas/sh_crate.lua")
	Cloud.IncludeSV("christmas/sv_crate.lua")
	Cloud.IncludeCL("christmas/cl_crate.lua")
	Cloud.IncludeSV("christmas/sv_sleigh.lua")
end

if CLIENT && Cloud.TestMode then
	concommand.Add("_save_prop", function(ply, cmd, args)
		local ent = ply:GetEyeTrace().Entity
		print(ent)
		local p = ent:GetPos()
		local a = ent:GetAngles()
		local str = "[{Vector("..p.x..","..p.y..","..p.z.."),Angle("..a.p..","..a.y..","..a.r..")}] = '" .. ent:GetModel() .. "',"
		print(str)
		SetClipboardText(str)
	end)
end

local added = false
local function AddEnts()
	if added then return end
	DarkRP.createEntity("Small " .. Cloud.Seasons[current_season].name, {
		ent = "small_gift",
		model = Cloud.Seasons[Cloud.Season].model,
		price = 50000,
		max = 1,
		cmd = "buysmallgift",
		category = "Other"
	})

	DarkRP.createEntity("Large " .. Cloud.Seasons[current_season].name, {
		ent = "large_gift",
		model = Cloud.Seasons[Cloud.Season].model,
		price = 100000,
		max = 1,
		cmd = "buylargegift",
		category = "Other"
	})

	if current_season == "halloween" then
		DarkRP.createEntity("Zippo", {
			ent = "weapon_cg_zippo",
			model = "models/cg/zippo/w_zippo.mdl",
			price = 1000,
			max = 1,
			cmd = "buyzippo",
			category = "Other",
			customCheck = function(ply) return !ply:HasWeapon("weapon_cg_zippo") end,
			CustomCheckFailMsg = "You already have a Zippo.",
			spawn = function(ply) return Halloween.GiveZippo(ply) end,
		})
	elseif current_season == "christmas" then
		DarkRP.createEntity("Christmas Radio", {
			ent = "ent_christmasradio",
			model = "models/cg/christmas_jukebox/christmas_jukebox.mdl",
			price = 15000,
			max = 1,
			cmd = "buychristmasradio",
			category = "Other"
		})
	end

	added = true
end
hook.Add("DarkRPFinishedLoading", "GiftR.AddEnts", AddEnts) 
