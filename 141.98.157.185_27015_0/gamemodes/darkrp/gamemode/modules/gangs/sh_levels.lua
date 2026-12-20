-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_levels.lua
if CLIENT then
	local player_GetAll = player.GetAll
	local pairs = pairs
    local gang_esp = CreateClientConVar("cg_gang_esp", 0)
	local hook_added = false
    function Gangs.AddESPHook()
		if hook_added then return end
        hook.Add("HUDPaint", "Gangs.ESP", function()
            if !gang_esp:GetBool() then return end
            if LocalPlayer():InEvent() then return end
            if LocalPlayer():GetNetVar("inFFA") then return end
			if LocalPlayer():IsCloaked() then return end
			if LocalPlayer():isCP() then return end
            local gang = LocalPlayer():GetGang()
            local level = gang and Gangs.Cache.GetLevel(gang)
            local espLvl = Gangs.Config and Gangs.Config.ESPLevel
            if level and espLvl and (Gangs.HasLevel(gang, espLvl) or Gangs.Cache.GetPermanentLevels(gang)[espLvl]) then
                for k, e in pairs(player_GetAll()) do
                    if e != LocalPlayer() and e:GetGang() == gang then
                        if e:isCP() then continue end
                        if e:Team() == TEAM_ADMIN or e:Team() == TEAM_MOD then continue end
                        if e:IsCloaked() then continue end
                        if e:GetNetVar("inFFA") then continue end
                        Cloud.DrawESP(e, false, true)
                    end
                end
            end
        end)
		hook_added = true
    end
end

local function AddMemberSlots(amount)
    return SERVER and function(gang) Gangs.UpdateMaxSlots(gang, amount) end
end

local function AddToMaxRanks(amount)
    return SERVER and function(gang) Gangs.UpdateMaxRanks(gang, amount) end
end

function Gangs.HasLevel(gang, level)
	return Gangs.Cache.GetLevel(gang) >= level || Gangs.Cache.GetPermanentLevels(gang)[level]
end

function Gangs.GangMethAccess(ply)
	if not IsValid(ply) or ply:isTerrorist() then return false end
	local jobTable = ply:getJobTable()
	if not jobTable or jobTable.category ~= "The Bad" then return false end
	local gang = ply:GetGang()
	local lvl = Gangs.Config.MethLevel
	return gang and lvl and Gangs.HasLevel(gang, lvl)
end

function Gangs.GetVIPEventCost(ply)
	local base = (Gangs.Config and Gangs.Config.VIPEventCost) or 5000000
	local gang = IsValid(ply) and ply:GetGang()
	local discountLvl = Gangs.Config and Gangs.Config.VIPEventDiscountLevel
	if gang and discountLvl and Gangs.HasLevel(gang, discountLvl) then
		return math.Round(base * 0.5)
	end
	return base
end

function PLAYER:GivePermWeapon(wep)
    local wep = self:Give(wep)
    if IsValid(wep) then
        wep.Permawep = true
    end
end

