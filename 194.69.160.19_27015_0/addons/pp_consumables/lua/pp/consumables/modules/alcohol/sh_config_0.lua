-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/sh_config.lua
PPAlcohol.Config = {
    StaffPermission = "ppcore_status_staff",
    BartenderSpecs = {spectre_spirits = true},
    TesterSpecs = {spectre_executor = true},
    TesterBranches = {alpha1 = true},
    MaxIngredients = 6, MaxParts = 6, NameLength = 48,
    PreparationSeconds = 3, InteractionDistance = 120,
    DrinkLifetime = 600, MaxDrinksPerBartender = 8, MaxDrinksGlobal = 80,
    DrinkCooldown = 3, LevelPerAlcoholML = 1.1,
    HoldSeconds = 1, TerminalShare = 0.20, MaxPayment = 2147483647,
    TerminalModel = "models/props_lab/keypad.mdl",
    DrinkSound = "npc/barnacle/barnacle_gulp1.wav",
    MumbleThreshold = 60, MumbleMinSeconds = 45, MumbleMaxSeconds = 90,
    Speech = {Enabled = true, Threshold = 15, MaxChangedFraction = 0.95,
        Interjections = {"hic...", "hip...", "euh...", "hein ?", "mmh..."}},
    Mumbles = {
        "Mmh... le plafond, là... il tourne dans l'autre sens, hic...",
        "Chhh... j'vous jure, le verre m'a parlé... blbl...",
        "J'suis trèèès... opéra... opératio... bref, tout va bien.",
        "Hic... qui qu'a mis deux portes à la même porte ?",
        "Mbrl... faut sauver les... les glaçons, chef...",
        "Nnnon, c'est pas moi qui tangue... c'est l'bâtiment.",
        "Euh... spect... spiri... santé, voilà. Hic !",
        "Ch'ais plus c'que j'disais... mais c'était important, mmmh..."
    },
    EliminationPerSecond = 0.08, ComaThreshold = 90, ComaSeconds = 60,
    RecoveryLevel = 45, TreatmentSeconds = 10, TreatmentCooldown = 15,
    BarModel = "models/mark2580/gtav/barstuff/cockshaker.mdl",
    CocktailModel = "models/mark2580/gtav/barstuff/Cocktail.mdl",

    Ingredients = {
        beer = {name = "Bière", ml = 250, abv = 5, model = "Beer_Logger.mdl"},
        wine = {name = "Vin rouge", ml = 100, abv = 12, model = "Wine_Red.mdl"},
        champagne = {name = "Champagne", ml = 100, abv = 12, model = "champ_jer_01a.mdl"},
        brandy = {name = "Brandy", ml = 40, abv = 40, model = "Bottle_Brandy.mdl"},
        cognac = {name = "Cognac", ml = 40, abv = 40, model = "Bottle_Cognac.mdl"},
        vodka = {name = "Vodka", ml = 40, abv = 40, model = "Vodka_Bottle.mdl"},
        rum = {name = "Rhum", ml = 40, abv = 40, model = "Rum_Bottle.mdl"},
        whiskey = {name = "Whisky", ml = 40, abv = 40, model = "Whiskey_Bottle.mdl"},
        tequila = {name = "Tequila", ml = 40, abv = 38, model = "Tequila.mdl"},
        orange = {name = "Jus d'orange", ml = 80, abv = 0, model = "TequSunrise.mdl"},
        water = {name = "Eau / glace", ml = 80, abv = 0, model = "glass_01.mdl"}
    }
}

