-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_playtime.lua
local TIERS = Christmas.Playtime.Tiers
local Draw = Christmas.Advent.Draw
local COLUMNS = 4
local GAP = 10
local TITLE_BAR = 30
local TRACK_PAD = 24

local RED, GREEN = Color(128, 34, 40), Color(30, 86, 52)
local GOLD, GOLD_DIM = Color(232, 186, 82), Color(190, 160, 100)
local GOLD_TEXT = Color(40, 26, 8)
local CREAM = Color(255, 240, 205)
local MUTED = Color(150, 150, 150)
local CHECK = Color(60, 160, 90)
local LOCK = Color(205, 205, 205)
local CLAIMED_BG = Color(26, 26, 26)
local TRACK = Color(58, 58, 58)
local SHADE = Color(0, 0, 0, 70)
local LEGEND = {{"Claimed", CHECK}, {"Next", GOLD}, {"Locked", LOCK}}

local state = {minutes = 0, tier = 0}

local function Duration(minutes)
	return math.floor(minutes / 60) .. "h " .. minutes % 60 .. "m"
end

local function TierState(tier)
	if tier <= state.tier then return "claimed" end
	if tier == state.tier + 1 then return "next" end

	return "locked"
end

local function MinutesLeft(tier)
	return math.max(TIERS[tier].hours * 60 - state.minutes, 0)
end

local function StatusText()
	local nextTier = TIERS[state.tier + 1]
	if !nextTier then return Duration(state.minutes) .. " played", "All earned!" end

	return Duration(state.minutes) .. " played", "Next: " .. nextTier.hours .. " hours"
end

