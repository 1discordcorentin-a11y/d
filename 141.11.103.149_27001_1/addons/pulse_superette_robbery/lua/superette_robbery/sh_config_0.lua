-- oink.industries
-- lua source: addons/pulse_superette_robbery/lua/superette_robbery/sh_config.lua
--[[---------------------------------------------------------
    BRAQUAGE DE SUPÉRETTE - CONFIG (partagée client + serveur)
-----------------------------------------------------------]]

SuperetteRobbery = SuperetteRobbery or {}

SuperetteRobbery.Config = {
    -- Props de la caisse (à poser où tu veux, voir README)
    Model = "models/props_interiors/cashregister01.mdl",

    -- Argent (tiré au hasard à chaque braquage)
    MinMoney = 1589,
    MaxMoney = 2589,

    -- Délais
    Cooldown   = 1800,  -- secondes avant de re-braquer CETTE caisse (30 minutes)
    RetryDelay = 50,    -- secondes d'attente si le braquage est interrompu

    -- Braquage
    RobDuration    = 60,  -- durée de l'animation de braquage (secondes)
    MaxRobDistance = 150, -- distance max (unités) avant que le braquage soit annulé
    MinPolice      = 3,   -- nombre minimum de policiers connectés (0 = désactivé)

    -- Armes autorisées pour lancer un braquage (il faut l'une d'elles EN MAIN)
    AllowedWeapons = {
        -- Armes de poing
        "tfa_ins2_walther_p99",
        "tfa_ins2_m9",
        "tfa_ins2_glock_19",
        -- Fusils de précision
        "tfa_ins2_k98",
        "tfa_ins2_warface_awm",
        -- Fusils d'assaut
        "tfa_ins2_fn_fal",
        "tfa_ins2_acr",
        "tfa_ins2_akm",
        -- SMG
        "tfa_ins2_uzi",
        "tfa_ins2_ump45",
        "tfa_ins2_mp7",
        "tfa_ins2_warface_bt_mp9",
        -- Fusils à pompe
        "tfa_ins2_nova",
        "tfa_ins2_remington_m870",
        -- Armes blanches
        "tfa_l4d2mw_knife",
        "tfa_l4d2mw_bat",
        "tfa_l4d2mw_fireaxe",
        "tfa_l4d2mw_golfclub",
    },

    -- Alerte police (le point est placé sur la caisse braquée)
    AlertDuration     = 120,    -- le point disparait au bout de 60 secondes
    AlertRadiusMeters = 30,    -- ou dès qu'un policier est à moins de 30 mètres
    UnitsPerMeter     = 52.49, -- conversion unités Source -> mètres

    -- Affichage 3D2D au dessus de la caisse
    DisplayDistance = 500,
    DisplayHeight   = 22,
}

