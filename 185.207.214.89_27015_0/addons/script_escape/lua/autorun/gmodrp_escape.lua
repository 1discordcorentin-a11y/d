-- oink.industries
-- lua source: addons/script_escape/lua/autorun/gmodrp_escape.lua

// Escape for agagicRP, made by zohartdev (https://discord.gg/FnhSJcAJcB) in 2022

if(SERVER)then

	resource.AddFile("resource/fonts/VKSansDisplay-Bold.ttf")
	resource.AddFile("resource/fonts/VKSansDisplay-DemiBold.ttf")
	resource.AddFile("resource/fonts/VKSansDisplay-Medium.ttf")
	resource.AddFile("resource/fonts/VKSansDisplay-Regular.ttf")

	return
end

if file.Exists('vg/addons/escape/vg_addon.lua', 'LUA') then return end

// FUNCS

local _b = ScrW()
local function ss(a)
	return a / 1920 * _b
end

file.CreateDir("imgur")
local imgurCache, matPlaceholder = {}, Material("icon16/error.png")
function ImgurImage(filename, params)
    if (imgurCache[filename]) then return imgurCache[filename] end
    if (file.Exists("imgur/"..filename, "DATA")) then
        local mat = Material("data/imgur/"..filename, params)
        imgurCache[filename] = mat
        return mat
    end

    http.Fetch("https://i.imgur.com/"..filename, function(body)
        file.Write("imgur/"..filename, body)
        if (file.Exists("imgur/"..filename, "DATA")) then
            imgurCache[filename] = Material("data/imgur/"..filename, params)
        end
    end)

    return imgurCache[filename] || matPlaceholder
end

hook.Add("OnScreenSizeChanged", "MRPDM", function()
	_b = ScrW()
end)

local function getMat(path, params)
	return WebMaterial("materials/mrp_esc/" .. path .. ".png", "smooth mips " .. (params || ""))
end

local function LerpColor(ft, clr, to)
	clr.r, clr.g, clr.b = Lerp(ft, clr.r, to.r), Lerp(ft, clr.g, to.g), Lerp(ft, clr.b, to.b)
end

local blur = Material("pp/blurscreen")
function drawBlur(panel, amount)
	local x, y = panel:LocalToScreen(0, 0)
	local scrW, scrH = ScrW(), ScrH()
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(blur)

	for i = 1, 3 do
		blur:SetFloat("$blur", (i / 3) * (amount or 6))
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
	end
end

local function timeString(time)
	local h = math.floor(time / 3600)
	local m = math.floor((time - math.floor(h * 3600)) / 60)

	return h .. "ч. " .. m .. "м. " .. math.floor(time - h * 3600 - m * 60) .. "с."
end

// FONTS

surface.CreateFont("MRPESC::PlayerName", {
	font = "VK Sans Display Medium",
	size = ss(30),
	extended = true
})

surface.CreateFont("MRPESC::PlayerTime", {
	font = "VK Sans Display Regular",
	size = ss(20),
	extended = true
})

surface.CreateFont("MRPESC::ServerTitle", {
	font = "VK Sans Display Bold",
	size = ss(38),
	extended = true
})

surface.CreateFont("MRPESC::Button", {
	font = "VK Sans Display Bold",
	size = ss(23),
	extended = true
})

surface.CreateFont("MRPESC::ButtonSmall", {
	font = "VK Sans Display Bold",
	size = ss(17),
	extended = true
})

surface.CreateFont("MRPESC::ServerOnline", {
	font = "VK Sans Display Bold",
	size = ss(15),
	extended = true
})

// VARS

local clr_gold = Color(242, 201, 76)

local esc_servers = {
	{
		bg = ImgurImage("4l1sXIJ.png"),
		maxonline = 128,
		ip = "185.207.214.89:27015",
	},
	--{
	--	bg = ImgurImage("3EkeVTN.png"),
	--	maxonline = 128,
	--	ip = "212.22.93.145:27018",
	--},
	--{
	--	bg = ImgurImage("LvuB9QR.png"),
	--	maxonline = 128,
	--	ip = "212.22.93.116:28015",
	--},
}

local esc_sale = {
	-- bg = ImgurImage("A0jSzL3.png"),
	bg = ImgurImage("3W180pj.png"),
	-- callback = function() gui.OpenURL("https://discord.gg/ddaYdet9h6/") end,
	callback = function()
		local url = mb.GetSocialURL('telegram')
		if url then gui.OpenURL(url) end
	end,
  }

local mat_bgmain = getMat("bg_main")

// MENU

local mat_bg = getMat("bg")
escapeVGUI = nil

