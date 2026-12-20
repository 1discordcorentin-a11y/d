-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/games/sh_load.lua
Tokens.Games = Tokens.Games or {}
Tokens.Games.Modes = {
    [1] = {name = "Versus", enabled = true},
    [2] = {name = "Jackpot", enabled = true},
    [3] = {name = "Crash", enabled = true},
}

local function HasEnough(ply, amount)
	return ply:HasEnough(amount)
end

local function Format(amount)
	return Crash.FormatTokens(amount)
end

Tokens.Games.Jackpots = {}

hook.Add("Cloud.Loaded", "Token.RegisterJackpot", function()
	local no_limit = Jackpot.RegisterPot(1, nil, Tokens.Give, HasEnough, Format, "No Limit TKN", "TKN")
	local fifty_limit = Jackpot.RegisterPot(1, 50, Tokens.Give, HasEnough, Format, "50 TKN Limit", "TKN")
	local ten_limit = Jackpot.RegisterPot(1, 10, Tokens.Give, HasEnough, Format, "10 TKN Limit", "TKN")
	Tokens.Games.Jackpots[no_limit] = true
	Tokens.Games.Jackpots[fifty_limit] = true
	Tokens.Games.Jackpots[ten_limit] = true

	Tokens.Games.CrashMenuId = Crash.RegisterMode(1, 10, Tokens.Give, HasEnough, Format, "TKN", "TKN")
end)

Tokens.IncludeSV("sv_data.lua")
Tokens.IncludeSV("sv_versus.lua")
Tokens.IncludeCL("cl_versus.lua")
Tokens.IncludeCL("cl_menu.lua")
Tokens.IncludeCL("vgui/versus_row.lua")
