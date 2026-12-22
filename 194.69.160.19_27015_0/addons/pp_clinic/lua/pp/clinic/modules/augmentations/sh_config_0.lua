-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/sh_config.lua
local A = PP_Augmentations
A.Config = {
    MaxDistance = 150,
    InstallTime = 0,
    MaxChips = 3,
    MaxImplants = 2,
    MaxEnergy = 100,
    OpticalZoomFOV = 25,
    OpticalZoomTransition = 0.65,
    EnergyRestore = 2,

    CloakEnergyDrain = 2,
    PaintPrice = 1500,
    SellMultiplier = 0.5,
    MaxProtection = 85,
    RegenCombatDelay = 10,
    ClinicModel = "models/auditor/fozer/kappa_10_pm.mdl",

    AutoPathfinder = true,
    DrawLimbs = true,
    InvalidModels = {},

}
A.SlotNames = {"Bras droit", "Bras gauche", "Jambe droite", "Jambe gauche", "Modules internes", "Implants oculaires"}

