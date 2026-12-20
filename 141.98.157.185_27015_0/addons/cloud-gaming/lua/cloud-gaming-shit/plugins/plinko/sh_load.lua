-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/plinko/sh_load.lua
Plinko = Plinko or {}

Plinko.Rows = 16
Plinko.AnimStepSeconds = 0.28
Plinko.DropCooldown = 0.5

Plinko.MinBet = 100
Plinko.MaxBet = 1000000

Plinko.TokensEnabled = true
Plinko.MinTokenBet = 1
Plinko.MaxTokenBet = 10

Plinko.PayoutScaleHundredths = 100

Plinko.RiskNames = { "LOW", "MEDIUM", "HIGH" }

local RiskMultipliers = {
	{ 14.59, 8.2, 1.82, 1.28, 1.28, 1.09, 1, 1, 0.6, 1, 1, 1.09, 1.28, 1.28, 1.82, 8.2, 14.59 },
	{ 50, 37.38, 9.12, 4.56, 2.74, 1.37, 0.95, 0.55, 0.35, 0.55, 0.95, 1.37, 2.74, 4.56, 9.12, 37.38, 50 },
	{ 50, 50, 23.71, 8.21, 3.65, 2, 0.3, 0.3, 0.3, 0.3, 0.3, 2, 3.65, 8.21, 23.71, 50, 50 },
}

if #RiskMultipliers != #Plinko.RiskNames then
	error("[Plinko] RiskMultipliers must define exactly " .. #Plinko.RiskNames .. " risk tables.")
end

Plinko.PayoutHundredths = {}
for ri, raw in ipairs(RiskMultipliers) do
	if !istable(raw) or #raw != Plinko.Rows + 1 then
		error("[Plinko] RiskMultipliers[" .. ri .. "] must have " .. (Plinko.Rows + 1) .. " entries (Rows + 1).")
	end
	local baked = {}
	for bi, m in ipairs(raw) do
		local h = math.floor((tonumber(m) or 0) * Plinko.PayoutScaleHundredths + 0.5)
		if h <= 0 then
			error("[Plinko] RiskMultipliers[" .. ri .. "][" .. bi .. "] bakes to a non-positive multiplier.")
		end
		baked[bi] = h
	end
	Plinko.PayoutHundredths[ri] = baked
end

function Plinko.DropAnimSeconds()
	return (Plinko.Rows + 0.9) * Plinko.AnimStepSeconds + 0.5
end

Cloud.IncludeSV("sv_plinko.lua")
Cloud.IncludeCL("cl_plinko.lua")

