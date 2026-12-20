-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/bhop_race/cl_leaderboard.lua
Cloud.BHopRace = Cloud.BHopRace or {}
local BHopRace = Cloud.BHopRace

local lb = {
	requested = false,
	featured = {},
	top10 = {}, -- raceId -> rows
	racesById = {}, -- raceId -> name
	layout = nil,
}

local BLOCK_W = 380
local COL_GAP = 18
local COL_TOP = 50
local ROW_H = 25
local HEADER_Y = COL_TOP + 20
local DATA_START_Y = HEADER_Y + 34
local TOP_SECTION_H = DATA_START_Y - COL_TOP
local BOTTOM_PAD = 14
local DIM = Color(160, 165, 175)

local function ellipsize(s, maxChars)
	s = tostring(s or "")
	maxChars = tonumber(maxChars) or 20
	if #s <= maxChars then return s end
	if maxChars <= 3 then return s:sub(1, maxChars) end
	return s:sub(1, maxChars - 3) .. "..."
end

local function resolveRowDisplayName(steam64, fallbackNick, onlineBySteam64)
	steam64 = tostring(steam64 or "")
	local liveNick = onlineBySteam64 and onlineBySteam64[steam64]
	if liveNick and liveNick ~= "" then
		return liveNick
	end
	fallbackNick = tostring(fallbackNick or "")
	if fallbackNick ~= "" then return fallbackNick end
	return steam64
end

local function refreshLeaderboardDisplayNames()
	local onlineBySteam64 = {}
	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) then
			onlineBySteam64[ply:SteamID64()] = ply:Nick()
		end
	end

	for _, rows in pairs(lb.top10 or {}) do
		for i = 1, #rows do
			local row = rows[i]
			if row then
				row.displayName = resolveRowDisplayName(row.steam64, row.nick, onlineBySteam64)
			end
		end
	end
end

local function rebuildLeaderboardLayout()
	local totalW = (BLOCK_W * 3) + (COL_GAP * 2)
	local heights = {}

	for col = 1, 3 do
		local raceId = tonumber(lb.featured[col] or 0) or 0
		local rows = (raceId > 0 and lb.top10 and lb.top10[raceId]) or {}
		local n = math.min(10, #rows)
		local lines = n > 0 and n or 1
		heights[col] = TOP_SECTION_H + lines * ROW_H + BOTTOM_PAD
	end

	local maxColH = math.max(heights[1], heights[2], heights[3])
	lb.layout = {
		totalW = totalW,
		totalH = COL_TOP + maxColH + 12,
		maxColH = maxColH,
	}
end

net.Receive("BHopRace.Leaderboard.Sync", function()
	lb.featured = {}
	lb.top10 = {}
	lb.racesById = {}
	lb.layout = nil

	for slot = 1, 3 do
		lb.featured[slot] = net.ReadUInt(32)
	end

	for slot = 1, 3 do
		local title = net.ReadString()
		local raceId = tonumber(lb.featured[slot]) or 0
		if raceId > 0 and title ~= "" then
			lb.racesById[raceId] = title
		end

		local n = net.ReadUInt(4)
		local rows = {}
		for i = 1, n do
			rows[i] = {
				steam64 = net.ReadString(),
				nick = net.ReadString(),
				time = net.ReadFloat(),
			}
		end
		if raceId > 0 then
			lb.top10[raceId] = rows
		end
	end

	refreshLeaderboardDisplayNames()
	rebuildLeaderboardLayout()
	lb.requested = true
end)

local function fmtTime(t)
	t = tonumber(t) or 0
	return string.format("%.3fs", t)
end

local function getRaceName(raceId)
	return lb.racesById and lb.racesById[raceId] or ("Race #" .. tostring(raceId))
end

local function requestIfNeeded()
	if lb.requested then return end
	net.Start("BHopRace.Leaderboard.Request")
	net.SendToServer()
	lb.requested = true
end

hook.Add("PostDrawOpaqueRenderables", "BHopRace.Leaderboard3D2D", function()
	local cfg = BHopRace.CFG or {}
	local pos = cfg.LEADERBOARD_POS
	local ang = cfg.LEADERBOARD_ANG
	if not isvector(pos) or not isangle(ang) then return end

	local distSqr = pos:DistToSqr(LocalPlayer():GetPos())
	if distSqr > (cfg.LEADERBOARD_DRAW_DIST_SQR or 250000) then return end

	requestIfNeeded()

	local layout = lb.layout
	if not layout then return end

	local totalW = layout.totalW
	local totalH = layout.totalH
	local maxColH = layout.maxColH

	cam.Start3D2D(pos, ang, 0.22)
		DankUI.DrawOutlinedRect(0, 0, totalW, totalH)
		draw.SimpleTextOutlined("BHOP Leaderboard", "DermaLarge", totalW / 2, 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)

		for col = 1, 3 do
			local x = (col - 1) * (BLOCK_W + COL_GAP)
			DankUI.DrawOutlinedRect(x, COL_TOP, BLOCK_W, maxColH)

			local raceId = tonumber(lb.featured[col] or 0) or 0
			local title = raceId > 0 and getRaceName(raceId) or ("Featured Slot " .. col)
			draw.SimpleTextOutlined(ellipsize(title, 22), "cg.font.24", x + BLOCK_W / 2, COL_TOP + 8, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)

			draw.SimpleTextOutlined("#", "cg.font.24", x + 14, HEADER_Y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
			draw.SimpleTextOutlined("Name", "cg.font.24", x + 48, HEADER_Y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
			draw.SimpleTextOutlined("Time", "cg.font.24", x + BLOCK_W - 105, HEADER_Y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)

			local rows = (raceId > 0 and lb.top10 and lb.top10[raceId]) or {}
			local n = math.min(10, #rows)
			local y = DATA_START_Y

			if n == 0 then
				local msg = raceId > 0 and "No times yet." or "Not configured."
				draw.SimpleTextOutlined(msg, "cg.font.20", x + BLOCK_W / 2, y, DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
			else
				for i = 1, n do
					local row = rows[i]
					if row then
						draw.SimpleTextOutlined(i, "cg.font.20", x + 14, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
						draw.SimpleTextOutlined(ellipsize(row.displayName or row.nick or row.steam64, 16), "cg.font.20", x + 48, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
						draw.SimpleTextOutlined(fmtTime(row.time), "cg.font.20", x + BLOCK_W - 105, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
					end
					y = y + ROW_H
				end
			end
		end
	cam.End3D2D()
end)


