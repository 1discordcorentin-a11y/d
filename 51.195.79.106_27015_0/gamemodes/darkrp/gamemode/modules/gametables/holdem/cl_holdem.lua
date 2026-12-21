-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/holdem/cl_holdem.lua
local chipPath = "models/nxrp/cards/chip.mdl"
local tableTop = 32.65
local ivory = Color(237, 241, 247)
local ink = Color(25, 32, 38)
local deckPos = Vector(-21, 0, tableTop + .2)

surface.CreateFont("HoldemTable", {font = "Roboto", size = 27, weight = 500, extended = true})

function GameHoldem:initializeClient()
	BaseCardGame.methods.initializeClient(self)
	self.snapshot = {phase = "waiting", players = {}, board = {}, handID = 0, actor = 0, pot = 0}
	self.phase = "waiting"
	self.legalActions, self.chipFlights = {}, {}
	self.chipModel = ClientsideModel(chipPath, RENDERGROUP_OTHER)
	if IsValid(self.chipModel) then self.chipModel:SetNoDraw(true) end
end

function GameHoldem:RPC_State()
	local state = net.ReadTable()
	self.pendingDeal = self.pendingDeal or self.hasState and state.handID ~= self.snapshot.handID and state.phase ~= "waiting"
	if not self.worldDirty then self.animateChanges = self.hasState == true end
	self.hasState = true
	if self.pendingDeal then
		self.resetVisuals = false
		self.animateChanges = true
	end
	self.snapshot, self.phase, self.worldDirty = state, state.phase, true
end

function GameHoldem:RPC_YourCards()
	local seat, vehicle = net.ReadUInt(8), net.ReadEntity()
	local packet = net.ReadTable()
	if self.handVehicle ~= vehicle and not self.pendingDeal then self.resetVisuals = true end
	self.myPlayer, self.handVehicle = seat, seat > 0 and vehicle or nil
	self.myCards, self.legalActions = packet.cards or {}, packet.actions or {}
	self.worldDirty = true
end

function GameHoldem:RPC_Check()
	self:queueCardSound("check", 0)
end

function GameHoldem:seatPosition(seat, x, y, z)
	local pos = Vector(x, y, z)
	pos:Rotate(Angle(0, (seat - 1) * 60, 0))
	return pos
end

function GameHoldem:seatName(seat)
	local record = self.snapshot.players[seat] or {}
	if record.bot then return DarkRP.getPhrase("holdem_bot", seat) end
	return record.name and record.name ~= "" and record.name or DarkRP.getPhrase("holdem_empty")
end

function GameHoldem:rebuildWorld(animate)
	local state, now = self.snapshot, SysTime()
	local previous = self.visualSnapshot
	local fresh = previous and previous.handID ~= state.handID
	local oldByKey, nextByKey, poses, ghosts = {}, {}, {}, {}
	for _, pose in ipairs(self.poses) do oldByKey[pose.key] = pose end
	if not animate or fresh then self:clearCardSounds() end
	local dealt, revealed = 0, 0
	local function add(pose)
		pose.width, pose.height = 4.2 * (pose.scale or 1), 5.88 * (pose.scale or 1)
		local old = not fresh and oldByKey[pose.key]
		if animate and pose.zone ~= "deck" then
			local from, delay, arc = old, 0, 0
			if not from then
				from = {pos = deckPos, ang = Angle(0, 0, 180), card = 0}
				if pose.zone == "hole" then
					dealt = dealt + 1
					delay = (fresh and .3 or 0) + (dealt - 1) * .055
					self:queueCardSound("deal", delay)
				else
					revealed = revealed + 1
					delay = (revealed - 1) * .12
					self:queueCardSound("play", delay + .25)
				end
				arc = 3
			elseif from.card ~= pose.card then
				self:queueCardSound("play", .2)
			end

			if from.pos == pose.pos and from.ang == pose.ang and from.card == pose.card then
				pose.motion = from.motion
			else
				local pos, ang, card = self:cardLocalTransform(from, now)
				pose.motion = {pos = pos, ang = ang, card = card, start = now + delay, duration = .4, arc = arc}
			end
		end

		pose.lift = old and old.lift or 0
		table.insert(poses, pose)
		nextByKey[pose.key] = pose
	end

	local dealtSeats = 0
	for _, record in ipairs(state.players) do
		if record.inHand or record.dealt then dealtSeats = dealtSeats + 1 end
	end
	local boardCount = #(state.board or {})
	local burned = boardCount >= 3 and boardCount - 2 or 0
	local remaining = math.max(0, 52 - dealtSeats * 2 - boardCount - burned)
	for index = 1, math.min(26, remaining) do
		add({key = "deck:" .. index, zone = "deck", card = 0,
			pos = deckPos + Vector(0, 0, index * remaining / math.max(1, math.min(26, remaining)) * .021), ang = Angle(0, 0, 180)})
	end
	for index, card in ipairs(state.board or {}) do
		add({key = "board:" .. index, zone = "board", card = card,
			pos = Vector((index - 3) * 4.8, 0, tableTop), ang = Angle()})
	end
	for seat = 1, 6 do
		local record = state.players[seat] or {}
		if (record.inHand or record.dealt) and not record.folded then
			for index = 1, 2 do
				local shown = record.cards and record.cards[index]
				local mine = self:ownsHand() and self.myPlayer == seat
				local card = shown or mine and self.myCards[index] or 0
				add({key = "hole:" .. seat .. ":" .. index, zone = "hole", card = card, owner = seat,
					private = mine and not shown, hand = mine and index or nil, scale = .72,
					pos = self:seatPosition(seat, (index - 1.5) * 3.25, -22.5, tableTop + (shown and .025 or 2.2)),
					ang = Angle(0, (seat - 1) * 60, shown and 0 or 55)})
			end
		end
	end

	if animate then
		local collected = false
		for _, old in ipairs(self.poses) do
			if old.zone ~= "deck" and (fresh or not nextByKey[old.key]) then
				local pos, ang, card = self:cardLocalTransform(old, now)
				table.insert(ghosts, {key = old.key, zone = "muck", card = 0, private = old.private, owner = old.owner,
					scale = old.scale, pos = Vector(-19, 7, tableTop), ang = Angle(0, 0, 180), width = old.width, height = old.height,
					motion = {pos = pos, ang = ang, card = card, start = now, duration = .3, arc = 2}, expires = now + .3})
				collected = true
			end
		end
		for _, ghost in ipairs(self.cardGhosts) do
			if not fresh and ghost.expires > now then table.insert(ghosts, ghost) end
		end
		if collected then self:queueCardSound("collect", .12) end
	end

	self:updateChipPresentation(state, animate, fresh)
	if animate and previous and previous.phase ~= "showdown" and state.phase == "showdown" and self:ownsHand() then
		self:queueCardSound("finish", .5)
	end

	self.poses, self.cardGhosts, self.visualSnapshot = poses, ghosts, state
	self.ownEvaluation = nil
	if self:ownsHand() and #self.myCards == 2 and #(state.board or {}) >= 3 then
		local cards = {self.myCards[1], self.myCards[2]}
		for _, card in ipairs(state.board) do table.insert(cards, card) end
		self.ownEvaluation = HoldemRules.evaluate(cards)
	end

	self.worldDirty, self.resetVisuals, self.pendingDeal = false, false, false
