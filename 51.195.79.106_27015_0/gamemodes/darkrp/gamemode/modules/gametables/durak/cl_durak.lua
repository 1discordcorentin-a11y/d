-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/durak/cl_durak.lua
local ivory = Color(240, 235, 219)
local gold = Color(237, 190, 91)
local muted = Color(152, 166, 174)
local ink = Color(20, 31, 36, 245)
local hoverFill = Color(255, 255, 255, 12)
local actions = {{"take", "R"}, {"done", "D"}, {"restart", "ENTER"}}
local cardWidth, cardHeight, tableTop = 4.2, 5.88, 32.65
local ranks = {"6", "7", "8", "9", "10", "J", "Q", "K", "A"}
local suitGlyphs = {"♣", "♦", "♥", "♠"}

local function seatedGame()
	local pl = LocalPlayer()
	if not IsValid(pl) then return end
	local vehicle = pl:GetVehicle()
	if not IsValid(vehicle) then return end
	local ent = vehicle:GetParent()
	if not IsValid(ent) or ent:GetClass() ~= "game_table" or ent.clientGameID ~= "durak" then return end
	if not ent.game or not ent.game:isSeated() then return end
	return ent.game, vehicle
end

function GameDurak:initializeClient()
	BaseCardGame.methods.initializeClient(self)
	self:rebuildWorld(false)
end

function GameDurak:RPC_State()
	local state = net.ReadTable()
	self.pendingDeal = self.pendingDeal or self.hasPublicState and self.phase == "waiting" and state.phase ~= "waiting" and state.round == 1
	if not self.worldDirty then self.animateChanges = self.hasPublicState == true end
	if self.pendingDeal then
		self.resetVisuals = false
		self.animateChanges = true
	end
	self.hasPublicState = true
	self.winner = state.winner
	for name, value in pairs(state) do self[name] = value end
	if state.phase == "waiting" then self.resetVisuals = true end
	self.worldDirty = true
end

function GameDurak:cardPlayable(card)
	if self:canPlayCard(self.myPlayer, card, 0) then return true end
	for target = 1, #self.board do
		if self:canPlayCard(self.myPlayer, card, target) then return true end
	end
	return false
end

function GameDurak:RPC_YourCards()
	self.myPlayer = net.ReadUInt(8)
	local vehicle = net.ReadEntity()
	if self.handVehicle ~= vehicle and not self.pendingDeal then self.resetVisuals = true end
	self.myCards = net.ReadTable()
	self.handVehicle = self.myPlayer > 0 and vehicle or nil
	if not table.iHasValue(self.myCards, self.selectedCard) then self.selectedCard = nil end
	self.worldDirty = true
end

