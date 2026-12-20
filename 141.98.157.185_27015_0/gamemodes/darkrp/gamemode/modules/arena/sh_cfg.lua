-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/arena/sh_cfg.lua
Arena = Arena || {Top10={}, Top10Gangs={}}

nw.Register "inArena"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()

nw.Register "elo"
	:Write(net.WriteUInt, 12)
	:Read(net.ReadUInt, 12)
	:SetLocalPlayer()

nw.Register "numberOne"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()

function PLAYER:InArena()
	return self:GetNetVar("inArena")
end

DarkRP.AddNotifyType("Arena", Color(100, 200, 200))

DarkRP.DontLoadDirectory("modules/arena/events")
hook.Add("Events.LoadCustom", "Arena.Events", function()
    Cloud.Events.ReadFiles(GAMEMODE.FolderName.."/gamemode/modules/arena/events/")
end)

Arena.Loadouts = {
	["ak47"] = {weps={"m9k_ak47", "m9k_remington1858"}, armor=100},
	["belgian"] = {weps={"m9k_smgp90", "m9k_scar", "m9k_kac_pdw", "m9k_fal"}, armor=100},
	["british"] = {weps={"m9k_l85", "m9k_sten"}, armor=100},
	["russian"] = {weps={"m9k_pkm", "m9k_vikhr", "m9k_svt40"}, armor=100},
	["knife"] = {weps={"csgo_daggers"}, armor=100},
	["css_awp"] = {weps={"bb_awp"}, armor=100},
	["dragon_lore"] = {weps={"awpdragon"}, armor=100},
	["css_deagle"] = {weps={"bb_deagle"}, armor=100},
	["own_weapons_no_sweps"] = {no_strip=true, job_weapons=true, no_sweps=true},
	["own_weapons"] = {no_strip=true, job_weapons=true},
}

Arena.Maps = {
	['arena_bvr_1x1']  = {1,1},
	['arena_cobble_1x1']  = {1,1},
	['arena_cross_1x1']  = {1,1},
	['arena_devtexturev2_1x1']  = {1,1},
	['arena_shipment_1x1']  = {1,1},
	['arena_pastel_1x1']  = {1,1},
	['arena_redline_1x1']  = {1,1},
	['arena_redroom_1x1']  = {1,1},
	['arena_tunnel_1x1']  = {1,1},
	['arena_bridges_1x1']  = {1,1},
	['arena_tower_1x1']  = {1,1},
	['arena_skywar_1x1']  = {1,1},
	['arena_blox_1x1']  = {1,1},
	['arena_biomes_1x1']  = {1,1},
	['arena_fragment_1x1']  = {1,1},
	['arena_warehouse_1x1']  = {1,1},
	['arena_freeforall_2x2']  = {2,2},
	['turf_bridgemap_1x1']  = {1,1},
	['turf_thai_bride_2x2']  = {2,2}, 
	['turf_city17_2x2']  = {2,2}, 
	-- ['turf_slide_down_2x2']  = {2,2},
	['turf_townhall_1x1']  = {1,1},
	['turf_chernobyl_2x2']  = {2,2},
	['turf_neonspace_1x1']  = {1,1},
	-- ['turf_towerofohio_2x2']  = {2,2},
	['turf_lost_civilization_2x2'] = {2,2},
	['turf_forest_2x2'] = {2,2},
} 

if Cloud.TestMode then
	Arena.Maps['arena_test_1x1']  = {1,1}
	Arena.Maps['arena_test_2x2']  = {2,2}
	Arena.Maps['turf_dev_2x2']  = {2,2}
end


if SERVER && Cloud.DevMode then
	concommand.Add("_arena_map_table", function()
		print("{")
		for k, v in pairs(Event.Custom.GetFiles("maps")) do
			if string.StartWith(v, "arena_") then
				local explode = string.Explode("_", v)
				local size = string.Explode(".", explode[3])
				if size[2] then
					size = string.Explode("x", size[1])
					print("['" .. string.StripExtension(v) .. "'] " .. " = " .. "{" .. size[1] .. "," .. size[2] .. "},")
				end
			end
		end
		print("}")
	end)
end

local maps_for_ui = table.Copy(Arena.Maps)
maps_for_ui["arena_freeforall_2x2"] = nil

Arena.Settings = {
	["map"] = table.GetKeys(maps_for_ui),
	["weapons"] = table.GetKeys(Arena.Loadouts),
	["gamemode"] = {"one_vs_one", "cs_arena", "tdm"},
	["players_per_team"] = {min=2, max=20},
	["cash_wager"] = {min=10000, max=1000000000, format=DarkRP.formatMoney},
	["credit_wager"] = {min=1, max=50},
	["effects_elo"] = {"yes", "no"},
	["invite_only"] = {"yes", "no"},
}

local ranks = {
	[1] = {elo=1100, name="bronze"},
	[2] = {elo=1200, name="silver"},
	[3] = {elo=1300, name="gold"},
	[4] = {elo=1400, name="platinum"},
	[5] = {elo=1600, name="diamond"},
	[6] = {elo=1800, name="crimson"},
	[7] = {elo=2000, name="iridescent"}
}
Arena.NumberOneElo = 2100

function Arena.GetNextRank(rank)
	for k, v in pairs(ranks) do
		if v.name == rank then
			if ranks[k + 1] then
				return ranks[k + 1].elo
			end
			return v.elo
		end
	end
end

function Arena.EloToRank(elo)
	local rank = "bronze"
	for k, v in ipairs(ranks) do
		if elo >= v.elo then
			rank = v.name
		else
			break
		end
	end
	return rank
end

function Arena.GetRank(ply)
	return ply:GetNetVar("numberOne") && "number_1" || Arena.EloToRank(ply:GetNetVar("elo") || 1000)
end

function Arena.GetGangRank(gang)
	return Gangs.Cache.IsNumberOne(gang) && "number_1" || Arena.EloToRank(Gangs.Cache.GetElo(gang))
end
