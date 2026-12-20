-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/props/sh_load.lua
Tokens.Props = Tokens.Props or {}

local function UpdatePropLimit(number)
    return function(ply) ply.propLimit = ply.propLimit + number end
end

function Tokens.Props.Create(tbl)
	if tbl.propsAdded then
		tbl.func = UpdatePropLimit(tbl.propsAdded)
	end
	local ITEM = Tokens.CFG.CreateItem(tbl)
	return ITEM
end

Tokens.IncludeSH("sh_cfg.lua")
local function Load()
	Tokens.Props.Load()	
	for _, item in pairs(Tokens.Props.Items) do
		Tokens.CFG.AddItem(item)
	end
end
Load()

Tokens.IncludeSV("sv_props.lua")
Tokens.IncludeCL("cl_props.lua")
