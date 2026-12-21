-- oink.industries
-- lua source: lua/fishing_mod/sh_locale.lua
local locales = {}
local translations

local function translate(entries, lang)
	if entries.en then return entries[lang] or entries.en end
	local result = {}
	for key, value in pairs(entries) do result[key] = translate(value, lang) end
	return result
end

function fishingmod.getLocale(pl)
	local language = fishingmod.adapter.getLanguage()
		or nxlocale and nxlocale.getLanguage and nxlocale.getLanguage()
		or (CLIENT and GetConVar("gmod_language"):GetString()) or "en"

	if SERVER and IsValid(pl) then
		local choice = pl:GetInfo("nxrp_lang")
		if #choice == 2 then language = choice end
	end

	if not locales[language] then
		if nxlocale and nxlocale.getSpecificLngTable then
			locales[language] = nxlocale.getSpecificLngTable("fishingmod", language)
		end
		if not locales[language] then
			translations = translations or include("nxlocale/fishingmod.lua")
			locales[language] = translate(translations, language)
		end
	end

	return locales[language]
end

function fishingmod.getPhrase(key, ...)
	return string.format(fishingmod.getLocale()[key], ...)
end

function fishingmod.getCatchName(name, pl)
	local locale = fishingmod.getLocale(pl)
	if not name or name == "" or name == "unknown" then return locale.unknown_catch end
	if locale.catch_names[name] then return locale.catch_names[name] end

	-- Sized catches already carry this stable prefix in their networked identifier.
	for size, translated in pairs(locale.size_names) do
		local prefix = size .. " "

		if name:sub(1, #prefix) == prefix then
			local base = name:sub(#prefix + 1)
			return string.format(locale.sized_catch, locale.catch_names[base] or base, translated)
		end
	end

	return name
end

if CLIENT then
	function fishingmod.updateLanguage()
		local locale = fishingmod.getLocale()

		for _, key in ipairs({"category", "rod_name", "rod_instructions", "boat_name", "bobber_name", "hook_name", "seagull_name"}) do
			language.Add("fishingmod." .. key, locale[key])
		end

		language.Add("weapon_fishing_rod", locale.rod_name)
		language.Add("entity_fishing_rod", locale.rod_name)
		language.Add("fishing_mod_boat", locale.boat_name)
		language.Add("fishing_rod_bobber", locale.bobber_name)
		language.Add("fishing_rod_hook", locale.hook_name)
		language.Add("fishing_mod_seagull", locale.seagull_name)

		local weapon = weapons.GetStored("weapon_fishing_rod")
		if weapon then weapon.PrintName = locale.rod_name end

		local entry = list.Get("Weapon").weapon_fishing_rod

		if entry then
			entry.PrintName = locale.rod_name
			list.Set("Weapon", "weapon_fishing_rod", entry)
		end

		for _, wep in ipairs(ents.FindByClass("weapon_fishing_rod")) do
			wep.PrintName = locale.rod_name
		end
	end

	local addInitializeHook = hook.AddRun or hook.Add
	addInitializeHook("Initialize", "Fishingmod.Locale", fishingmod.updateLanguage)
end

hook.Add("LocaleChanged", "Fishingmod", function()
	locales = {}
	if CLIENT then fishingmod.updateLanguage() end
end)

