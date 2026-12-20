-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/sh_entities.lua
-- Printer cost: 5% of net worth, min £5k, max £25k (shared for server charge and client display).
PRINTER_COST_MIN = 5000
PRINTER_COST_CAP = 25000
PRINTER_COST_PERCENT = 0.05 -- 5%
function GetPrinterCost(ply)
	if not IsValid(ply) then return PRINTER_COST_MIN end
	local networth = ply:GetNetVar("money") or 0
	return math.max(PRINTER_COST_MIN, math.min(PRINTER_COST_CAP, math.Round(networth * PRINTER_COST_PERCENT)))
end

DarkRP.createEntity("Terminal Camera", {
	ent = "terminal_camera",
	model = "models/dav0r/camera.mdl",
	price = 2500,
	max = 1,
	cmd = "buyterminalcamera",
	category = "Other"
})

DarkRP.createEntity("Terminal", {
	ent = "terminal",
	model = "models/props_phx/rt_screen.mdl",
	price = 1000,
	max = 1,
	cmd = "buyterminal",
	category = "Other"
})

DarkRP.createEntity("Gang Credit Printer", {
	ent = "gang_credit_printer",
	model = "models/cg/credit_printer/credit_printer.mdl",
	price = 100000,
	max = 1,
	cmd = "buygangcreditprinter",
	customCheck = function(ply)
		return Cloud.DevMode || (!ply:isCP() && ply:Team() != TEAM_PHARMACIST && ply:GetGang() != nil && !Gangs.Cache.HasSpawnedPrinter(ply:GetGang()) && 
		Gangs.Permissions.HasPermission(ply, ply:GetGang(), 'z') && (Cloud.QAMode || #Gangs.OnlineMembers(ply:GetGang()) >= 2))
	end,
	CustomCheckFailMsg = 'You either do not have a gang or correct permission, not have 2+ online members, or your gang has spawned one.',
	category = "Other"
})


local drugsAllowed = {}

DarkRP.createEntity("Alcohol", {
	ent = "durgz_alcohol",
	model = "models/props_junk/PopCan01a.mdl",
	price = 2500,
	max = 1,
	cmd = "buyalcoholcan",
	allowed = drugsAllowed,
	category = "Drugs"
})

DarkRP.createEntity("PCP", {
	ent = "durgz_pcp",
	model = "models/props_lab/jar01a.mdl",
	price = 2500,
	max = 1,
	cmd = "buypcp",
	allowed = drugsAllowed,
	category = "Drugs"
})

DarkRP.createEntity("LSD", {
	ent = "durgz_weed",
	model = "models/props_lab/huladoll.mdl",
	price = 2500,
	max = 1,
	cmd = "buylsd",
	allowed = drugsAllowed,
	category = "Drugs"
})

local function HasDrugs(ply)
	return SERVER && ply:HasItem("drugs") || false
end

DarkRP.createEntity("Alcohol TKN", {
	ent = "durgz_alcohol",
	model = "models/props_junk/PopCan01a.mdl",
	price = 2500,
	max = 1,
	cmd = "buyalcoholcanperm",
	customCheck = HasDrugs,
	customCheckOnUI = true,
	category = "Drugs"
})

DarkRP.createEntity("PCP TKN", {
	ent = "durgz_pcp",
	model = "models/props_lab/jar01a.mdl",
	price = 2500,
	max = 1,
	cmd = "buypcpperm",
	customCheck = HasDrugs,
	customCheckOnUI = true,
	category = "Drugs"
})

DarkRP.createEntity("LSD TKN", {
	ent = "durgz_weed",
	model = "models/props_lab/huladoll.mdl",
	price = 2500,
	max = 1,
	cmd = "buylsdperm",
	customCheck = HasDrugs,
	customCheckOnUI = true,
	category = "Drugs"
})

/*

DarkRP.createEntity("Small Present", {
	ent = "small_gift",
	model = "models/items/cs_gift.mdl",
	price = 40000,
	max = 1,
	cmd = "buysmallpresent",
	category = "Other"
})

DarkRP.createEntity("Large Present", {
	ent = "large_gift",
	model = "models/items/cs_gift.mdl",
	price = 80000,
	max = 1,
	cmd = "buylargepresent",
	category = "Other"
})

*/

DarkRP.createEntity("Toll", {
	ent = "toll",
	model = "models/props_c17/fence01b.mdl",
	price = 5000,
	max = 1,
	cmd = "buytoll",
	allowed = {},
	category = "Other"
})

DarkRP.createEntity("Metal Detector", {
	ent = "metal_detector",
	model = "models/props_wasteland/interior_fence002e.mdl",
	price = 5000,
	max = 1,
	cmd = "buymetaldetector"
})

DarkRP.createEntity("Money Box", {
	ent = "money_box",
	model = "models/props_junk/PlasticCrate01a.mdl",
	price = 500,
	max = 1,
	cmd = "buymoneybox",
	category = "Other"
})

DarkRP.createEntity("Gang Sign", {
	ent = "gang_sign",
	model = "models/props_phx/construct/metal_plate1.mdl",
	price = 5000,
	max = 1,
	customCheck = function(ply)
		return ply:GetGang() != nil
	end,
	cmd = "buygangsign",
	category = "Other"
})

DarkRP.createEntity("Donation Box", {
	ent = "donation_box",
	model = "models/props_junk/PlasticCrate01a.mdl",
	price = 500,
	max = 1,
	cmd = "buydonationbox",
	category = "Other",
	allowed = {TEAM_HOBO}
})

DarkRP.createEntity("Charge", {
	ent = "printr_charge",
	model = "models/Items/battery.mdl",
	price = 1000,
	max = 1,
	cmd = "buyprintercharge",
	category = "Printers",
	customCheck = function(ply)
		return !ply:isCP()
	end
})

DarkRP.createEntity("CPU", {
	ent = "printr_cpu",
	model = "models/props_lab/reciever01d.mdl",
	price = 25000,
	max = 1,
	cmd = "buyprintercpu",
	category = "Printers",
	customCheck = function(ply)
		return !ply:isCP() && ply:Team() != TEAM_PHARMACIST
	end
})

DarkRP.createEntity("Printer", {
	ent = "printr",
	model = "models/cg/money_printer/money_printer.mdl",
	price = 7000,
	max = 1,
	cmd = "buyprinter",
	category = "Printers",
	getPrice = function(ply) return GetPrinterCost(ply) end,
	customCheck = function(ply)
		return !ply:isCP() && ply:Team() != TEAM_PHARMACIST && (SERVER && ply:GetCount("printr_automated") == 0 && (!ply.Printer || !IsValid(ply.Printer)))
	end
})

DarkRP.createEntity("Printer Rack", {
	ent = "printr_rack",
	model = "models/stromic/rack.mdl",
	price = 50000,
	max = 3,
	cmd = "buyprinterrack",
	category = "Printers",
	allowed = {TEAM_BANKER}
})

--[[ Legacy crypto_miner F4 entity (replaced by Bitminers). Not used.
DarkRP.createEntity("Crypto Miner", {
	ent = "crypto_miner",
	model = "models/props_lab/monitor01a.mdl",
	price = 10000,
	max = 1,
	cmd = "buycryptominer",
	category = "Crypto",
	allowed = {TEAM_CRYPTO}
})
--]]

DarkRP.createEntity("Blackjack Table", {
	ent = "pcasino_blackjack_table",
	model = "models/freeman/owain_blackjack_table.mdl",
	price = 10000,
	max = 1,
	category = "Casino",
	cmd = "buyblackjacktable",
	allowed = {TEAM_CASINOMANAGER}
})

DarkRP.createEntity("Roulette Table", {
	ent = "pcasino_roulette_table",
	model = "models/freeman/owain_roulette_table.mdl",
	price = 10000,
	max = 1,
	category = "Casino",
	cmd = "buyroulettetable",
	allowed = {TEAM_CASINOMANAGER}
})

-- Teams that can SEE meth entities in F4.
-- Actual access is controlled by `methEntityCheck` so we can show the items without granting them for free.
local allowedMeth = {
	TEAM_DDEALER,
	TEAM_INSURGENT,
	TEAM_GANG_COOK,

	-- "The Bad" jobs (gang level unlock via Gangs.GangMethAccess):
	TEAM_GANG,
	TEAM_MOB,
	TEAM_THIEF,
	TEAM_MTHEIF,
	TEAM_SCUM,
	TEAM_STEALTH,
	TEAM_PARKOUR,
}

-- Teams that ALWAYS have meth access (not gated by gang level).
local allowedMethAlways = {
	[TEAM_DDEALER] = true,
	[TEAM_INSURGENT] = true,
	[TEAM_GANG_COOK] = true,
}
local function methEntityCheck(ply)
	if allowedMethAlways[ply:Team()] then return true end
	-- Custom jobs should be able to unlock meth when their job has the `meth` attribute.
	-- On the client, `RPExtraTeams[team].id` is the custom job id.
	if DarkRP and DarkRP.CustomJobAttributes and RPExtraTeams then
		local team_tbl = RPExtraTeams[ply:Team()]
		local job_id = team_tbl and team_tbl.id

		-- Fallback (server-side) mapping if present.
		if not job_id and Jobs and Jobs.TeamToJobID then
			job_id = Jobs.TeamToJobID[ply:Team()]
		end

		if job_id and DarkRP.CustomJobAttributes[job_id] and DarkRP.CustomJobAttributes[job_id].meth then
			return true
		end
	end
	return Gangs and Gangs.GangMethAccess and Gangs.GangMethAccess(ply)
end

DarkRP.createEntity("Gas Canister", {
	ent = "eml_gas",
	model = "models/props_c17/canister01a.mdl",
	price = 500,
	max = 1,
	category = "Drugs",
	cmd = "buygascanister",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Liquid Iodine", {
	ent = "eml_iodine",
	model = "models/props_lab/jar01b.mdl",
	price = 600,
	max = 1,
	category = "Drugs",
	cmd = "buyiodine",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Jar", {
	ent = "eml_jar",
	model = "models/props_lab/jar01a.mdl",
	price = 500,
	max = 1,
	category = "Drugs",
	cmd = "buyjar",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Muriatic Acid", {
	ent = "eml_macid",
	model = "models/props_junk/garbage_plasticbottle001a.mdl",
	price = 800,
	max = 1,
	category = "Drugs",
	cmd = "buymacid",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Pot", {
	ent = "eml_pot",
	model = "models/props_c17/metalPot001a.mdl",
	price = 800,
	max = 2,
	category = "Drugs",
	cmd = "buypot",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Special Pot", {
	ent = "eml_spot",
	model = "models/props_c17/metalPot001a.mdl",
	price = 1000,
	max = 1,
	category = "Drugs",
	cmd = "buyspot",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Stove", {
	ent = "eml_stove",
	model = "models/props_c17/furnitureStove001a.mdl",
	price = 8000,
	max = 1,
	category = "Drugs",
	cmd = "buystove",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Liquid Sulfur", {
	ent = "eml_sulfur",
	model = "models/props_lab/jar01b.mdl",
	price = 1000,
	max = 1,
	category = "Drugs",
	cmd = "buysulfur",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

DarkRP.createEntity("Water", {
	ent = "eml_water",
	model = "models/props_junk/garbage_plasticbottle003a.mdl",
	price = 300,
	max = 1,
	category = "Drugs",
	cmd = "buywater",
	allowed = allowedMeth,
	customCheck = methEntityCheck,
	customCheckOnUI = true,
})

local moonshine = {TEAM_BREWER}
if TEAM_HALLOWEEN then
	table.insert(moonshine, TEAM_HALLOWEEN)
end
if TEAM_GRINCH then
	table.insert(moonshine, TEAM_GRINCH)
end
if TEAM_SANTA then
	table.insert(moonshine, TEAM_SANTA)
end

DarkRP.createEntity("Dank Juice", {
	ent = "bottle2",
	model = "models/props_junk/garbage_glassbottle003a.mdl",
	price = 1000,
	max = 1,
	category = "Moonshine",
	cmd = "buydankjuice",
	hide = true,
	noDirectPurchase = true,
	allowed = moonshine
})

DarkRP.createEntity("Alcohol", {
	ent = "bottle1",
	model = "models/props_junk/garbage_plasticbottle003a.mdl",
	price = 1000,
	max = 1,
	category = "Moonshine",
	cmd = "buyalcohol",
	hide = true,
	noDirectPurchase = true,
	allowed = moonshine
})

DarkRP.createEntity("Brewer", {
	ent = "bottlemaker",
	model = "models/cg/moonshine_brewer/moonshine_brewer.mdl",
	price = 12000,
	max = 1,
	category = "Moonshine",
	cmd = "buybottlemaker",
	allowed = moonshine
})

local allowedDJ = {TEAM_RADIO, TEAM_INSURGENT, TEAM_VANGUARD}

DarkRP.createEntity("TV", {
	ent = "whk_tv",
	model = "models/props/cs_office/TV_plasma.mdl",
	price = 1000,
	max = 1,
	category = "Other",
	cmd = "buywhktv",
	allowed = allowedDJ
})

DarkRP.createEntity("Charger Battery", {
	ent = "recharger_charge",
	model = "models/props_lab/tpplug.mdl",
	price = 500,
	max = 1,
	cmd = "buychargerbattery",
	category = "Medic",
	allowed = {TEAM_MEDIC, TEAM_SWATM, TEAM_PHARMACIST, TEAM_BATTLEMEDIC}
})

DarkRP.createEntity("Armor Charger CJ", {
	ent = "armor_charger_slow",
	model = "models/props_combine/health_charger001.mdl",
	price = 20000,
	max = 1,
	category = "Medic",
	cmd = "buyarmorchargercj",
	allowed = {TEAM_FATMAN, TEAM_SAVAGE, TEAM_INSURGENT, TEAM_VANGUARD}
})

DarkRP.createEntity("Armor Charger TKN", {
	ent = "armor_charger_slow",
	model = "models/props_combine/health_charger001.mdl",
	price = 20000,
	max = 1,
	category = "Medic",
	cmd = "buyarmorchargertkn",
	customCheck = function(ply)
		return SERVER && ply:HasItem("armour_charger")
	end
})

DarkRP.createEntity("Armor Charger", {
	ent = "armor_charger",
	model = "models/props_c17/consolebox05a.mdl",
	price = 5000,
	max = 1,
	category = "Medic",
	cmd = "buyarmorcharger",
	customCheckOnUI = true,
	customCheck = function(ply)
		if SERVER then
			local id = JobLevels.JobToID[ply:Team()]
			if id && id == "swat_medic" && JobLevels.HasUnlock(ply, "swat_medic", "passive_chargers") then
				return true
			end
			return ply:Team() == TEAM_MEDIC or ply:Team() == TEAM_PHARMACIST
		else
			return ply:isCP() || ply:Team() == TEAM_MEDIC or ply:Team() == TEAM_PHARMACIST
		end
	end
})

DarkRP.createEntity("Health Charger", {
	ent = "health_charger",
	model = "models/props_c17/consolebox05a.mdl",
	price = 3500,
	max = 1,
	category = "Medic",
	cmd = "buyhealthcharger",
	customCheck = function(ply)
		return SERVER && ((ply:Team() == TEAM_SWATM && JobLevels.HasUnlock(ply, "swat_medic", "passive_chargers")) || ply:Team() == TEAM_MEDIC or ply:Team() == TEAM_PHARMACIST)
	end,
	allowed = {TEAM_MEDIC, TEAM_SWATM, TEAM_PHARMACIST}
})

DarkRP.createEntity("Gun Shelf", {
	ent = "gun_shelf",
	not_in_spawn = true,
	model = "models/props_c17/furnitureshelf001a.mdl",
	price = 8000,
	max = 1,
	category = "Other",
	cmd = "buygunshelf",
	allowed = {} 
})

DarkRP.createEntity("Gun Shelf Perma", {
	ent = "gun_shelf",
	not_in_spawn = true,
	model = "models/props_c17/furnitureshelf001a.mdl",
	price = 8000,
	max = 1,
	category = "Other",
	cmd = "buygunshelfperma",
	hide = true,
	customCheck = function(ply)
		return SERVER && ply:HasItem("gun_shelf")
	end
})

DarkRP.createEntity("Board Game CJ", {
	ent = "ent_chess_board",
	model = "models/props_phx/games/chess/board.mdl",
	price = 5000,
	max = 1,
	category = "Other",
	cmd = "buyboardgamecj",
	allowed = {}
})

local function boardGameCheck(ply)
	if SERVER then
		if ply.HasItem and ply:HasItem("chess_board") then return true end
	elseif ply.OwnsItem and ply:OwnsItem("chess_board") then
		return true
	end
	return false
end

DarkRP.createEntity("Board Game", {
	ent = "ent_chess_board",
	model = "models/props_phx/games/chess/board.mdl",
	price = 5000,
	max = 1,
	category = "Other",
	cmd = "buyboardgame",
	customCheck = boardGameCheck,
	customCheckOnUI = true,
	CustomCheckFailMsg = "Buy Board Game access in the token store, or add it to your custom job."
})

local allowedWeed = {TEAM_GANG, TEAM_INSURGENT, TEAM_FATMAN, TEAM_SAVAGE, TEAM_GANG_COOK}
if TEAM_HALLOWEEN then
	table.insert(allowedWeed, TEAM_HALLOWEEN)
end
if TEAM_GRINCH then
	table.insert(allowedWeed, TEAM_GRINCH)
end
if TEAM_SANTA then
	table.insert(allowedWeed, TEAM_SANTA)
end

DarkRP.createEntity("Plant Pot", {
	ent = "weed_plant",
	model = "models/nater/weedplant_pot.mdl",
	price = 12000,
	max = 1,
	category = "Weed",
	cmd = "buyplantpot",
	allowed = allowedWeed
})

DarkRP.createEntity("Stardawg Seeds", {
	ent = "weed_seed",
	model = "models/props_junk/garbage_bag001a.mdl",
	price = 6000,
	max = 1,
	category = "Weed",
	cmd = "buyseeds",
	hide = true,
	noDirectPurchase = true,
	allowed = allowedWeed
})

DarkRP.createEntity("Grow Formula", {
	ent = "weed_grow",
	model = "models/props_junk/garbage_plasticbottle001a.mdl",
	price = 25000,
	max = 1,
	cmd = "buygrowformula",
	hide = true,
	noDirectPurchase = true,
	category = "Weed",
	allowed = allowedWeed
})

DarkRP.createEntity("Weed Box", {
	ent = "weed_box",
	model = "models/props_junk/PlasticCrate01a.mdl",
	price = 10000,
	max = 1,
	category = "Weed",
	cmd = "buyweedbox",
	allowed = allowedWeed
})

DarkRP.createEntity("Drug Lab", {
	ent = "drug_lab",
	model = "models/props_lab/crematorcase.mdl",
	price = 35000,
	max = 1,
	category = "Drugs",
	cmd = "buydruglab",
	allowed = {}
})

DarkRP.createEntity("Shelf", {
	ent = "store_shelf",
	model = "models/props_c17/furnitureshelf001a.mdl",
	price = 1500,
	max = 1,
	category = "Store",
	cmd = "buystoreshelf",
	allowed = {TEAM_STOREOWNER, TEAM_VANGUARD}
})

-- Registered after Gangs loads (sh_entities runs before modules).
hook.Add("DarkRPFinishedLoading", "Gangs.AmmoBoxF4", function()
	DarkRP.createEntity("Gang Ammo Box", {
		ent = "ammo_box",
		model = "models/items/ammocrate_smg1.mdl",
		price = 8000,
		max = 1,
		cmd = "buygangammobox",
		customCheck = function(ply)
			-- CP should not be able to spawn gang unlock entities.
			if ply.isCP and ply:isCP() then return false end
			local g = ply:GetGang()
			return g and g ~= "" and Gangs and Gangs.Cache and Gangs.Cache.HasItem(g, "gang_ammo_box")
		end,
		customCheckOnUI = true,
		CustomCheckFailMsg = "Your gang has not unlocked the Ammo Box in the Gang Credit Store.",
		category = "Other"
	})
end)

hook.Add("DarkRPFinishedLoading", "Pharmacy.F4Entities", function()
	local pharm = {TEAM_PHARMACIST}
	DarkRP.createEntity("Pharmacy grow bed", {
		ent = "weed_plant",
		model = "models/nater/weedplant_pot.mdl",
		price = 7500,
		max = 2,
		category = "Pharmacy",
		cmd = "buypharmgrowbed",
		allowed = pharm,
		spawn = function(ply, tr, tblE)
			local ent = ents.Create("weed_plant")
			if not ent:IsValid() then error("weed_plant invalid") end
			ent.dt = ent.dt or {}
			ent.dt.owning_ent = ply
			ent:CPPISetOwner(ply)
			if ent.Setowning_ent then ent:Setowning_ent(ply) end
			ent:SetPos(tr.HitPos + Vector(0, 0, 4))
			ent.SID = ply.SID
			ent.allowed = tblE.allowed
			ent.DarkRPItem = tblE
			ent.PharmacyPlant = true
			ent:SetCustomCollisionCheck(true)
			ent:Spawn()
			local phys = ent:GetPhysicsObject()
			if phys:IsValid() then phys:Wake() end
			return ent
		end,
	})
	-- Strain mixer (pharmacy_processor) and packager: map / admin spawn only, not F4
end)
