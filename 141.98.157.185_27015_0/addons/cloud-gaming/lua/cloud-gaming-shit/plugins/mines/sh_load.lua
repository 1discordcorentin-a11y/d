-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/mines/sh_load.lua
Mines = Mines or {}

Mines.GridSizes = { 25, 36 }

Mines.MinBet = 100
Mines.MaxBet = 10000000
Mines.MinTokenBet = 1
Mines.MaxTokenBet = 10

Mines.HouseEdge = 0.9025

Mines.MineBounds = {
	[25] = { 1, 24 },
	[36] = { 1, 35 },
}

Mines.MaxPayout = 2147483647
Mines.MaxMultiplier = 50

if !isnumber(Mines.HouseEdge) or Mines.HouseEdge <= 0 or Mines.HouseEdge >= 1 then
	error("Mines.HouseEdge must be a number between 0 and 1")
end

function Mines.IsAllowedGrid(tiles)
	tiles = math.floor(tonumber(tiles) or 0)
	for _, n in ipairs(Mines.GridSizes) do
		if n == tiles then return true end
	end
	return false
end

function Mines.MineBoundsFor(tiles)
	tiles = math.floor(tonumber(tiles) or 0)
	local b = Mines.MineBounds[tiles]
	if istable(b) and #b >= 2 then
		return math.floor(tonumber(b[1]) or 1), math.floor(tonumber(b[2]) or 1)
	end
	return 1, math.max(1, tiles - 1)
end

function Mines.DefaultMineCount(tiles)
	local lo, hi = Mines.MineBoundsFor(tiles)
	return math.Clamp(math.floor(tiles * 0.12 + 0.5), lo, hi)
end

Mines.RtpBasisPoints = math.floor(Mines.HouseEdge * 10000 + 0.5)

function Mines.MultHundredths(fairNum, fairDen)
	return math.floor(Mines.RtpBasisPoints / 100 * fairNum / fairDen)
end

function Mines.MultCapHundredths(stake)
	stake = math.max(1, math.floor(tonumber(stake) or 1))
	return math.min(Mines.MaxMultiplier * 100, math.floor(Mines.MaxPayout * 100 / stake), 4294967295)
end

Cloud.IncludeSV("sv_mines.lua")
Cloud.IncludeCL("cl_mines.lua")

