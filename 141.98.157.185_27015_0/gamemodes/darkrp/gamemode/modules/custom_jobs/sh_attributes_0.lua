-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/sh_attributes.lua
Jobs = Jobs or {}
Jobs.AttributeCatalog = Jobs.AttributeCatalog or {}

Jobs.Attributes = Jobs.Attributes or {}
Jobs.AttributeCatalog.Definitions = Jobs.AttributeCatalog.Definitions or {}
for attribute_id, attr in pairs(Jobs.AttributeCatalog.Definitions) do
	if istable(attr) && !Jobs.Attributes[attribute_id] then
		Jobs.Attributes[attribute_id] = attr
	end
end

Jobs.AttributeCatalog.AddPriceMin = 15
Jobs.AttributeCatalog.AddPriceMax = 65
Jobs.AttributeCatalog.AddPriceDefault = 30

function Jobs.AttributeCatalog.ParseAddPrice(raw)
	local text = string.Trim(tostring(raw or ""))
	if text == "" then
		return Jobs.AttributeCatalog.AddPriceDefault
	end

	local price = math.floor(tonumber(text) or -1)
	if price < Jobs.AttributeCatalog.AddPriceMin || price > Jobs.AttributeCatalog.AddPriceMax then
		return nil
	end

	return price
end

function Jobs.AttributeCatalog.AddPriceRangeMessage()
	return "Price must be between " .. Jobs.AttributeCatalog.AddPriceMin .. " and " .. Jobs.AttributeCatalog.AddPriceMax .. " job credits."
end

Jobs.AttributeCatalog.WeaponCategories = {
	"SWEP",
	"AR",
	"SMG",
	"SHOTGUN",
	"PISTOL",
	"SNIPER",
	"CSS",
	"HL2",
	"LMG",
	"OTHER",
}

function Jobs.AttributeCatalog.IsWeaponCategory(category)
	for _, name in ipairs(Jobs.AttributeCatalog.WeaponCategories) do
		if name == category then
			return true
		end
	end
	return false
end

function Jobs.AttributeCatalog.RowToAttribute(row)
	return {
		price = tonumber(row.price) or 0,
		personal_price = tonumber(row.personal_price) or 0,
		type = row.attr_type or "weapon",
		desc = row.description or "",
		category = row.category or "SWEP",
		private = tobool(row.is_private),
		model = row.model != "" && row.model || nil,
		money_making = tobool(row.money_making),
	}
end

function Jobs.AttributeCatalog.AttributeToRow(attribute_id, attr)
	return {
		attribute_id = attribute_id,
		attr_type = attr.type or "weapon",
		category = attr.category or "SWEP",
		price = attr.price or 0,
		description = attr.desc or "",
		is_private = attr.private and 1 or 0,
		model = attr.model or "",
		money_making = attr.money_making and 1 or 0,
	}
end

function Jobs.AttributeCatalog.MergeDefinition(attribute_id, attr, from_database)
	if !attribute_id || attribute_id == "" || !attr then
		return false
	end

	Jobs.Attributes = Jobs.Attributes or {}
	Jobs.Attributes[attribute_id] = attr
	if from_database then
		Jobs.AttributeCatalog.Definitions = Jobs.AttributeCatalog.Definitions or {}
		Jobs.AttributeCatalog.Definitions[attribute_id] = attr
	end
	return true
end

function Jobs.AttributeCatalog.GetSyncPayload()
	local payload = {}
	for attribute_id in pairs(Jobs.AttributeCatalog.Definitions or {}) do
		payload[attribute_id] = Jobs.Attributes[attribute_id]
	end
	for attribute_id in pairs(Jobs.AttributeCatalog.Overrides or {}) do
		payload[attribute_id] = Jobs.Attributes[attribute_id]
	end
	return payload
end