function closeESC()
	escapeVGUI:Stop()
	escapeVGUI:AlphaTo(0, .2, 0, function() escapeVGUI:Remove() end)
end

local esc_buttons = {
	{
		{
			name = "ОТКЛЮЧИТЬСЯ",
			callback = function() RunConsoleCommand("disconnect") end,
			clr = Color(30, 5, 5),
			textclr = Color(255, 63, 63),
		},
		{
			name = "НАСТРОЙКИ",
			callback = function() closeESC() gui.ActivateGameUI() RunConsoleCommand("gamemenucommand", "OpenOptionsDialog") end,
		},
	},
	{
		{
			name = "СКАЧАТЬ КОНТЕНТ",
			callback = function() gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=1960421047") end,
			textclr = clr_gold
		},
		{
			name = "ПРАВИЛА",
			callback = function() gui.OpenURL("https://docs.google.com/document/d/1g0s7M92wKzdItOEwfLC8S2wzlpGX4yvmdcKyIOg0ZZE/edit?clckid=cfbeddcf&tab=t.0") end,
			textclr = clr_gold
		},
	},
	{
		{
			name = "ДОНАТ",
			callback = function() RunConsoleCommand("say", "/donate") end,
			bg = mat_bg,
			textclr = color_black
		},
	},
	{
		{
			name = "ОТКРЫТЬ СТАРОЕ МЕНЮ",
			callback = function() closeESC() gui.ActivateGameUI() end
		},
		{
			name = "НАЙТИ СЕТЕВУЮ ИГРУ",
			callback = function() closeESC() gui.ActivateGameUI() RunConsoleCommand("gamemenucommand", "OpenServerBrowser") end
		},
	},
}

