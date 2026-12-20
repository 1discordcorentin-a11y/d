-- oink.industries
-- lua source: addons/roasts-tokens/lua/autorun/roasts-tokens.lua
if (SERVER) then
	AddCSLuaFile()
	AddCSLuaFile("roasts-tokens/loader.lua")
end

include("roasts-tokens/loader.lua")
