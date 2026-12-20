-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/cases/sh_load.lua
Tokens.Cases = Tokens.Cases or {}
-- Add this string to any case rarity table (blue/purple/pink/red/yellow) to allow rolling "nothing" (no item, no inventory).
Tokens.Cases.NothingID = "nothing"

local function UseFunction(item, ply)
	RunConsoleCommand("tokens_open_case", item:GetID())
end

function Tokens.Cases.Create(tbl)
	tbl.save = true
	tbl.canUse = true
	tbl.useFunc = UseFunction
	tbl.canSell = false
	tbl.stackable = true
	tbl.hidden = true
	tbl.boneNumber = 12
	tbl.noSale = true
	tbl.isCase = true
	local ITEM = Tokens.CFG.CreateItem(tbl)
	return ITEM
end

Tokens.Cases.Colors = {
	["yellow"] = Color(255, 223, 0, 255),
	["red"] = Color(255, 0, 0, 200),
	["pink"] = Color(255, 20, 147, 200),
	["purple"] = Color(139, 0, 139, 200),
	["blue"] = Color(0, 100, 255, 200)
}

Tokens.IncludeSH("sh_"..engine.ActiveGamemode().."_cfg.lua")

local function Load()
	Tokens.Cases.Load()	
	for _, item in pairs(Tokens.Cases.Items) do
		Tokens.CFG.AddItem(item)
	end
end
Load() 

function Tokens.Cases.Register(tbl, contents)
	local ITEM = Tokens.Cases.Create(tbl)
	Tokens.CFG.AddItem(ITEM)
 	table.insert(Tokens.Cases.Items, ITEM)
	Tokens.Cases.Contents[tbl.id] = contents
	return ITEM
end

Tokens.IncludeSV("sv_cases.lua")
Tokens.IncludeCL("cl_cases.lua")
