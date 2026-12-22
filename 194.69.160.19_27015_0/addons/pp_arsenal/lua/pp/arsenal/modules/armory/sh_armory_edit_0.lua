-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/sh_armory_edit.lua
local M = {}

M.RuleFields = {
	{"branches", "Branches requises", "branches", {"branch", "branches", "branch_id", "branchID"}},
	{"specializations", "Spécialisations requises", "specs", {"specialization", "specializations", "spec", "spec_id", "specID"}},
	{"grades", "Grades requis", "grades", {"grade", "grades", "grade_id", "gradeID"}},
	{"char_types", "Types de personnage", "types", {"char_type", "char_types", "character_type", "character_types"}},
	{"temp_job_ids", "Fonctions temporaires requises", "temp", {"temp_job_id", "temp_job_ids", "temp_job", "temp_jobs"}},
	{"job_ids", "Affectations requises", "jobs", {"job_id", "job_ids", "job", "jobs"}},
	{"not_branches", "Branches exclues", "branches"},
	{"not_grades", "Grades exclus", "grades"},
	{"not_char_types", "Types de personnage exclus", "types"},
	{"not_specializations", "Spécialisations exclues", "specs"},
	{"not_temp_jobs", "Fonctions temporaires exclues", "temp"},
	{"not_jobs", "Affectations exclues", "jobs"},
}

function M.Equal(first, second)
	if first == second then return true end
	if type(first) ~= "table" or type(second) ~= "table" or table.Count(first) ~= table.Count(second) then return false end
	for key, value in pairs(first) do if not M.Equal(value, second[key]) then return false end end
	return true
end

function M.NormalizeList(values)
	if type(values) == "string" then return {values} end
	local result = {}
	for key, value in pairs(values or {}) do
		if type(key) == "number" and type(value) == "string" then result[#result + 1] = value
		elseif type(key) == "string" and value == true then result[#result + 1] = key end
	end
	table.sort(result)
	return result
end

function M.NormalizeRule(rule)
	if rule == true or rule == false or rule == "*" or rule == "free" then return false end
	if type(rule) == "string" then return {branches = {rule}} end
	if type(rule) ~= "table" then return end
	if rule.free == true then return false end
	local row = {is_k9 = rule.is_k9, reason = rule.reason}
	for _, field in ipairs(M.RuleFields) do
		for _, alias in ipairs(field[4] or {field[1]}) do
			local value = rule[alias]
			if value then row[field[1]] = M.NormalizeList(value) break end
		end
	end
	return row
end

function M.ApplyRow(record, current, edits)
	local nextRecord = table.Copy(record or {})
	for key, value in pairs(edits) do
		if not M.Equal(value, current[key]) then nextRecord[key] = value end
	end
	return next(nextRecord) and nextRecord or nil
end

function M.ValidateProgression(settings, validID, integer, list, mounted)
	for key, value in pairs(settings) do
		if key == "Price" or key == "SightPrice" then
			if not integer(value, 0, 2147483647) then return false end
		elseif key == "attachments" then
			if type(value) ~= "table" or table.Count(value) > 256 then return false end
			for id, rule in pairs(value) do
				if not validID(id, 192) or type(rule) ~= "table" or not next(rule) then return false end
				if mounted and (not ARC9 or not ARC9.GetAttTable or not ARC9.GetAttTable(id)
					or ARC9.IsAttachmentRetired(id) or not PP_ARC9 or not PP_ARC9.GetCanonicalAttachment
					or PP_ARC9.GetCanonicalAttachment(id) ~= id) then return false end
				for field, entry in pairs(rule) do
					if field == "global" and type(entry) == "boolean" then
					elseif field == "only" and entry == false then
					elseif (field == "only" or field == "denied")
						and list(entry, 64, function(spec) return validID(spec, 80) end) then
					else return false end
				end
			end
		else return false end
	end
	return true
end

return M

