-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/keno/sh_load.lua
Keno = Keno or {}

Keno.PoolSize = 40
Keno.DrawSize = 10
Keno.MinPicks = 1
Keno.MaxPicks = 10

Keno.MinBet = 100
Keno.MaxBet = 250000
Keno.MinTokenBet = 1
Keno.MaxTokenBet = 10

Keno.PayoutMultiplier = 1.0

Keno.RevealStepSeconds = 0.12
Keno.RevealHoldSeconds = 0.6


Keno.RiskNames = { "Classic", "Low", "Medium", "High" }

Keno.Payouts = {
	{
		[1]  = { 0.64, 1.69 },
		[2]  = { 0, 1.83, 3.46 },
		[3]  = { 0, 1, 1.26, 23.78 },
		[4]  = { 0, 0, 2.22, 7.95, 50 },
		[5]  = { 0, 0, 1.52, 4.24, 13.13, 50 },
		[6]  = { 0, 0, 1.17, 2.12, 6.59, 50, 50 },
		[7]  = { 0, 0, 1.07, 1.56, 3.41, 14.63, 50, 50 },
		[8]  = { 0, 0, 1, 1.37, 1.83, 5.03, 35.67, 50, 50 },
		[9]  = { 0, 0, 1, 1.18, 1.55, 2.29, 6.85, 45.68, 50, 50 },
		[10] = { 0, 0, 0.96, 1.1, 1.25, 1.72, 3.35, 12.44, 47.87, 50, 50 },
	},
	{
		[1]  = { 0.64, 1.69 },
		[2]  = { 0, 1.83, 3.46 },
		[3]  = { 0, 1.01, 1.16, 24.69 },
		[4]  = { 0, 0, 1.82, 10.1, 50 },
		[5]  = { 0, 0, 1.47, 4.2, 14.7, 50 },
		[6]  = { 0, 0, 1.17, 2.12, 6.59, 50, 50 },
		[7]  = { 0, 0, 1.07, 1.56, 3.41, 14.63, 50, 50 },
		[8]  = { 0, 0, 1, 1.37, 1.83, 5.03, 35.67, 50, 50 },
		[9]  = { 0, 0, 1, 1.18, 1.55, 2.29, 6.85, 45.68, 50, 50 },
		[10] = { 0, 0, 0.96, 1.1, 1.25, 1.72, 3.35, 12.44, 47.87, 50, 50 },
	},
	{
		[1]  = { 0.37, 2.5 },
		[2]  = { 0, 1.65, 4.66 },
		[3]  = { 0, 0, 2.55, 45.61 },
		[4]  = { 0, 0, 0, 19.99, 50 },
		[5]  = { 0, 0, 0, 5.1, 50, 50 },
		[6]  = { 0, 0, 0, 0, 33.67, 50, 50 },
		[7]  = { 0, 0, 0, 0, 12.93, 50, 50, 50 },
		[8]  = { 0, 0, 0, 0, 6.18, 28.44, 50, 50, 50 },
		[9]  = { 0, 0, 0, 0, 4.12, 11.33, 50, 50, 50, 50 },
		[10] = { 0, 0, 0, 0, 3.24, 7.41, 12.04, 50, 50, 50, 50 },
	},
	{
		[1]  = { 0, 3.61 },
		[2]  = { 0, 0, 15.64 },
		[3]  = { 0, 0, 2.16, 50 },
		[4]  = { 0, 0, 0, 19.99, 50 },
		[5]  = { 0, 0, 0, 5.1, 50, 50 },
		[6]  = { 0, 0, 0, 0, 33.67, 50, 50 },
		[7]  = { 0, 0, 0, 0, 12.93, 50, 50, 50 },
		[8]  = { 0, 0, 0, 0, 6.18, 28.44, 50, 50, 50 },
		[9]  = { 0, 0, 0, 0, 4.12, 11.33, 50, 50, 50, 50 },
		[10] = { 0, 0, 0, 0, 0, 16.03, 28.49, 50, 50, 50, 50 },
	},
}

local function BuildPayoutHundredths()
	if !istable(Keno.Payouts) or #Keno.Payouts < 1 then
		error("Keno: Payouts must be a non-empty list")
	end
	local out = {}
	for ri, riskTbl in ipairs(Keno.Payouts) do
		if !istable(riskTbl) then
			error("Keno: Payouts[" .. ri .. "] must be a table")
		end
		local riskOut = {}
		for picks = Keno.MinPicks, Keno.MaxPicks do
			local row = riskTbl[picks]
			if !istable(row) or #row != picks + 1 then
				error("Keno: Payouts[" .. ri .. "][" .. picks .. "] must have " .. (picks + 1) .. " entries")
			end
			local rowOut = {}
			for i = 1, picks + 1 do
				local v = tonumber(row[i])
				if !v or v < 0 then
					error("Keno: Payouts[" .. ri .. "][" .. picks .. "][" .. i .. "] must be a number >= 0")
				end
				rowOut[i] = math.floor(v * Keno.PayoutMultiplier * 100 + 0.5)
			end
			riskOut[picks] = rowOut
		end
		out[ri] = riskOut
	end
	return out
end

Keno.PayoutHundredths = BuildPayoutHundredths()

function Keno.NumRisks()
	return #Keno.Payouts
end

function Keno.IsAllowedRisk(riskIdx)
	riskIdx = math.floor(tonumber(riskIdx) or -1)
	return riskIdx >= 0 and riskIdx < Keno.NumRisks()
end

function Keno.IsAllowedPickCount(picks)
	picks = math.floor(tonumber(picks) or 0)
	return picks >= Keno.MinPicks and picks <= Keno.MaxPicks
end

function Keno.GetPayoutHundredths(riskIdx, picks, hits)
	riskIdx = math.floor(tonumber(riskIdx) or 0)
	picks = math.floor(tonumber(picks) or 0)
	hits = math.floor(tonumber(hits) or 0)
	local riskTbl = Keno.PayoutHundredths[riskIdx + 1]
	if !riskTbl then return 0 end
	local row = riskTbl[picks]
	if !row then return 0 end
	if hits < 0 or hits > picks then return 0 end
	return row[hits + 1] or 0
end

function Keno.MaxHundredthsForPicks(riskIdx, picks)
	riskIdx = math.floor(tonumber(riskIdx) or 0)
	picks = math.floor(tonumber(picks) or 0)
	local riskTbl = Keno.PayoutHundredths[riskIdx + 1]
	if !riskTbl then return 0 end
	local row = riskTbl[picks]
	if !row then return 0 end
	local best = 0
	for _, v in ipairs(row) do
		if v > best then best = v end
	end
	return best
end

function Keno.EstimatedRevealAnimSeconds()
	return Keno.DrawSize * Keno.RevealStepSeconds + Keno.RevealHoldSeconds + 0.4
end

Cloud.IncludeSV("sv_keno.lua")
Cloud.IncludeCL("cl_keno.lua")

