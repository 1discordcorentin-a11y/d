-- oink.industries
-- lua source: addons/pulse_bank_robbery/lua/bank_robbery/sh_config.lua
--[[---------------------------------------------------------
    BRAQUAGE DE BANQUE - CONFIG (partagée client + serveur)
-----------------------------------------------------------]]

BankRobbery = BankRobbery or {}

BankRobbery.Config = {
    -- Palette de billets (entité avec [E])
    PalletModel = "models/props/cs_assault/MoneyPalletE.mdl",
    PalletPos   = Vector(-1929.033447, 3392.504395, -250.031258),
    PalletAng   = Angle(-89.000000, -0.136923, 0.000000),

    -- Point d'alerte envoyé aux policiers
    PolicePos   = Vector(-1517.550903, 2158.362305, 3.131447),

    -- Argent
    BaseMoney   = 95000,   -- argent dans la banque quand elle est pleine
    Cooldown    = 3600,     -- secondes avant de pouvoir re-braquer (1 heure)
    RetryDelay  = 60,       -- secondes d'attente si le braquage est interrompu

    -- Braquage
    RobDuration     = 120,   -- durée de l'animation de braquage (secondes)
    MaxRobDistance  = 200,  -- distance max (unités) avant que le braquage soit annulé
    MinPolice       = 6,    -- nombre minimum de policiers connectés (0 = désactivé)

    -- Alerte police
    AlertDuration     = 120, -- le point disparait au bout de 60 secondes
    AlertRadiusMeters = 30, -- ou dès qu'un policier est à moins de 30 mètres
    UnitsPerMeter     = 52.49, -- conversion unités Source -> mètres

    -- Affichage 3D2D au dessus de la palette
    DisplayDistance = 600,
}

