-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/sh_cfg.lua
function Tokens.Accessories.Load()
	Tokens.CFG.AddCategory("Hats")
	Tokens.CFG.AddCategory("Masks")
	Tokens.CFG.AddCategory("Halloween")
	Tokens.CFG.AddCategory("Christmas")
	Tokens.CFG.AccessoryRenderDistance = 600000
end

local function AddItemDirectory(name)
	Tokens.IncludeSH("items/"..name.."/init.lua")
end
AddItemDirectory("hats")
AddItemDirectory("masks")
