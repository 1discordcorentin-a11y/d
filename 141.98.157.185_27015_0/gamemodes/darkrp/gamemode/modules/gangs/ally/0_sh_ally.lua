-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/ally/0_sh_ally.lua
Gangs.Ally = Gangs.Ally or {}

if CLIENT then
	Gangs.Ally.EventsPaused = false
	Gangs.Ally.IncomingRequests = Gangs.Ally.IncomingRequests or {}
end

function Gangs.Ally.GetAllianceChangeCost()
	local item = Gangs.Store and Gangs.Store.Items and Gangs.Store.Items["gang_ally_pact"]
	local price = item and item.price or 200
	return math.max(1, math.floor(price / 2))
end

-- RAM-only cooldown between submit / accept / break (seconds).
Gangs.Ally.ChangeCooldownSeconds = 7200