Gangs.Config.Levels = {
    [1] = {
        name = "Spawn with an unarrest baton",
        price = 100000,
        power = 5,
        loadout = function( ply )
            ply:GivePermWeapon( "unarrest_stick" )
        end
    },
    [2] = {
        name = "Spawn in with 100 armour",
        price = 100000,
        power = 5,
        loadout = function( ply )
            ply:SetArmor( 100 )
        end
    },
    [3] = {
        name = "Unlock Gang Printer",
        price = 250000,
        power = 5,
    },
    [4] = {
        name = "Gang spawns with a Tommy Gun (Buff Tommy Gun)",
        price = 500000,
        power = 5,
        loadout = function( ply )
            ply:GivePermWeapon( "m9k_thompson" )
        end
    },
    [5] = {
        name = "Unlocks 1 more gang slot",
        buyFunc = AddMemberSlots(1),
        price = 750000,
        power = 5,
    },
    [6] = {
        name = "Gang spawns with Climb Swep",
        price = 1000000,
        power = 5,
		loadout = function(ply)
			ply:GivePermWeapon("climb_swep2")
		end,
    },
    [7] = {
        name = "Gang has meth entities",
        price = 1500000,
        power = 5,
    },
    [8] = {
        name = "Spawns with Lockpick",
        price = 2500000,
        power = 5,
        loadout = function(ply)
            ply:GivePermWeapon("pro_lockpick_update")
        end,
    },
    [9] = {
        name = "Gang spawns with a hammer",
        price = 5000000,
        power = 10,
        loadout = function(ply)
            ply:GivePermWeapon("wp_hammer")
        end
    },
    [10] = {
        name = "Gang spawns with Cracker",
        price = 7500000,
        power = 15,
        loadout = function(ply)
            ply:GivePermWeapon("3d2dcracker_weapon")
        end,
    },
    [11] = {
        name = "Gang spawns with a pickaxe",
        price = 10000000,
        power = 20,
        loadout = function(ply)
            ply:GivePermWeapon("pickaxe")
        end
    },
    [12] = {
        name = "Unlocks another 2 custom ranks",
        price = 10000000,
        buyFunc = AddToMaxRanks(2),
        power = 20
    },
    [13] = {
        name = "Gang ESP",
        price = 20000000,
        power = 40
    },
    [14] = {
        name = "Unlocks another 2 custom ranks",
        price = 20000000,
        buyFunc = AddToMaxRanks(2),
        power = 40
    },
    [15] = {
        name = "Gang spawns with a CSS source knife",
        price = 25000000,
        power = 50,
        loadout = function(ply)
            ply:GivePermWeapon("csgo_cssource")
        end
    },
    [16] = {
        name = "Gang spawns with Mossberg",
        price = 25000000,
        power = 50,
        loadout = function(ply)
            ply:GivePermWeapon("m9k_mossberg590")
        end,
    },
    [17] = {
        name = "Gang spawns with Magic Sword",
        price = 30000000,
        power = 55,
        loadout = function(ply)
            ply:GivePermWeapon("weapon_lightsaber")
        end,
    },
    [18] = {
        name = "Unlocks another custom rank",
        price = 30000000,
        buyFunc = AddToMaxRanks(1),
        power = 55
    },
    [19] = {
        name = "VIP events 50% off",
        price = 40000000,
        power = 65,
    },
    [20] = {
        name = "Unlocks another custom rank",
        price = 40000000,
        buyFunc = AddToMaxRanks(1),
        power = 65
    },
    [21] = {
        name = "Gang unlocks PKM",
        price = 50000000,
        power = 100,
        loadout = function(ply)
            ply:GivePermWeapon("m9k_pkm")
        end
    },
    [22] = {
        name = "Unlocks 1 more gang slot",
        buyFunc = AddMemberSlots(1),
        price = 50000000,
        power = 100,
    },
    [23] = {
        name = "Gang spawns with Revolver",
        price = 60000000,
        power = 110,
        loadout = function(ply)
            ply:GivePermWeapon("m9k_model627")
        end,
    },
    [24] = {
        name = "Gang spawns with Intervention",
        price = 60000000,
        power = 110,
        loadout = function(ply)
            ply:GivePermWeapon("m9k_intervention")
        end,
    },
    [25] = {
        name = "Prestige",
        price = 150000000,
        power = 250,
        prestige = true,
    },
}

function Gangs.GetLevelPrice(level, prestige)
	local price = Gangs.Config.Levels[level].price
	if prestige && prestige > 0 then
		price = price + (price * (prestige / 15))
	end
	return math.Round(price)
end

