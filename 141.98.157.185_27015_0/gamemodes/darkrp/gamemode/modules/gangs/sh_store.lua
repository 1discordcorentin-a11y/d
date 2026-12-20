-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_store.lua
Gangs.Store = Gangs.Store or {}

-- Gang-only drug time bonus vs base config; compared to skill result (cook seconds / stove tick), not multiplied into it.
Gangs.Store.ReducedDrugCookTimeMult = 0.85

if SERVER then
    function Gangs.Store.Colour(gang, args)
        local color = Gangs.StringToColor(args[1])
        if color then
            Gangs.UpdateColor(gang, color)
        end
    end

    function Gangs.Store.BuffZone(gang, args)
        local zone = args[1]
        if zone then
            Cloud.Zone.AdjustPrinters(3600, 0.3, zone) 
        end
    end

    function Gangs.Store.ChargeArea(gang, args)
        local zone = args[1]
        if zone then
            Cloud.Zone.ChargeArea(3600, zone) 
        end
    end

    function Gangs.Store.CreditPrinterReplacement(gang, args)
        Gangs.Cache.ClearSpawnedPrinter(gang)
    end
end

Gangs.Store.Items = {
    ["change_colour"] = {price=50, on_buy=Gangs.Store.Colour, save=false, name="Gang Colour", desc="Change your gangs colour.", args={[1] = "color"}},
    ["color_sign"] = {price=75, on_buy=false, save=true, name="Gang Colour: Sign", desc="Your gang sign is painted your gang colour."},
    ["color_moonshine"] = {price=30, on_buy=false, save=true, name="Gang Colour: Moonshine", desc="Your moonshine brewers are painted your gang colour."},
    ["color_metal_detector"] = {price=30, on_buy=false, save=true, name="Gang Colour: Metal Detector", desc="Your metal detectors are painted your gang colour."},
    ["rival_metal_detector_alert"] = {price=20, on_buy=false, save=true, name="Rival Metal Detector Alert", desc="Lets your metal detectors alert your gang when a rival member is detected."},
    ["color_doors"] = {price=150, on_buy=false, save=true, name="Gang Colored Doors", desc="Makes your gangs doors your gang color."},
    ["color_weed_box"] = {price=30, on_buy=false, save=true, name="Gang Colour: Weed Box", desc="Your weed boxes are painted your gang colour."},
    ["color_weed_pots"] = {price=30, on_buy=false, save=true, name="Gang Colour: Weed Pots", desc="Your weed pots are painted your gang colour."},
    ["gang_dealer"] = {price=50, on_buy=false, save=true, name="Gang Dealer", desc="Get access to exclusive weapons with a new job."},
    ["gang_cook_job"] = {price=100, on_buy=false, save=true, name="Gang Cook Job", desc="One job that has meth, cocaine and weed. 1 slot."},
    ["anti_ithaca"] = {price=175, on_buy=false, save=true, name="Anti Ithaca", desc="Makes your gang doors ithaca resistent."},
    ["lockpick_slow"] = {price=100, on_buy=false, save=true, name="Lockpick Slow", desc="Doubles the time it takes to lockpick your gangs doors."},
    ["extra_pots"] = {price=200, on_buy=false, save=true, name="Extra Weed Grow", desc="Allows you to use more grow formula."},
    ["extra_moonshine"] = {price=125, on_buy=false, save=true, name="Extra Brewer", desc="Get an extra moonshine brewer."},
    ["25_weed_limit"] = {price=100, on_buy=false, save=true, name="+10% Weed Price", desc="Earn an extra 10% when selling weed."},
    ["color_printer"] = {price=50, on_buy=false, save=true, name="Gang Colour: Printer", desc="Your money printers are painted your gang colour."},
    ["color_credit_printer"] = {price=50, on_buy=false, save=true, name="Gang Colour: Credit Printer", desc="Your gang credit printer is painted your gang colour."},
    ["credit_printer_replacement"] = {price=2, on_buy=Gangs.Store.CreditPrinterReplacement, save=false, rebuyable=true, name="Spawn Replacement: Credit Printer", desc="Clears the one-spawn lock if your credit printer was destroyed, so you can buy another from the F4 menu. Only when no printer exists and the lock is still active."},
    ["printer_50_zone"] = {price=10, on_buy=Gangs.Store.BuffZone, save=false, name="30% Printer Zone Boost", desc="Pick a zone to boost all printers in by 30% for 1 hour.", args={[1] = "string"}},
    ["printer_charge_1hour"] = {price=5, on_buy=Gangs.Store.ChargeArea, save=false, name="Permanent Printer Charge Zone", desc="Pick a zone to permanently charge printers for 1 hour.", args={[1] = "string"}},
    ["gang_ally_pact"] = {price=100, save=true, name="Gang Alliance", desc="Ally with another gang. Leaders can also allow allies to unlock your gang-owned doors."},
    ["gang_ally_esp"] = {price=50, save=true, name="Ally ESP", desc="See allied gang members through walls."},
    ["gang_rival_system"] = {price=50, save=true, name="Rival System", desc="Choose up to 3 rival gangs. Track kills, turfs, etc vs them."},
    ["custom_rank_colours"] = {price=100, on_buy=false, save=true, name="Custom Rank Colours", desc="Select colours for each rank."},
    ["prop_limit"] = {price=100, on_buy=false, save=true, name="+10 Gang Prop Limit", desc="Adds +10 props per member."},
    ["gold_gmod_tool"] = {price=30, on_buy=false, save=true, name="Gold Toolgun", desc="Toolgun appears shiny gold for all gang members."},
    ["gang_ammo_box"] = {price=75, on_buy=false, save=true, name="Ammo Box (F4)", desc="Unlocks the Ammo Box bought via F4."},
    ["reduced_cocaine_time"] = {price=80, on_buy=false, save=true, name="Reduced Cocaine Time", desc="Cook cocaine ~15% faster vs base time."},
    ["reduced_meth_time"] = {price=80, on_buy=false, save=true, name="Reduced Meth Time", desc="Cook meth ~15% faster vs base tick on your stoves."},
    ["item_bank"] = {price=100, on_buy=false, save=true, name="Gang Inventory", desc="Shared item storage for your gang. Open it from Gang Home."},
    ["gang_pings"] = {price=75, on_buy=false, save=true, name="Gang Pings", desc="Your ping key (middle mouse, change it in F4) marks a spot for your gang, double tap marks an enemy. Pick which ranks can ping in Ranks."}
}

