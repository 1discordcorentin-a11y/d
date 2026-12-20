-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/items/sh_prices.lua
Prices = Prices || {Registered={}, NumCPs=1, NextCheck=CurTime() + 60}

function Prices.Register(id, min, max, player_bonus, cp_bonus)
	Prices.Registered[id] = {min=min, max=max, player_bonus=player_bonus || 30, cp_bonus=cp_bonus || 800}
end

function Prices.CPEffectedPrice(id)
	if CurTime() > Prices.NextCheck then
		Prices.NumCPs = #Cloud.GetCPs()
		Prices.NextCheck = CurTime() + 120
	end
	local info = Prices.Registered[id]
	local num = math.Round((player.GetCount() * info.player_bonus) + Prices.NumCPs * info.cp_bonus)
	local price = math.Clamp(num, info.min, info.max)
	local modified = hook.Run("Prices.ModifyCPEffected", id, price)
	return isnumber(modified) and modified or price
end

function Prices.GetAllCurrent()
	local tbl = {}
	for k, v in pairs(Prices.Registered) do
		tbl[k] = Prices.CPEffectedPrice(k)
	end
	return tbl
end

if Cloud.DevMode then
	local variations = {
		["peak"] = {100, 8},
		["alot_cp"] = {90, 12},
		["empty"] = {20, 2},
		["medium"] = {50, 5},
	}
	concommand.Add("_test_price", function(ply, cmd, args)
		local pc, cp_count = unpack(variations[args[2]])
		local info = Prices.Registered[args[1]]
		local num = math.Round((pc * info.player_bonus) + cp_count * info.cp_bonus)
		print(math.Clamp(num, info.min, info.max))
	end)
end

