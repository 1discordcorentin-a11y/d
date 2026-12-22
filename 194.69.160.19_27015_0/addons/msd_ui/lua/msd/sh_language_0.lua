-- oink.industries
-- lua source: addons/msd_ui/lua/msd/sh_language.lua
local files = file.Find("msd/language/*", "LUA")

for k, v in ipairs(files) do
	if (SERVER) then
		include("msd/language/" .. v)
		AddCSLuaFile("msd/language/" .. v)
		MsgC(Color(174, 0, 255), "[MSD] Langue chargée : " .. v .. "\n")
	else
		include("msd/language/" .. v)
	end
end

function MSD.GetPhrase(name, ...)
	local lang = MSD.Language[MSD.Config.Language] or MSD.Language["en"]
	local phrase = istable(lang) and lang[name] or nil

	if not phrase then
		phrase = istable(MSD.Language["en"]) and MSD.Language["en"][name] or nil
	end

	if not phrase then return name end

	local ok, result = pcall(string.format, phrase, ...)
	return ok and result or phrase
end