end

function GameHoldem:think()
	local seated = self:isSeated()
	local vehicle = seated and LocalPlayer():GetVehicle() or nil
	if self.wasSeated ~= seated or self.lastVehicle ~= vehicle then
		self.wasSeated, self.lastVehicle = seated, vehicle
		if not self.pendingDeal then self.resetVisuals = true end
		self.worldDirty = true
	end
	if self.worldDirty then self:rebuildWorld(self.animateChanges and not self.resetVisuals) end
	local now = SysTime()
	self:updateCardMotion(now)
	self:updateCardSounds(now)
	self:updateChipMotion(now)
end

function GameHoldem:draw()
	if self.removed or not IsValid(self.cardModel) or EyePos():DistToSqr(self.ent:GetPos()) > 1024 ^ 2 then return end
	local tone, red, green, blue, side, face = self:beginModelDraw()
	local owns = self:ownsHand()
	for index = 1, #self.poses + #self.cardGhosts do
		local pose = index <= #self.poses and self.poses[index] or self.cardGhosts[index - #self.poses]
		local pos, ang, card = self:poseTransform(pose)
		if pose.private and (not owns or pose.owner ~= self.myPlayer) then card = 0 end
		self:modelLight(ang, side, face)
		self:drawCardModel(pos, ang, card, pose.scale or 1)
	end

	local state = self.snapshot
	self:modelLight(self.ent:GetAngles(), side, face)
	self:drawChipPresentation(SysTime())
	self:endModelDraw(red, green, blue)

	for seat = 1, 6 do
		local record = state.players[seat] or {}
		local caption = self:seatName(seat)
		local detail = DarkRP.getPhrase("holdem_stack", record.stack or 0)
		if record.folded then detail = DarkRP.getPhrase("holdem_fold") end
		if record.allIn and not record.folded then detail = DarkRP.getPhrase("holdem_allin") end
		if record.occupied and not record.inHand and record.stack == 0 then detail = DarkRP.getPhrase("holdem_out") end
		if state.smallBlindSeat == seat then detail = "SB | " .. detail end
		if state.bigBlindSeat == seat then detail = "BB | " .. detail end
		local ang = self.ent:LocalToWorldAngles(Angle(0, (seat - 1) * 60, 0))
		self:drawSeatCaption(self:seatPosition(seat, 0, -27, tableTop + .05),
			Angle(0, (seat - 1) * 60, 0), caption, detail, state.actor == seat, 14)
		if state.button == seat then
			cam.Start3D2D(self.ent:LocalToWorld(self:seatPosition(seat, -6, -19, tableTop + .1)), ang, .025)
				draw.RoundedBox(28, -28, -28, 56, 56, ivory)
				draw.SimpleText("D", "HoldemTable", 0, 0, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
	render.SetToneMappingScaleLinear(tone)
end

function GameHoldem:onRemove()
	BaseCardGame.methods.onRemove(self)
	if IsValid(self.chipModel) then self.chipModel:Remove() end
	self.raiseChoice = nil
	self.chipFlights = {}
	self.chipChanges, self.chipInventories, self.chipTarget, self.chipSnapshot = {}, nil, nil, nil
end

