-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/gambling/cl_gambling.lua
Gambling.CLR = {
	base = DankUI.Background,
	surface = DankUI.FrameBG,
	card = DankUI.Panel,
	cardHover = Color(61, 61, 61),
	border = DankUI.Outline,
	divider = Color(55, 55, 55, 110),
	accent = DankUI.CloudBlue,
	accentDim = DankUI.CloudBlueLight,
	gold = Color(235, 140, 0),
	green = Color(80, 200, 120),
	red = Color(220, 80, 80),
	blue = DankUI.CloudBlueLight,
	white = DankUI.TextColor,
	muted = Color(150, 150, 150),
	textDim = Color(190, 190, 190),
}

function Gambling.Radius()
	return 0
end

local function GetMenu()
	return Gambling._ClientMenu
end

local function SetMenu(fr)
	Gambling._ClientMenu = fr
end

local rowH = 62

local function OpenGame(key)
	local menu = GetMenu()
	if IsValid(menu) then
		menu:Close()
	end
	net.Start("Gambling.Open")
	net.WriteString(key)
	net.SendToServer()
end

local function BuildRow(scroll, game)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(rowH)
	row:SetMouseInputEnabled(true)
	row:SetCursor("hand")
	row.Paint = function(s, w, h)
		local hovered = s:IsHovered()
		draw.RoundedBox(0, 0, 0, w, h, hovered and Gambling.CLR.cardHover or DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
		if hovered then
			draw.RoundedBox(0, 0, 0, 3, h, Gambling.CLR.accent)
		end
	end
	row.OnMousePressed = function()
		OpenGame(game.key)
	end

	local name = DankUI.CreateLabel(row, game.name, "dank_ui.medium")
	name:SetPos(14, 8)
	name:SetMouseInputEnabled(false)

	local tagline = DankUI.CreateLabel(row, game.tagline, "dank_ui.small")
	tagline:SetPos(14, 38)
	tagline:SetTextColor(Gambling.CLR.muted)
	tagline:SetMouseInputEnabled(false)

	scroll:AddItem(row)
end

function Gambling.OpenMenu()
	local menu = GetMenu()
	if IsValid(menu) then
		menu:Close()
		return
	end

	local w = math.Clamp(ScrW() * 0.3, 400, 540)
	local h = math.Clamp(ScrH() * 0.55, 420, 620)

	menu = vgui.Create("dank_ui.frame")
	SetMenu(menu)
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Gambling")

	local scroll = vgui.Create("dank_ui.scroll", menu)
	scroll:SetPos(10, 40)
	scroll:SetSize(w - 20, h - 50)
	scroll:SetSpacing(4)

	for _, game in ipairs(Gambling.Games) do
		BuildRow(scroll, game)
	end
end

net.Receive("Gambling.Menu", function()
	Gambling.OpenMenu()
end)

if IsValid(Gambling._ClientMenu) then
	Gambling._ClientMenu:Remove()
	Gambling._ClientMenu = nil
end