function GameDurak:rebuildWorld(animate)
	local previous = self.poses
	self.poses = {}
	local function add(pos, yaw, card, properties)
		local pose = properties or {}
		pose.pos, pose.ang, pose.card = pos, pose.ang or Angle(0, yaw, pose.roll or 0), card
		pose.width, pose.height = pose.width or cardWidth, pose.height or cardHeight
		table.insert(self.poses, pose)
	end

	local deckCount = self.stackNum or 0
	-- The restaurant table's felt is at 32.54; keep paper barely above it.
	local cardSurface = tableTop - .1
	local deckOrigin, deckYaw = Vector(-22.5, .6, cardSurface), -6
	if deckCount > 0 and self.kozyr then
		local offset = Vector(2.35, -.4, .0105)
		offset:Rotate(Angle(0, deckYaw, 0))
		add(deckOrigin + offset, deckYaw + 90, self.kozyr, {key = "trump", zone = "deck"})
	end

	for index = 1, math.min(deckCount - 1, 24) do
		local offset = Vector((index * 7 % 5 - 2) * .006, (index * 3 % 7 - 3) * .004,
			.0325 + (index - 1) * .022)
		offset:Rotate(Angle(0, deckYaw, 0))
		add(deckOrigin + offset, deckYaw + (index % 3 - 1) * .12, 0,
			{key = "deck:" .. index, zone = "deck", roll = 180})
	end

	local discarded = self.discardCount or 0
	for index = 1, math.min(discarded, 12) do
		add(Vector(22, 0, cardSurface + .0105 + (index - 1) * .022), (index % 3 - 1) * 4, 0,
			{key = "discard:" .. index, zone = "discard", roll = 180})
	end

	local tableCards = {}
	for pairNum, pair in ipairs(self.board or {}) do
		local pos = Vector(-9 + (pairNum - 1) % 3 * 8, -5 + math.floor((pairNum - 1) / 3) * 10, cardSurface + .0105)
		add(pos, 0, pair.attack, {target = pairNum, key = "card:" .. pair.attack, zone = "board", owner = self.attacker})
		tableCards[pair.attack] = true
		if pair.defense then
			add(pos + Vector(1.1, -1.4, .025), -12, pair.defense,
				{key = "card:" .. pair.defense, zone = "board", owner = self.defender})
			tableCards[pair.defense] = true
		end
	end

	local game, vehicle = seatedGame()
	local seated = game == self and self.handVehicle == vehicle
	for seat = 1, 2 do
		local mine = seated and self.myPlayer == seat and self.phase ~= "waiting"
		local cards = mine and self.myCards or nil
		local count = cards and #cards or (self.counts or {})[seat] or 0
		for index, shape in ipairs(self:handLayout(seat, count)) do
			if mine and tableCards[cards[index]] then continue end
			add(shape.pos, 0, mine and cards[index] or 0, {hand = mine and index or nil, ang = shape.ang,
				key = mine and "card:" .. cards[index] or "hand:" .. seat .. ":" .. index, zone = "hand", owner = seat})
		end
	end

	local poses = self.poses
	self.poses = previous
	if animate == nil then animate = self.animateChanges and not self.resetVisuals end
	self:reconcileCards(poses, animate)
	self.worldDirty, self.resetVisuals, self.pendingDeal = false, false, false
end

function GameDurak:actionButton()
	if seatedGame() ~= self or self.handVehicle ~= LocalPlayer():GetVehicle() then return end
	for _, action in ipairs(actions) do
		if not self:canAction(self.myPlayer, action[1]) then continue end
		local text = action[2] .. "  " .. DarkRP.getPhrase("durak_" .. action[1])
		surface.SetFont("nx_hud_small")
		local width = math.max(yscale(160), surface.GetTextSize(text) + yscale(36))
		local height = yscale(40)
		return action[1], text, (ScrW() - width) / 2, ScrH() - yscale(135), width, height
	end
end

function GameDurak:hoveredAction()
	if not vgui.CursorVisible() then return end
	local action, _, x, y, width, height = self:actionButton()
	if not action then return end
	local mouseX, mouseY = gui.MousePos()
	if mouseX >= x and mouseX <= x + width and mouseY >= y and mouseY <= y + height then return action end
end

function GameDurak:pick(aim)
	if seatedGame() ~= self or self:inputBlocked() then return end
	if self:hoveredAction() then return end
	local origin = EyePos()
	local direction = aim or (vgui.CursorVisible() and gui.ScreenToVector(gui.MousePos()) or EyeVector())
	local pl = LocalPlayer()
	local trace = util.TraceLine({start = origin, endpos = origin + direction * 256,
		filter = {pl, pl:GetVehicle()}, mask = MASK_SOLID})
	local closest, hovered = trace.Fraction * 256

	for _, pose in ipairs(self.poses) do
		local pos, ang = self:poseTransform(pose)
		local normal = ang:Up()
		local denominator = direction:Dot(normal)
		if math.abs(denominator) < .0001 then continue end
		local distance = (pos - origin):Dot(normal) / denominator
		if distance < 0 or distance > 256 or distance >= closest then continue end
		local delta = origin + direction * distance - pos
		local x, y = delta:Dot(ang:Forward()), -delta:Dot(ang:Right())
		if math.abs(x) > pose.width / 2 or math.abs(y) > pose.height / 2 then continue end
		closest = distance
		hovered = (pose.hand or pose.target) and not pose.motion and pose or nil
	end

	return hovered
