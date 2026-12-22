-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_config.lua
local function load()
if SERVER then AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_config.lua") end
AAS_CONFIG = {}

AAS_CONFIG.PlaneModel = "models/custom/c17_static_closed.mdl"
AAS_CONFIG.CrateModel = "models/marrko/eftprops/scontainer_crate_boxes.mdl"
AAS_CONFIG.PlaneSound = "thrusters/jet03.wav"
AAS_CONFIG.CrateOpenSound = "physics/metal/metal_solid_impact_bullet.wav"
AAS_CONFIG.PlaneVolume = 0.25
AAS_CONFIG.PlaneSoundLevel = 140
AAS_CONFIG.PlaneAttenuation = 0.8
AAS_CONFIG.SoundFadeDuration = 3
AAS_CONFIG.PlaneSpeed = 1000
AAS_CONFIG.PlaneFadeDuration = 3
AAS_CONFIG.PlaneFlightRadius = 15000
AAS_CONFIG.DropPointFraction = 0.75
AAS_CONFIG.PlaneScale = 1
AAS_CONFIG.PlaneAngleOffset = Angle(0, -90, 0)
AAS_CONFIG.PlaneAudioDistance = 12000
AAS_CONFIG.MinOpenAirHeight = 1500

AAS_CONFIG.TabletModel = "models/tablet_uav/c_tablet_uav.mdl"
AAS_CONFIG.TabletWorldModel = "models/tablet_uav/w_tablet_uav.mdl"
AAS_CONFIG.CamMaxHeight = 3500
AAS_CONFIG.CamMinHeight = 1500
AAS_CONFIG.CamSpeed = 500
AAS_CONFIG.SatelliteSkyOffset = 96
AAS_CONFIG.MinSatelliteClearance = 1500

AAS_CONFIG.PreviewModels = {
	lvs_fnd_turret_repair = "models/fnd/turret/fnd_turret_supply.mdl",
    pp_ammo_crate = "models/items/ammocrate_smg1.mdl",
    drivable_wheelchair = "models/props_unique/wheelchair01.mdl"
}

AAS_CONFIG.PreviewIcons = {
    aas_orbital_cannon = "pp_air_support/strikes/heavy.png",
    mortar_bomb_shell = "pp_air_support/strikes/he.png",
    artillery_he = "pp_air_support/strikes/heavy.png",
    mortar_fire_shell = "pp_air_support/strikes/fire.png",
    artillery_se = "pp_air_support/strikes/smoke.png"
}

AAS_CONFIG.PlayerGlobalCooldown = 90
AAS_CONFIG.StockRegenInterval = 15 * 60
AAS_CONFIG.ImmediateDeliveryPrice = 1500
AAS_CONFIG.OutOfStockDeliveryPrice = 15000
AAS_CONFIG.DefaultStocks = {
    VEHICLE = 2,
    MATERIAL = 4,
    OFFENSIVE = 2,
}

local tabletAccess = {
    Forces = {
        FIM = true,
        FIS = true,
        EM = true
    },
    MinGrade = "sergent"
}
AAS_CONFIG.TabletGradeExemptions = {
    delta45_ingenieur = true,
    delta45_pilote = true,
    nu7_infanterie_mechanise = true,
    spectre_spirits = true,
}

AAS_CONFIG.Access = {
    PermissionCategory = "Projet Patate",
    SAMRestrictPermission = "pp_air_support_restrict",
    SAMAllowPermission = "pp_air_support_unrestrict",
    SAMGlobalRestrictPermission = "pp_air_support_global_restrict",
    SAMGlobalAllowPermission = "pp_air_support_global_unrestrict",
    SAMStockPermission = "pp_air_support_stock",
    BypassUserGroups = {
        superadmin = true
    },

    SpecializationBypassForces = { EM = true },
    ForceHierarchyBypass = { EM = true },
    Tablet = tabletAccess,
    Satellite = tabletAccess,
    GPS = tabletAccess,
    Types = {
        VEHICLE = tabletAccess,
        MATERIAL = tabletAccess,
        OFFENSIVE = tabletAccess
    }
}

if not PPChar or not PPChar.Hierarchy then include("darkrp/gamemode/core/characters/shared/sh_hierarchy.lua") end
AAS_CONFIG.GradePower = table.Copy(PPChar.Hierarchy.Power)

