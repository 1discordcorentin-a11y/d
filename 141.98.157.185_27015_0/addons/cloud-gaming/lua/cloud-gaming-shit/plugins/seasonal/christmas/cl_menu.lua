-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_menu.lua
local TIERS = Christmas.Playtime.Tiers
local Draw = Christmas.Advent.Draw
local LAST_DAY = 25
local GAP = 10
local TITLE_BAR = 30
local TODAY_TALL = 140
local FOOTER_TALL = 46
local BUTTON_WIDE, BUTTON_TALL = 150, 30
local WIDE_GRID = 900

local RED, GREEN = Color(128, 34, 40), Color(30, 86, 52)
local GOLD = Color(232, 186, 82)
local CREAM = Color(255, 240, 205)
local MUTED = Color(150, 150, 150)
local TRACK = Color(58, 58, 58)
local MARKERS = {RED, GREEN, GOLD}

local EVENTS = {
	{"Christmas Trees", "Grab the presents under the Christmas trees. Press E on an empty tree to see when the next one appears."},
	{"Present Airdrop", "About every hour, presents drop at the fountain. Get there quick to grab one."},
	{"The Grinch", "The Grinch sneaks around stealing presents. Stop him before he gets away and grab the presents he drops."},
	{"Snowman Boss", "A Snowman Boss shows up about every hour. Everyone who damages it earns Gift Shop points."},
	{"Blizzard", "Every hour or two a blizzard rolls in. Outside, the wind slows you down and magic swords stop working."},
	{"Christmas Jobs", "Play as Santa, Santa's Elf or the Grinch from F4. Santa's side and the Grinch can kill each other on sight."},
	{"Christmas Crate", "Spend Gift Shop points on a Christmas Crate in the Gift Shop (!giftshop) for Christmas hats and candy cane weapons."},
	{"Token Store", "Look for the candy cane sword, Christmas knives and the snowball thrower in the token store."},
}

local state = {day = 0, wait = 0, at = 0, minutes = 0, tier = 0}
local menu

local function FontTall(font)
	surface.SetFont(font)
	local _, tall = surface.GetTextSize("Ay")
	return tall
end

local function Duration(minutes)
	return math.floor(minutes / 60) .. "h " .. minutes % 60 .. "m"
end

local function WaitLeft()
	return state.wait - (RealTime() - state.at)
end

local function AdventStatus()
	if !state.adventLoaded then return "Open it to see today's door.", "A new door every day." end
	if state.day < 1 then return "First door opens 1 December.", "A new door every day." end
	if state.day > LAST_DAY then return "Advent is over.", "See you next year!" end
	if state.claimed then return "Door " .. state.day .. " is open!", state.day == LAST_DAY && "Merry Christmas!" || "Come back tomorrow!" end
	if WaitLeft() > 0 then return "Door " .. state.day .. " opens in " .. math.ceil(WaitLeft() / 60) .. " min.", "Needs 30 minutes online." end

	return "Door " .. state.day .. " is ready to open!", "Open it today or it's gone."
end

local function PlaytimeStatus()
	if !state.playtimeLoaded then return "Open it to see your progress.", "Rewards for active hours." end

	local nextTier = TIERS[state.tier + 1]
	if !nextTier then return Duration(state.minutes) .. " played", "Every reward earned!" end

	return Duration(state.minutes) .. " of " .. nextTier.hours .. "h played", "Next: " .. nextTier.reward.short
end

local function PlaytimeFraction()
	local nextTier = TIERS[state.tier + 1]
	if !nextTier then return 1 end

	local reached = state.tier > 0 && TIERS[state.tier].hours * 60 || 0
	return math.Clamp((state.minutes - reached) / (nextTier.hours * 60 - reached), 0, 1)
end

local function Header(frame)
	local title = DankUI.CreateLabel(frame, "Merry Christmas!", "dank_ui.30")
	title:SetPos(24, TITLE_BAR + 10)

	local subtitle = DankUI.CreateLabel(frame, "Here's everything going on this Christmas.", "dank_ui.small")
	subtitle:SetPos(24, title:GetY() + title:GetTall() + 2)
	subtitle:SetTextColor(MUTED)

	return subtitle:GetY() + subtitle:GetTall()
end

