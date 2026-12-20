-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/f4/cl_loadout.lua
local model_fix = {
	["weapon_camo"] = "models/weapons/v_hands.mdl",
	["bhop_swep"] = "models/props_junk/cardboard_box001a.mdl",
	["climb_swep2"] = "models/props_junk/cardboard_box001a.mdl",
	["diguisekit"] = "models/weapons/v_models/v_pda_spy.mdl",
	["weapon_fists"] = "models/perp2/v_fists.mdl",
	["weapon_crossbow"] = "models/weapons/w_crossbow.mdl",
	["weapon_ar2"] = "models/weapons/w_irifle.mdl",
	["weapon_357"] = "models/weapons/w_357.mdl",
	["weapon_shotgun"] = "models/weapons/w_shotgun.mdl",
}

local FALLBACK_MODEL = "models/props_junk/cardboard_box001a.mdl"

local name_fix = {
	["weapon_ar2"] = "Pulse Rifle",
	["weapon_357"] = ".357 Magnum",
	["weapon_shotgun"] = "Shotgun",
	["weapon_crossbow"] = "Crossbow",
}

local hold_to_category = {
	pistol = "Pistols",
	revolver = "Pistols",
	smg = "SMGs",
	ar2 = "Rifles",
	crossbow = "Rifles",
	shotgun = "Shotguns",
	rpg = "Snipers & Launchers",
	grenade = "Explosives",
	slam = "Explosives",
	knife = "Melee",
	melee = "Melee",
	melee2 = "Melee",
	fists = "Melee",
}