AAS_CONFIG.Entities = {
    {
        CatalogID = 18,
        Name = "Station de maintenance",
        Description = "Station de réparation et réapprovisionnement des véhicules.",
        Class = "lvs_fnd_turret_repair",
        SpawnTime = 10,
        Cooldown = 60,
        DropType = "MATERIAL",
        Access = {
            Specializations = { "spectre_spirits", "delta45_ingenieur", "delta45_pilote", "nu7_infanterie_mechanise" }
        }
    },
    {
        CatalogID = 19,
        Name = "Caisse de munition",
        Description = "Une caisse contenant des munitions.",
        Class = "pp_ammo_crate",
        SpawnTime = 10,
        Cooldown = 60,
        DropType = "MATERIAL",
    },
    {
        CatalogID = 20,
        Name = "Chaise roulante",
        Description = "Une chaise médicale.",
        Class = "drivable_wheelchair",
        SpawnTime = 10,
        Cooldown = 60,
        DropType = "MATERIAL",
        Access = {
            Specializations = { "fonction_medecin", "spectre_guardian" }
        }
    },

    {
        CatalogID = 21,
        Name = "Bombardement léger",
        Description = "Largue une ligne de 10 bombes MK81.",
        Class = "sw_bomb_mk81_v3",
        SpawnTime = 10,
        Cooldown = 60,
        DropType = "OFFENSIVE",
        OffensiveType = "BOMB",
        BombClass = "sw_bomb_mk81_v3",
        BombModel = "models/sw/usa/bombs/mk81.mdl",
        BombCount = 10,
        BombDelay = 0.5,
        BombDamage = 175,
        BombRadius = 350,
		StockMax = 3,
        Access = {
            Specializations = { "spectre_spirits", "nu7_genie" }
        }
    },
    {
        CatalogID = 22,
        Name = "Bombardement moyen",
        Description = "Largue un tapis de 15 bombes MK82.",
        Class = "sw_bomb_mk82_v3",
        SpawnTime = 10,
        Cooldown = 120,
        DropType = "OFFENSIVE",
        OffensiveType = "BOMB",
        BombClass = "sw_bomb_mk82_v3",
        BombModel = "models/sw/usa/bombs/mk82.mdl",
        BombCount = 15,
        BombDelay = 0.5,
        BombDamage = 250,
        BombRadius = 500,
        Access = {
            Specializations = { "spectre_spirits", "nu7_genie" }
        }
    },
    {
        CatalogID = 23,
        Name = "Bombardement lourd",
        Description = "Largue un tapis de 20 bombes MK84.",
        Class = "sw_bomb_mk84_v3",
        SpawnTime = 10,
        Cooldown = 180,
        DropType = "OFFENSIVE",
        OffensiveType = "BOMB",
        BombClass = "sw_bomb_mk84_v3",
        BombModel = "models/sw/usa/bombs/mk84.mdl",
        BombCount = 20,
        BombDelay = 0.5,
        BombDamage = 400,
        BombRadius = 700,
		StockMax = 1,
        Access = {
            Specializations = { "spectre_spirits", "nu7_genie" }
        }
    },
    {
        CatalogID = 24,
        Name = "Canon électromagnétique",
        Description = "Une puissante décharge tirée depuis un canon électromagnétique à très large zone d'effet.",
        Class = "aas_orbital_cannon",
        SpawnTime = 10,
        Cooldown = 900,
        DropType = "OFFENSIVE",
        OffensiveType = "ORBITAL",
		StockMax = 1,
        DamageMultiplier = 2,
        RadiusMultiplier = 2,
        Access = {
            Specializations = { "spectre_spirits", "nu7_genie" }
        }
    },
    {
        CatalogID = 25,
        Name = "Frappe (HE)",
        Description = "Salve de 30 obus HE dispersés.",
        Class = "mortar_bomb_shell",
        SpawnTime = 10,
        Cooldown = 180,
        DropType = "OFFENSIVE",
		StockMax = 1,
        OffensiveType = "STRIKE",
        StrikeCount = 30,
        StrikeDelay = 3,
        StrikeDispersion = 2000,
        Access = {
            Specializations = { "spectre_spirits", "nu7_genie" }
        }
    },
    {
        CatalogID = 26,
        Name = "Frappe (500 kg)",
        Description = "Une frappe puissante de 500 kg.",
        Class = "artillery_he",
        SpawnTime = 10,
        Cooldown = 600,
		StockMax = 1,
        DropType = "OFFENSIVE",
        OffensiveType = "STRIKE",
        StrikeCount = 1,
        StrikeDelay = 1,
        StrikeDispersion = 500,
        Access = {
            Specializations = { "spectre_spirits", "nu7_genie" }
        }
    },
    {
        CatalogID = 27,
        Name = "Frappe (Incendiaire)",
        Description = "Salve de 20 obus incendiaires.",
        Class = "mortar_fire_shell",
        SpawnTime = 10,
		StockMax = 1,
        Cooldown = 120,
        DropType = "OFFENSIVE",
        OffensiveType = "STRIKE",
        StrikeCount = 20,
        StrikeDelay = 1.5,
        StrikeDispersion = 1500,
        Access = {
            Specializations = { "spectre_spirits", "nu7_genie" }
        }
    },
    {
        CatalogID = 28,
        Name = "Frappe (Fumigène)",
        Description = "Couverture fumigène dense.",
        Class = "artillery_se",
        SpawnTime = 10,
        Cooldown = 60,
		StockMax = 3,
        DropType = "OFFENSIVE",
        OffensiveType = "STRIKE",
        StrikeCount = 10,
        StrikeDelay = 0.3,
        StrikeDispersion = 1000,
    },
    {
        CatalogID = 29,
		Operators = {beta7 = "beta7_nrbc", spectre = "spectre_spirits"},
        Name = "Frappe (Chimique)",
        Description = "Déploie les nuages chimiques ARC9 sur la zone ciblée.",
        Class = "arc9_cod2019_gas",
        SpawnTime = 10,
        Cooldown = 60,
        StockMax = 3,
        DropType = "OFFENSIVE",
        OffensiveType = "STRIKE",
        StrikeCloud = true,
        StrikeCount = 10,
        StrikeDelay = 0.3,
        StrikeDispersion = 1000,
    },
    {
        CatalogID = 30,
		Operators = {medic = true},
        Name = "Frappe (Stim)",
        Description = "Déploie les nuages de soin ARC9 sur la zone ciblée.",
        Class = "arc9_cod2019_gas_heal",
        SpawnTime = 10,
        Cooldown = 60,
        StockMax = 3,
        DropType = "OFFENSIVE",
        OffensiveType = "STRIKE",
        StrikeCloud = true,
        StrikeCount = 10,
        StrikeDelay = 0.3,
        StrikeDispersion = 1000,
    },
}

