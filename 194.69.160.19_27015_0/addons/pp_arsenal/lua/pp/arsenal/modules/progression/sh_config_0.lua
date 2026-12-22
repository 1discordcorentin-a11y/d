-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_config.lua
PP_ARC9 = PP_ARC9 or {}
PP_ARC9.Config = PP_ARC9.Config or {}

local CONFIG = PP_ARC9.Config

-- Une licence vaut pour tous ses alias et toutes les armes compatibles du personnage.
-- Tarifs catalogue, y compris les surcharges de l’armurerie. Remise appliquée une seule fois.
CONFIG.PriceMultiplier = 0.5
CONFIG.Price = 5500
CONFIG.SightPrice = 3500
CONFIG.LicensePrices = {
    decoration = 2500,
    thermal = 12500,
    ammunition = 9000,
    emp = 12000,
    launcher = 18000,
}

CONFIG.StableScopeMask = true

CONFIG.GlobalBlacklist = {

    ["cod2019_ammo_tracer_col"] = true,
    ["cod2019_ammo_tracer_random"] = true,

    ["cod2019_ammo_sg_col"] = true,
    ["cod2019_ammo_sg_frag"] = true,
    ["cod2019_ammo_sg_frag_x4"] = true,

    ["cod2019_ammo_rpg_rock"] = true,
    ["cod2019_ammo_rpg_harpoon"] = true,

    ["cod2019_ammo_ubgl_rock"] = true,
    ["cod2019_ammo_ubgl_slug"] = true,
    ["cod2019_ammo_ubgl_buck"] = true,
    ["cod2019_ammo_ubgl_sg_magnum"] = true,
    ["cod2019_ammo_ubgl_sg_slug"] = true,
    ["cod2019_ammo_ubgl_sg_flechette"] = true,
    ["cod2019_ammo_ubgl_sg_rebounder"] = true,

    ["cod2019_ammo_crossbow_hl2"] = true,
    ["cod2019_ammo_crossbow_rock"] = true,

    ["cod2019_ammo_gl_rock"] = true,
    ["cod2019_ammo_gl_slug"] = true,
    ["cod2019_ammo_gl_buck"] = true,

    ["cod2019_perks_soh"] = true,
    ["cod2019_perks_soh_alt"] = true,
    ["cod2019_perks_speedmelee"] = true,
    ["cod2019_perks_heavyhitter"] = true,
    ["cod2019_perks_bolt"] = true,
    ["cod2019_perks_bolt_alt"] = true,
    ["cod2019_perks_slamfire"] = true,
    ["cod2019_perks_burst"] = true,
    ["cod2019_perks_burst_2"] = true,
    ["cod2019_perks_auto"] = true,
    ["cod2019_perks_super_sprint"] = true,
    ["cod2019_perks_rock_multi"] = true,
    ["cod2019_vlk_semiauto"] = true,
}

CONFIG.SpecializationBlacklist = CONFIG.SpecializationBlacklist or {}

local MEDIC_SPECIALIZATIONS = {fonction_medecin = true,groupe_interet_medecin = true, cmo_medecin = true}

local CROSSBOW_SNAP_SPECIALIZATIONS = {
    ["delta4_reconnaissance"] = true,
    ["spectre_ghost"] = true,
}

local M32_SPECIALIZATIONS = {
    ["spectre_spirits"] = true,
    ["nu7_genie"] = true,
    ["nu7_operateur"] = true,
    ["nu7_infanterie_mechanise"] = true,
    ["delta45_ingenieur"] = true,
    ["spectre_sector"] = true,
}

if SERVER then AddCSLuaFile("pp/arsenal/modules/progression/sh_emp_access.lua") end
local emp = include("pp/arsenal/modules/progression/sh_emp_access.lua")

local sedative = {delta4_infiltration = true, spectre_ghost = true, spectre_spirits = true}
CONFIG.BranchAlternatives = {
	cod2019_ammo_crossbow_energy = emp.branches,
	cod2019_ammo_gl_soporifique = {"beta7"},
	cod2019_ammo_crossbow_soporifique = {"beta7"},
	cod2019_ammo_gl_he = {"nu7"},
    cod2019_ammo_gl_energy = emp.branches,
    cod2019_ammo_ubgl_energy = emp.branches,
}

local M32_GAS_SPECIALIZATIONS = {
    ["spectre_spirits"] = true,
    ["beta7_nrbc"] = true,
}

local WEP_INC_SPECIALIZATIONS = {
    ["spectre_spirits"] = true,
    ["beta7_incendiaire"] = true,
}

CONFIG.SpecializationOnly = {
	cod2019_ammo_gl_he = {spectre_spirits = true, spectre_sector = true},

    ["cod2019_ammo_crossbow_gasheal"] = MEDIC_SPECIALIZATIONS,
    ["cod2019_ammo_gl_gasheal"] = MEDIC_SPECIALIZATIONS,
    ["cod2019_gas_heal"] = MEDIC_SPECIALIZATIONS,

    ["cod2019_ammo_crossbow_gas"] = M32_GAS_SPECIALIZATIONS,
    ["cod2019_ammo_crossbow_flash"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_crossbow_smoke"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_crossbow_mine"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_crossbow_semtex"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_crossbow_expl"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_ubgl_inc"] = WEP_INC_SPECIALIZATIONS,
    ["cod2019_ammo_crossbow_thermite"] = WEP_INC_SPECIALIZATIONS,
    ["cod2019_ammo_gl_inc"] = WEP_INC_SPECIALIZATIONS,

    ["cod2019_ammo_crossbow_locator"] = CROSSBOW_SNAP_SPECIALIZATIONS,

    ["cod2019_ammo_gl_flash"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_gl_energy"] = emp.specializations,
    ["cod2019_ammo_crossbow_energy"] = emp.specializations,
    ["cod2019_ammo_gl_soporifique"] = sedative,
    ["cod2019_ammo_crossbow_soporifique"] = sedative,
    ["cod2019_ammo_gl_mine"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_gl_seeker"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_gl_smoke"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_gl_sticky"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_ubgl_flash"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_ubgl_smoke"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_ubgl_energy"] = emp.specializations,
    ["cod2019_ammo_ubgl_sticky"] = M32_SPECIALIZATIONS,
    ["cod2019_ammo_ubgl_mine"] = M32_SPECIALIZATIONS,

    ["cod2019_ammo_gl_gas"] = M32_GAS_SPECIALIZATIONS,
    ["cod2019_ammo_ubgl_gas"] = M32_GAS_SPECIALIZATIONS,
    ["cod2019_ammo_db"] = WEP_INC_SPECIALIZATIONS,
    ["cod2019_ammo_sg_db"] = WEP_INC_SPECIALIZATIONS,
}