local category_fix = {
	["adrenaline"] = "SWEPs",
	["adrenaline_tree"] = "SWEPs",
	["bb_aug"] = "Rifles",
	["bb_dualelites"] = "Pistols",
	["bb_dualelites_alt"] = "Pistols",
	["bb_mac10"] = "SMGs",
	["bb_mac10_alt"] = "SMGs",
	["bb_mp5_alt"] = "SMGs",
	["bb_p90"] = "SMGs",
	["bb_p90_alt"] = "SMGs",
	["bb_sg552"] = "Rifles",
	["bb_tmp"] = "SMGs",
	["bb_tmp_alt"] = "SMGs",
	["blast_jdj"] = "Snipers & Launchers",
	["blast_msbsb"] = "Rifles",
	["ch_bitminers_tablet"] = "SWEPs",
	["diguisekit"] = "SWEPs",
	["explosive_fists"] = "Melee",
	["graffiti"] = "SWEPs",
	["grappling_hook"] = "SWEPs",
	["juju_ppsh"] = "SMGs",
	["m9k_auga3"] = "Rifles",
	["m9k_bizonp19"] = "SMGs",
	["m9k_bo1_olympia"] = "Shotguns",
	["m9k_ex41"] = "Snipers & Launchers",
	["m9k_exile"] = "Snipers & Launchers",
	["m9k_fists"] = "Melee",
	["m9k_ied"] = "Explosives",
	["m9k_jackhammer"] = "Shotguns",
	["m9k_jdj_poo"] = "Snipers & Launchers",
	["m9k_m79gl"] = "Snipers & Launchers",
	["m9k_milkormgl"] = "Snipers & Launchers",
	["m9k_mp5"] = "SMGs",
	["m9k_mp5sd"] = "SMGs",
	["m9k_mp7"] = "SMGs",
	["m9k_mp9"] = "SMGs",
	["m9k_mustang"] = "Pistols",
	["m9k_mx4"] = "SMGs",
	["m9k_orbital_strike"] = "Explosives",
	["m9k_ranger"] = "Shotguns",
	["m9k_remington7615p"] = "Snipers & Launchers",
	["m9k_sl8"] = "Snipers & Launchers",
	["m9k_smgp90"] = "SMGs",
	["m9k_sten"] = "SMGs",
	["m9k_striker12"] = "Shotguns",
	["m9k_tar21"] = "Rifles",
	["m9k_tec9"] = "SMGs",
	["m9k_thompson_shook"] = "SMGs",
	["m9k_usas"] = "Shotguns",
	["m9k_usc"] = "SMGs",
	["m9k_uzi"] = "SMGs",
	["mac_bo2_chicom"] = "SMGs",
	["mac_bo2_crssbw_f"] = "Snipers & Launchers",
	["mac_bo2_deathmach"] = "Rifles",
	["mac_bo2_msmc"] = "SMGs",
	["mac_bo2_pdw"] = "SMGs",
	["mac_bo2_peacekpr"] = "SMGs",
	["mac_bo2_s12"] = "Shotguns",
	["mac_bo2_scorp"] = "SMGs",
	["mac_bo2_type25"] = "Rifles",
	["mac_bo2_vector"] = "SMGs",
	["mac_bo2_warmach"] = "Snipers & Launchers",
	["mac_bo2_xpr50"] = "Snipers & Launchers",
	["robotnik_bo1_74g"] = "SMGs",
	["robotnik_bo1_74u"] = "SMGs",
	["robotnik_bo1_aug"] = "Rifles",
	["robotnik_bo1_cl"] = "Snipers & Launchers",
	["robotnik_bo1_dm"] = "Rifles",
	["robotnik_bo1_h10"] = "Shotguns",
	["robotnik_bo1_m11"] = "SMGs",
	["robotnik_bo1_m14"] = "Rifles",
	["robotnik_bo1_mpl"] = "SMGs",
	["robotnik_bo1_ol"] = "Shotguns",
	["robotnik_bo1_rpg"] = "Snipers & Launchers",
	["robotnik_bo1_skrp"] = "SMGs",
	["tfa_cso_elvenranger"] = "Snipers & Launchers",
	["tfa_cso_plasmagun"] = "Rifles",
	["tfa_cso_turbulent3"] = "SMGs",
	["tfa_scavenger"] = "Snipers & Launchers",
	["tfa_wavegun"] = "Pistols",
	["unclen8_chainsaw"] = "Rifles",
	["weapon_357"] = "Pistols",
	["weapon_ar2"] = "Rifles",
	["weapon_cctv_monitor"] = "SWEPs",
	["weapon_crossbow"] = "Snipers & Launchers",
	["weapon_crowbar"] = "Melee",
	["weapon_cuff_elastic"] = "SWEPs",
	["weapon_cuff_plastic"] = "SWEPs",
	["weapon_cuff_police"] = "SWEPs",
	["weapon_cuff_rope"] = "SWEPs",
	["weapon_cuff_shackles"] = "SWEPs",
	["weapon_cuff_standard"] = "SWEPs",
	["weapon_cuff_tactical"] = "SWEPs",
	["weapon_drill"] = "SWEPs",
	["weapon_drone_controller"] = "SWEPs",
	["weapon_fists"] = "Melee",
	["weapon_flechettegun"] = "SMGs",
	["weapon_frag"] = "Explosives",
	["weapon_heartbeat"] = "SWEPs",
	["weapon_leash_elastic"] = "SWEPs",
	["weapon_leash_rope"] = "SWEPs",
	["weapon_medkit"] = "SWEPs",
	["weapon_pistol"] = "Pistols",
	["weapon_rpg"] = "Snipers & Launchers",
	["weapon_shook"] = "Melee",
	["weapon_shotgun"] = "Shotguns",
	["weapon_signal_jammer"] = "SWEPs",
	["weapon_slam"] = "Explosives",
	["weapon_smg1"] = "SMGs",
	["weapon_stunstick"] = "Melee",
	["ztm_trashcollector"] = "SWEPs",
}

local function DisplayName(class)
	local swep = weapons.Get(class)
	return (swep and swep.PrintName) or name_fix[class] or class
end

local function WeaponCategory(class)
	if category_fix[class] then return category_fix[class] end

	local base, rating = string.match(class, "^(.-)_(%d+)$")
	if base and DynaWep and DynaWep.Generated and DynaWep.Generated[base] and DynaWep.Generated[base][tonumber(rating)] then
		class = base
		if category_fix[class] then return category_fix[class] end
	end

	local swep = weapons.Get(class)
	if swep and (swep.Base == "csgo_baseknife" or swep.Category == "CS:GO Knives" or swep.Category == "CS:GO Knives (TFA Skins)") then return "Melee" end
	return hold_to_category[swep and swep.HoldType] or "SWEPs"