-- Les anciens numéros 1 à 17 restent réservés aux réglages archivés.
local pilots = {delta45 = "delta45_pilote", spectre = "spectre_spirits"}
local mechanized = {nu7 = "nu7_infanterie_mechanise", spectre = "spectre_spirits"}
local deltaSupport = table.Copy(mechanized)
deltaSupport.delta45 = true
local engineers = {nu7 = "nu7_genie", delta45 = "delta45_ingenieur", spectre = "spectre_spirits"}
local walkers = {nu7 = "nu7_infanterie_mechanise", spectre = {spectre_spirits = true, spectre_sector = true}}
local echo = {echo12 = true}

local function vehicle(id, class, name, operators, seconds, cooldown)
	local items = AAS_CONFIG.Entities
	items[#items + 1] = {
		CatalogID = id, Class = class, Name = name, Operators = operators, DropType = "VEHICLE",
		PrintTime = seconds, SpawnTime = 0, Cooldown = cooldown, StockMax = 1,
		Aircraft = operators == pilots,
	}
end

-- Durées standard selon la moyenne géométrique des trois dimensions du
-- gabarit imprimé. De 25 à 420 unités Source, compter de 10 à 60 secondes.
vehicle(45, "lvs_cr2_blackops_ltv", "HMLTV-999C · Transport", nil, 22, 120)
vehicle(46, "lvs_cr2_blackops_ltv_mg", "HMLTV-999C · Tourelle", deltaSupport, 22, 180)
vehicle(47, "lvs_blackops_apc_hmg", "VL-90 blindé", mechanized, 25, 240)
vehicle(48, "lvs_asian_aaa_gauss", "Type 912 antiaérien", deltaSupport, 28, 300)
vehicle(49, "lvs_cr_us_tank_gauss", "M5A2 Atlas", mechanized, 34, 300)
vehicle(50, "lvs_crysis_hovercraft_mg", "Aéroglisseur LCAC", mechanized, 28, 180)
vehicle(51, "lvs_cod_iw_c12_un", "Marcheur C12", walkers, 25, 300)
vehicle(52, "lvs_spidertank_blackout", "Char araignée", {spectre = "spectre_spirits"}, 51, 300)
vehicle(53, "lvs_cr_asian_truck_opt3_mg", "Camion de transport tactique", engineers, 28, 180)
vehicle(54, "lvs_fnd_turret_plas", "Tourelle FND à plasma", engineers, 40, 180)
vehicle(55, "lvs_fnd_turret_plas_supply", "Tourelle FND à plasma · Soutien", engineers, 40, 180)
vehicle(56, "lvs_rsvlt_aa_turret", "Tourelle antiaérienne RSVLT", engineers, 27, 180)
vehicle(57, "lvs_ah50_wings_mg", "AH-50 à ailettes", pilots, 52, 120)
vehicle(58, "lvs_crysis_wz19", "WZ-19", pilots, 60, 240)
vehicle(59, "lvs_c1_vtol_cargo_h", "MV-24T King Fisher · Véhicules", pilots, 60, 300)
vehicle(60, "lvs_c2_vtol_cargo", "MV-24T King Fisher · Troupes", pilots, 60, 300)
vehicle(61, "lvs_c3_vtol_mp_agl", "MV-24C Hunter", pilots, 60, 240)
vehicle(62, "lvs_cr_chimera", "MV-35 Chimera", pilots, 60, 240)
vehicle(63, "lvs_oblivion_drone", "Drone Oblivion", echo, 15, 180)
vehicle(64, "obldrone_station", "Station de réparation des drones", echo, 20, 60)

for _, _ppAirSupportEntity in ipairs(AAS_CONFIG.Entities or {}) do
    _ppAirSupportEntity.CatalogInheritsStock = _ppAirSupportEntity.StockMax == nil
    if _ppAirSupportEntity.StockMax == nil then _ppAirSupportEntity.StockMax = (AAS_CONFIG.DefaultStocks or {})[_ppAirSupportEntity.DropType or ""] or 1 end
end

end
load()
return true

