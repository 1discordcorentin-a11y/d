-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_advent.lua
local LAST_DAY = 25
local DOOR_ORDER = {18, 3, 11, 25, 7, 9, 21, 1, 14, 5, 20, 2, 16, 8, 23, 12, 6, 13, 24, 4, 19, 10, 22, 17, 15}
local COLUMNS = 5
local GAP = 10
local TITLE_BAR = 30
local SPIN_TIME = 2.2
local ANSWER_TIMEOUT = 8
local FAIL_TIME = 2.5
local FLAKES = 70
local CONFETTI = 140
local PRESENT = "models/zerochain/props_christmas/zpn_present01.mdl"
local SOUND_HOVER = "garrysmod/ui_hover.wav"
local SOUND_OPEN = "doors/latchunlocked1.wav"
local SOUND_SPIN = "weapons/physcannon/energy_sing_flyby1.wav"
local SOUND_POP = "garrysmod/balloon_pop_cute.wav"
local SOUND_CHIME = "ambient/levels/canals/windchime2.wav"

local RED, RED_INNER = Color(128, 34, 40), Color(146, 42, 48)
local GREEN, GREEN_INNER = Color(30, 86, 52), Color(36, 100, 61)
local GOLD_DOOR, GOLD_INNER = Color(150, 112, 40), Color(176, 134, 52)
local GOLD, GOLD_DIM = Color(232, 186, 82), Color(190, 160, 100)
local GOLD_TEXT = Color(40, 26, 8)
local CREAM = Color(255, 240, 205)
local RIBBON = Color(170, 30, 36)
local SNOW = Color(238, 242, 248)
local OPENED_BG = Color(26, 26, 26)
local MISSED_BG, MISSED_LINE, MISSED_TEXT = Color(44, 44, 44), Color(58, 58, 58), Color(110, 110, 110)
local MUTED = Color(150, 150, 150)
local CHECK = Color(60, 160, 90)
local LOCK = Color(205, 205, 205)
local SHADE = Color(0, 0, 0, 70)
local HOVER = Color(255, 255, 255, 18)
local WAIT_PILL = Color(70, 70, 70)
local CARD_HEADER = Color(150, 32, 40)
local GIFT_BOX, GIFT_LID = Color(196, 40, 48), Color(210, 46, 54)
local COIN_INNER, COIN_TEXT = Color(250, 214, 120), Color(120, 80, 20)
local CASH, CASH_LINE, CASH_TEXT = Color(64, 150, 84), Color(150, 210, 160), Color(20, 60, 30)
local WIRE = Color(40, 60, 40)
local BULBS = {Color(230, 70, 70), Color(90, 200, 110), Color(232, 186, 82), Color(110, 170, 240)}
local CONFETTI_COLOURS = {Color(220, 60, 60), Color(70, 190, 100), Color(232, 186, 82), Color(238, 242, 248)}
local LEGEND = {{"Today", GOLD}, {"Opened", CHECK}, {"Missed", MISSED_TEXT}, {"Locked", LOCK}}
local REWARD_FONTS = {"dank_ui.large", "dank_ui.30", "dank_ui.medium", "dank_ui.small"}

local state = {today = 0, claimed = {}, wait = 0, nextDay = 0, at = 0}
local pending

local function Elapsed()
	return RealTime() - state.at
end

local function WaitLeft()
	return state.wait - Elapsed()
end

local function NextLeft()
	return math.max(state.nextDay - Elapsed(), 0)
end

local function DoorState(day)
	if state.claimed[day] then return "opened" end
	if day == state.today then return (state.wait > 0 && WaitLeft() > -1) && "waiting" || "today" end
	if state.today > 0 && day < state.today then return "missed" end

	return "locked"
end

local function Clock(seconds)
	seconds = math.floor(seconds)
	return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
end

local function StatusText()
	if state.today < 1 then return "Starts 1 December", "" end
	if state.today > LAST_DAY then return "Advent is over", "See you next year!" end
	if state.today == LAST_DAY then return "Day 25 of 25", "Merry Christmas!" end

	return "Day " .. state.today .. " of " .. LAST_DAY, "Next door in " .. Clock(NextLeft())