end

local function IconModel(swep, class)
	if swep and swep.ShowWorldModel == false and istable(swep.WElements) then
		for _, element in pairs(swep.WElements) do
			if element.type == "Model" and isstring(element.model) and element.model != "" and (element.rel == nil or element.rel == "") then
				return element.model
			end
		end
	end
	return (swep and swep.WorldModel != "" and swep.WorldModel) or model_fix[class] or FALLBACK_MODEL
end

local unequipped = {}

local LOADOUT_FILE = "cloud_gaming/loadout.dat"

local function SaveLoadout()
	if !file.IsDir("cloud_gaming", "DATA") then
		file.CreateDir("cloud_gaming")
	end
	file.Write(LOADOUT_FILE, util.TableToJSON(unequipped))
end

local function SyncLoadout()
	net.Start("DarkRP.Loadout.Sync")
		net.WriteTable(unequipped)
	net.SendToServer()
end

hook.Add("InitPostEntity", "F4.Loadout.Load", function()
	if !file.Exists(LOADOUT_FILE, "DATA") then
		SyncLoadout()
		return
	end

	file.AsyncRead(LOADOUT_FILE, "DATA", function(_, _, status, data)
		if status == FSASYNC_OK then
			unequipped = util.JSONToTable(data) or {}
		end
		SyncLoadout()
	end)
end)

net.Receive("DarkRP.Equipped", function()
	local jobTable = RPExtraTeams[LocalPlayer():Team()]
	if !jobTable then return end

	local weapon = net.ReadString()
	local equipped = net.ReadBool()

	if !unequipped[jobTable.command] then
		unequipped[jobTable.command] = {}
	end

	if equipped then
		unequipped[jobTable.command][weapon] = nil
	else
		unequipped[jobTable.command][weapon] = true
	end

	SaveLoadout()
end)

function F4.IsEquipped(weapon)
	local jobTable = RPExtraTeams[LocalPlayer():Team()]
	if !jobTable then return true end

	local job_unequip = unequipped[jobTable.command]
	return !istable(job_unequip) or !job_unequip[weapon]
end

local next_toggle = {}

local equipped_col = Color(55, 120, 55, 100)
local unequipped_col = Color(120, 55, 55, 100)
local grey = Color(30, 30, 30, 200)
local grey2 = Color(50, 50, 50, 220)

local function AddWeapon(scroll, class, perma_id)
	local swep = weapons.Get(class)
	local print_name = DisplayName(class)
	local world_model = IconModel(swep, class)

	local equipped
	if perma_id then
		equipped = Tokens.WepIsEquipped(class) == true
	else
		equipped = F4.IsEquipped(class)
	end

	local row = vgui.Create("DPanel", scroll)
	row:SetSize(scroll:GetWide(), 64)
	row:SetCursor("hand")
	row.FadeColor = table.Copy(DankUI.CloudBlue)
	row.FadeColor.a = 0
	row.FadeMax = 100

	local status = vgui.Create("DLabel", row)

	row.OnMousePressed = function()
		local ply = LocalPlayer()
		if ply:isArrested() or ply:GetNetVar("inArena") or ply:InEvent() or ply:InGangEvent() or ply:InDodgeball() then return end
		if LocalPlayer().NextPress and LocalPlayer().NextPress > CurTime() then return end
		if (next_toggle[class] or 0) > CurTime() then return end
		LocalPlayer().NextPress = CurTime() + 0.6
		next_toggle[class] = CurTime() + 2.1

		equipped = !equipped
		status:SetText(equipped and "Equipped" or "Unequipped")
		status:SizeToContents()
		status:SetWide(status:GetWide() + 1)

		if perma_id then
			RunConsoleCommand("permawep_equip", perma_id)
		else
			RunConsoleCommand("darkrp_equip", class)
		end
	end

	row.Style = function(self, w, h, col, t)
		draw.RoundedBox(0, 0, 0, w, h, equipped and equipped_col or unequipped_col)
		draw.BottomGradient(self, scroll, w, h, col)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawLine(0, h - 1, w, h - 1)
	end

	local iconPanel = vgui.Create("DPanel", row)
	iconPanel:SetSize(64, 64)
	iconPanel:SetPos(0, 0)
	iconPanel.Paint = function(self, w, h)
		draw.Gradient(self, scroll, w - 2, h - 2, grey, 0.2, "top", grey2, 1, 1)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawLine(w - 1, 0, w - 1, h)
	end

	local icon = vgui.Create("SpawnIcon", iconPanel)
	icon:SetSize(64, 64)
	icon:SetModel(world_model)
	icon:SetMouseInputEnabled(false)

	local name = vgui.Create("DLabel", row)
	name:SetText(print_name)
	name:SetFont("dank_ui.small")
	name:SizeToContents()
	name:SetWide(name:GetWide() + 1)

	status:SetText(equipped and "Equipped" or "Unequipped")
	status:SetFont("dank_ui.small")
	status:SizeToContents()
	status:SetWide(status:GetWide() + 1)

	name:SetPos(icon:GetWide() + 5, (row:GetTall() / 2) - name:GetTall())
	status:SetPos(name.x, name.y + name:GetTall())

	scroll:AddItem(row)
