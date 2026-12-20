-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/events/sh_load.lua
Tokens.Events = Tokens.Events or {}

local function CanStart(event)
	return function(ply) return Tokens.Events.CanStartEvent(ply, event) end
end

function Tokens.Events.Create(tbl)
	tbl.canSell = false
	tbl.save = false
	if !tbl.canBuy then
		tbl.canBuy = CanStart(tbl.event)
	end
	local ITEM = Tokens.CFG.CreateItem(tbl)
	return ITEM
end

Tokens.IncludeCL("cl_events.lua")
Tokens.IncludeSV("sv_events.lua")
Tokens.IncludeSH("sh_"..engine.ActiveGamemode().."_cfg.lua")

local function Load()
	Tokens.Events.Load()	
	for _, item in pairs(Tokens.Events.Items) do
		Tokens.CFG.AddItem(item)
	end
end
Load()

