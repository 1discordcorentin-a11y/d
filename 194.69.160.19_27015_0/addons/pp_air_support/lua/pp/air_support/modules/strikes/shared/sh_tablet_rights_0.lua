-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_tablet_rights.lua
local A, P = PPAirSupport, PPAirSupport.TabletSettings
local folder = "pp/arsenal/modules/armory/"
P.Rules = {}
P.RuleTargets = {
	{"tablet", "Tablette de terrain"},
	{"air", "Soutien aérien"},
	{"reinforcements", "Renfort héliporté"},
	{"codes", "Codes d’alerte"},
}
if SERVER then
	for _, path in ipairs({"sh_access.lua", "sh_armory_edit.lua", "sh_armory_config.lua", "cl_armory_forms.lua"}) do
		AddCSLuaFile(folder .. path)
	end
end

-- Le formulaire, la normalisation et la décision sont ceux de l'armurerie.
-- Aucun abonnement à son catalogue, à ses prix ou au compte du joueur.
local M = include(folder .. "sh_armory_config.lua")
local access = include(folder .. "sh_access.lua")({}).ppArmoryAccessAllowed
P.RuleEditor = M

function P.ValidTarget(key, existing)
	if not isstring(key) or #key > 24 then return false end
	for _, service in ipairs(P.RuleTargets) do if key == service[1] then return true end end
	local category, number = key:match("^(%a+):(%d+)$")
	local id = tonumber(number)
	if not id or tostring(id) ~= number or id > 255 then return false end
	if category == "item" and id > 0 then return not existing or A.CatalogByID[id] ~= nil end
	if category == "code" then
		local codes = RDV and RDV.DEFCON and RDV.DEFCON.LIST

		return not existing or codes and codes[id] ~= nil
	end

	return false
end

local function validPolicy(entry)
	if not istable(entry) or not next(entry) then return false end
	for k, value in pairs(entry) do
		if k == "allow" then
			if not M.ValidateAccess(value) then return false end
		elseif k == "deny" then
			if not M.ValidateExclusions(value) then return false end
		else
			return false
		end
	end

	return true
end

function P.ValidateRules(rows)
	if not istable(rows) then return false end
	for key, entry in pairs(rows) do
		if not P.ValidTarget(key) or not validPolicy(entry) then return false end
	end

	return true
end

function P.ChangeRule(key, entry)
	if not P.ValidTarget(key, true) or entry ~= false and not validPolicy(entry) then return end
	local rows = table.Copy(P.Rules)
	rows[key] = entry or nil

	return rows
end

-- nil hérite des règles de mission. Une liste noire seule ne transforme
-- donc jamais une mission spécialisée en libre-service.
function P.Decide(key, info)
	local rule = P.Rules[key]
	if not rule then return end
	if not info or (tonumber(info.id) or 0) <= 0 then return false, "Aucun personnage actif." end
	local grade = info.grade_id
	if (grade == nil or grade == "") and (info.rank_index or 0) ~= 0 then
		local hierarchy = PPChar.Hierarchy
		local ranks = info.rank_group == "FIM" and hierarchy.FIM or info.rank_group == "État-major" and hierarchy.EM
		local rank = ranks and ranks[tonumber(info.rank_index)]
		if rank then
			info = table.Copy(info)
			info.grade_id = rank[3]
		end
	end
	for _, excluded in ipairs(rule.deny or {}) do
		if access(excluded, info) then return false, excluded.reason or "Votre affectation est exclue de cet accès." end
	end
	if rule.allow == nil then return end
	if not access(rule.allow, info) then return false, "Votre personnage ne remplit pas les conditions d’accès." end

	return true
end

function P.CodeAllowed(ply, id, info)
	local system = RDV and RDV.DEFCON
	if not system or not system.LIST[id] or not P.Enabled("codesEnabled") then return false end
	if A.IsStaffTablet(ply) then return true end
	info = info or A.GetCharacterInfo(ply)
	local group = P.Decide("codes", info)
	if group == false then return false end
	local custom = P.Decide("code:" .. id, info)
	if custom ~= nil then return custom end
	if group ~= nil then return group end

	return A.GetSupportCamp(ply) == "foundation" and system.CanChange and system.CanChange(ply) == true
end

function P.AllowedCodes(ply, info)
	local list = RDV and RDV.DEFCON and RDV.DEFCON.LIST
	local ids = {}
	if list then
		info = info or A.GetCharacterInfo(ply)
		for id in pairs(list) do
			if P.CodeAllowed(ply, id, info) then ids[id] = true end
		end
	end

	return ids
end

return true