function Gangs.Store.CanAfford(item_id, gang)
    local credits = Gangs.Cache.GetCredits(gang)
    local item = Gangs.Store.Items[item_id]
    return credits >= item.price
end

function Gangs.Store.ItemExists(item_id)
    return Gangs.Store.Items[item_id] != nil
end

local function HasItem(pl, item_id)
	return CLIENT or SERVER and (pl:GetGang() and Gangs.Cache.HasItem(pl:GetGang(), item_id))
end

local function BadPermissions(raid, mug, kidnap)
	return {
		["Can raid"] = raid,
		["Can mug"] = mug,
		["Can kidnap"] = kidnap
	}
end

local player_GetAll = player.GetAll
local function GangBossIsFree(gang, max)
    local count = 0
    for k, v in pairs(player_GetAll()) do
        if v:Team() == TEAM_GANGBOSS and v:GetGang() == gang then
            count = count + 1
            if count == max then
                return false
            end
        end
    end
    return true
end

local function GangBossCheck(ply)
    local gang = ply:GetGang()
	if !gang then return false end
    local level = Gangs.Cache.GetLevel(gang)
	local permanent_levels = Gangs.Cache.GetPermanentLevels(gang)
    if level and (level >= 16 || permanent_levels[16]) then
		local max = 1
		if level >= 22 || permanent_levels[22] then
			max = max + 1
		end
		if level >= 23 || permanent_levels[23] then
			max = max + 1
		end
        return GangBossIsFree(gang, max)
    end
    return false
end

