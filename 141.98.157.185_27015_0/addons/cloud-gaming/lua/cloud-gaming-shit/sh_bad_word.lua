-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/sh_bad_word.lua
local dodgy = {
	"nigger",
	"nigga",
	"faggot",
	"wog",
	"coon",
	"n!gger",
	"nlgger",
	"n1gger",
	"n1gg3r",
	"n!gga",
	"nlgga",
	"n1gga",
	"nigg4",
	"n1gg4",
	"w0g",
	"fagg0t",
}

local string_match = string.match
local string_lower = string.lower

function Cloud.ContainsBadWord(msg)
	local lower = string_lower(msg)
	for _, v in ipairs(dodgy) do
		if string_match(lower, v) then
			return true
		end
	end
	if string_match(lower, "www[.]") || string_match(lower, "http") && !string_match(lower, "gaming.co.uk") then
		return true
	end
	return false 
end