end

function F4.CreateLoadoutPage(panel)
	local job = LocalPlayer():Team()
	local jobTable = RPExtraTeams[job]

	local manageable = jobTable and job != TEAM_ADMIN and job != TEAM_MOD and !LocalPlayer():InEvent()
	local job_weapons = manageable and table.Copy(jobTable.weapons or {}) or {}

	local seen = {}
	for _, class in pairs(job_weapons) do
		seen[class] = true
	end

	local perma_items = {}
	if manageable then
		for class in pairs(F4.ManagedDefaults) do
			if !seen[class] then
				seen[class] = true
				table.insert(job_weapons, class)
			end
		end

		for _, item in pairs(LocalPlayer():GetOwnedItems()) do
			if item.IsPermaWep and !seen[item:GetSwep()] then
				seen[item:GetSwep()] = true
				perma_items[item:GetSwep()] = item:GetID()
				table.insert(job_weapons, item:GetSwep())
			end
		end

		for class in pairs(Jobs.Privates.ClaimedWeapons) do
			if !seen[class] then
				seen[class] = true
				table.insert(job_weapons, class)
			end
		end
	end

	if table.IsEmpty(job_weapons) then
		local lbl = DankUI.CreateLabel(panel, "This job has no loadout weapons to manage.", "dank_ui.medium")
		lbl:SetPos(panel:GetWide() / 2 - lbl:GetWide() / 2, panel:GetTall() / 2 - lbl:GetTall() / 2)
		return
	end

	local categorised = {}
	for _, class in pairs(job_weapons) do
		local category_name = WeaponCategory(class)
		categorised[category_name] = categorised[category_name] or {}
		table.insert(categorised[category_name], class)
	end

	local width = math.floor(panel:GetWide() / table.Count(categorised))
	local i = 0
	for category_name, classes in SortedPairs(categorised) do
		table.sort(classes, function(a, b) return DisplayName(a) < DisplayName(b) end)

		local header = vgui.Create("DButton", panel)
		header:SetSize(width, 30)
		header:SetPos(i * width, 0)
		header:SetText(category_name)

		local scroll = vgui.Create("dank_ui.scroll", panel)
		scroll:SetSize(width, panel:GetTall() - 30)
		scroll:SetPos(i * width, 30)
		scroll:SetPadding(-1)

		for _, class in ipairs(classes) do
			AddWeapon(scroll, class, perma_items[class])
		end

		i = i + 1
	end
end

function F4.OpenLoadoutMenu()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.6, ScrH() * 0.9)
	fr:Center()
	fr:SetTitle("Loadout")

	local content = vgui.Create("DPanel", fr)
	content:SetSkin("material_dark")
	content:SetSize(fr:GetWide(), fr:GetTall() - 30)
	content:SetPos(0, 30)
	content.Paint = function() end

	F4.CreateLoadoutPage(content)
end

concommand.Add("job_loadout", function()
	F4.OpenLoadoutMenu()
end)