end

function GameDurak:sendMove(card, target)
	self:RPC("Move")
		net.WriteUInt(card, 8)
		net.WriteUInt(target or 0, 4)
	self:EndRPC()
end

function GameDurak:sendAction(action)
	if not self:canAction(self.myPlayer, action) then return end
	self.selectedCard = nil
	self:RPC("Action")
		net.WriteString(action)
	self:EndRPC()
end

function GameDurak:activate(aim)
	if self:inputBlocked() then return end
	local action = self:hoveredAction()
	if action then self:sendAction(action) return end
	local pose = self:pick(aim)
	if not pose then return end

	if pose.hand then
		if self.myPlayer == self.attacker and self:canPlayCard(self.myPlayer, pose.card, 0) then
			self:sendMove(pose.card, 0)
		elseif self:cardPlayable(pose.card) then
			if self.selectedCard ~= pose.card then self:queueCardSound("select", 0) end
			self.selectedCard = pose.card
		end
	elseif pose.target and self.selectedCard and self:canPlayCard(self.myPlayer, self.selectedCard, pose.target) then
		self:sendMove(self.selectedCard, pose.target)
		self.selectedCard = nil
	end
end

function GameDurak:keyPress(key)
	if seatedGame() ~= self or self:inputBlocked() then return end
	if key == MOUSE_LEFT and not vgui.CursorVisible() then self:activate() end
	if key == MOUSE_RIGHT then self.selectedCard = nil end
	if key == KEY_R then self:sendAction("take") end
	if key == KEY_D then self:sendAction("done") end
	if key == KEY_ENTER then self:sendAction("restart") end

	local slot = key >= KEY_1 and key <= KEY_9 and key - KEY_1 + 1 or key == KEY_0 and 10
	local card = slot and self.myCards[slot]
	if not card then return end
	if self.myPlayer == self.attacker then
		if self:canPlayCard(self.myPlayer, card, 0) then self:sendMove(card, 0) end
	elseif self:cardPlayable(card) then
		if self.selectedCard ~= card then self:queueCardSound("select", 0) end
		self.selectedCard = card
	end
end

function GameDurak:mousePress(key, aim)
	if self:inputBlocked() then return end
	if key == MOUSE_LEFT then self:activate(aim) end
	if key == MOUSE_RIGHT then self.selectedCard = nil end
end

function GameDurak:think()
	local game, vehicle = seatedGame()
	local seated = game == self
	if self.wasSeated ~= seated or self.lastVehicle ~= vehicle then
		self.wasSeated, self.lastVehicle = seated, vehicle
		if not self.pendingDeal then self.resetVisuals = true end
		self.worldDirty = true
	end

	if self.worldDirty then self:rebuildWorld() end
	local now = SysTime()
	self:updateCardMotion(now)
	self.hover = seated and self:pick() or nil
	self:updateCardSounds(now)
end

