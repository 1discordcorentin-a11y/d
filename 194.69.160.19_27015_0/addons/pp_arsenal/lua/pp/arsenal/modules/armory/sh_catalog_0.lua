-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/sh_catalog.lua
return function(ENT)
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Armurerie"
ENT.Author = "Snoopy / Projet Patate"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.AdminOnly = false
ENT.Category = "Projet Patate"

local CONFIG = {}

CONFIG.Model = "models/props_c17/Lockers001a.mdl"
CONFIG.TextHeight = Vector(0, 0, 40)
CONFIG.UseDistance = 170
CONFIG.MaxWeapons = 2
CONFIG.MaxEquipment = 2
if PPArmoryCapacity then
    PPArmoryCapacity.BaseWeapons, PPArmoryCapacity.BaseEquipment = CONFIG.MaxWeapons, CONFIG.MaxEquipment
end
CONFIG.CurrencyName = "Points de réquisition"
CONFIG.CurrencyShort = "PR"

CONFIG.AccessBlacklist = {
    { is_k9 = true, reason = "Accès armurerie interdit aux K9." },
    { branch = "k9", reason = "Accès armurerie interdit aux K9." },
    { specialization = "k9", reason = "Accès armurerie interdit aux K9." },
    { temp_job_id = "k9", reason = "Accès armurerie interdit aux K9." },
    { job_id = "k9", reason = "Accès armurerie interdit aux K9." }
}

CONFIG.Categories = {
    pistol = { name = "Armes de poing", kind = "weapon", order = 10, access = nil },
    light = { name = "Armes légères", kind = "weapon", order = 20, access = { not_branches = { "etat_major" } } },
    heavy = { name = "Armes lourdes", kind = "weapon", order = 30, access = { not_branches = { "etat_major" } } },
    sniper = { name = "Armes de précision", kind = "weapon", order = 40, access = { specializations = { "spectre_ghost", "delta4_reconnaissance" }, not_branches = { "etat_major" } } },
    support = { name = "Armes de soutien", kind = "weapon", order = 50, access = { not_branches = { "etat_major" } } },
    equipment = { name = "Équipements", kind = "equipment", order = 60, access = { not_branches = { "etat_major" } } }
}

local emp = include("pp/arsenal/modules/progression/sh_emp_access.lua")
local function launcherAccess()
    return {any = {{branches = table.Copy(emp.branches)}, {specializations = table.Copy(emp.specializations)}}}
end

-- Le rôle Spirits des Libérateurs partage la spécialité, mais pas la branche.
local function timedChargeAccess()
    return {any = {
        {branches = {"nu7"}, specializations = {"nu7_genie"}},
        {branches = {"spectre"}, specializations = {"spectre_spirits"}},
    }}
end