local function TodayCard(frame, x, y, w, colour, title, status)
	local card = vgui.Create("DPanel", frame)
	card:SetPos(x, y)
	card:SetSize(w, TODAY_TALL)
	card.Paint = function(self, cardWidth, cardHeight)
		Draw.Box(0, 0, cardWidth, cardHeight, colour)
		Draw.SnowCap(cardWidth)
		draw.SimpleText(title, "dank_ui.20", 16, 16, CREAM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local first, second = status()
		draw.SimpleText(first, "dank_ui.small", 16, 48, GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(second, "dank_ui.small", 16, 70, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	return card
end

local function CardButton(card, text, command)
	local button = vgui.Create("DButton", card)
	button:SetSize(BUTTON_WIDE, BUTTON_TALL)
	button:SetPos(16, TODAY_TALL - BUTTON_TALL - 16)
	button:SetText(text)
	button.DoClick = function()
		RunConsoleCommand(command)
	end
	return button
end

local function ProgressBar(card, button)
	local x = button:GetX() + button:GetWide() + 16
	local bar = vgui.Create("DPanel", card)
	bar:SetPos(x, button:GetY() + BUTTON_TALL / 2 - 4)
	bar:SetSize(card:GetWide() - x - 16, 8)
	bar:SetMouseInputEnabled(false)
	bar.Paint = function(self, barWidth, barHeight)
		Draw.Box(0, 0, barWidth, barHeight, TRACK)
		Draw.Box(0, 0, barWidth * PlaytimeFraction(), barHeight, GOLD)
	end
end

local function Today(frame, x, y, w)
	local half = math.floor((w - GAP) / 2)
	local advent = TodayCard(frame, x, y, half, RED, "Advent Calendar", AdventStatus)
	CardButton(advent, "Open calendar", "_advent_menu")

	local playtime = TodayCard(frame, x + half + GAP, y, w - half - GAP, GREEN, "Playtime Rewards", PlaytimeStatus)
	ProgressBar(playtime, CardButton(playtime, "Open rewards", "_christmas_playtime_menu"))
end

local function WrapLines(text, width)
	local lines = {}
	for _, line in ipairs(DankUI.WordWrap("dank_ui.small", text, width)) do
		if string.Trim(line) != "" then table.insert(lines, line) end
	end
	return lines
end

local function EventCard(row, index, lines, fonts)
	local card = vgui.Create("DPanel", row)
	card.Paint = function(self, cardWidth, cardHeight)
		DankUI.DrawOutlinedBox(0, 0, cardWidth, cardHeight, DankUI.Panel, DankUI.Outline)
		Draw.SnowCap(cardWidth)
		Draw.Box(12, 16 + fonts.title / 2 - 6, 12, 12, MARKERS[(index - 1) % #MARKERS + 1])
		draw.SimpleText(EVENTS[index][1], "dank_ui.20", 32, 16, CREAM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		for i, line in ipairs(lines) do
			draw.SimpleText(line, "dank_ui.small", 12, 22 + fonts.title + (i - 1) * fonts.line, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
	return card
end

local function FillEvents(scroll, w)
	local columns = w >= WIDE_GRID && 4 || 2
	local cardWide = math.floor((w - GAP * (columns - 1)) / columns)
	local fonts = {title = FontTall("dank_ui.20"), line = FontTall("dank_ui.small")}
	local wrapped, most = {}, 1
	for index, entry in ipairs(EVENTS) do
		wrapped[index] = WrapLines(entry[2], cardWide - 24)
		most = math.max(most, #wrapped[index])
	end
	local cardTall = 22 + fonts.title + most * fonts.line + 14

	local row
	for index in ipairs(EVENTS) do
		local column = (index - 1) % columns
		if column == 0 then
			row = vgui.Create("DPanel", scroll)
			row:SetTall(cardTall)
			row:SetPaintBackground(false)
			scroll:AddItem(row)
		end
		local card = EventCard(row, index, wrapped[index], fonts)
		card:SetPos(column * (cardWide + GAP), 0)
		card:SetSize(cardWide, cardTall)
	end
end

local function WhatsOn(frame, x, y, w, h)
	local label = DankUI.CreateLabel(frame, "What's on", "dank_ui.20")
	label:SetPos(x, y)

	local scroll = vgui.Create("dank_ui.scroll", frame)
	scroll:SetPos(x, y + label:GetTall())
	scroll:SetSize(w, h - label:GetTall())
	scroll:SetSpacing(GAP)
	FillEvents(scroll, w)
end

local function Footer(frame, w, h)
	local footer = vgui.Create("DPanel", frame)
	footer:SetPos(0, h - FOOTER_TALL)
	footer:SetSize(w, FOOTER_TALL)
	footer.Paint = function(self, footerWidth, footerHeight)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawLine(0, 0, footerWidth, 0)
		draw.SimpleText("Type !christmas to open this again.", "dank_ui.small", 24, footerHeight / 2, MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local close = vgui.Create("DButton", footer)
	close:SetSize(BUTTON_WIDE, BUTTON_TALL)
	close:SetPos(w - BUTTON_WIDE - 24, (FOOTER_TALL - BUTTON_TALL) / 2)
	close:SetText("Close")
	close.DoClick = function()
		frame:Close()
	end
end

local function OpenFrame()
	local w, h = math.floor(math.Clamp(ScrW() * 0.55, 640, 1100)), math.floor(math.Clamp(ScrH() * 0.75, 540, 860))
	menu = vgui.Create("dank_ui.frame")
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Christmas")

	local top = Header(menu)
	Draw.Garland(menu, 20, top + 6, w - 40)
	Today(menu, 24, top + 42, w - 48)
	local listTop = top + 42 + TODAY_TALL + 14
	WhatsOn(menu, 24, listTop, w - 48, h - listTop - FOOTER_TALL - 12)
	Footer(menu, w, h)
	Draw.Snowfall(menu, w, h)
end

net.Receive("Christmas.Menu", function()
	state.day = net.ReadUInt(5)
	state.adventLoaded = net.ReadBool()
	state.claimed = net.ReadBool()
	state.wait = net.ReadUInt(12)
	state.playtimeLoaded = net.ReadBool()
	state.minutes = net.ReadUInt(17)
	state.tier = net.ReadUInt(4)
	state.at = RealTime()

	if !IsValid(menu) then OpenFrame() end
end)

hook.Add("InitPostEntity", "Christmas.Menu", function()
	RunConsoleCommand("_christmas_menu")
end)

