-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/servers/darkrp/items.lua
function Tokens.Load()
    Tokens.CFG.AddCategory("Misc")
    Tokens.CFG.AddCategory("Skills")
end

local function VIPUpgradeCheck(ply)
    if ply:GetUserGroup() == "vip" or ply:GetUserGroup() == "goldvip" then
        return true
    else
        Tokens.Notify(ply, "You must be VIP to buy this!")
    end
    return false
end

Tokens.CFG.Items = {
    Tokens.CFG.CreateItem({
        id = "insurgent_cj",
        name = "Insurgent Job",
        category = "Misc",
        boneNumber = 4,
        price = 400,
		description = 'Access to exclusive Insurgent custom job.',
        model = "models/player/guerilla.mdl",
        job = "insurgent",
        save = true,
        noSale = true,
        onlyTokens = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "vanguard_cj",
        name = "Vanguard Job",
        category = "Misc",
        boneNumber = 4,
        price = 450,
		description = 'Access to exclusive Vanguard CP custom job.',
        model = "models/furious/player/policeint/policeint_male_02.mdl",
        bodygroups = {[2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 2, [8] = 1},
        job = "vanguard",
        save = true,
        noSale = true,
        onlyTokens = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "mining_cj",
        name = "Mining Pete Job",
        category = "Misc",
        boneNumber = 4,
        price = 400,
        model = "models/player/eli.mdl",
        save = true,
        hidden = true,
        noSale = true,
        onlyTokens = true,
        canSell = false 
    }),
    Tokens.CFG.CreateItem({
        id = "extra_printer",
        name = "Extra Printer",
        category = "Misc",
        price = 125,
		description = 'Access to the extra printer plugin. Prints same amount as base printer. Theoretically doubling the amount you print.',
        model = "models/props_c17/consolebox01a.mdl",
        save = true,
        onlyTokens = true,
        noSale = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "gun_shelf",
        name = "Gun Shelf",
        category = "Misc",
        price = 125,
		hidden = true,
        model = "models/props_c17/furnitureshelf001a.mdl",
        save = true,
        onlyTokens = true,
        noSale = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "armour_charger",
        name = "Armour Charger",
        category = "Misc",
		description = 'Access to armour charger entity.',
        price = 350,
        model = "models/props_combine/health_charger001.mdl",
        save = true,
        noSale = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "chess_board",
        name = "Board Game",
        category = "Misc",
		description = 'Access to the chess and checkers board entity.',
        price = 100,
        model = "models/props_phx/games/chess/board.mdl",
        scale = 0.12,
        save = true,
        noSale = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "500_ammo",
        name = "+500 Ammo",
        category = "Misc",
		description = '+500 rifle, pistol, smg, sniper, shotgun and revolver ammo on each spawn.',
        price = 150,
        model = "models/items/ammocrate_ar2.mdl",
		scale = 0.5,
        save = true,
        noSale = true,
        canSell = true,
		hook = 'Tokens.PlayerSpawn',
        func = Tokens.ItemFunctions.Ammo(500),
    }),
    Tokens.CFG.CreateItem({
        id = "50sp",
        name = "50 Skill Points",
        category = "Skills",
        price = 100,
        func = Tokens.ItemFunctions.GiveSkillPoints(50),
        model = "models/maxofs2d/hover_rings.mdl",
        save = false,
        noSale = true,
        onlyTokens = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "100sp",
        name = "100 Skill Points",
        category = "Skills",
        price = 175,
        func = Tokens.ItemFunctions.GiveSkillPoints(100),
        model = "models/maxofs2d/hover_rings.mdl",
        save = false,
        noSale = true,
        onlyTokens = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "200sp",
        name = "200 Skill Points",
        category = "Skills",
        price = 325,
        func = Tokens.ItemFunctions.GiveSkillPoints(200),
        model = "models/maxofs2d/hover_rings.mdl",
        save = false,
        noSale = true,
        onlyTokens = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "400sp",
        name = "400 Skill Points",
        category = "Skills",
        price = 600,
        func = Tokens.ItemFunctions.GiveSkillPoints(400),
        model = "models/maxofs2d/hover_rings.mdl",
        save = false,
        noSale = true,
        onlyTokens = true,
        canSell = false
    }),
    -- money 
    -- Tokens.CFG.CreateItem({
    --     id = "20m",
    --     name = "20M RPCash",
    --     category = "Misc",
    --     price = 100,
    --     func = Tokens.ItemFunctions.GiveMoney(20000000),
    --     model = "models/props/cs_assault/money.mdl",
    --     save = false,
    --     noSale = true,
    --     onlyTokens = true,
    --     canSell = false
    -- }),
    -- Tokens.CFG.CreateItem({
    --     id = "40m",
    --     name = "40M RPCash",
    --     category = "Misc",
    --     price = 190,
    --     func = Tokens.ItemFunctions.GiveMoney(40000000),
    --     model = "models/props/cs_assault/money.mdl",
    --     save = false,
    --     noSale = true,
    --     onlyTokens = true,
    --     canSell = false
    -- }),
    -- Tokens.CFG.CreateItem({
    --     id = "80m",
    --     name = "80M RPCash",
    --     category = "Misc",
    --     price = 360,
    --     func = Tokens.ItemFunctions.GiveMoney(80000000),
    --     model = "models/props/cs_assault/money.mdl",
    --     save = false,
    --     noSale = true,
    --     onlyTokens = true,
    --     canSell = false
    -- }),
    -- Tokens.CFG.CreateItem({
    --     id = "160m",
    --     name = "160M RPCash",
    --     category = "Misc",
    --     price = 700,
    --     func = Tokens.ItemFunctions.GiveMoney(160000000),
    --     model = "models/props/cs_assault/money.mdl",
    --     save = false,
    --     noSale = true,
    --     onlyTokens = true,
    --     canSell = false
    -- }),
    -- ranks
    Tokens.CFG.CreateItem({
        id = "vip",
        name = "VIP",
        category = "Ranks",
        price = 100,
        func = Tokens.ItemFunctions.GiveRank("vip"),
        model = "models/props_combine/breenbust.mdl",
        save = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "uvip",
        name = "Ultimate VIP",
        category = "Ranks",
        price = 175,
        func = Tokens.ItemFunctions.GiveRank("ultimatevip"),
        model = "models/props_combine/breenbust.mdl",
        save = true,
        onlyTokens = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "vip_upgrade",
        name = "Upgrade To Ultimate",
        category = "Ranks",
        price = 75,
        func = Tokens.ItemFunctions.GiveRank("ultimatevip"),
        canBuy = VIPUpgradeCheck,
        model = "models/props_combine/breenbust.mdl",
        save = true,
        onlyTokens = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "tmod",
        name = "Trial Moderator",
        category = "Ranks",
        price = 250,
        model = "models/props_combine/breenbust.mdl",
        save = true,
        func = Tokens.ItemFunctions.GiveMoney(2500000),
        onlyTokens = true,
        canSell = false
    }),
    -- boosters
	/*

    Tokens.CFG.CreateItem({
        id = "25armor_30mins",
        name = "25 Armor (1 hour)",
        category = "Boosters",
        price = 4,
        func = Tokens.ItemFunctions.Armor(25),
        model = "models/player/urban.mdl",
        boneNumber = 4,
        save = true,
        canSell = false,
        timeActive = 60,
        hook = "Tokens.Playerloadout"
    }),
    Tokens.CFG.CreateItem({
        id = "25health_30mins",
        name = "25 Health (1 hour)",
        category = "Boosters",
        price = 3,
        func = Tokens.ItemFunctions.Health(25),
        model = "models/items/healthkit.mdl",
        save = true,
        canSell = false,
        timeActive = 60,
        hook = "Tokens.Playerloadout"
    }),
    Tokens.CFG.CreateItem({
        id = "speed_30mins",
        name = "Run Speed (30 mins)",
        category = "Boosters",
        price = 4,
        func = Tokens.ItemFunctions.RunSpeed(300),
        model = "models/props_junk/shoe001a.mdl",
        save = true,
        canSell = false,
        timeActive = 30,
        hook = "Tokens.Playerloadout"
    }),
	*/
    --- restores
    Tokens.CFG.CreateItem({
        id = "health",
        name = "Restore Health",
        category = "Boosters",
        price = 30,
        func = Tokens.ItemFunctions.SetHealth(100),
        model = "models/items/healthkit.mdl",
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "armor",
        name = "Restore Armor",
        category = "Boosters",
        price = 30,
        func = Tokens.ItemFunctions.SetArmor(100),
        model = "models/player/urban.mdl",
        boneNumber = 4,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "gold_5",
        name = "+5 gold limit",
        category = "Misc",
        price = 10,
        model = "models/okxapack/valuables/valuable_bar.mdl",
        save = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "gold_10",
        name = "+10 gold limit",
        category = "Misc",
        price = 20,
        model = "models/okxapack/valuables/valuable_bar.mdl",
        save = true,
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "extra_textscreen",
        name = "+2 Textscreens",
        category = "Misc",
		description = 'Increases textscreen limit by 2.',
        price = 100,
        save = true,
        model = "models/weapons/w_toolgun.mdl",
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "extra_buttons",
        name = "+5 Buttons",
        category = "Misc",
		description = 'Increases button limit by 5.',
        price = 100,
        save = true,
        model = "models/maxofs2d/button_05.mdl",
        canSell = true
    }),
    Tokens.CFG.CreateItem({
        id = "extra_inv_slots",
        name = "+5 Inventory Slots",
        category = "Misc",
		description = 'Adds an extra row (+5 slots) to your personal inventory.',
        price = 125,
        save = true,
        model = "models/props_junk/cardboard_box002a.mdl",
        onlyTokens = true,
        noSale = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "extra_bank_slots",
        name = "+5 Bank Slots",
        category = "Misc",
		description = 'Adds an extra row (+5 slots) to your inventory bank storage.',
        price = 125,
        save = true,
        model = "models/props_c17/suitcase_passenger_physics.mdl",
        onlyTokens = true,
        noSale = true,
        canSell = false
    }),
    Tokens.CFG.CreateItem({
        id = "drugs",
        name = "Drugs",
        category = "Misc",
        price = 10,
        model = "models/props_lab/jar01a.mdl",
        save = true,
		hidden = true,
        canSell = false
    }),
}
