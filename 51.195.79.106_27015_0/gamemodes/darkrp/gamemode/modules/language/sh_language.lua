-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/language/sh_language.lua
local rp_languages = {}
DarkRP.Config.LangCvar = CLIENT and CreateClientConVar("nxrp_lang", "auto", true, true, "auto for default server region language, xx ISO code for other languages (en, ru, fr)")
local choice = CLIENT and DarkRP.Config.LangCvar:GetString() or "auto"
local selectedLanguage = choice:len() ~= 2 and DarkRP.Config.locale or choice


function DarkRP.addLanguage(name, tbl)
	ErrorNoHaltWithStack("DarkRP.addLanguage is deprecated\n")
	local old = rp_languages[name] or {}
	rp_languages[name] = tbl

	-- Merge the language with the translations added by DarkRP.addPhrase
	for k,v in pairs(old) do
		if rp_languages[name][k] then continue end
		rp_languages[name][k] = v
	end
end

function DarkRP.addPhrase(lang, name, phrase)
	ErrorNoHaltWithStack("DarkRP.addPhrase is deprecated\n")
	rp_languages[lang] = rp_languages[lang]  or {}
	rp_languages[lang][name] = phrase
end

function DarkRP.getLanguage()
	return rp_languages[selectedLanguage] and selectedLanguage or "en"
end

function DarkRP.getPhrase(name, ...)
	--do return name end
	local langTable = rp_languages[selectedLanguage] or rp_languages.en

	return (langTable[name] or rp_languages.en[name]) and string.format(langTable[name] or rp_languages.en[name], ...) or nil
end

function DarkRP.lKey(name)
	local langTable = rp_languages[selectedLanguage] or rp_languages.en

	return langTable[name] or rp_languages.en[name]
end


local function process_tree(piece, path)
	for keyname, content in pairs(piece) do
		local fk, fv = next(content)

		if istable(fv) and #fv == 0 then
			local path = path and table.iCopyShallow(path) or {}
			table.insert(path, keyname)
			process_tree(content, path)
		else
			for lng, str in pairs(content) do
				if not rp_languages[lng] then
					rp_languages[lng] = {}
				end

				if not path then
					rp_languages[lng][keyname] = str
				else
					local d = rp_languages[lng]

					for i, v in ipairs(path) do
						if not d[v] then
							d[v] = {}
						end

						d = d[v]
					end

					d[keyname] = str
				end
			end
		end
	end
end

local stringFiles = {
	"interface",
	"character_jobs",
	"law_government",
	"traffic_fines_ui",
	"traffic_fines_backend",
	"economy_trade",
	"vehicles",
	"traffic_limiter",
	"equipment_building",
	"communication_groups",
	"table_games",
	"minigames",
}

for _, name in ipairs(stringFiles) do
	local path = "strings/" .. name .. ".lua"
	AddCSLuaFile(path)
	process_tree(include(path))
end

