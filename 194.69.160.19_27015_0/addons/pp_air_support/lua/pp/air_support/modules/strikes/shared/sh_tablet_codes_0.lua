-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_tablet_codes.lua
local P = PPAirSupport.TabletSettings
local baseList, boundList
local CUSTOM_FIRST, CUSTOM_MAX = 8, 24
P.NextCode = CUSTOM_FIRST
P.CodeOverrides = {}
P.CodeFields = {
	{key = "Name", label = "Nom", text = 80, required = true},
	{key = "Description", label = "Description", text = 300},
	{key = "Color", label = "Couleur hexadécimale", text = 7},
	{key = "Sound", label = "Son local", text = 120},
}

local function catalogue()
	local defcon = RDV and RDV.DEFCON
	return defcon and defcon.LIST
end

local function defconDefaultSound()
	local config = RDV and RDV.DEFCON and RDV.DEFCON.CFG
	return config and config.SOUND or "buttons/blip1.wav"
end

local function readBase()
	local list = catalogue()
	if not list then return {} end
	if boundList == list then return baseList end
	if not next(list) then return {} end
	baseList, boundList = {}, list
	for id, row in pairs(list) do
		local color = row.Color
		baseList[id] = {
			Name = row.Name,
			Description = row.Description or "",
			Color = color and string.format("#%02X%02X%02X", color.r, color.g, color.b) or "#EBF4F8",
			Sound = row.Sound or defconDefaultSound(),
			nativeColor = color,
			nativeSound = row.Sound,
		}
	end

	return baseList
end

function P.ValidateCodeValue(key, value)
	for _, field in ipairs(P.CodeFields) do
		if field.key == key then
			if not P.ValidText(value, field.text, field.required) then return false end
			if key == "Color" then return value:match("^#%x%x%x%x%x%x$") ~= nil end
			if key == "Sound" then
				if value == "" then return true end
				local path, suffix = value:match("^([%w_][%w_/%-]*)%.(%a+)$")
				return path ~= nil and not path:find("//", 1, true)
					and (suffix == "wav" or suffix == "mp3" or suffix == "ogg")
			end
			return true
		end
	end

	return false
end

function P.ValidateCodes(overrides, strict, nextID)
	if not istable(overrides) then return false end
	if nextID and (not isnumber(nextID) or nextID ~= math.floor(nextID) or nextID < CUSTOM_FIRST or nextID > 256) then return false end
	local known = readBase()
	local created, available = 0, table.Count(known)
	for key, patch in pairs(overrides) do
		local id = tonumber(key)
		if not id or not isstring(key) or tostring(id) ~= key or id ~= math.floor(id)
			or id < 0 or id > 255 or not istable(patch) then return false end
		if patch.custom then
			if id < CUSTOM_FIRST or known[id] or nextID and id >= nextID or patch.disabled
				or not patch.Name or not patch.Color then return false end
			created, available = created + 1, available + 1
		elseif strict and not known[id] then
			return false
		elseif patch.disabled and known[id] then
			available = available - 1
		end
		for field, value in pairs(patch) do
			if field == "custom" or field == "disabled" then
				if value ~= true then return false end
			elseif not P.ValidateCodeValue(field, value) then
				return false
			end
		end
	end

	return created <= CUSTOM_MAX and (available > 0 or not strict and not next(known))
end

function P.CodeOperation(op)
	local overrides = table.Copy(P.CodeOverrides)
	local action, id, nextID = op.action or "save", op.id, P.NextCode
	if action == "add" then
		if nextID > 255 then return end
		id, nextID = nextID, nextID + 1
	end
	if not isnumber(id) or id ~= math.floor(id) or id < 0 or id > 255 then return end
	local key = tostring(id)
	local base, prior = readBase()[id], overrides[key]
	if action ~= "add" and not base and not (prior and prior.custom) then return end
	if action == "remove" then
		if base then
			prior = prior or {}
			prior.disabled = true
			overrides[key] = prior
		else
			overrides[key] = nil
		end
	elseif action == "restore" and base and prior and prior.disabled then
		prior.disabled = nil
		if not next(prior) then overrides[key] = nil end
	elseif action == "save" or action == "add" then
		if not istable(op.values) or op.values.custom ~= nil or op.values.disabled ~= nil then return end
		if prior and prior.disabled then return end
		local row = table.Copy(op.values)
		if not base then row.custom = true end
		overrides[key] = next(row) and row or nil
	else
		return
	end
	if not P.ValidateCodes(overrides, true, nextID) then return end

	return overrides, nextID, id
end

function P.AdminCodes()
	local rows = {}
	for id, base in pairs(readBase()) do
		local patch = P.CodeOverrides[tostring(id)] or {}
		local values = table.Copy(patch)
		values.disabled = nil
		rows[#rows + 1] = {
			id = id, disabled = patch.disabled,
			defaults = {Name = base.Name, Description = base.Description, Color = base.Color, Sound = base.Sound},
			values = values,
		}
	end
	for key, patch in pairs(P.CodeOverrides) do
		if not patch.custom then continue end
		local values = table.Copy(patch)
		values.custom = nil
		rows[#rows + 1] = {id = tonumber(key), custom = true,
			defaults = {Name = "", Description = "", Color = "#EBF4F8", Sound = ""}, values = values}
	end
	table.sort(rows, function(a, b) return a.id > b.id end)

	return rows
end

local function applyRow(list, id, base, patch)
	if patch.disabled then list[id] = nil return end
	local row = list[id] or {}
	row.Name, row.Description = patch.Name or base.Name, patch.Description or base.Description or ""
	local hex = patch.Color
	if hex then
		row.Color = Color(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
	else
		row.Color = base.nativeColor
	end
	row.Sound = patch.Sound or base.nativeSound
	if row.Sound == "" then row.Sound = nil end
	list[id] = row
end

function P.ApplyCodes(overrides)
	local list = catalogue()
	if not list then return end
	local native = readBase()
	if not next(native) then return end
	for id in pairs(list) do
		if not native[id] and not overrides[tostring(id)] then list[id] = nil end
	end
	for id, base in pairs(native) do applyRow(list, id, base, overrides[tostring(id)] or {}) end
	for key, patch in pairs(overrides) do
		if patch.custom then applyRow(list, tonumber(key), {}, patch) end
	end
	local defcon = RDV.DEFCON
	if SERVER and defcon.SetDefcon and defcon.CURRENT ~= nil and not list[defcon.CURRENT] then
		defcon.SetDefcon(defcon.GetMaxDefcon(), nil, "configuration")
	end
	if CLIENT then hook.Run("PP.Tablet.CodesUpdated") end
end

return true

