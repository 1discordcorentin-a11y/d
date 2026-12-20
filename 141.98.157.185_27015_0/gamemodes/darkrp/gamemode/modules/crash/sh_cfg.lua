-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/crash/sh_cfg.lua
local function canAfford(ply, amount)
	return ply:canAfford(amount)
end

local function addMoney(ply, amount, onComplete)
	ply:addMoney(amount)
	if onComplete then onComplete() end
end

Crash.RegisterMode(1000, 10000000, addMoney, canAfford, DarkRP.formatMoney, "RPCash", "rpcash")