local function PaintCard(self, w, h)
	local tierState = TierState(self.tier)
	local entry = TIERS[self.tier]
	if tierState == "claimed" then
		Draw.Box(0, 0, w, h, CLAIMED_BG)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	else
		if tierState == "next" then Draw.Glow(w, h) end
		Draw.Box(0, 0, w, h, self.tier % 2 == 1 && RED || GREEN)
		Draw.SnowCap(w)
	end
	draw.SimpleText(entry.hours .. " hours", "dank_ui.30", w / 2, 30, tierState == "locked" && GOLD_DIM || CREAM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(entry.reward.short, "dank_ui.small", w / 2, h - 48, tierState == "claimed" && MUTED || DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function PaintCardState(self, w, h)
	local tierState = TierState(self.tier)
	if tierState == "claimed" then
		Draw.Tick(w / 2 - 38, h - 20)
		draw.SimpleText("Claimed", "dank_ui.small", w / 2 - 22, h - 20, CHECK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end
	if tierState == "next" then
		surface.SetDrawColor(GOLD)
		surface.DrawOutlinedRect(0, 0, w, h, 3)
		local left = MinutesLeft(self.tier)
		Draw.Pill(w / 2, h - 20, left > 0 && Duration(left) .. " to go" || "Reached!", GOLD, GOLD_TEXT)
		return
	end

	Draw.Box(0, 0, w, h, SHADE)
	Draw.Lock(w / 2 - 30, h - 22)
	draw.SimpleText("Locked", "dank_ui.small", w / 2 - 20, h - 20, LOCK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function Card(parent, tier)
	local card = vgui.Create("DPanel", parent)
	card:NoClipping(true)
	card.tier = tier
	card.Paint = PaintCard
	card.PaintOver = PaintCardState
	return card
end

local function CardArt(card, size)
	local reward = TIERS[card.tier].reward
	local x = card:GetWide() / 2 - size / 2
	if reward.icon == "model" && file.Exists(reward.model, "GAME") then return Draw.Model(card, reward.model, x, 54, size, function() return 40 end) end

	local art = vgui.Create("DPanel", card)
	art:SetPos(x, 54)
	art:SetSize(size, size)
	art:SetMouseInputEnabled(false)
	art.Paint = function(self, artWidth, artHeight)
		if reward.icon == "tokens" then return Draw.Coin(artWidth, artHeight) end

		Draw.Present(artWidth, artHeight, 1)
	end
	return art
end

local function LayoutCards(grid, cards)
	local rows = math.ceil(#cards / COLUMNS)
	local w = (grid:GetWide() - GAP * (COLUMNS - 1)) / COLUMNS
	local h = (grid:GetTall() - GAP * (rows - 1)) / rows
	local size = math.floor(math.max(math.min(w - 40, h - 120), 40))
	for i, card in ipairs(cards) do
		local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
		card:SetPos(math.floor(column * (w + GAP)), math.floor(row * (h + GAP)))
		card:SetSize(math.floor(w), math.floor(h))
		CardArt(card, size)
	end
end

local function Track(frame, x, y, w)
	local track = vgui.Create("DPanel", frame)
	track:SetPos(x, y)
	track:SetSize(w, 46)
	track:SetMouseInputEnabled(false)
	track.Paint = function(self, trackWidth, trackHeight)
		local last = TIERS[#TIERS].hours
		local span = trackWidth - TRACK_PAD * 2
		Draw.Box(TRACK_PAD, 10, span, 8, TRACK)
		Draw.Box(TRACK_PAD, 10, span * math.min(state.minutes / (last * 60), 1), 8, GOLD)
		for _, entry in ipairs(TIERS) do
			local markerX = TRACK_PAD + span * entry.hours / last
			local reached = state.minutes >= entry.hours * 60
			draw.RoundedBox(7, markerX - 7, 7, 14, 14, reached && GOLD || TRACK)
			draw.SimpleText(entry.hours .. "h", "dank_ui.small", markerX, 34, reached && GOLD || MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	return track
end

local function Header(frame, w)
	local title = DankUI.CreateLabel(frame, "Christmas Playtime", "dank_ui.30")
	title:SetPos(24, TITLE_BAR + 10)

	local subtitle = DankUI.CreateLabel(frame, "Rewards for active hours this Christmas. Idle time doesn't count.", "dank_ui.small")
	subtitle:SetPos(24, title:GetY() + title:GetTall() + 2)
	subtitle:SetTextColor(MUTED)

	local status = vgui.Create("DPanel", frame)
	status:SetSize(math.min(340, w * 0.4), 30)
	status:SetPos(w - status:GetWide() - 24, TITLE_BAR + 10)
	status.Paint = function(self, statusWidth, statusHeight)
		DankUI.DrawOutlinedBox(0, 0, statusWidth, statusHeight, DankUI.Panel, DankUI.Outline)
		local left, right = StatusText()
		draw.SimpleText(left, "dank_ui.small", 12, statusHeight / 2, GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(right, "dank_ui.small", statusWidth - 12, statusHeight / 2, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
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
			Draw.Box(x, footerHeight / 2 - 7, 14, 14, entry[2])
			draw.SimpleText(entry[1], "dank_ui.small", x + 20, footerHeight / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + 110
		end
		if footerWidth >= 880 then
			draw.SimpleText("Rewards are added to your account automatically.", "dank_ui.small", footerWidth - 24, footerHeight / 2, MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
end

local function OpenFrame()
	local w, h = math.floor(math.Clamp(ScrW() * 0.55, 640, 1100)), math.floor(math.Clamp(ScrH() * 0.75, 540, 860))
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(w, h)
	frame:Center()
	frame:SetTitle("Christmas Playtime")
	Christmas.Playtime.Frame = frame

	local top = Header(frame, w)
	Draw.Garland(frame, 20, top + 6, w - 40)
	Track(frame, 24, top + 42, w - 48)

	local grid = vgui.Create("DPanel", frame)
	grid:SetPos(24, top + 96)
	grid:SetSize(w - 48, h - top - 96 - 58)
	grid:SetPaintBackground(false)

	local cards = {}
	for tier in ipairs(TIERS) do
		cards[tier] = Card(grid, tier)
	end
	LayoutCards(grid, cards)
	frame.Cards = cards

	Footer(frame, w, h)
	Draw.Snowfall(frame, w, h)
end

net.Receive("Christmas.Playtime.Menu", function()
	state.minutes = net.ReadUInt(17)
	state.tier = net.ReadUInt(4)

	if !IsValid(Christmas.Playtime.Frame) then OpenFrame() end
end)