Dev.Command("gang_level_total", function(ply)
	local total = 0
	for i=0, 14 do
		local level_total = 0

		for k, v in pairs(Gangs.Config.Levels) do
			level_total = level_total + Gangs.GetLevelPrice(k, i) 
		end

		total = total + level_total
		print('Prestige ' .. i .. ': ' .. DarkRP.formatMoney(level_total))
	end
	print('Total: ' .. DarkRP.formatMoney(total))
end)

local base_url = "http://cloud-gaming.co.uk/darkrp/calling_cards/"

local card_options = {
	["african"] = base_url .. "ui_playercard_376.png",
	["golem"] = base_url .. "ui_playercard_324.png",
	["discovery"] = base_url .. "ui_playercard_t9287.png",
	["heartade"] = base_url .. "ui_playercard_003.png",
	["skull"] = base_url .. "ui_playercard_035.png",
	["airbourne"] = base_url .. "ui_playercard_071.png",
	["spider"] = base_url .. "ui_playercard_125.png",
	["godzilla"] = base_url .. "ui_playercard_606.png",
	["space"] = base_url .. "ui_playercard_653.png",
	["action"] = base_url .. "ui_playercard_670.png",
	["bear"] = base_url .. "ui_playercard_1050.png",
	["street"] = base_url .. "ui_playercard_t9474_v6.png",
	["jungle"] = base_url .. "ui_playercard_t9625.png",
	["gold_sniper"] = base_url .. "ui_playercard_mc_gold_sn_alpha50.png",
	["cartoon_shooter"] = base_url .. "ui_playercard_t91012.png",
	["skull_blue"] = base_url .. "ui_playercard_t9768.png",
	["anime"] = base_url .. "ui_playercard_1413.png",
	["airdrop"] = base_url .. "ui_playercard_t91406.png",
	["skydive"] = base_url .. "ui_playercard_t91060.png",
	["cinema_shootout"] = base_url .. "ui_playercard_t9332.png",
	["miami_bond"] = base_url .. "ui_playercard_t91019.png",
	["mist_fight"] = base_url .. "ui_playercard_t91099_sy.png",
	["skull_samurai"] = base_url .. "ui_playercard_t9599_v1.png",
	["skull_destroyer"] = base_url .. "ui_playercard_t9770.png",
	["future_dreads"] = base_url .. "ui_playercard_t9600_v4.png",
}

Gangs.Materials = {}
for id, str in pairs( list.Get( "OverrideMaterials" ) ) do
	if ( !table.HasValue( Gangs.Materials, str ) ) then
		table.insert( Gangs.Materials, str )
	end
end

function Gangs.PlayersGangHasItem(ply, item_id) 
	return ply:GetGang() && Gangs.Cache.HasItem(ply:GetGang(), item_id)
end

Gangs.CardInts = {}
for k, v in pairs(card_options) do
	local int = CallingCards.Register(k, v, Gangs.PlayersGangHasItem)
	if int then
		Gangs.CardInts[int] = true
	end
end

local player_models = {
	"models/player/Suits/male_01_closed_tie.mdl",
	"models/player/Suits/male_01_open.mdl",
	"models/player/Suits/male_01_open_waistcoat.mdl",
	"models/player/Suits/male_01_shirt_tie.mdl",
	"models/player/Suits/male_02_closed_tie.mdl",
	"models/player/Suits/male_02_open.mdl",
	"models/player/Suits/male_02_open_waistcoat.mdl",
	"models/player/Suits/male_02_shirt_tie.mdl",
	"models/player/Suits/male_03_closed_tie.mdl",
	"models/player/Suits/male_03_open.mdl",
	"models/player/Suits/male_03_open_waistcoat.mdl",
	"models/player/Suits/male_03_shirt_tie.mdl",
	"models/player/Suits/male_04_closed_tie.mdl",
	"models/player/Suits/male_04_open.mdl",
	"models/player/Suits/male_04_open_waistcoat.mdl",
	"models/player/Suits/male_04_shirt_tie.mdl",
	"models/player/Suits/male_05_closed_tie.mdl",
	"models/player/Suits/male_05_open.mdl",
	"models/player/Suits/male_05_open_waistcoat.mdl",
	"models/player/Suits/male_05_shirt_tie.mdl",
	"models/player/Suits/male_06_closed_tie.mdl",
	"models/player/Suits/male_06_open.mdl",
	"models/player/Suits/male_06_open_waistcoat.mdl",
	"models/player/Suits/male_06_shirt_tie.mdl",
	"models/player/Suits/male_07_closed_tie.mdl",
	"models/player/Suits/male_07_open.mdl",
	"models/player/Suits/male_07_open_waistcoat.mdl",
	"models/player/Suits/male_07_shirt_tie.mdl",
}


