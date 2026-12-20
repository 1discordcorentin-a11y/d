-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/player_model/sh_load.lua
Tokens.PlayerModel = Tokens.PlayerModel || {}

local function func(ply)
	return !ply:isCP() && !ply:isTerrorist() && !DarkRP.IsStaffJob(ply:Team()) && ply:Team() != TEAM_MUTANT
end

Tokens.PlayerModel.AllModels = {}
Tokens.PlayerModel.Hidden = {}

function Tokens.PlayerModel.Create(tbl)
	tbl.save = true
	tbl.canSell = false
    tbl.category = "Model"
	tbl.model = tbl.id
	tbl.noSale = true
	table.insert(Tokens.PlayerModel.AllModels, tbl.model)

	if tbl.hidden then
		Tokens.PlayerModel.Hidden[tbl.model] = true
	end

	local ITEM = Tokens.CFG.CreateItem(tbl)
	ITEM.IsPlayerModel = true
	PlayerModel.Register(tbl.model, func)
	return ITEM
end

Tokens.IncludeSH("sh_cfg.lua")

for _, item in pairs(Tokens.PlayerModel.Items) do
	Tokens.CFG.AddItem(item)
end
Tokens.IncludeSV("sv_playermodel.lua")
Tokens.IncludeCL("cl_playermodel.lua")

