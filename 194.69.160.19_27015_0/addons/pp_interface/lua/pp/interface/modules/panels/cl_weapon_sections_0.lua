-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_weapon_sections.lua
-- Les rubriques et les vignettes sont des métadonnées de la liste d’armes.
-- Sandbox les réutilise pour la recherche et la reconstruction d’une seule icône.
local sections = {
	["Actions et outils"] = {
		"eon_rappel",
		"mvp_perfecthands",
		"weapon_pet",
		"weapon_pp_blindfold",
		"weapon_pp_fouiller",
		"zld_constructor",
	},
	["Intervention"] = {
		"weapon_pp_electric_baton",
		"weapon_pp_tactical_bomb",
		"weapon_pp_training_bomb",
		"weapon_rpt_handcuff",
		"weapon_rpt_stungun",
		"weapon_sanic_m2_flamethrower",
	},
	["Médecine"] = {
		"defibrillator_advanced",
		"med_kit_advanced",
		"tf_weapon_medigun",
		"weapon_btc3000",
		"weapon_m9",
		"weapon_pp_breathalyzer",
		"weapon_pp_sobering",
	},
	["Objets personnels"] = {
		"weapon_gnarc_cigar_nohud",
		"weapon_gnarc_cigarette_nohud",
		"weapon_gnarc_joint_nohud",
		"weapon_gnarc_pipe_nohud",
		"weapon_gnarc_pod_nohud",
	},
	["Protection et infiltration"] = {
		"deployable_shield",
		"heavy_shield",
		"pp_disguise",
		"riot_shield",
		"weapon_camouflage_optique",
		"weapon_coral_shield",
	},
	["Reconnaissance"] = {
		"weapon_aas_tablet",
		"weapon_aas_tablet_staff",
		"weapon_pp_access_hacker",
		"weapon_pp_gps_beacon",
		"weapon_rpw_binoculars",
		"weapon_rpw_binoculars_nvg",
	},
	["Soutien"] = {
		"weapon_extinguisher",
		"weapon_extinguisher_infinite",
		"weapon_pp_supply_bag_ammo",
		"weapon_pp_supply_bag_armor",
		"weapon_pp_supply_bag_health",
		"weapon_unified_repair",
	},
}

local category, icons, missing = {}, {}, {}
local pending = setmetatable({}, {__mode = "k"})
for name, classes in pairs(sections) do
	for _, class in ipairs(classes) do
		category[class] = name
		local path = "pp_ui/spawnmenu/" .. class .. ".png"
		if file.Exists("materials/" .. path, "GAME") then icons[class] = path else missing[class] = path end
	end
end

-- Les trois sacs seraient tronqués au même mot. Ne raccourcir que le
-- libellé de la tuile. Conserver le nom complet dans la recherche et l’aide.
local captions = {
	weapon_pp_supply_bag_ammo = "Sac · Munitions",
	weapon_pp_supply_bag_health = "Sac · Soins",
	weapon_pp_supply_bag_armor = "Sac · Armure",
	weapon_pp_sobering = "Anti-intoxication",
	weapon_aas_tablet_staff = "Tablette staff",
	weapon_coral_shield = "Gén. de bouclier",
	weapon_extinguisher_infinite = "Extincteur infini",
	weapon_gnarc_pod_nohud = "Vapoteuse",
	zld_constructor = "Discothèque",
}

spawnmenu.AddContentType("pp_weapon", function(parent, data)
	local icon = spawnmenu.CreateContentIcon("weapon", parent, data)
	if IsValid(icon) and missing[data.spawnname] then pending[icon] = data.spawnname end
	local caption = captions[data.spawnname]
	if IsValid(icon) and caption then
		local help = icon:GetTooltip()
		icon:SetName(caption)
		icon:SetTooltip(help)
	end

	return icon
end)

local function decorate(weapon, class)
	if not category[class] or not weapon or not weapon.Spawnable then return end
	if weapon.Category ~= "Projet Patate" then return end

	weapon.SubCategory = category[class]
	if (captions[class] or missing[class]) and not weapon.ScriptedEntityType then weapon.ScriptedEntityType = "pp_weapon" end
	if icons[class] then weapon.IconOverride = icons[class] end
end

-- Le M2 du Workshop peut rejoindre la catégorie après son enregistrement.
local function syncList()
	local entries = list.GetForEdit("Weapon")
	for class in pairs(category) do decorate(entries[class], class) end
end

-- Un pack récupéré après l'ouverture ne doit pas obliger à reconstruire
-- le menu. Seules les tuiles dont le fichier manquait sont conservées.
local function recover()
	if not next(missing) then return end
	local entries = list.GetForEdit("Weapon")
	for class, path in pairs(missing) do
		if file.Exists("materials/" .. path, "GAME") then
			icons[class], missing[class] = path, nil
			decorate(entries[class], class)
		end
	end
	for icon, class in pairs(pending) do
		if not IsValid(icon) or icon:GetSpawnName() ~= class then
			pending[icon] = nil
		elseif icons[class] then
			icon:SetMaterial(icons[class])
			pending[icon] = nil
		end
	end
end

hook.Add("PP.Workshop.Mounted", "PP.UI.WeaponSection", recover)
hook.Add("GameContentChanged", "PP.UI.WeaponSection", recover)
hook.Add("PreRegisterSWEP", "PP.UI.WeaponSection", decorate)
hook.Add("PopulateWeapons", "PP.UI.WeaponSection", syncList)
syncList()

