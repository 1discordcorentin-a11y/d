-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/wheel/sh_load.lua
Wheel = Wheel or {}

Wheel.MinBet = 100
Wheel.MaxBet = 10000000
Wheel.MinTokenBet = 1
Wheel.MaxTokenBet = 10

Wheel.SpinDuration = 3.6
Wheel.SpinEasePower = 4
Wheel.SpinMinFullTurns = 5
Wheel.SpinWaitTimeout = Gambling.LockTimeout + 1

Wheel.RiskNames = { "Low", "Medium", "High", "Risky", "OG" }

local function segmentsFromCounts(counts)
	local t = {}
	for _, row in ipairs(counts) do
		for _ = 1, row[2] do
			t[#t + 1] = row[1]
		end
	end
	return t
end

Wheel.SegmentsByRisk = {
	segmentsFromCounts({
		{ 119, 13 },
		{ 129, 5 },
		{ 150, 2 },
		{ 216, 1 },
		{ 0, 9 },
	}),
	segmentsFromCounts({
		{ 408, 1 },
		{ 225, 2 },
		{ 153, 3 },
		{ 122, 4 },
		{ 0, 10 },
	}),
	segmentsFromCounts({
		{ 159, 3 },
		{ 212, 3 },
		{ 319, 3 },
		{ 637, 1 },
		{ 0, 20 },
	}),
	segmentsFromCounts({
		{ 1062, 1 },
		{ 318, 1 },
		{ 425, 1 },
		{ 0, 17 },
	}),
	segmentsFromCounts({
		{ 301, 6 },
		{ 301, 6 },
		{ 1805, 1 },
		{ 1805, 1 },
		{ 0, 6 },
	}),
}

function Wheel.GetSegments(riskIdx)
	riskIdx = math.floor(tonumber(riskIdx) or 0)
	return Wheel.SegmentsByRisk[riskIdx + 1] or Wheel.SegmentsByRisk[1]
end

function Wheel.NumRisks()
	return #Wheel.SegmentsByRisk
end

function Wheel.RequiresColorBet(riskIdx)
	return math.floor(tonumber(riskIdx) or 0) == 4
end

function Wheel.SegmentMatchesBet(segIdx, multHundredths, betIdx)
	if math.floor(tonumber(multHundredths) or 0) <= 0 then
		return false
	end
	segIdx = math.floor(tonumber(segIdx) or 1)
	betIdx = math.floor(tonumber(betIdx) or 0)
	if betIdx == 0 then
		return segIdx >= 1 and segIdx <= 6
	end
	if betIdx == 1 then
		return segIdx >= 7 and segIdx <= 12
	end
	if betIdx == 2 then
		return segIdx == 13
	end
	if betIdx == 3 then
		return segIdx == 14
	end
	return false
end

function Wheel.GetBetLabel(betIdx)
	local names = { "RED", "BLACK", "BLUE", "GREEN" }
	return names[math.floor(tonumber(betIdx) or 0) + 1] or "?"
end

function Wheel.FormatMult(multHundredths)
	local h = math.floor(tonumber(multHundredths) or 0)
	return string.format("%d.%02d", math.floor(h / 100), h % 100)
end

function Wheel.GetLegendMultipliers(riskIdx)
	riskIdx = math.floor(tonumber(riskIdx) or 0)
	if riskIdx == 4 then
		return { 301, 1805, 0 }
	end
	if riskIdx == 0 then
		return { 119, 129, 150, 216, 0 }
	end
	if riskIdx == 1 then
		return { 122, 153, 225, 408, 0 }
	end
	if riskIdx == 2 then
		return { 159, 212, 319, 637, 0 }
	end
	return { 1062, 425, 318, 0 }
end

Cloud.IncludeSV("sv_wheel.lua")
Cloud.IncludeCL("cl_wheel.lua")