local function func(ply)
	return !ply:isCP() && !ply:isTerrorist() && !DarkRP.IsStaffJob(ply:Team()) && ply:Team() != TEAM_MUTANT
end

Gangs.PlayerModels = {}
for k, v in pairs(player_models) do
	Gangs.PlayerModels[v] = true
	PlayerModel.Register(v, func)
end

local accessories = {}

local gangTowerAccessories = {
	["gang_afro"] = {
		name = "Afro",
		model = "models/gmod_tower/afro.mdl",
		slot = "hat",
		scale = 1,
		offpos = Vector(0.61, 0, 4.3),
		offang = Angle(0, 15, 0),
	},
	["gang_jason_mask"] = {
		name = "Jason Mask",
		model = "models/gmod_tower/halloween_jasonmask.mdl",
		slot = "mask",
		scale = 1,
		offpos = Vector(1.2, -0.2, -4.9),
		offang = Angle(0, 10, 0),
	},
	["gang_teamrocket_hat"] = {
		name = "Team Rocket Hat",
		model = "models/gmod_tower/teamrockethat.mdl",
		slot = "hat",
		scale = 1.05,
		offpos = Vector(0, 0, 2.45),
		offang = Angle(0, 12, 0),
	},
	["gang_lego_head"] = {
		name = "Lego Head",
		model = "models/gmod_tower/legohead.mdl",
		slot = "mask",
		scale = 1.05,
		offpos = Vector(0, 0, 0),
		offang = Angle(0, 0, 0),
	},
	["gang_batman_mask"] = {
		name = "Batman Mask",
		model = "models/gmod_tower/batmanmask.mdl",
		slot = "mask",
		scale = 1.05,
		offpos = Vector(1.83, -0.2, 2.7),
		offang = Angle(0, 4.4, 0),
	},
	["gang_sombrero"] = {
		name = "Sombrero",
		model = "models/gmod_tower/sombrero.mdl",
		slot = "hat",
		scale = 1.05,
		offpos = Vector(1, 0, 5),
		offang = Angle(0, 12, 0),
	},
	["gang_drink_cap"] = {
		name = "Drink Cap",
		model = "models/gmod_tower/drinkcap.mdl",
		slot = "hat",
		scale = 1,
		offpos = Vector(0.61, 0, 4.28),
		offang = Angle(0, 0, 0),
	},
	["gang_fedora_hat"] = {
		name = "Fedora Hat",
		model = "models/gmod_tower/fedorahat.mdl",
		slot = "hat",
		scale = 1,
		offpos = Vector(0.61, 0, 5.5),
		offang = Angle(0, 0, 0),
	},
	["gang_metaknight_mask"] = {
		name = "Meta Knight Mask",
		model = "models/gmod_tower/metaknight_mask.mdl",
		slot = "mask",
		scale = 1,
		offpos = Vector(5.5, 0, -1.8),
		offang = Angle(0, 13.21, 0),
	},
}

for id, data in pairs(gangTowerAccessories) do
	accessories[id] = {
		name = data.name,
		scale = data.scale or 1,
		offpos = data.offpos,
		offang = data.offang,
		model = data.model,
		price = 50,
		category = "Gang",
		save = false,
		canSell = false,
		has_item_check = Gangs.PlayersGangHasItem,
		slot = data.slot,
	}
