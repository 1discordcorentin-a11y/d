-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/gambling/sh_load.lua
Gambling = Gambling or {}

Gambling.LockTimeout = 15

Gambling.Games = {
	{ key = "crash", name = "Crash", tagline = "Cash out before it crashes", command = "crash" },
	{ key = "jackpot", name = "Jackpot", tagline = "Winner takes the pot", command = "jackpot" },
	{ key = "coinflips", name = "Coin Flips", tagline = "50/50 versus another player", command = "coinflip" },
	{ key = "keno", name = "Keno", tagline = "Pick numbers, hit the draw", command = "keno" },
	{ key = "mines", name = "Mines", tagline = "Dodge the mines, cash out anytime", command = "mines" },
	{ key = "plinko", name = "Plinko", tagline = "Drop the ball, hit a big bin", command = "plinko" },
	{ key = "wheel", name = "Wheel", tagline = "Bet a color, spin the wheel", command = "wheel" },
}

function Gambling.GetGame(key)
	for _, game in ipairs(Gambling.Games) do
		if game.key == key then
			return game
		end
	end
end

local UINT32 = 4294967296

function Gambling.MaskSet(lo, hi, idx)
	lo = (tonumber(lo) or 0) % UINT32
	hi = (tonumber(hi) or 0) % UINT32
	idx = math.floor(tonumber(idx) or -1)
	if idx < 0 or idx > 39 then return lo, hi end
	if idx < 32 then
		return bit.bor(lo, bit.lshift(1, idx)) % UINT32, hi
	end
	return lo, bit.bor(hi, bit.lshift(1, idx - 32)) % UINT32
end

function Gambling.MaskHas(lo, hi, idx)
	idx = math.floor(tonumber(idx) or -1)
	if idx < 0 or idx > 39 then return false end
	if idx < 32 then
		return bit.band(tonumber(lo) or 0, bit.lshift(1, idx)) != 0
	end
	return bit.band(tonumber(hi) or 0, bit.lshift(1, idx - 32)) != 0
end

function Gambling.MaskCount(lo, hi)
	local n = 0
	for i = 0, 39 do
		if Gambling.MaskHas(lo, hi, i) then
			n = n + 1
		end
	end
	return n
end

function Gambling.MaskAnd(aLo, aHi, bLo, bHi)
	local lo = bit.band(tonumber(aLo) or 0, tonumber(bLo) or 0) % UINT32
	local hi = bit.band(tonumber(aHi) or 0, tonumber(bHi) or 0) % UINT32
	return lo, hi
end

function Gambling.MaskStrip(lo, hi, poolSize)
	lo = (tonumber(lo) or 0) % UINT32
	hi = (tonumber(hi) or 0) % UINT32
	poolSize = math.floor(tonumber(poolSize) or 0)
	if poolSize <= 0 then return 0, 0 end
	if poolSize >= 32 then
		return lo, hi % (2 ^ (math.min(poolSize, 40) - 32))
	end
	return lo % (2 ^ poolSize), 0
end

function Gambling.Payout(stake, multHundredths)
	stake = math.floor(tonumber(stake) or 0)
	multHundredths = math.floor(tonumber(multHundredths) or 0)
	if stake <= 0 or multHundredths <= 0 then return 0 end
	return math.floor(stake * multHundredths / 100)
end

Cloud.IncludeSV("sv_currency.lua")
Cloud.IncludeSV("sv_data.lua")
Cloud.IncludeSV("sv_menu.lua")
Cloud.IncludeCL("cl_gambling.lua")

