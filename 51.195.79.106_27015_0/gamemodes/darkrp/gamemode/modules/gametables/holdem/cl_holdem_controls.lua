-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/holdem/cl_holdem_controls.lua
local ivory, muted, gold = Color(237, 241, 247), Color(168, 183, 203), Color(237, 190, 91)
local glass, hoverFill = Color(18, 26, 33, 235), Color(255, 255, 255, 12)
local outlineColor = Color(0, 0, 0, 240)
local outlineOffsets = {{-1, -1}, {0, -1}, {1, -1}, {-1, 0}, {1, 0}, {-1, 1}, {0, 1}, {1, 1}}

function GameHoldem:drawBetLabels()
	local width = math.max(1, math.floor(yscale(1)))
	for _, label in ipairs(self:chipBetLabels(SysTime())) do
		local point = self.ent:LocalToWorld(label.pos):ToScreen()
		if point.visible then
			local left, right, top = math.huge, -math.huge, math.huge
			for _, corner in ipairs(label.topCorners) do
				local projected = self.ent:LocalToWorld(corner):ToScreen()
				if projected.visible then
					left, right = math.min(left, projected.x), math.max(right, projected.x)
					top = math.min(top, projected.y)
				end
			end
			if top < math.huge then point.x, point.y = (left + right) / 2, top - yscale(4) end

			local text = tostring(label.amount)
			for _, offset in ipairs(outlineOffsets) do
				draw.BeautyText(text, "nx_hud_small", nil, point.x + offset[1] * width, point.y + offset[2] * width,
					outlineColor, .5, 1)
			end
			draw.BeautyText(text, "nx_hud_small", "nx_hud_small_shadow", point.x, point.y, gold, .5, 1)
		end
	end
end