local function buildESC()
	if(IsValid(escapeVGUI))then escapeVGUI:Remove() end

	local scrW, scrH, ply = ScrW(), ScrH(), LocalPlayer()

	escapeVGUI = vgui.Create("EditablePanel")
	escapeVGUI:SetPos(0, 0)
	escapeVGUI:SetSize(scrW, scrH)

	local avatar = vgui.Create("AvatarImage", escapeVGUI)
	avatar:SetPos(ss(60), ss(60))
	avatar:SetSize(ss(83), ss(83))
	avatar:SetPlayer(ply, 128)

	local curW, curH, curS, curO = ss(378), ss(83), ss(20), ss(60)
	local curX, curY = curO, scrH - curO - curH

	for k, v in ipairs(esc_buttons) do
		for i, j in ipairs(v) do
			local btn = vgui.Create("MRPESC::Button", escapeVGUI)
			btn:SetPos(curX, curY)
			btn:SetSize(curW, curH)
			btn.text, btn.font, btn.clr, btn.bg, btn.textclr, btn.DoClick = j.name, "MRPESC::Button", j.clr, j.bg, j.textclr, j.callback

			curY = curY - curH
		end

		curY = curY - curS
	end

	local serverTitle = markup_Parse("<font=MRPESC::ServerTitle><color=255,255,255>GmodRP</color></font>")
	function escapeVGUI:Paint(w, h)
		drawBlur(self, 3)

		surface.SetDrawColor(0, 0, 0, 140)
		surface.DrawRect(0, 0, w, h)

		surface.SetMaterial(mat_bgmain)
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(0, 0, w, h)

		draw.SimpleText(ply:Nick(), "MRPESC::PlayerName", ss(171), ss(70))
		draw.SimpleText(ba.str.FormatTime(ply:GetPlayTime()), "MRPESC::PlayerTime", ss(173), ss(107))

		local x = w - ss(749)
		draw.SimpleText("НАШИ СЕРВЕРА", "MRPESC::PlayerName", x, ss(18))
		//if(esc_sale)then draw.SimpleText("АКТИВНЫЕ АКЦИИ", "MRPESC::PlayerName", x, h - ss(280)) end

		serverTitle:Draw(ss(249), curY + curH - ss(76), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 255, TEXT_ALIGN_CENTER)

		local level = ply:GetLevel()
		RNDX.DrawMaterial(0, 300, 50, 100, 100, color_white, LEVELS:GetLevelIcon(level))
		draw.SimpleText(level, 'donate.bold.27', 350, 100, color_white, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end

	local curX, curY, curW, curH, curS = scrW - ss(747), ss(110), ss(687), ss(220), ss(10)
	for k, v in ipairs(esc_servers) do
		local server = vgui.Create("MRPESC::ServerTile", escapeVGUI)
		server:SetPos(curX, curY - 60)
		server:SetSize(curW, curH - 70)
		server:SetServer(v.bg, v.ip, v.maxonline, k)

		curY = curY + curH + curS - 70
	end

	if(esc_sale and mb.GetSocialURL('telegram')) then
		local sale, o = vgui.Create("MRPESC::Sale", escapeVGUI), ss(60)
		sale:SetPos(scrW - curW - o, scrH - curH - o + 50)
		sale:SetSize(curW, ss(200))
		sale:SetSale(esc_sale.bg, esc_sale.callback)
	end
end

local function openESC()
	if(!IsValid(escapeVGUI))then buildESC() end

	escapeVGUI:Stop()
	escapeVGUI:SetAlpha(0)
	escapeVGUI:MakePopup()
	escapeVGUI:AlphaTo(255, .2)
end

// VGUI

// Button

local PANEL = {}

function PANEL:Init()
	self:SetText("")
	self.a = 220
end

function PANEL:Paint(w, h)
	local a, bg, clr = Lerp(FrameTime()*12, self.a, self:IsDown() && 150 || (self:IsHovered() && 255 || 220)), self.bg, self.clr || color_black
	self.a = a

	if(bg)then
		surface.SetDrawColor(255, 255, 255, a)
		surface.SetMaterial(bg)
		surface.DrawTexturedRect(0, 0, w, h)
	else
		surface.SetDrawColor(clr.r, clr.g, clr.b, a)
		surface.DrawRect(0, 0, w, h)
	end

	draw.SimpleText(self.text, self.font, w/2, h/2, self.textclr || color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPESC::Button", PANEL, "DButton")

// ServerTile

PANEL = {}

local mat_online = getMat("online")
local function titlePaint(self, w, h)
	self.online, self.max = player.GetCount(), game.MaxPlayers()
	drawBlur(self, 5)

	surface.SetDrawColor(0, 0, 0, 160)
	//surface.DrawRect(0, 0, w, h)

	local curX, curY, curW = w - ss(285), ss(20), ss(108)
	surface.DrawRect(curX, curY, curW, ss(43))

	self.title:Draw(ss(26), ss(23))

	local o, s = ss(14), ss(15)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(mat_online)
	surface.DrawTexturedRect(curX + curW - o - s, curY + o, s, s)

	draw.SimpleText(self.online .. " / " .. self.max, "MRPESC::ServerOnline", curX + ss(40), curY + ss(13), color_white, TEXT_ALIGN_CENTER)
end

function PANEL:SetServer(bg, ip, maxplayers, id)
	local title, h = vgui.Create("EditablePanel", self), ss(65)
	title:SetPos(0, self:GetTall() - h)
	title:SetSize(self:GetWide(), h)
	title.Paint = titlePaint

	local connect = vgui.Create("MRPESC::Button", title)
	connect:SetPos(title:GetWide() - ss(167), ss(20))
	connect:SetSize(ss(147), ss(43))
	connect.bg, connect.textclr, connect.text, connect.font = mat_bg, color_black, "ПОДКЛЮЧИТЬСЯ", "MRPESC::ButtonSmall"

	function connect:DoClick()
		permissions.AskToConnect(ip)
	end

	title.max, title.online, self.bg, title.title = maxplayers, player.GetCount(), bg, markup_Parse("<font=MRPESC::ServerTitle><color=255,255,255>GmodRP</color></font>")
end

function PANEL:Paint(w, h)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(self.bg)
	surface.DrawTexturedRect(0, 0, w, h)
end

vgui.Register("MRPESC::ServerTile", PANEL, "EditablePanel")

// Sale

PANEL = {}

function PANEL:Paint(w, h)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(self.bg)
	surface.DrawTexturedRect(0, 0, w, h)
end

function PANEL:SetSale(bg, callback)
	local open = vgui.Create("MRPESC::Button", self)
	open:SetPos(self:GetWide() - ss(167), self:GetTall() - ss(63))
	open:SetSize(ss(147), ss(43))
	open.bg, open.textclr, open.text, open.font = mat_bg, color_black, "ПОДРОБНЕЕ", "MRPESC::ButtonSmall"

	open.DoClick = callback

	self.bg = bg
end

vgui.Register("MRPESC::Sale", PANEL, "EditablePanel")

// HOOKS

local firstPressed
hook.Add("PreRender", "MRPESC::ShowHide", function()
	if (not firstPressed) and input.IsButtonDown(KEY_ESCAPE) then
		firstPressed = true
		if RPBar and RPBar.ConsumeEscape and RPBar.ConsumeEscape() then
			gui.HideGameUI()
			return
		end

		if IsValid(escapeVGUI) then
			closeESC()
		else
			openESC()
		end

		if gui.IsGameUIVisible() then
			gui.HideGameUI()
			return true
		end
	elseif not input.IsButtonDown(KEY_ESCAPE) then
		firstPressed = false
	end
end)

