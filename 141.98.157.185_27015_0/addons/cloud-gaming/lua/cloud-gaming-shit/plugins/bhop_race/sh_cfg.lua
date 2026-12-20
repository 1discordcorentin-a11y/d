-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/bhop_race/sh_cfg.lua
Cloud.BHopRace = Cloud.BHopRace or {}

Cloud.BHopRace.CFG = {
	-- Volume matches client render.DrawBox: local mins (-R,-R,0), maxs (R,R,H), rotated by checkpoint ang, origin at cp.pos.
	CHECKPOINT_RADIUS = 96,
	CHECKPOINT_HEIGHT = 128,
	MAX_CHECKPOINTS = 128,
	ADMIN_COMMAND_COOLDOWN = 1.0,
	RUN_EXPIRE_SECONDS = 180,
	-- Wallet cost to start a run (bhop_race_run / menu). Admin bhop_race_start is free.
	ENTRY_FEE = 5000,

	LEADERBOARD_POS = Vector(351.968750, -1509.441284, -49.291336),
	LEADERBOARD_ANG = Angle(0, -90, 90),
	LEADERBOARD_DRAW_DIST_SQR = 250000, -- ~500 units

	-- Checkpoint 1 while it is the next target: hue drifts through the spectrum (starts near yellow).
	CHECKPOINT_RAINBOW_HUE_OFFSET = 55,
	CHECKPOINT_RAINBOW_HUE_PER_SEC = 22,
}

local function bhopCheckpointAng(cp)
	if cp and cp.ang and isangle(cp.ang) then
		return Angle(cp.ang.p, cp.ang.y, cp.ang.r)
	end
	return Angle(0, 0, 0)
end

local function normalizeWorldAabb(pMin, pMax)
	if not isvector(pMin) or not isvector(pMax) then return nil, nil end
	return Vector(
		math.min(pMin.x, pMax.x),
		math.min(pMin.y, pMax.y),
		math.min(pMin.z, pMax.z)
	), Vector(
		math.max(pMin.x, pMax.x),
		math.max(pMin.y, pMax.y),
		math.max(pMin.z, pMax.z)
	)
end

-- World offset from checkpoint origin into DrawBox local axes (Forward, Right, Up).
local function worldOffsetToCheckpointLocal(d, ang)
	local f = ang:Forward()
	local r = ang:Right()
	local u = ang:Up()
	return d:Dot(f), d:Dot(r), d:Dot(u)
end

local function intervalOverlap(a0, a1, b0, b1)
	return a0 <= b1 and a1 >= b0
end

-- Same OBB as render.DrawBox(pos, cpAng, mins, maxs): player world AABB vs local box [-R,R]^2 x [0,H].
function Cloud.BHopRace.PlayerIntersectsCheckpointVolume(ply, cp, cfg)
	if not IsValid(ply) or not ply:IsPlayer() or not cp or not isvector(cp.pos) then return false end
	cfg = cfg or Cloud.BHopRace.CFG
	local rad = tonumber(cfg.CHECKPOINT_RADIUS) or 96
	local h = tonumber(cfg.CHECKPOINT_HEIGHT) or 128

	local pos = cp.pos
	local ang = bhopCheckpointAng(cp)

	local pMin, pMax
	if ply.WorldSpaceAABB then
		pMin, pMax = ply:WorldSpaceAABB()
	end
	if not isvector(pMin) or not isvector(pMax) then
		local pp = ply:GetPos()
		local hm, hx = ply:GetHull()
		if not isvector(hm) or not isvector(hx) then return false end
		pMin = pp + hm
		pMax = pp + hx
	end

	pMin, pMax = normalizeWorldAabb(pMin, pMax)
	if not pMin then return false end

	local lpMinX, lpMinY, lpMinZ = math.huge, math.huge, math.huge
	local lpMaxX, lpMaxY, lpMaxZ = -math.huge, -math.huge, -math.huge
	for _, wx in ipairs({pMin.x, pMax.x}) do
		for _, wy in ipairs({pMin.y, pMax.y}) do
			for _, wz in ipairs({pMin.z, pMax.z}) do
				local lx, ly, lz = worldOffsetToCheckpointLocal(Vector(wx, wy, wz) - pos, ang)
				lpMinX = math.min(lpMinX, lx)
				lpMaxX = math.max(lpMaxX, lx)
				lpMinY = math.min(lpMinY, ly)
				lpMaxY = math.max(lpMaxY, ly)
				lpMinZ = math.min(lpMinZ, lz)
				lpMaxZ = math.max(lpMaxZ, lz)
			end
		end
	end

	return intervalOverlap(lpMinX, lpMaxX, -rad, rad)
		and intervalOverlap(lpMinY, lpMaxY, -rad, rad)
		and intervalOverlap(lpMinZ, lpMaxZ, 0, h)
end


