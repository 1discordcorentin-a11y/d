-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/jackpot/sh_cfg.lua
local function canAfford(ply, amount)
	return ply:canAfford(amount)
end

local function addMoney(ply, amount, cback)
	ply:addMoney(amount)
	cback()
end

Jackpot.RegisterPot(25000, nil, addMoney, canAfford, DarkRP.formatMoney, "No Limit", "rpcash")
Jackpot.RegisterPot(25000, 1000000, addMoney, canAfford, DarkRP.formatMoney, "£1M limit", "rpcash")
Jackpot.RegisterPot(10000, 100000, addMoney, canAfford, DarkRP.formatMoney, "£100K Limit", "rpcash")
