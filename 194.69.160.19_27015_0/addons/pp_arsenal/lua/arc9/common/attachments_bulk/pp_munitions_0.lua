-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/attachments_bulk/pp_munitions.lua
local function load(kind, round, name, compact, icon, description)
	local bolt = kind == "crossbow"
	local underbarrel = kind == "ubgl"
	local att = {
		PrintName = name,
		CompactName = compact,
		Description = description,
		SortOrder = 0.6,
		Icon = Material("entities/attachs/cod2019_ammo_gl_" .. icon .. ".png", "mips smooth"),
		MenuCategory = "ARC9 - MW2019 Attachments",
		AutoStats = true,
		Free = false,
		Category = {"cod2019_ammo_" .. kind},
	}
	if bolt then
		att.Model = "models/weapons/cod2019/attachs/weapons/crossbow/attachment_vm_sn_crossbow_mag_stunbolt.mdl"
		att.BoneMerge = true
		att.ActivateElements = {"bolt_none"}
		att.ShootEnt = "arc9_cod2019_proj_crossbow_" .. round
	elseif underbarrel then
		att.InvAtt = "cod2019_ammo_gl_" .. round
		att.ShootEntUBGL = "arc9_cod2019_proj_40mm_" .. round
	else
		att.ShootEnt = "arc9_cod2019_proj_40mm_" .. round
	end
	ARC9.LoadAttachment(att, "cod2019_ammo_" .. kind .. "_" .. round)
end

local gas = "Nuage magenta de 20 s. Après cinq secondes d’inhalation, vous tombez dans le coma pendant une minute. Hors du nuage ou avec un masque à gaz, chaque seconde d’exposition se dissipe en une seconde."
load("gl", "soporifique", "Grenade soporifique", "Sommeil", "gas", gas)
load("ubgl", "soporifique", "Grenade soporifique", "Sommeil", "gas", gas)
load("crossbow", "soporifique", "Carreau soporifique", "Sommeil", "gas", gas)
load("crossbow", "energy", "Carreau IEM", "IEM", "energy", "Déclenche une impulsion électromagnétique au contact, sans souffle explosif.")

