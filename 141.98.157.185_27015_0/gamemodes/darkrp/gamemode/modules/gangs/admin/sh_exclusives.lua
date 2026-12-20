-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/admin/sh_exclusives.lua
Gangs.Exclusives = Gangs.Exclusives or {}

DarkRP.AddNotifyType("GangAdmin", Color(180, 120, 255))

local function gangPlayerModelCheck(ply)
	return !ply:isCP() && !ply:isTerrorist() && !DarkRP.IsStaffJob(ply:Team()) && ply:Team() != TEAM_MUTANT
end

function Gangs.Exclusives.StaffAllowed(ply)
	if Cloud.TestMode then return true end

	if SERVER and (not IsValid(ply) or not ply:IsPlayer()) then
		return true
	end
	if not IsValid(ply) then return false end
	return ply:IsSuperAdmin() or (Cloud.RootAccess and Cloud.RootAccess(ply))
end

function Gangs.Exclusives.IsValidClass(class)
	if not isstring(class) then return false end
	class = string.Trim(class)
	if class == "" or #class > 64 then return false end
	return class:match("^[%w_]+$") != nil
end

function Gangs.Exclusives.ModelRowPath(row)
	if isstring(row) then return row end
	if not istable(row) then return nil end
	return row[1] or row["1"] or row.player_model
end

function Gangs.Exclusives.ModelRowParts(row)
	if isstring(row) then return row, nil, nil end
	if not istable(row) then return nil, nil, nil end
	return row[1] or row["1"] or row.player_model,
		row[2] or row["2"] or row.skin_id,
		row[3] or row["3"] or row.bodygroups
end

function Gangs.Exclusives.RegisterOwnedPlayerModels(models)
	for _, row in ipairs(models or {}) do
		local path = Gangs.Exclusives.ModelRowPath(row)
		if path then
			Gangs.Exclusives.RegisterPlayerModel(path)
		end
	end
end

function Gangs.Exclusives.IsValidModelPath(mdl)
	if not isstring(mdl) then return false end
	mdl = string.Trim(mdl)
	if mdl == "" or #mdl > 255 then return false end
	if not string.StartWith(string.lower(mdl), "models/") then return false end
	return mdl:match("^[%w_/%.%-]+$") != nil
end

function Gangs.Exclusives.RegisterPlayerModel(mdl)
	if not Gangs.Exclusives.IsValidModelPath(mdl) then return false end
	if not PlayerModel or not PlayerModel.Register then return false end
	if not PlayerModel.Registered[mdl] then
		PlayerModel.Register(mdl, gangPlayerModelCheck)
	end
	Gangs.PlayerModels = Gangs.PlayerModels or {}
	Gangs.PlayerModels[mdl] = true
	if SERVER then
		util.PrecacheModel(mdl)
	end
	return true
end

function Gangs.Exclusives.IsAssignableWeaponClass(class)
	if not Gangs.Exclusives.IsValidClass(class) then return false end
	if not weapons.Get(class) then return false end
	local nonWeaponItems = {
		prop_limit = true,
		gokart = true,
		printer_cpu = true,
	}
	return not nonWeaponItems[class]
end

Gangs.Exclusives.StaffWeapons = Gangs.Exclusives.StaffWeapons or {}
Gangs.Exclusives.StaffSweps = Gangs.Exclusives.StaffSweps or {}

if not Gangs.Exclusives.PrestigeWeaponDefaults then
	Gangs.Exclusives.PrestigeWeaponDefaults = {}
	for class in pairs(Gangs.Config.PrestigeShop.weapon.options or {}) do
		Gangs.Exclusives.PrestigeWeaponDefaults[class] = true
	end
	Gangs.Exclusives.PrestigeSwepDefaults = {}
	for class in pairs(Gangs.Config.PrestigeShop.swep.options or {}) do
		Gangs.Exclusives.PrestigeSwepDefaults[class] = true
	end
end

local function removeStaffPollutionFromShop(class, isSwep)
	if isSwep then
		if Gangs.PermaSweps and Gangs.PermaSweps[class] and not Gangs.Exclusives.PrestigeSwepDefaults[class] then
			Gangs.PermaSweps[class] = nil
		end
	else
		if Gangs.PermaWeapons and Gangs.PermaWeapons[class] and not Gangs.Exclusives.PrestigeWeaponDefaults[class] then
			Gangs.PermaWeapons[class] = nil
		end
	end
end

Gangs.Exclusives.RemoveStaffPollutionFromShop = removeStaffPollutionFromShop

function Gangs.Exclusives.EnsureStaffCatalog(class, isSwep)
	if not Gangs.Exclusives.IsValidClass(class) then return false end
	if isSwep then
		if not Gangs.Exclusives.StaffSweps[class] then
			Gangs.Exclusives.StaffSweps[class] = { desc = "Staff-assigned exclusive SWEP." }
		end
	else
		Gangs.Exclusives.StaffWeapons[class] = true
	end
	removeStaffPollutionFromShop(class, isSwep)
	return true
end

function Gangs.Exclusives.IsStaffWeapon(item_id)
	return Gangs.Exclusives.StaffWeapons[item_id] == true
end

function Gangs.Exclusives.IsStaffSwep(item_id)
	return Gangs.Exclusives.StaffSweps[item_id] != nil
end

function Gangs.Exclusives.IsExclusiveWeapon(item_id)
	if Gangs.Exclusives.IsStaffWeapon(item_id) or Gangs.Exclusives.IsStaffSwep(item_id) then return true end
	if Gangs.PermaWeapons and Gangs.PermaWeapons[item_id] then return true end
	if Gangs.PermaSweps and Gangs.PermaSweps[item_id] then return true end
	if Gangs.Store and Gangs.Store.Items and Gangs.Store.Items[item_id] then return false end
	return weapons.Get(item_id) != nil
end

