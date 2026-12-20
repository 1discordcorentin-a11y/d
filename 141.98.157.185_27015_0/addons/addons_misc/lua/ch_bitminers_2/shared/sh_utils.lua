-- oink.industries
-- lua source: addons/addons_misc/lua/ch_bitminers_2/shared/sh_utils.lua
--[[
	Language functions
--]]
local function CH_Bitminers_GetLang()
	local lang = CH_Bitminers.Config.Language or "en"

	return lang
end

function CH_Bitminers.LangString( text )
	local translation = text .." (Translation missing)"
	
	if CH_Bitminers.Config.Lang[ text ] then
		translation = CH_Bitminers.Config.Lang[ text ][ CH_Bitminers_GetLang() ]
	end
	
	return translation
end