function GameDurak:draw()
	if self.removed or EyePos():DistToSqr(self.ent:GetPos()) > 1024 ^ 2 then return end
	if not IsValid(self.cardModel) then return end
	-- Match mahjong: map lights and HDR exposure must not wash out the faces.
	local tone, oldRed, oldGreen, oldBlue, sideLight, faceLight = self:beginModelDraw()
	local game, vehicle = seatedGame()
	local seated = game == self and self.handVehicle == vehicle

	local ghosts = self.cardGhosts or {}
	for index = 1, #self.poses + #ghosts do
		local pose = index <= #self.poses and self.poses[index] or ghosts[index - #self.poses]
		local pos, ang, card = self:poseTransform(pose)
		if pose.hand and not seated then card = 0 end
		self:modelLight(ang, sideLight, faceLight)
		local playable = seated and (pose.hand and self:cardPlayable(pose.card)
			or pose.target and self.selectedCard and self:canPlayCard(self.myPlayer, self.selectedCard, pose.target))
		if seated and pose.card == self.selectedCard then
			render.SetColorModulation(1, .94, .78)
		elseif seated and self.hover == pose then
			render.SetColorModulation(1, .98, .91)
		elseif playable then
			render.SetColorModulation(.9, 1, .94)
		else
			render.SetColorModulation(1, 1, 1)
		end

		self:drawCardModel(pos, ang, card)
	end

	self:endModelDraw(oldRed, oldGreen, oldBlue)

	for seat = 1, 2 do
		local yaw = (seat - 1) * 180
		local pos = Vector(0, -27, tableTop + .02)
		pos:Rotate(Angle(0, yaw, 0))
		local name = (self.names or {})[seat]
		if not name or name == "" then name = DarkRP.getPhrase("durak_seat", seat) end
		if self.ent.clientBotsEnabled and seat == 2 then name = DarkRP.getPhrase("durak_bot") end
		self:drawSeatCaption(pos, Angle(0, yaw, 0), name,
			DarkRP.getPhrase("durak_hand_count", (self.counts or {})[seat] or 0), self.curPlayer == seat, 27)
	end

	render.SetToneMappingScaleLinear(tone)
end

function GameDurak:hudPaint()
	if seatedGame() ~= self then return end
	local key = "durak_waiting"
	if self.phase == "finished" then
		key = self.winner == 0 and "durak_draw" or self.winner == self.myPlayer and "durak_win" or "durak_lose"
	elseif self.phase == "taking" then
		key = "durak_taking"
	elseif self.phase ~= "waiting" then
		key = "durak_opponent"
		if self.myPlayer == self.attacker then
			key = "durak_attack"
		elseif self.phase == "defend" then
			key = self.selectedCard and "durak_defend_target" or "durak_defend_hand"
		end
	end

	draw.BeautyText(DarkRP.getPhrase(key), "nx_hud", "nx_hud_shadow", ScrW() / 2, yscale(35),
		key == "durak_defend_target" and gold or ivory, .5, 0)
	draw.BeautyText(DarkRP.getPhrase("durak_deck", self.stackNum or 0, self.discardCount or 0),
		"nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, yscale(66), muted, .5, 0)
	draw.BeautyText(DarkRP.getPhrase("durak_controls"), "nx_hud_small", "nx_hud_small_shadow",
		ScrW() / 2, ScrH() - yscale(40), ivory, .5, 0)
	local action, text, x, y, width, height = self:actionButton()
	if action then
		local hovered = self:hoveredAction() == action
		draw.RoundedBox(yscale(7), x, y, width, height, ink)
		if hovered then draw.RoundedBox(yscale(7), x, y, width, height, hoverFill) end
		draw.BeautyText(text, "nx_hud_small", "nx_hud_small_shadow", x + width / 2, y + height / 2,
			hovered and gold or ivory, .5, .5)
	end

	local card = self.hover and self.hover.hand and self.hover.card or self.selectedCard
	if card then
		local rank, suit = self:decodeCard(card)
		draw.BeautyText(ranks[rank] .. suitGlyphs[suit], "nx_hud", "nx_hud_shadow",
			ScrW() / 2, ScrH() - yscale(180), gold, .5, 0)
	end
	if self.selectedCard and self.phase == "defend" and self.handVehicle == LocalPlayer():GetVehicle() then
		for _, pose in ipairs(self.poses) do
			if pose.target and not pose.motion and self:canPlayCard(self.myPlayer, self.selectedCard, pose.target) then
				local pos, ang = self:poseTransform(pose)
				local point = (pos - ang:Right() * (pose.height / 2 + .8)):ToScreen()
				if point.visible then
					draw.BeautyText(DarkRP.getPhrase("durak_cover_here"), "nx_hud_small", "nx_hud_small_shadow",
						point.x, point.y, gold, .5, 1)
				end
			end
		end
	end
end

GameDurak.overviewHeight = 78
GameDurak.overviewSpan = 36
GameDurak.overviewCenter = tableTop

