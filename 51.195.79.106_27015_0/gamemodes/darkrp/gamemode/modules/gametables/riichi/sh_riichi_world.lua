-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/riichi/sh_riichi_world.lua
RiichiWorld = {
	tableModel = "models/nxrp/mahjong/table.mdl",
	tileModel = "models/nxrp/mahjong/tile.mdl",
	tableTop = 32,
	tableHalf = 44,
	seatRadius = 64,
	tileMins = Vector(-1, -.5, 0),
	tileMaxs = Vector(1, .5, 2.8317714),
}

local tileHeight = RiichiWorld.tileMaxs.z
local tileWidth = RiichiWorld.tileMaxs.x - RiichiWorld.tileMins.x
local discardGap = .1
local riverLeft = -(tileWidth * 6 + discardGap * 5) / 2
local rotations = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}}

local function publicTile(tile, redTiles)
	if RiichiRules.tileType(tile) and (tile <= 34 or redTiles) then return tile end
end

function RiichiWorld.build(snapshot, localSeat)
	local poses = {}
	local redTiles = snapshot.rulesVersion == 2
	local model = RiichiWorld.tileModel
	local totalHandCount = 0
	local revealed = snapshot.phase == "result" or snapshot.phase == "finished"
	local ownSeat = localSeat and localSeat >= 1 and localSeat <= 4
		and localSeat % 1 == 0 and localSeat == snapshot.seat and localSeat or 0
	local spectatorHands = snapshot.spectatorHands == true and snapshot.seat == 0 and localSeat == 0

	-- x/y are tile centers, not model origins. Source roll -90 puts local -Y face up.
	local function add(kind, seat, index, tile, hidden, x, y, z, flat, sideways, clickable, suffix)
		local yaw = sideways and 90 or 0
		local roll = flat and (hidden and 90 or -90) or 0

		if flat then
			local direction = hidden and -1 or 1
			if sideways then x = x + direction * tileHeight / 2 else y = y - direction * tileHeight / 2 end
		end

		local rotation = rotations[seat]
		tile = not hidden and publicTile(tile, redTiles) or nil
		table.insert(poses, {
			key = (kind == "indicator" and "wall" or kind) .. ":" .. seat .. ":" .. index .. (suffix or ""),
			kind = kind, seat = seat, index = index, tile = tile,
			model = model, hidden = tile == nil, bodygroup = tile and RiichiRules.tileBodygroup(tile) or 34,
			pos = Vector(x * rotation[1] - y * rotation[2], x * rotation[2] + y * rotation[1], z),
			ang = Angle(0, (seat - 1) * 90 + yaw, roll),
			clickable = clickable == true and tile ~= nil,
		})
	end

	for seat = 1, 4 do
		local pl = (snapshot.players or {})[seat] or {}
		local melds = pl.melds or {}
		local hand, isRevealed

		if revealed then
			hand = pl.revealedHand
			isRevealed = hand ~= nil
		end

		if not hand and seat == ownSeat then hand = snapshot.hand end
		local spectatorHand = spectatorHands and pl.spectatorHand
		if not hand and spectatorHand then hand = spectatorHand end
		local flatHand = isRevealed or spectatorHands and spectatorHand ~= nil

		local handCount = math.max(0, math.min(14, math.floor(hand and #hand or pl.handCount or 0)))
		totalHandCount = totalHandCount + handCount
		local drawnIndex

		local drawnTile = spectatorHand and pl.spectatorDrawnTile or seat == ownSeat and snapshot.drawnTile
		if hand and not isRevealed and drawnTile then
			for index = handCount, 1, -1 do
				if hand[index] == drawnTile then
					drawnIndex = index
					break
				end
			end
		end

		-- Public counts identify a drawn proxy without reading an opponent's tiles.
		if (not hand or spectatorHand) and not revealed and not drawnIndex and handCount % 3 == 2 then drawnIndex = handCount end

		local concealedCount = handCount - (drawnIndex and 1 or 0)
		local handWidth = concealedCount * tileWidth + math.max(0, concealedCount - 1) * .15
		-- Actor keys follow rendered slots, not sorted source indices shifted by a draw.
		local handIndex = 0
		for index = 1, handCount do
			if index ~= drawnIndex then
				handIndex = handIndex + 1
				local x = (handIndex - (concealedCount + 1) / 2) * (tileWidth + .15)
				add("hand", seat, handIndex, hand and hand[index], not hand, x, -37,
					RiichiWorld.tableTop + (flatHand and .5 or 0), flatHand, false, seat == ownSeat and not revealed)
			end
		end

		if drawnIndex then
			add("hand", seat, handCount, hand and hand[drawnIndex], not hand,
				handWidth / 2 + .75 + tileWidth / 2, -37, RiichiWorld.tableTop + (flatHand and .5 or 0),
				flatHand, false, seat == ownSeat and not revealed)
		end

		local row, width = {}, 0
		local function rowTile(entry, gap)
			if #row > 0 then width = width + (gap or .15) end
			entry.center = width + entry.width / 2
			width = width + entry.width
			table.insert(row, entry)
		end

		local meldRight, meldY = 38, -37
		for meldIndex = 1, math.min(#melds, 4) do
			row, width = {}, 0
			local meld = melds[meldIndex]
			local closed = meld.kind == "kan" and not meld.open
			local added = meld.kind == "kan" and meld.added == true and not closed
			local count = meld.kind == "kan" and 4 or 3
			local flatCount = added and 3 or count
			local relative = ((meld.from or seat) - seat) % 4
			local calledIndex = relative == 1 and flatCount or relative == 2 and 2 or 1
			local calledEntry
			local tileOrder = {}
			for tileIndex = 1, flatCount do tileOrder[tileIndex] = (meld.tiles or {})[tileIndex] end

			if meld.calledTile then
				for tileIndex, tile in ipairs(tileOrder) do
					if tile == meld.calledTile then
						table.remove(tileOrder, tileIndex)
						table.insert(tileOrder, calledIndex, tile)
						break
					end
				end
			end
			if closed then
				for tileIndex, tile in ipairs(tileOrder) do
					if RiichiRules.isRed(tile) and (tileIndex == 1 or tileIndex == 4) then
						tileOrder[2], tileOrder[tileIndex] = tile, tileOrder[2]
						break
					end
				end
			end

			for tileIndex = 1, flatCount do
				local sideways = not closed and tileIndex == calledIndex
				local entry = {
					kind = "meld", index = meldIndex, suffix = ":" .. tileIndex,
					tile = tileOrder[tileIndex], hidden = closed and (tileIndex == 1 or tileIndex == 4),
					flat = true, sideways = sideways, width = sideways and tileHeight or 2,
				}
				rowTile(entry, tileIndex == 1 and .65 or .15)
				if sideways then calledEntry = entry end
			end

			if added then
				calledEntry.stacked = (meld.tiles or {})[4]
				calledEntry.hasStack = true
			end

			-- Keep calls in the right-side strip, away from adjacent seats' corners.
			if meldRight - width < 18 then
				meldRight, meldY = 38, meldY + 3.4
			end

			for _, entry in ipairs(row) do
				local x = meldRight - width + entry.center
				local z = RiichiWorld.tableTop + .5
				add(entry.kind, seat, entry.index, entry.tile, entry.hidden, x, meldY, z,
					entry.flat, entry.sideways, entry.clickable, entry.suffix)

				if entry.hasStack then
					add("meld", seat, entry.index, entry.stacked, false, x, meldY, z + 1, true, true, false, ":4")
				end
			end
			meldRight = meldRight - width - .65
		end

		local visibleIndex, riverX = 0, riverLeft
		for index, discard in ipairs(pl.discards or {}) do
			if not discard.called and visibleIndex < 36 then
				if visibleIndex % 6 == 0 then riverX = riverLeft end
				local width = discard.riichi and tileHeight or tileWidth
				local riverRow = math.floor(visibleIndex / 6)
				add("discard", seat, index, discard.tile, false, riverX + width / 2,
					-10.5 - riverRow * (tileHeight + discardGap), RiichiWorld.tableTop + .5, true, discard.riichi, false)
				riverX = riverX + width + discardGap
				visibleIndex = visibleIndex + 1
			end
		end
	end

	-- Live slots drain top first; dead odd slots remain upper tiles for dora 5/7/9/11/13.
	local waiting = snapshot.phase == "waiting" or totalHandCount == 0
	local liveCount = waiting and 122 or math.max(0, math.min(122, math.floor(snapshot.wallCount or 0)))
	for slot = 1, 136 do
		if slot <= liveCount or slot >= 123 then
			local seat = math.floor((slot - 1) / 34) + 1
			local column = math.floor(((slot - 1) % 34) / 2)
			local layer = slot >= 123 and slot % 2 or 1 - slot % 2
			local indicatorIndex = slot >= 127 and slot % 2 == 1 and (slot - 125) / 2 or nil
			local tile = not waiting and indicatorIndex and (snapshot.doraIndicators or {})[indicatorIndex] or nil
			tile = publicTile(tile, redTiles)
			add(tile and "indicator" or "wall", seat, slot, tile, not tile, (column - 8) * 2.1,
				-30, RiichiWorld.tableTop + .5 + layer, true, false, false)
		end
	end

	local doraCounts = {}
	for _, pose in ipairs(poses) do
		if pose.kind == "indicator" then
			local tile = RiichiRules.indicatorDora(pose.tile)
			doraCounts[tile] = (doraCounts[tile] or 0) + 1
		end
	end
	for _, pose in ipairs(poses) do
		local tile = RiichiRules.tileType(pose.tile)
		pose.dora = tile and ((doraCounts[tile] or 0) + (RiichiRules.isRed(pose.tile) and 1 or 0)) or 0
	end

	return poses
end