function GameHoldem:getButtons()
	local buttons = {}
	local choice = self:getRaiseChoice()
	if not self:ownsHand() then return buttons end
	local actions = self.legalActions
	local function add(action, key, phrase, amount)
		table.insert(buttons, {action = action, key = key,
			text = (key and key .. "  " or "") .. DarkRP.getPhrase(phrase, amount)})
	end

	if choice then
		add("raise_down", "A", "holdem_less")
		add("raise_confirm", "G", "holdem_confirm")
		add("raise_up", "D", "holdem_more")
		add("raise_cancel", "R", "holdem_cancel")
	elseif self.snapshot.actor == self.myPlayer then
		if actions.fold then add("fold", "S", "holdem_fold") end
		if actions.check then
			add("check", "W", "holdem_check")
		elseif actions.call then
			add("call", "W", "holdem_call", actions.call)
		end
		if actions.raiseMin and actions.raiseMax then add("raise", "R", "holdem_raise") end
		if actions.allin then add("allin", "H", "holdem_allin") end
	end
	local total, gap = 0, yscale(8)
	surface.SetFont("nx_hud_small")
	for _, button in ipairs(buttons) do
		button.width = math.max(yscale(108), surface.GetTextSize(button.text) + yscale(28))
		total = total + button.width
	end
	total = total + math.max(0, #buttons - 1) * gap
	local scale = math.min(1, (ScrW() - yscale(32)) / math.max(1, total))
	local x = (ScrW() - total * scale) / 2
	for _, button in ipairs(buttons) do
		button.x, button.y = x, ScrH() - yscale(120)
		button.width, button.height = button.width * scale, yscale(42)
		x = x + button.width + gap * scale
	end
	return buttons
end

function GameHoldem:hoveredButton()
	if not vgui.CursorVisible() then return end
	local x, y = gui.MousePos()
	for _, button in ipairs(self:getButtons()) do
		if x >= button.x and x <= button.x + button.width and y >= button.y and y <= button.y + button.height then
			return button
		end
	end
end

function GameHoldem:sendAction(action, amount)
	if not self:ownsHand() then return false end
	local allowed = self.legalActions
	if action ~= "fold" and action ~= "check" and action ~= "call" and action ~= "raise" and action ~= "allin" then return false end
	if self.snapshot.actor ~= self.myPlayer then return false end
	if action == "raise" then
		if not allowed.raiseMin or not allowed.raiseMax or type(amount) ~= "number"
			or amount ~= math.floor(amount) or amount < allowed.raiseMin or amount > allowed.raiseMax then return false end
	elseif not allowed[action] then
		return false
	end

	self:RPC("Action")
		net.WriteString(action)
		net.WriteUInt(amount or 0, 32)
	self:EndRPC()
	self.raiseChoice = nil
	return true
end

function GameHoldem:getRaiseChoice()
	local choice = self.raiseChoice
	if not choice then return end
	if not self:ownsHand() or self.snapshot.actor ~= self.myPlayer or choice.seat ~= self.myPlayer
		or choice.vehicle ~= self.handVehicle or choice.handID ~= self.snapshot.handID
		or self.legalActions.raiseMin ~= choice.minimum or self.legalActions.raiseMax ~= choice.maximum then
		self.raiseChoice = nil
		return
	end
	return choice
end

function GameHoldem:openRaise()
	if self:getRaiseChoice() then self.raiseChoice = nil return end
	local actions = self.legalActions
	if not self:ownsHand() or self.snapshot.actor ~= self.myPlayer or not actions.raiseMin or not actions.raiseMax then return end
	self.raiseChoice = {value = actions.raiseMin, minimum = actions.raiseMin, maximum = actions.raiseMax,
		handID = self.snapshot.handID, seat = self.myPlayer, vehicle = self.handVehicle}
end

function GameHoldem:adjustRaise(direction)
	local choice = self:getRaiseChoice()
	if not choice then return end
	local step = math.max(1, math.floor(self.snapshot.bigBlind or 10))
	choice.value = math.Clamp(choice.value + direction * step, choice.minimum, choice.maximum)
end

function GameHoldem:confirmRaise()
	local choice = self:getRaiseChoice()
	if choice then self:sendAction("raise", choice.value) end
end

function GameHoldem:activateButton(button)
	if not button then return end
	if button.action == "raise" then
		self:openRaise()
	elseif button.action == "raise_down" then
		self:adjustRaise(-1)
	elseif button.action == "raise_up" then
		self:adjustRaise(1)
	elseif button.action == "raise_confirm" then
		self:confirmRaise()
	elseif button.action == "raise_cancel" then
		self.raiseChoice = nil
	else
		self:sendAction(button.action)
	end
end

function GameHoldem:keyPress(key)
	if not self:isSeated() or self:inputBlocked() then return end
	if key == KEY_W then
		self:sendAction(self.legalActions.check and "check" or "call")
	elseif key == KEY_S then
		self:sendAction("fold")
	elseif key == KEY_A then
		self:adjustRaise(-1)
	elseif key == KEY_D then
		self:adjustRaise(1)
	elseif key == KEY_R then
		self:openRaise()
	elseif key == KEY_G then
		self:confirmRaise()
	elseif key == KEY_H then
		self:sendAction("allin")
	end
end

function GameHoldem:mousePress(key)
	if key ~= MOUSE_LEFT or self:inputBlocked() then return end
	self:activateButton(self:hoveredButton())
end

function GameHoldem:hudPaint()
	if not self:isSeated() then return end
	self:drawBetLabels()
	local state = self.snapshot
	local phase = DarkRP.getPhrase("holdem_" .. (state.phase or "waiting"))
	local title = DarkRP.getPhrase("gametable_game_holdem") .. " | #" .. (state.handID or 0) .. " | " .. phase
	draw.BeautyText(title, "nx_hud", "nx_hud_shadow", ScrW() / 2, yscale(30), ivory, .5, 0)
	draw.BeautyText(DarkRP.getPhrase("holdem_pot", state.pot or 0), "nx_hud", "nx_hud_shadow",
		ScrW() / 2, yscale(61), gold, .5, 0)
	local line = ""
	local mine = state.players[self.myPlayer]
	if self:ownsHand() and mine and not mine.inHand and mine.stack == 0 then
		line = DarkRP.getPhrase("holdem_out")
	elseif self:ownsHand() and mine and (mine.sittingOut or not mine.inHand and not mine.dealt and state.phase ~= "waiting") then
		line = DarkRP.getPhrase("holdem_return_wait")
	elseif (state.actor or 0) > 0 then
		local seconds = math.max(0, math.ceil((state.deadline or 0) - CurTime()))
		line = state.actor == self.myPlayer and DarkRP.getPhrase("holdem_your_turn", seconds)
			or DarkRP.getPhrase("holdem_player_turn", self:seatName(state.actor), seconds)
	elseif (state.nextHandAt or 0) > CurTime() then
		line = DarkRP.getPhrase("holdem_next_hand", math.ceil(state.nextHandAt - CurTime()))
	end
	draw.BeautyText(line, "nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, yscale(96), ivory, .5, 0)
	local y = yscale(126)
	for index, pot in ipairs(state.pots or {}) do
		if index > 1 then
			draw.BeautyText(DarkRP.getPhrase("holdem_sidepot", index - 1, pot.amount or 0),
				"nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, y, muted, .5, 0)
			y = y + yscale(24)
		end
	end
	if state.phase == "showdown" then
		for _, result in ipairs(state.results or {}) do
			local name = result.bot and DarkRP.getPhrase("holdem_bot", result.seat) or result.name or self:seatName(result.seat)
			local text = DarkRP.getPhrase("holdem_wins", name, result.amount or 0)
			if result.category then text = text .. " | " .. DarkRP.getPhrase("holdem_hand_" .. result.category) end
			draw.BeautyText(text, "nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, y, gold, .5, 0)
			y = y + yscale(25)
		end
	end

	local buttons = self:getButtons()
	local hovered = not self:inputBlocked() and self:hoveredButton()
	for _, button in ipairs(buttons) do
		draw.RoundedBox(yscale(7), button.x, button.y, button.width, button.height, glass)
		local selected = hovered and hovered.action == button.action
		if selected then draw.RoundedBox(yscale(7), button.x, button.y, button.width, button.height, hoverFill) end
		draw.BeautyText(button.text, "nx_hud_small", "nx_hud_small_shadow", button.x + button.width / 2, button.y + button.height / 2,
			selected and gold or ivory, .5, .5)
	end
	local choice = self:getRaiseChoice()
	if choice then
		draw.BeautyText(DarkRP.getPhrase("holdem_raise_choice", choice.value, choice.minimum, choice.maximum),
			"nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, ScrH() - yscale(157), gold, .5, 0)
	elseif self.ownEvaluation and self:ownsHand() then
		draw.BeautyText(DarkRP.getPhrase("holdem_hand_" .. self.ownEvaluation.name), "nx_hud_small", "nx_hud_small_shadow",
			ScrW() / 2, ScrH() - yscale(157), gold, .5, 0)
	end

	local help = choice and "holdem_raise_controls" or #buttons > 0 and "holdem_controls" or "holdem_view_controls"
	draw.BeautyText(DarkRP.getPhrase(help), "nx_hud_small", "nx_hud_small_shadow",
		ScrW() / 2, ScrH() - yscale(55), ivory, .5, 0)
	-- draw.BeautyText(DarkRP.getPhrase("holdem_virtual"), "nx_hud_small", "nx_hud_small_shadow",
	-- 	ScrW() / 2, ScrH() - yscale(29), muted, .5, 0)
end

GameHoldem.overviewHeight = 80
GameHoldem.overviewSpan = 35
GameHoldem.overviewCenter = 33
GameHoldem.overviewKeyboardCleanup = true