-- Déblocages permanents en PR. Les dotations sans tarif restent accessibles dès la sélection.
CONFIG.Items = {
    pistol = {
        { name = ".357", class = "arc9_cod2019_pi_357", price = 13500 },
        { name = ".50 GS", class = "arc9_cod2019_pi_50gs", price = 15000 },
        { name = "1911", class = "arc9_cod2019_pi_m1911", price = 4000 },
        { name = "M19", class = "arc9_cod2019_pi_m19" },
        { name = "Renetti", class = "arc9_cod2019_pi_renetti", price = 7500 }
    },
    light = {
        { name = "AUG", class = "arc9_cod2019_sm_aug", price = 21500 },
        { name = "CX-9", class = "arc9_cod2019_sm_cx9", price = 16000 },
        { name = "Fennec", class = "arc9_cod2019_sm_vector", price = 20500 },
        { name = "ISO", class = "arc9_cod2019_sm_iso", price = 14500 },
        { name = "MP5", class = "arc9_cod2019_sm_mp5" },
        { name = "MP7", class = "arc9_cod2019_sm_mp7", price = 17500 },
        { name = "P90", class = "arc9_cod2019_sm_p90", price = 19500 },
        { name = "PP19 Bizon", class = "arc9_cod2019_sm_bizon", price = 13500 },
        { name = "Striker 45", class = "arc9_cod2019_sm_striker45", price = 15000 },
        { name = "Uzi", class = "arc9_cod2019_sm_uzi", price = 9500 }
    },
    heavy = {
        { name = "AK-47", class = "arc9_cod2019_ar_ak47", price = 15000 },
        { name = "AN-94", class = "arc9_cod2019_ar_an94", price = 22500 },
        { name = "AS VAL", class = "arc9_cod2019_ar_asval", price = 30000 },
        { name = "CR-56 AMAX", class = "arc9_cod2019_ar_cr56amax", price = 25500 },
        { name = "FAL", class = "arc9_cod2019_ar_fal", price = 27000 },
        { name = "FN Scar 17", class = "arc9_cod2019_ar_scar", price = 33000 },
        { name = "FR 5.56", class = "arc9_cod2019_ar_famas", price = 19000 },
        { name = "Grau 5.56", class = "arc9_cod2019_ar_grau556", price = 21000 },
        { name = "Kilo 141", class = "arc9_cod2019_ar_kilo141", price = 24000 },
        { name = "M13", class = "arc9_cod2019_ar_m13", price = 24000 },
        { name = "M4A1", class = "arc9_cod2019_ar_m4" },
        { name = "Oden", class = "arc9_cod2019_ar_oden", price = 30000 },
        { name = "RAM-7", class = "arc9_cod2019_ar_ram7", price = 28500 },
        { name = "725", class = "arc9_cod2019_sh_725", price = 17500 },
        { name = "Origin 12", class = "arc9_cod2019_sh_origin12", price = 32000 },
        { name = "R9-0", class = "arc9_cod2019_sh_r90", price = 27000 },
        { name = "JAK-12", class = "arc9_cod2019_sh_jak12", price = 36500 },
        { name = "Model 680", class = "arc9_cod2019_sh_model680", price = 19500 },
        { name = "VLK Rogue", class = "arc9_cod2019_sh_vlk", price = 25500 }
    },
    sniper = {
        { name = "AX-50", class = "arc9_cod2019_sn_ax50", price = 52500 },
        { name = "Rytec AMR", class = "arc9_cod2019_sn_rytec", price = 105000 },
        { name = "HDR", class = "arc9_cod2019_sn_hdr", price = 45000 },
        { name = "Dragunov", class = "arc9_cod2019_sn_svd", price = 30000 },
        { name = "Kar98k", class = "arc9_cod2019_mm_kar98k", price = 18000 },
        { name = "MK2 Carbine", class = "arc9_cod2019_mm_mk2", price = 19500 },
        { name = "EBR-14", class = "arc9_cod2019_mm_m14", price = 25500 },
        { name = "SKS", class = "arc9_cod2019_mm_sks", price = 22500 },
        { name = "SP-R 208", class = "arc9_cod2019_mm_spr208" }
    },
    support = {
        { name = "Bruen Mk9", class = "arc9_cod2019_lm_bruenmk9", price = 54000, access = { specializations = { "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "FiNN LMG", class = "arc9_cod2019_lm_finn", price = 34500, access = { specializations = { "spectre_spirits", "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "Holger-26", class = "arc9_cod2019_lm_holger", access = launcherAccess() },
        { name = "M91", class = "arc9_cod2019_lm_m91", price = 48000, access = { specializations = { "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "MG34", class = "arc9_cod2019_lm_mg34", price = 39000, access = { specializations = { "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "Minigun", class = "arc9_cod2019_lm_minigun", price = 185000, access = { specializations = { "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "PKM", class = "arc9_cod2019_lm_pkm", price = 43500, access = { specializations = { "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "RAAL MG", class = "arc9_cod2019_lm_raal", price = 63000, access = { specializations = { "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "SA87", class = "arc9_cod2019_lm_sa86", price = 30000, access = { specializations = { "spectre_spirits", "spectre_sector", "nu7_genie", "nu7_operateur", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "Javelin", class = "arc9_cod2019_la_jokr", price = 115000, access = { specializations = { "spectre_spirits", "nu7_genie", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
		{
			name = "MGL-32", class = "arc9_cod2019_la_m32", price = 75000,
			access = {any = {
				{branches = {"nu7"}},
				{branches = {"spectre"}, specializations = {"spectre_ghost"}},
				{branches = table.Copy(emp.branches)},
				{specializations = table.Copy(emp.specializations)},
			}},
		},
        { name = "PILA", class = "arc9_cod2019_la_pila", price = 66000, access = { specializations = { "spectre_spirits", "nu7_genie", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "RPG", class = "arc9_cod2019_la_rpg", price = 45000, access = { specializations = { "spectre_spirits", "nu7_genie", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "STRELA", class = "arc9_cod2019_la_strela", price = 55500, access = { specializations = { "spectre_spirits", "nu7_genie", "nu7_infanterie_mechanise", "delta45_ingenieur" } } },
        { name = "Arbalète", class = "arc9_cod2019_mm_crossbow", price = 31500, access = {any = {
			{branches = table.Copy(emp.branches)},
			{specializations = table.Copy(emp.specializations)},
			{specializations = {"fonction_medecin", "groupe_interet_medecin", "cmo_medecin",
				"spectre_guardian", "delta4_reconnaissance", "spectre_ghost", "beta7_nrbc", "beta7_incendiaire"}},
		}}},
        { name = "Lance-flamme", class = "weapon_sanic_m2_flamethrower", price = 36000, access = { specializations = { "spectre_spirits", "beta7_incendiaire", "beta7_nrbc" } } }
    },
    equipment = {
		{
			name = "Bandeau", class = "weapon_pp_blindfold", price = 0,
			access = {branches = {"alpha1", "spectre", "groupe_interet", "cmo", "liberateurs"}},
		},
		{
			name = "Sac de ravitaillement médical", class = "weapon_pp_supply_bag_health", price = 0,
			access = {
				specializations = {"fonction_medecin", "groupe_interet_medecin", "cmo_medecin", "spectre_guardian"},
				not_branches = {"liberateurs"},
			},
		},
		{
			name = "Sac de ravitaillement en armure", class = "weapon_pp_supply_bag_armor", price = 0,
			access = {any = {
				{branches = {"delta45", "nu7"}},
				{specializations = {"spectre_spirits"}, not_branches = {"liberateurs"}},
			}},
		},
		{
			name = "Sac de ravitaillement en munitions", class = "weapon_pp_supply_bag_ammo", price = 0,
			access = {any = {
				{branches = {"delta45"}},
				{specializations = {"spectre_spirits"}, not_branches = {"liberateurs"}},
			}},
		},
        { name = "Couteau", class = "arc9_cod2019_me_knife" },
        { name = "Jumelles", class = "weapon_rpw_binoculars" },
        { name = "Jumelles NVG", class = "weapon_rpw_binoculars_nvg" },
        { name = "Extincteur", class = "weapon_extinguisher_infinite" },
        { name = "Corde de Rappel", class = "eon_rappel" },
        { name = "Parachute", class = "pp_parachute_pack", equipment_type = "entity", slot = "utility_pack", preview_model = "models/props_survival/parachute/chute.mdl" },
        { name = "Couteau de lancer", class = "arc9_cod2019_nade_knife", price = 5500 },
        { name = "Bouclier Anti-émeute", class = "riot_shield" },
        { name = "Bouclier Lourd", class = "heavy_shield", price = 12000 },
        { name = "Bouclier Déployable", class = "deployable_shield", price = 25000, access = { specializations = { "spectre_spirits", "spectre_sector", "nu7_genie", "nu7_operateur" } } },
        { name = "Jetpack", class = "jetpack_spectre", equipment_type = "entity", slot = "utility_pack", preview_model = "models/halo_jetpack.mdl", price = 67500, access = { specializations = { "spectre_spirits", "delta45_ingenieur", "spectre_ghost", "delta45_pilote", "delta4_reconnaissance" } } },
        { name = "Jumppack", class = "jumppack_spectre", equipment_type = "entity", slot = "utility_pack", preview_model = "models/halo_jetpack.mdl", price = 45000, access = { specializations = { "spectre_spirits", "delta45_ingenieur", "spectre_ghost", "delta45_pilote", "delta4_reconnaissance" } } },
        { name = "Camouflage Optique", class = "weapon_camouflage_optique", price = 55000, access = { specializations = { "spectre_ghost", "delta4_infiltration" } } },
        { name = "Tranquilisant", class = "weapon_m9", price = 7500, access = { specializations = { "spectre_ghost", "delta4_infiltration", "spectre_spirits", "beta7_nrbc" } } },
        { name = "Outil multifonction", class = "weapon_unified_repair", price = 8500, access = { specializations = { "spectre_spirits", "delta45_ingenieur" } } },
        { name = "FIMNet Breacher", class = "weapon_pp_access_hacker", price = 31500, access = { specializations = { "echo12_hacker", "spectre_spirits", "delta45_ingenieur", "delta4_infiltration" } } },
        { name = "Kit de déguisement", class = "pp_disguise", access = { specializations = { "delta4_infiltration" } } },
        { name = "BTC-3000", class = "weapon_btc3000", price = 45000, access = { specializations = { "spectre_guardian" } } },
        { name = "Medigun", class = "tf_weapon_medigun", price = 100000, access = { specializations = { "spectre_guardian", "fonction_medecin" } } },
        { name = "Générateur de bouclier", class = "weapon_coral_shield", price = 66000, access = { specializations = { "spectre_spirits", "delta45_ingenieur" } } },
        { name = "Claymore", class = "arc9_cod2019_nade_claymores", price = 36000, access = { specializations = { "spectre_spirits", "nu7_genie" } } },
        { name = "C4", class = "arc9_cod2019_nade_c4", price = 28500, access = { specializations = { "spectre_spirits", "nu7_genie" } } },
        { name = "C4 à minuteur", class = "weapon_pp_tactical_bomb", price = 31500, preview_model = "models/weapons/w_sb.mdl", access = timedChargeAccess() },
        { name = "C4 d’entraînement", class = "weapon_pp_training_bomb", price = 0, preview_model = "models/weapons/w_sb.mdl", access = timedChargeAccess() },
        { name = "Mine de proximité", class = "arc9_cod2019_nade_landmines", price = 40500, access = { specializations = { "spectre_spirits", "nu7_genie" } } },
        { name = "Charge pénétrante", class = "arc9_cod2019_nade_drillcharge", price = 15000, access = { specializations = { "spectre_spirits", "nu7_genie" } } },
        { name = "Grenade Paralysante", class = "arc9_cod2019_nade_stun", price = 5500 },
        { name = "Grenade Frag", class = "arc9_cod2019_nade_frag", price = 6500 },
        { name = "Semtex", class = "arc9_cod2019_nade_semtex", price = 10000 },
        { name = "Grenade Flash", class = "arc9_cod2019_nade_flash", price = 4500 },
        { name = "Thermite", class = "arc9_cod2019_nade_thermite", price = 10500, access = { specializations = { "spectre_spirits", "beta7_incendiaire", "nu7_genie", "delta45_ingenieur" } } },
        { name = "Grenade à Détection", class = "arc9_cod2019_nade_snapshot", price = 12000, access = { specializations = { "spectre_ghost", "delta4_reconnaissance" } } },
        { name = "Grenade IEM", class = "arc9_cod2019_nade_energy", price = 13500, access = launcherAccess() },
        { name = "Grenade soporifique", class = "arc9_cod2019_nade_soporifique", price = 13500, access = {any = {
            {branches = {"beta7"}, not_char_types = {"temp"}},
            {branches = {"delta4"}, specializations = {"delta4_infiltration"}, not_char_types = {"temp"}},
            {branches = {"spectre"}, specializations = {"spectre_ghost", "spectre_spirits"}, not_char_types = {"temp"}},
        }}},
        { name = "Grenade à gaz", class = "arc9_cod2019_nade_gas", price = 13500, access = { specializations = { "spectre_spirits", "beta7_nrbc" } } },
        { name = "Grenade incendiaire", class = "arc9_cod2019_nade_thermite_alt", price = 12500, access = { specializations = { "spectre_spirits", "beta7_incendiaire" } } },
        { name = "Grenade fumigène", class = "arc9_cod2019_nade_smoke", price = 2500 },
        { name = "Grenade Leurre", class = "arc9_cod2019_nade_decoy", price = 3000, access = { branches = { "delta4", "spectre" } } }
    }
}

CONFIG.PreviewModelOverrides = {
    arc9_cod2019_pi_357 = "models/weapons/cod2019/w_pist_357.mdl",
    arc9_cod2019_pi_50gs = "models/weapons/cod2019/w_pist_50gs.mdl",
    arc9_cod2019_pi_m1911 = "models/weapons/cod2019/w_pist_m1911.mdl",
    arc9_cod2019_pi_m19 = "models/weapons/cod2019/w_pist_m19.mdl",
    arc9_cod2019_pi_renetti = "models/weapons/cod2019/w_pist_renetti.mdl",
    arc9_cod2019_pi_sykov = "models/weapons/cod2019/w_pist_sykov.mdl",
    arc9_cod2019_pi_x16 = "models/weapons/cod2019/w_pist_x16.mdl",
    arc9_cod2019_sm_aug = "models/weapons/cod2019/w_smg_aug.mdl",
    arc9_cod2019_sm_cx9 = "models/weapons/cod2019/w_smg_cx9.mdl",
    arc9_cod2019_sm_vector = "models/weapons/cod2019/w_smg_vector.mdl",
    arc9_cod2019_sm_iso = "models/weapons/cod2019/w_smg_iso.mdl",
    arc9_cod2019_sm_mp5 = "models/weapons/cod2019/w_smg_mp5.mdl",
    arc9_cod2019_sm_mp7 = "models/weapons/cod2019/w_smg_mp7.mdl",
    arc9_cod2019_sm_p90 = "models/weapons/cod2019/w_smg_p90.mdl",
    arc9_cod2019_sm_bizon = "models/weapons/cod2019/w_smg_bizon.mdl",
    arc9_cod2019_sm_striker45 = "models/weapons/cod2019/w_smg_striker45.mdl",
    arc9_cod2019_sm_uzi = "models/weapons/cod2019/w_smg_uzi.mdl",
    arc9_cod2019_ar_ak47 = "models/weapons/cod2019/w_rif_ak47.mdl",
    arc9_cod2019_ar_an94 = "models/weapons/cod2019/w_rif_an94.mdl",
    arc9_cod2019_ar_asval = "models/weapons/cod2019/w_rif_asval.mdl",
    arc9_cod2019_ar_cr56amax = "models/weapons/cod2019/w_rif_cr56amax.mdl",
    arc9_cod2019_ar_fal = "models/weapons/cod2019/w_rif_fal.mdl",
    arc9_cod2019_ar_scar = "models/weapons/cod2019/w_rif_scar.mdl",
    arc9_cod2019_ar_famas = "models/weapons/cod2019/w_rif_famas.mdl",
    arc9_cod2019_ar_grau556 = "models/weapons/cod2019/w_rif_grau556.mdl",
    arc9_cod2019_ar_kilo141 = "models/weapons/cod2019/w_rif_kilo141.mdl",
    arc9_cod2019_ar_m13 = "models/weapons/cod2019/w_rif_m13.mdl",
    arc9_cod2019_ar_m4 = "models/weapons/cod2019/w_rif_m4a1.mdl",
    arc9_cod2019_ar_oden = "models/weapons/cod2019/w_rif_oden.mdl",
    arc9_cod2019_ar_ram7 = "models/weapons/cod2019/w_rif_ram7.mdl",
    arc9_cod2019_sh_725 = "models/weapons/cod2019/w_shot_725.mdl",
    arc9_cod2019_sh_origin12 = "models/weapons/cod2019/w_shot_origin12.mdl",
    arc9_cod2019_sh_r90 = "models/weapons/cod2019/w_shot_r90.mdl",
    arc9_cod2019_sh_jak12 = "models/weapons/cod2019/w_shot_jak12.mdl",
    arc9_cod2019_sh_model680 = "models/weapons/cod2019/w_shot_model680.mdl",
    arc9_cod2019_sh_vlk = "models/weapons/cod2019/w_shot_vlk.mdl",
    arc9_cod2019_sn_ax50 = "models/weapons/cod2019/w_snip_ax50.mdl",
    arc9_cod2019_sn_hdr = "models/weapons/cod2019/w_snip_hdr.mdl",
    arc9_cod2019_sn_svd = "models/weapons/cod2019/w_snip_svd.mdl",
    arc9_cod2019_sn_rytec = "models/weapons/cod2019/w_snip_rytec.mdl",
    arc9_cod2019_mm_kar98k = "models/weapons/cod2019/w_snip_kar98k.mdl",
    arc9_cod2019_mm_mk2 = "models/weapons/cod2019/w_snip_mk2.mdl",
    arc9_cod2019_mm_m14 = "models/weapons/cod2019/w_snip_m14.mdl",
    arc9_cod2019_mm_sks = "models/weapons/cod2019/w_snip_sks.mdl",
    arc9_cod2019_mm_spr208 = "models/weapons/cod2019/w_snip_spr208.mdl",
    arc9_cod2019_mm_crossbow = "models/weapons/cod2019/w_eq_crossbow.mdl",
    arc9_cod2019_lm_bruenmk9 = "models/weapons/cod2019/w_lmg_bruenmk9.mdl",
    arc9_cod2019_lm_finn = "models/weapons/cod2019/w_lmg_finn.mdl",
    arc9_cod2019_lm_holger = "models/weapons/cod2019/w_lmg_holger.mdl",
    arc9_cod2019_lm_m91 = "models/weapons/cod2019/w_lmg_m91.mdl",
    arc9_cod2019_lm_mg34 = "models/weapons/cod2019/w_lmg_mg34.mdl",
    arc9_cod2019_lm_pkm = "models/weapons/cod2019/w_lmg_pkm.mdl",
    arc9_cod2019_lm_raal = "models/weapons/cod2019/w_lmg_raal.mdl",
    arc9_cod2019_lm_sa86 = "models/weapons/cod2019/w_lmg_sa86.mdl",
    arc9_cod2019_me_knife = "models/weapons/cod2019/w_melee_knife_oscar.mdl",
    arc9_cod2019_nade_knife = "models/weapons/cod2019/w_melee_knife_oscar.mdl",
    arc9_cod2019_nade_energy = "models/weapons/cod2019/w_eq_flash_world.mdl",
    arc9_cod2019_nade_soporifique = "models/weapons/cod2019/w_eq_gas_world.mdl",
    arc9_cod2019_nade_stun = "models/weapons/cod2019/w_eq_flash_world.mdl",
    arc9_cod2019_nade_frag = "models/weapons/cod2019/w_eq_frag_world.mdl",
    arc9_cod2019_nade_flash = "models/weapons/cod2019/w_eq_flash_world.mdl",
    arc9_cod2019_nade_thermite = "models/weapons/cod2019/w_eq_thermite_world.mdl",
    arc9_cod2019_nade_snapshot = "models/weapons/cod2019/w_eq_frag_world.mdl",
    arc9_cod2019_nade_smoke = "models/weapons/cod2019/w_eq_smoke_world.mdl",
    arc9_cod2019_nade_decoy = "models/weapons/cod2019/w_eq_frag_world.mdl"
}

CONFIG.CategoryOrder = { "pistol", "light", "heavy", "sniper", "support", "equipment" }

local catalogue = include("pp/arsenal/modules/armory/sh_armory_config.lua")
local context = include("pp/arsenal/modules/armory/sh_access.lua")(CONFIG)
context.Catalogue = catalogue
context.Defaults = catalogue.Defaults(CONFIG)
return context
end