end

Gangs.PrestigeAccessoryIds = {}
for id in pairs(gangTowerAccessories) do
	Gangs.PrestigeAccessoryIds[id] = true
end

Gangs.AccessoryInts = {}
Gangs.Accessories = Gangs.Accessories || {}
for id, accessory in pairs(accessories) do
	accessory.id = id
	local item = Tokens.Accessories.Create(id, accessory)
	Gangs.Accessories[id] = item
	if accessory.slot == "hat" then
		Tokens.Accessories.Hats[id] = accessory
	else
		Tokens.Accessories.Masks[id] = accessory
	end
	local int = Tokens.Accessories.CreateMapping(accessory, accessory.slot == "hat")
	Gangs.AccessoryInts[int] = true
	table.insert(Tokens.Accessories.Items, item)
end

Gangs.PrestigeColors = {
	[0] = table.Copy(DankUI.Red),
	[1] = Color(140, 0, 255),
	[2] = Color(0, 13, 255),
	[3] = Color(0, 153, 255),
	[4] = Color(0, 255, 183),
	[5] = Color(102, 255, 0),
	[6] = Color(200, 255, 0),
	[7] = Color(255, 204, 0),
	[8] = Color(255, 115, 0),
	[9] = Color(255, 60, 0),
	[10] = Color(255, 0, 0),
}

local function AddPropLimit(gang, members)
	for k, v in pairs(members) do
		Gangs.UpdatePlayerPropLimit(v)
	end
end

Gangs.PermaWeapons = {
	["tfa_wintershowl"] = true,
	["tfa_paralyzer"] = true,
	["tfa_raygun_mark2"] = true,
	["tfa_scavenger"] = true,
}

Gangs.PermaSweps = {
	["tfa_thundergun"] = {desc = "COD Thundergun blows people away (gravity)."},
	["rust_rock_perma"] = {desc = "Melee rock with magic sword features."},
	["rust_torch_perma"] = {desc = "Glowing torch, no melee, with magic sword features."},
	["rust_hatchet_perma"] = {desc = "Melee hatchet with magic sword features."},
}

if SERVER then
	resource.AddWorkshop("105150660") -- gokart
	resource.AddWorkshop("3740576276") -- wonder wepsweps
	resource.AddWorkshop("3744920739") -- cosmetics
	resource.AddWorkshop("3744923018") -- rust sweps
end


Gangs.Config.PrestigeShop = {
	["cosmetic"] = {options=accessories, name="Exclusive Cosmetic", browse_locked=false},
	["weapon"] = {options=Gangs.PermaWeapons, name="Exclusive Weapon", limit=3, browse_locked=false},
	["swep"] = {options=Gangs.PermaSweps, name="Exclusive SWEP", limit=3, browse_locked=false},
	["custom_calling_card"] = {
		name = "Custom Calling Card",
		description = "Your own design/image. Create ticket on Discord after purchase.",
		custom_calling_card = true,
	},
	["prestige_prop_limit"] = {name="+20 Gang Prop Limit", activate=AddPropLimit, limit=1},
	["gokart"] = { name = "Gang Go-Kart", limit = 1 },
	["printer_cpu"] = {name="Credit Printer CPU (+15%)", limit=1},
	["player_model"] = {options=player_models, name="Exclusive Player Model", browse_locked=true}
	-- ["credits"] = {activate=function(gang) Gangs.UpdateCredits(gang, 20) end, name="+20 Gang Credits", no_save=true},
	-- ["gang_sign_material"] = {options=Gangs.Materials, name="Gang Sign Material",  is_material=true},
	-- ["calling_card"] = { options = card_options, name = "Preset calling cards (owned)", equip_only = true },
}

-- 1 cred = this much cash; credit cost = ceil(price / CreditToCash)
Gangs.Config.CreditToCash = 500000