hook.Add("DarkRPFinishedLoading", "Gangs.Job", function()
    TEAM_GANGWEP = AddExtraTeam("Gang Dealer", {
        color = Color(255, 102, 178),
        model = "models/player/eli.mdl",
        description = [[Your gang is getting somewhere. You need your own supplies.]],
        weapons = {},
        command = "gangdealer",
        permissions = BadPermissions(false, false, false),
        max = 5,
        salary = 0,
        admin = 0,
        vote = false,
        chief = false,
        canDemote = false,
        hasLicense = true,
        customCheck = function(ply) return HasItem(ply, "gang_dealer") end,
        CustomCheckFailMsg = "Your gang has not unlocked this job.",
        PlayerLoadout = function( ply ) return ply:SetArmor( 100 ) end,
        category = "The Bad"
    })

    TEAM_GANGBOSS = AddExtraTeam("Gang Boss", {
        color = Color(255, 102, 102),
        model = "models/player/gman_high.mdl",
        description = [[The gang boss.]],
        weapons = {},
        command = "gangboss",
        permissions = BadPermissions(true, true, true),
        max = 20,
        salary = 0,
        admin = 0,
        vote = false,
        chief = false,
        canDemote = false,
        hasLicense = true,
        customCheck = GangBossCheck,
        CustomCheckFailMsg = "Your gang has not unlocked this job or someone in your gang is already using it.",
        PlayerLoadout = function( ply ) return ply:SetArmor( 100 ) end,
        category = "The Bad"
    })

	if SERVER then
        -- Gang level loadouts apply to any job in category "The Bad", but not terrorist jobs
        local function plyGetsGangLoadout(ply)
            if ply:isCP() or ply:isTerrorist() then return false end
            local jobTable = ply:getJobTable()
            return jobTable and jobTable.category == "The Bad"
        end
        hook.Add("PostPlayerLoadout", "Gangs.LoadOut", function(ply)
            local gang = ply:GetGang()
            if gang and plyGetsGangLoadout(ply) then
                local level = Gangs.Cache.GetLevel(gang)
                if level >= 1 then
                    for i=1, level do
						if !Gangs.Config.Levels[i] then break end
                        local loadout = Gangs.Config.Levels[i].loadout
                        if loadout then
                            loadout(ply)
                        end
                    end
                end
				for k, v in pairs(Gangs.Cache.GetPermanentLevels(gang)) do
					if k > level then
                        local loadout = Gangs.Config.Levels[k].loadout
                        if loadout then
                            loadout(ply)
                        end
					end
				end
            end
			if ply:GetNetVar("gang") == 178 && (ply:GetNetVar("gangRank") == "Capo" || ply:GetNetVar("gangRank") == "Underboss" || ply:GetNetVar("gangRank") == "owner") then
				ply:GivePermWeapon("mac_bo2_exec")
			end
			if ply:GetNetVar("gang") == 2472 then
				ply:GivePermWeapon("weapon_m4a1_beast")
				ply:GivePermWeapon("mac_bo2_xpr50")
			end
            if ply:GetNetVar("gang") == 4 then
                ply:GivePermWeapon("weapon_fed")
            end
        end)
	end

	local allowed = {TEAM_GANGWEP}

    DarkRP.createShipment("M4A1 CSS", {
        model = "models/weapons/w_rif_m4a1.mdl",
        entity = "bb_m4a1",
        price = 212500,
        amount = 10,
        separate = true,
        pricesep = 25000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("TMP", {
        model = "models/weapons/w_smg_tmp.mdl",
        entity = "bb_tmp",
        price = 153000,
        amount = 10,
        separate = true,
        pricesep = 18000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("USP", {
        model = "models/weapons/w_pist_usp.mdl",
        entity = "bb_usp",
        price = 85000,
        amount = 10,
        separate = true,
        pricesep = 10000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("Bizon", {
        model = "models/weapons/w_pp19_bizon.mdl",
        entity = "m9k_bizonp19",
        price = 127500,
        amount = 10,
        separate = true,
        pricesep = 15000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("Double Barrel", {
        model = "models/weapons/w_double_barrel_shotgun.mdl",
        entity = "m9k_dbarrel",
        price = 425000,
        amount = 10,
        separate = true,
        pricesep = 50000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("Dragunov", {
        model = "models/weapons/w_svd_dragunov.mdl",
        entity = "m9k_dragunov",
        price = 340000,
        amount = 10,
        separate = true,
        pricesep = 40000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("Scoped Taurus", {
        model = "models/weapons/w_raging_bull_scoped.mdl",
        entity = "m9k_scoped_taurus",
        price = 59500,
        amount = 10,
        separate = true,
        pricesep = 7000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("Browning Auto", {
        model = "models/weapons/w_browning_auto.mdl",
        entity = "m9k_browningauto5",
        price = 170000,
        amount = 10,
        separate = true,
        pricesep = 20000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("USAS", {
        model = "models/weapons/w_usas_12.mdl",
        entity = "m9k_usas",
        price = 212500,
        amount = 10,
        separate = true,
        pricesep = 25000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("VAL", {
        model = "models/weapons/w_dmg_vally.mdl",
        entity = "m9k_val",
        price = 170000,
        amount = 10,
        separate = true,
        pricesep = 20000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
    DarkRP.createShipment("Winchester 73", {
        model = "models/weapons/w_winchester_1873.mdl",
        entity = "m9k_winchester73",
        price = 212500,
        amount = 10,
        separate = true,
        pricesep = 25000,
        noship = false,
        allowed = allowed,
	    category = "Weapons"
    })
end)
