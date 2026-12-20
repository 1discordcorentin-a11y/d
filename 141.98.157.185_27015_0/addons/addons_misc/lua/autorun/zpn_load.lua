-- oink.industries
-- lua source: addons/addons_misc/lua/autorun/zpn_load.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

if Cloud.Season ~= "halloween" and Cloud.Season ~= "christmas" then
	Cloud.IncludeSH("sh_zpn_config_main.lua")
	Cloud.IncludeSH("zpn_languages/sh_zpn_language_en.lua")
	Cloud.IncludeSH("sh_zpn_config_theme.lua")
	Cloud.IncludeSH("sh_zpn_config_mask.lua")
	Cloud.IncludeSH("sh_zpn_config_shop.lua")
	Cloud.IncludeSH("zevent/util/sh_sounds.lua")
	Cloud.IncludeSH("zevent/util/sh_effects.lua")
	Cloud.IncludeSV("zevent/swep/sv_swep.lua")
	Cloud.IncludeSV("zevent/swep/sv_permanent.lua")

	game.AddParticles("particles/zpn_partypopper_vfx.pcf")
	PrecacheParticleSystem("zpn_pumbkin_shot")
	game.AddParticles("particles/zpn_partypopper_projectile.pcf")
	PrecacheParticleSystem("zpn_ppp")
	PrecacheParticleSystem("zpn_ppp_burst")
	PrecacheParticleSystem("zpn_ppp_head")

	return
end

local DebugPrint = false

local function NicePrint(txt)
    if DebugPrint == false then return end

    if SERVER then
        MsgC(Color(84, 150, 197), "[CLOUD-AI] " .. txt .. "\n")
    else
        MsgC(Color(193, 193, 98), "[CLOUD-AI] " .. txt .. "\n")
    end
end

// Only used for client spawn menus
local function PreLoadFile(path)
	if CLIENT then
		include(path)
	else
		AddCSLuaFile(path)
		include(path)
	end
end

local function LoadFiles(path)
	local files, _ = file.Find(path .. "/*", "LUA")

	for _, v in pairs(files) do
		if string.sub(v, 1, 3) == "sh_" then
			if CLIENT then
				include(path .. "/" .. v)
			else
				AddCSLuaFile(path .. "/" .. v)
				include(path .. "/" .. v)
			end
			NicePrint("// Loaded " .. v .. string.rep(" ", 38 - v:len()) .. " //")
		end
	end

	for _, v in pairs(files) do
		if string.sub(v, 1, 3) == "cl_" then
			if CLIENT then
				include(path .. "/" .. v)
				NicePrint("// Loaded " .. v .. string.rep(" ", 38 - v:len()) .. " //")
			else
				AddCSLuaFile(path .. "/" .. v)
			end
		elseif string.sub(v, 1, 3) == "sv_" then
			include(path .. "/" .. v)
			NicePrint("// Loaded " .. v .. string.rep(" ", 38 - v:len()) .. " //")
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45

local function Initialize()
	NicePrint(" ")
	NicePrint("///////////////////////////////////////////////////")
	NicePrint("///////////// Zeros PumpkinNight //////////////////")
	NicePrint("///////////////////////////////////////////////////")
	NicePrint("//                                               //")

	PreLoadFile("sh_zpn_config_main.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

	LoadFiles("zpn_languages")

	PreLoadFile("sh_zpn_config_theme.lua")
	PreLoadFile("sh_zpn_config_mask.lua")
	PreLoadFile("sh_zpn_config_shop.lua")
	PreLoadFile("sh_zpn_config_loot.lua")
	PreLoadFile("sv_zpn_hooks.lua")

	LoadFiles("zevent/util")
	LoadFiles("zevent/player")

	LoadFiles("zevent/boss")
	LoadFiles("zevent/candy")
	LoadFiles("zevent/data")
	LoadFiles("zevent/destructibles")
	LoadFiles("zevent/ghost")
	LoadFiles("zevent/minion")
	LoadFiles("zevent/scoreboard")
	LoadFiles("zevent/shop")
	LoadFiles("zevent/swep")
	LoadFiles("zevent/slapper")
	LoadFiles("zevent/mask")
	LoadFiles("zevent/loot")
	LoadFiles("zevent/beartrap")
	NicePrint("//                                               //")
	NicePrint("///////////////////////////////////////////////////")
	NicePrint("///////////////////////////////////////////////////")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

	if DebugPrint == false then
		if SERVER then
			MsgC(Color(84, 150, 197), "Zeros PumpkinNight - Loaded\n")
		else
			MsgC(Color(193, 193, 98), "Zeros PumpkinNight - Loaded\n")
		end
	end
end

// Needs to be created instantly
PreLoadFile("zevent/util/cl_settings.lua")

// Needs to wait for the gamemode to be fully loaded. Cant use a hook since to many servers have broken hooks. :I
timer.Simple(0,function()

	// If zeros libary is not installed on the server then lets tell them
	if zclib == nil then
		local function Warning(ply, msg)
			if GiftR and GiftR.AddChatText then
				GiftR.AddChatText(ply, msg)
			else
				ply:ChatPrint(msg)
			end
		end

		MsgC(Color(255, 0, 0), "[Zero´s PumpkinNight] > Zeros Lua Libary not found!")
		MsgC(Color(255, 0, 0), "https://steamcommunity.com/sharedfiles/filedetails/?id=2532060111")

		if CLIENT then
			surface.PlaySound( "common/warning.wav" )
		end

		if SERVER then
			for k,v in ipairs(player.GetAll()) do
				if IsValid(v) then
					Warning(v, "[Zero´s PumpkinNight] > Zeros Lua Libary not found!")
					Warning(v, "https://steamcommunity.com/sharedfiles/filedetails/?id=2532060111")
				end
			end
		end
		return
	end

	Initialize()
end)

