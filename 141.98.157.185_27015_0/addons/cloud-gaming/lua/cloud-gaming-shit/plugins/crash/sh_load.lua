-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/crash/sh_load.lua
Crash = Crash or {}

Crash.BettingSeconds = 12
Crash.CooldownSeconds = 4
Crash.MaxMultiplier = 50
Crash.GrowthPerSecond = 0.35
Crash.HouseEdgeFactor = 0.95
Crash.HouseEdgeChance = 20

Crash.Modes = {}

function Crash.RegisterMode(minBet, maxBet, currencyTake, currencyCheck, formatMoney, displayName, currencyKey)
	local modeId = table.insert(Crash.Modes, {
		min = minBet,
		max = maxBet,
		currency_take = currencyTake,
		currency_check = currencyCheck,
		format = formatMoney,
		name = displayName,
		currency = currencyKey,
	})
	if SERVER then
		Crash.ResetMode(modeId)
	end
	return modeId
end

function Crash.FormatTokens(amount)
	local n = math.floor(tonumber(amount) or 0)
	return n .. (n == 1 and " token" or " tokens")
end

function Crash.FormatMoney(modeId, amount)
	local mode = Crash.Modes[modeId]
	if !mode then return tostring(amount) end
	if mode.currency == "TKN" then
		return Crash.FormatTokens(amount)
	end
	if mode.format then
		return mode.format(amount)
	end
	return tostring(amount)
end

-- Tokens and RP cash are whole numbers; fractional winnings are rounded down.
function Crash.ComputePayout(modeId, betAmount, multiplier)
	return math.max(0, math.floor(betAmount * multiplier))
end

function Crash.GenerateCrashPoint()
	if math.random(1, Crash.HouseEdgeChance) == 1 then
		return 1
	end
	local roll = math.random()
	local point = math.floor((Crash.HouseEdgeFactor / (1 - roll)) * 100) / 100
	return math.Clamp(point, 1, Crash.MaxMultiplier)
end

function Crash.SimulateRounds(roundCount, betAmount, cashoutTarget, modeId)
	modeId = modeId or 1
	roundCount = math.max(1, math.floor(tonumber(roundCount) or 1000))
	betAmount = math.max(1, math.floor(tonumber(betAmount) or 1000000))
	cashoutTarget = math.max(1.01, tonumber(cashoutTarget) or 2)

	local totalWagered = 0
	local totalReturned = 0
	local wins = 0

	for _ = 1, roundCount do
		totalWagered = totalWagered + betAmount
		if Crash.GenerateCrashPoint() >= cashoutTarget then
			totalReturned = totalReturned + Crash.ComputePayout(modeId, betAmount, cashoutTarget)
			wins = wins + 1
		end
	end

	return {
		rounds = roundCount,
		bet = betAmount,
		cashout = cashoutTarget,
		wagered = totalWagered,
		returned = totalReturned,
		profit = totalReturned - totalWagered,
		wins = wins,
		losses = roundCount - wins,
	}
end

Cloud.IncludeSV("sv_crash.lua")
Cloud.IncludeSV("sv_currency.lua")
Cloud.IncludeSV("sv_data.lua")
Cloud.IncludeCL("cl_crash.lua")