end

local function SnowCap(w)
	DankUI.DrawBox(1, 1, w - 2, 5, SNOW)
	for x = 7, w - 7, 13 do
		local radius = 4 + (x * 7) % 4
		draw.RoundedBox(radius, x - radius, 4 - radius, radius * 2, radius * 2, SNOW)
	end
end

local function Pill(x, y, text, background, foreground)
	surface.SetFont("dank_ui.small")
	local textWidth, textHeight = surface.GetTextSize(text)
	draw.RoundedBox(4, x - textWidth / 2 - 10, y - textHeight / 2 - 2, textWidth + 20, textHeight + 4, background)
	draw.SimpleText(text, "dank_ui.small", x, y, foreground, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Lock(x, y)
	DankUI.DrawBox(x - 6, y, 12, 9, LOCK)
	DankUI.DrawBox(x - 5, y - 6, 2, 6, LOCK)
	DankUI.DrawBox(x + 3, y - 6, 2, 6, LOCK)
	DankUI.DrawBox(x - 5, y - 8, 10, 2, LOCK)
end

local function Tick(x, y)
	draw.RoundedBox(10, x - 10, y - 10, 20, 20, CHECK)
	surface.SetDrawColor(255, 255, 255)
	for offset = 0, 1 do
		surface.DrawLine(x - 5, y + offset, x - 1, y + 4 + offset)
		surface.DrawLine(x - 1, y + 4 + offset, x + 5, y - 4 + offset)
	end
end

local function DoorColours(day)
	if day == LAST_DAY then return GOLD_DOOR, GOLD_INNER end
	if day % 2 == 1 then return RED, RED_INNER end

	return GREEN, GREEN_INNER
end

local function Glow(w, h)
	local pulse = 0.6 + 0.4 * math.sin(RealTime() * 3)
	for i = 1, 5 do
		surface.SetDrawColor(GOLD.r, GOLD.g, GOLD.b, (70 - i * 12) * pulse)
		surface.DrawOutlinedRect(-i, -i, w + i * 2, h + i * 2)
	end
end

local function ClosedDoor(w, h, day, doorState)
	local base, inner = DoorColours(day)
	local lit = doorState != "locked"
	DankUI.DrawBox(0, 0, w, h, base)
	surface.SetDrawColor(inner)
	surface.DrawOutlinedRect(8, 12, w - 16, h - 20, 2)
	if day == LAST_DAY then
		DankUI.DrawBox(22, 0, 10, h, RIBBON)
		draw.RoundedBox(6, 12, 8, 14, 12, RIBBON)
		draw.RoundedBox(6, 28, 8, 14, 12, RIBBON)
		if w >= 170 then draw.SimpleText("Christmas Day", "dank_ui.small", w - 8, 10, CREAM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP) end
	end
	SnowCap(w)
	draw.RoundedBox(3, w - 20, h / 2 + 2, 6, 6, lit && GOLD || GOLD_DIM)
	draw.SimpleText(day, "dank_ui.30", w / 2, h / 2 - 6, day == LAST_DAY && CREAM || (lit && GOLD || GOLD_DIM), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if doorState == "today" then
		surface.SetDrawColor(GOLD)
		surface.DrawOutlinedRect(0, 0, w, h, 3)
		Pill(w / 2, h - 18, "OPEN", GOLD, GOLD_TEXT)
	elseif doorState == "waiting" then
		Pill(w / 2, h - 18, "In " .. math.ceil(math.max(WaitLeft(), 0) / 60) .. " min", WAIT_PILL, color_white)
	else
		DankUI.DrawBox(0, 0, w, h, SHADE)
		Lock(16, h - 18)
		draw.SimpleText("Dec " .. day, "dank_ui.small", 26, h - 16, LOCK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function OpenedDoor(w, h, day)
	DankUI.DrawBox(0, 0, w, h, OPENED_BG)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
	local base = DoorColours(day)
	draw.NoTexture()
	surface.SetDrawColor(base)
	surface.DrawPoly({{x = 0, y = 0}, {x = 22, y = 10}, {x = 22, y = h - 10}, {x = 0, y = h}})
	draw.SimpleText(day, "dank_ui.medium", w / 2 + 10, h / 2 - 12, GOLD_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(Christmas.Advent.Rewards[day].short, "dank_ui.small", w / 2 + 10, h / 2 + 14, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	Tick(w - 16, 16)
end

local function MissedDoor(w, h, day)
	DankUI.DrawBox(0, 0, w, h, MISSED_BG)
	surface.SetDrawColor(MISSED_LINE)
	surface.DrawOutlinedRect(8, 8, w - 16, h - 16, 2)
	draw.SimpleText(day, "dank_ui.30", w / 2, h / 2 - 8, MISSED_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Missed", "dank_ui.small", w / 2, h - 16, MISSED_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawPresent(w, h, squash)
	local centreX, centreY = w / 2, h / 2 + h * 0.08
	local boxWidth, boxHeight = w * 0.5 * squash, h * 0.36
	DankUI.DrawBox(centreX - boxWidth / 2, centreY - boxHeight / 2, boxWidth, boxHeight, GIFT_BOX)
	DankUI.DrawBox(centreX - boxWidth * 0.08, centreY - boxHeight / 2, boxWidth * 0.16, boxHeight, GOLD)
	DankUI.DrawBox(centreX - boxWidth / 2 - 6 * squash, centreY - boxHeight / 2 - 16, boxWidth + 12 * squash, 18, GIFT_LID)
	DankUI.DrawBox(centreX - boxWidth * 0.08, centreY - boxHeight / 2 - 16, boxWidth * 0.16, 18, GOLD)
	draw.RoundedBox(8, centreX - boxWidth * 0.36, centreY - boxHeight / 2 - 34, boxWidth * 0.3, 20, GOLD)
	draw.RoundedBox(8, centreX + boxWidth * 0.06, centreY - boxHeight / 2 - 34, boxWidth * 0.3, 20, GOLD)
end

local function DrawCoin(w, h)
	local radius = math.min(w, h) * 0.38
	draw.RoundedBox(radius, w / 2 - radius, h / 2 - radius, radius * 2, radius * 2, GOLD)
	draw.RoundedBox(radius * 0.78, w / 2 - radius * 0.78, h / 2 - radius * 0.78, radius * 1.56, radius * 1.56, COIN_INNER)
	draw.SimpleText("T", "dank_ui.large", w / 2, h / 2, COIN_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawCash(w, h)
	local boxWidth, boxHeight = w * 0.72, h * 0.42
	draw.RoundedBox(6, w / 2 - boxWidth / 2, h / 2 - boxHeight / 2, boxWidth, boxHeight, CASH)
	surface.SetDrawColor(CASH_LINE)
	surface.DrawOutlinedRect(w / 2 - boxWidth / 2 + 6, h / 2 - boxHeight / 2 + 6, boxWidth - 12, boxHeight - 12, 2)
	draw.SimpleText("$", "dank_ui.large", w / 2, h / 2, CASH_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawIcon(icon, w, h)
	if icon == "tokens" then return DrawCoin(w, h) end
	if icon == "cash" then return DrawCash(w, h) end

	DrawPresent(w, h, 1)
end

local function FitFont(text, maxWidth)
	for _, font in ipairs(REWARD_FONTS) do
		surface.SetFont(font)
		if surface.GetTextSize(text) <= maxWidth then return font end
	end

	return "dank_ui.small"
end

local function Footnote(day)
	if day >= LAST_DAY then return "Merry Christmas from Cloud Gaming!" end

	return "Added to your account. Come back tomorrow for door " .. (day + 1) .. "!"
end

local function OrbitModel(parent, model, x, y, size, speed)
	local panel = vgui.Create("DModelPanel", parent)
	panel:SetPos(x, y)
	panel:SetSize(size, size)
	panel:SetModel(model)
	panel:SetMouseInputEnabled(false)
	panel:SetFOV(32)

	local minimum, maximum = panel.Entity:GetRenderBounds()
	local centre = (minimum + maximum) * 0.5
	local reach = math.max((maximum - minimum):Length(), 8) * 1.5
	panel:SetLookAt(centre)
	panel.angle, panel.speed = 0, speed
	panel.LayoutEntity = function(self, ent)
		self.angle = (self.angle + self.speed() * FrameTime()) % 360
		self:SetCamPos(centre + Angle(0, self.angle, 0):Forward() * reach + Vector(0, 0, reach * 0.45))
	end
	return panel
end

local function Spinner(overlay)
	local size = math.floor(math.min(overlay:GetWide(), overlay:GetTall()) * 0.5)
	local x, y = overlay:GetWide() / 2 - size / 2, overlay:GetTall() / 2 - size / 2
	local start = RealTime()
	local function Speed()
		local fraction = math.min((RealTime() - start) / SPIN_TIME, 1)
		return Lerp(fraction * fraction, 140, 1500)
	end

	if file.Exists(PRESENT, "GAME") then return OrbitModel(overlay, PRESENT, x, y, size, Speed) end

	local panel = vgui.Create("DPanel", overlay)
	panel:SetPos(x, y)
	panel:SetSize(size, size)
	panel.angle = 0
	panel.Paint = function(self, w, h)
		self.angle = (self.angle + Speed() * FrameTime()) % 360
		DrawPresent(w, h, 0.35 + 0.65 * math.abs(math.cos(math.rad(self.angle))))
	end
	return panel
end

local function Rays(centreX, centreY, rotation, alpha)
	draw.NoTexture()
	surface.SetDrawColor(GOLD.r, GOLD.g, GOLD.b, alpha)
	for ray = 0, 11 do
		local startAngle = math.rad(rotation + ray * 30)
		local endAngle = startAngle + math.rad(11)
		surface.DrawPoly({{x = centreX, y = centreY}, {x = centreX + math.cos(startAngle) * 900, y = centreY + math.sin(startAngle) * 900}, {x = centreX + math.cos(endAngle) * 900, y = centreY + math.sin(endAngle) * 900}})
	end
end

local function MakeConfetti(centreX, centreY)
	local list = {}
	for i = 1, CONFETTI do
		local angle = math.Rand(0, math.pi * 2)
		local speed = math.Rand(160, 520)
		list[i] = {x = centreX, y = centreY, vx = math.cos(angle) * speed, vy = math.sin(angle) * speed - 220, rot = math.Rand(0, 360), turn = math.Rand(-400, 400), w = math.Rand(5, 9), h = math.Rand(9, 15), colour = CONFETTI_COLOURS[math.random(#CONFETTI_COLOURS)]}
	end
	return list
end

local function DrawConfetti(list, delta)
	draw.NoTexture()
	for _, piece in ipairs(list) do
		piece.vy = piece.vy + 520 * delta
		piece.vx = piece.vx * (1 - delta * 0.8)
		piece.x, piece.y = piece.x + piece.vx * delta, piece.y + piece.vy * delta
		piece.rot = piece.rot + piece.turn * delta
		surface.SetDrawColor(piece.colour)
		surface.DrawTexturedRectRotated(piece.x, piece.y, piece.w, piece.h, piece.rot)
	end
end

local function RewardCard(overlay, day, given, icon)
	local reward = Christmas.Advent.Rewards[day]
	local w, h = math.min(480, overlay:GetWide() - 40), math.min(380, overlay:GetTall() - 40)
	local x, y = overlay:GetWide() / 2 - w / 2, overlay:GetTall() / 2 - h / 2

	local card = vgui.Create("DPanel", overlay)
	card:SetSize(w, h)
	card:SetPos(x, y + 30)
	card:SetAlpha(0)
	card:AlphaTo(255, 0.2)
	card:MoveTo(x, y, 0.35, 0, 0.3)
	card.Paint = function(self, cardWidth, cardHeight)
		DankUI.DrawBox(0, 0, cardWidth, cardHeight, DankUI.FrameBG)
		surface.SetDrawColor(GOLD)
		surface.DrawOutlinedRect(0, 0, cardWidth, cardHeight, 2)
		DankUI.DrawBox(2, 2, cardWidth - 4, 44, CARD_HEADER)
		SnowCap(cardWidth)
		draw.SimpleText("Door " .. day .. " opened!", "dank_ui.medium", cardWidth / 2, 26, CREAM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(given, FitFont(given, cardWidth - 40), cardWidth / 2, cardHeight - 116, GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(Footnote(day), "dank_ui.small", cardWidth / 2, cardHeight - 76, MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local size = math.max(h - 210, 60)
	if icon == "model" && reward.model && file.Exists(reward.model, "GAME") then
		OrbitModel(card, reward.model, w / 2 - size / 2, 54, size, function() return 60 end)
	else
		local art = vgui.Create("DPanel", card)
		art:SetPos(w / 2 - size / 2, 54)
		art:SetSize(size, size)
		art.Paint = function(self, artWidth, artHeight) DrawIcon(icon, artWidth, artHeight) end
	end

	local back = vgui.Create("DButton", card)
	back:SetSize(190, 36)
	back:SetPos(w / 2 - 95, h - 52)
	back:SetText("Back to calendar")
	back.DoClick = function()
		pending = nil
		overlay:Remove()
	end
	return card
end

local function Reveal(overlay, day, given, icon)
	if IsValid(overlay.spinner) then overlay.spinner:Remove() end
	overlay.flashAt = RealTime()
	overlay.confetti = MakeConfetti(overlay:GetWide() / 2, overlay:GetTall() / 2)
	overlay.card = RewardCard(overlay, day, given, icon)
	surface.PlaySound(SOUND_POP)
	surface.PlaySound(SOUND_CHIME)
end

local function Fail(overlay, text)
	if IsValid(overlay.spinner) then overlay.spinner:Remove() end
	overlay.failText = text
	overlay.failAt = RealTime()
end

local function OverlayThink(overlay)
	if !pending || pending.overlay != overlay then return end

	local elapsed = RealTime() - pending.start
	if pending.result && elapsed >= SPIN_TIME then
		local result = pending.result
		pending.result, pending.done = nil, true
		Reveal(overlay, pending.day, result.given, result.icon)
	elseif !pending.done && !pending.result && !overlay.failAt && (pending.refused || elapsed > ANSWER_TIMEOUT) then
		Fail(overlay, pending.refused && "Door " .. pending.day .. " can't be opened right now." || "No answer from the server. Try again in a moment.")
	end

	if overlay.failAt && RealTime() - overlay.failAt > FAIL_TIME then
		pending = nil
		overlay:Remove()
	end
end

local function OverlayPaint(overlay, w, h)
	local elapsed = RealTime() - overlay.start
	surface.SetDrawColor(0, 0, 0, math.min(elapsed * 600, 190))
	surface.DrawRect(0, 0, w, h)
	Rays(w / 2, h / 2, RealTime() * 25, math.min(elapsed * 120, overlay.card && 30 || 45))

	if overlay.failText then
		draw.SimpleText(overlay.failText, "dank_ui.medium", w / 2, h / 2, CREAM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	if !overlay.card then
		draw.SimpleText("Door " .. overlay.day, "dank_ui.medium", w / 2, 44, GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Opening...", "dank_ui.medium", w / 2, h - 50, CREAM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if overlay.confetti then DrawConfetti(overlay.confetti, FrameTime()) end

	local flash = overlay.flashAt && 1 - (RealTime() - overlay.flashAt) / 0.25 || 0
	if flash > 0 then
		surface.SetDrawColor(255, 255, 255, 255 * flash)
		surface.DrawRect(0, 0, w, h)
	end
end

local function Claim(frame, day)
	local overlay = vgui.Create("DPanel", frame)
	overlay:SetPos(0, TITLE_BAR)
	overlay:SetSize(frame:GetWide(), frame:GetTall() - TITLE_BAR)
	overlay.start, overlay.day = RealTime(), day
	overlay.Paint = OverlayPaint
	overlay.Think = OverlayThink
	overlay.spinner = Spinner(overlay)

	pending = {day = day, start = RealTime(), overlay = overlay}
	surface.PlaySound(SOUND_OPEN)
	surface.PlaySound(SOUND_SPIN)

	net.Start("Advent.Claim")
		net.WriteUInt(day, 5)
	net.SendToServer()
end

local function Door(parent, frame, day)
	local door = vgui.Create("DButton", parent)
	door:SetText("")
	door:NoClipping(true)
	door.day = day
	door.Paint = function(self, w, h)
		local doorState = DoorState(day)
		if doorState == "opened" then
			OpenedDoor(w, h, day)
		elseif doorState == "missed" then
			MissedDoor(w, h, day)
		else
			if doorState == "today" then Glow(w, h) end
			ClosedDoor(w, h, day, doorState)
			if doorState == "today" && self:IsHovered() then DankUI.DrawBox(0, 0, w, h, HOVER) end
		end
	end
	door.Think = function(self)
		self:SetCursor(DoorState(day) == "today" && "hand" || "arrow")
	end
	door.OnCursorEntered = function()
		if DoorState(day) == "today" then surface.PlaySound(SOUND_HOVER) end
	end
	door.DoClick = function()
		if pending || DoorState(day) != "today" then return end
		Claim(frame, day)
	end
	return door
end

local function LayoutDoors(grid, doors)
	local rows = math.ceil(LAST_DAY / COLUMNS)
	local w = (grid:GetWide() - GAP * (COLUMNS - 1)) / COLUMNS
	local h = (grid:GetTall() - GAP * (rows - 1)) / rows
	for i, door in ipairs(doors) do
		local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
		door:SetPos(math.floor(column * (w + GAP)), math.floor(row * (h + GAP)))
		door:SetSize(math.floor(w), math.floor(h))
	end
end

local function Garland(frame, x, y, w)
	local strip = vgui.Create("DPanel", frame)
	strip:SetPos(x, y)
	strip:SetSize(w, 30)
	strip:SetMouseInputEnabled(false)
	strip.Paint = function(self, stripWidth, stripHeight)
		local now = RealTime()
		surface.SetDrawColor(WIRE)
		local previousX, previousY = 0, 4
		for wireX = 6, stripWidth, 6 do
			local wireY = 4 + 9 * math.sin(wireX / 70 * math.pi) ^ 2
			surface.DrawLine(previousX, previousY, wireX, wireY)
			previousX, previousY = wireX, wireY
		end
		for bulb = 0, math.floor((stripWidth - 20) / 34) do
			local bulbX = 10 + bulb * 34
			local bulbY = 10 + 9 * math.sin(bulbX / 70 * math.pi) ^ 2
			local colour = BULBS[bulb % #BULBS + 1]
			local glow = 0.55 + 0.45 * math.sin(now * 2 + bulb * 1.7)
			draw.RoundedBox(8, bulbX - 8, bulbY - 8, 16, 16, Color(colour.r, colour.g, colour.b, 90 * glow))
			draw.RoundedBox(4, bulbX - 4, bulbY - 5, 8, 10, Color(colour.r, colour.g, colour.b, 150 + 105 * glow))
		end
	end
end

local function Snowfall(frame, w, h)
	local snow = vgui.Create("DPanel", frame)
	snow:SetPos(0, TITLE_BAR)
	snow:SetSize(w, h - TITLE_BAR)
	snow:SetMouseInputEnabled(false)
	local flakes = {}
	for i = 1, FLAKES do
		flakes[i] = {x = math.Rand(0, w), y = math.Rand(0, h), speed = math.Rand(14, 34), size = math.random(2, 4), drift = math.Rand(0, math.pi * 2), alpha = math.random(40, 110)}
	end
	snow.Paint = function(self, snowWidth, snowHeight)
		local delta, now = FrameTime(), RealTime()
		for _, flake in ipairs(flakes) do
			flake.y = flake.y + flake.speed * delta
			if flake.y > snowHeight then flake.y, flake.x = -4, math.Rand(0, snowWidth) end
			surface.SetDrawColor(255, 255, 255, flake.alpha)
			surface.DrawRect(flake.x + math.sin(now + flake.drift) * 6, flake.y, flake.size, flake.size)
		end
	end
end

local function Header(frame, w)
	local title = DankUI.CreateLabel(frame, "Advent Calendar", "dank_ui.30")
	title:SetPos(24, TITLE_BAR + 10)

	local subtitle = DankUI.CreateLabel(frame, "One door a day from 1 to 25 December. Open it that day or it's gone.", "dank_ui.small")
	subtitle:SetPos(24, title:GetY() + title:GetTall() + 2)
	subtitle:SetTextColor(MUTED)

	local status = vgui.Create("DPanel", frame)
	status:SetSize(math.min(330, w * 0.4), 38)
	status:SetPos(w - status:GetWide() - 24, TITLE_BAR + 14)
	status.Paint = function(self, statusWidth, statusHeight)
		DankUI.DrawOutlinedBox(0, 0, statusWidth, statusHeight, DankUI.Panel, DankUI.Outline)
		local left, right = StatusText()
		draw.SimpleText(left, "dank_ui.small", 12, statusHeight / 2, GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(right, "dank_ui.small", statusWidth - 12, statusHeight / 2, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	status.Think = function()
		if state.asked || state.today < 1 || state.today >= LAST_DAY || NextLeft() > 0 then return end

		state.asked = true
		RunConsoleCommand("_advent_menu")
	end

	return subtitle:GetY() + subtitle:GetTall()
end

local function Footer(frame, w, h)
	local footer = vgui.Create("DPanel", frame)
	footer:SetPos(0, h - 46)
	footer:SetSize(w, 46)
	footer.Paint = function(self, footerWidth, footerHeight)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawLine(0, 0, footerWidth, 0)
		local x = 24
		for _, entry in ipairs(LEGEND) do
			DankUI.DrawBox(x, footerHeight / 2 - 7, 14, 14, entry[2])
			draw.SimpleText(entry[1], "dank_ui.small", x + 20, footerHeight / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + 110
		end
		if footerWidth >= 880 then
			draw.SimpleText("Today's door unlocks after 30 minutes on the server.", "dank_ui.small", footerWidth - 24, footerHeight / 2, MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
end

local function OpenFrame()
	local w, h = math.floor(math.Clamp(ScrW() * 0.55, 640, 1100)), math.floor(math.Clamp(ScrH() * 0.75, 540, 860))
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(w, h)
	frame:Center()
	frame:SetTitle("Advent Calendar")
	frame.OnRemove = function()
		pending = nil
	end
	Christmas.Advent.Frame = frame

	local top = Header(frame, w)
	Garland(frame, 20, top + 6, w - 40)

	local grid = vgui.Create("DPanel", frame)
	grid:SetPos(24, top + 42)
	grid:SetSize(w - 48, h - top - 42 - 58)
	grid:SetPaintBackground(false)

	local doors = {}
	for i, day in ipairs(DOOR_ORDER) do
		doors[i] = Door(grid, frame, day)
	end
	LayoutDoors(grid, doors)
	frame.Doors = doors

	Footer(frame, w, h)
	Snowfall(frame, w, h)
end

Christmas.Advent.DoorState = DoorState
Christmas.Advent.StatusText = StatusText
Christmas.Advent.Draw = {Box = DankUI.DrawBox, SnowCap = SnowCap, Pill = Pill, Lock = Lock, Tick = Tick, Glow = Glow, Coin = DrawCoin, Present = DrawPresent, Model = OrbitModel, Garland = Garland, Snowfall = Snowfall}

net.Receive("Advent.Menu", function()
	state.today = net.ReadUInt(5)
	state.claimed = {}
	for day = 1, LAST_DAY do
		state.claimed[day] = net.ReadBool()
	end
	state.wait = net.ReadUInt(12)
	state.nextDay = net.ReadUInt(17)
	state.at = RealTime()
	state.asked = nil

	if !IsValid(Christmas.Advent.Frame) then OpenFrame() end
end)

net.Receive("Advent.Opened", function()
	local day = net.ReadUInt(5)
	if !pending then return end
	if day == 0 then
		pending.refused = true
		return
	end
	if day != pending.day then return end

	pending.result = {given = net.ReadString(), icon = net.ReadString()}
end)

