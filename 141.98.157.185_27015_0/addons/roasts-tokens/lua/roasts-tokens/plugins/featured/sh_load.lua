-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/featured/sh_load.lua
Tokens.Featured = Tokens.Featured or {}

Tokens.IncludeSH("sh_cfg.lua")

local function Load()
	Tokens.Featured.Load()
end
Load()

Tokens.IncludeCL("cl_featured.lua")
Tokens.IncludeSV("sv_featured.lua")
