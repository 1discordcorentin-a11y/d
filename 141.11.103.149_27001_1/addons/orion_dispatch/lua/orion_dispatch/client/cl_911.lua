-- oink.industries
-- lua source: addons/orion_dispatch/lua/orion_dispatch/client/cl_911.lua
-- Orion Dispatch - Client: 911 Menu

-- ─── Constantes ──────────────────────────────────────────────────────────────

local W        = 520
local PAD      = 20
local ROW_H    = 74
local ROW_GAP  = 6
local HEADER_H = 58

local activeMenu = nil
local blurMat    = Material("pp/blurscreen")

-- ─── Fonts ───────────────────────────────────────────────────────────────────

surface.CreateFont("OD_Title",    { font = "Roboto", size = 22, weight = 800 })
surface.CreateFont("OD_Sub",      { font = "Roboto", size = 12, weight = 400 })
surface.CreateFont("OD_Label",    { font = "Roboto", size = 16, weight = 700 })
surface.CreateFont("OD_Count",    { font = "Roboto", size = 13, weight = 500 })
surface.CreateFont("OD_Btn",      { font = "Roboto", size = 16, weight = 800 })
surface.CreateFont("OD_Back",     { font = "Roboto", size = 13, weight = 600 })
surface.CreateFont("OD_MsgLabel", { font = "Roboto", size = 13, weight = 500 })
surface.CreateFont("OD_MsgInput", { font = "Roboto", size = 15, weight = 400 })

-- ─── Palette ─────────────────────────────────────────────────────────────────

local C = {
	bg        = Color(30, 33, 45),
	header    = Color(24, 27, 38),
	row       = Color(38, 42, 58),
	row_hov   = Color(50, 56, 76),
	row_dis   = Color(28, 30, 40),
	sep       = Color(46, 52, 70),
	entry_bg  = Color(22, 25, 36),
	entry_brd = Color(50, 56, 76),
	entry_foc = Color(90, 130, 255),
	btn_g     = Color(34, 150, 80),
	btn_ghov  = Color(44, 180, 100),
	btn_back  = Color(40, 44, 62),
	btn_bhov  = Color(54, 60, 82),
	close_hov = Color(185, 40, 40),
	text      = Color(232, 236, 250),
	muted     = Color(125, 133, 160),
	danger    = Color(215, 65, 65),
	success   = Color(65, 215, 120),
	white     = Color(255, 255, 255),
	icon_dis  = Color(52, 56, 72),
	overlay   = Color(0, 0, 0, 150),
}

-- ─── Helpers ─────────────────────────────────────────────────────────────────

local function Blur(panel, amount)
	local x, y = panel:LocalToScreen(0, 0)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(blurMat)
	for i = 1, 3 do
		blurMat:SetFloat("$blur", (i / 3) * amount)
		blurMat:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
	end
end

local function LC(t, a, b)
	return Color(Lerp(t,a.r,b.r), Lerp(t,a.g,b.g), Lerp(t,a.b,b.b), Lerp(t,a.a,b.a))
end

local function GetCat(id)
	for _, c in ipairs(OrionDispatch.Config.Categories) do
		if c.id == id then return c end
	end
end

-- Cache des matériaux pour DImage
local matCache = {}
local function GetMat(iconPath)
	if not matCache[iconPath] then
		matCache[iconPath] = Material(iconPath .. ".png", "noclamp smooth")
	end
	return matCache[iconPath]
end
OrionDispatch._resetIconCache = function() matCache = {} end

-- ─── Vue message ─────────────────────────────────────────────────────────────

local function ShowMessageView(frame, body, overlay, cat)
	body:Clear()

	local bH = 360
	frame:SetSize(W, HEADER_H + bH)
	frame:Center()
	body:SetSize(W, bH)

	-- Zone colorée en haut (bannière service)
	local banner = vgui.Create("DPanel", body)
	banner:SetPos(0, 0)
	banner:SetSize(W, 70)
	banner.Paint = function(s, w, h)
		surface.SetDrawColor(cat.color.r, cat.color.g, cat.color.b, 30)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(C.sep)
		surface.DrawRect(0, h - 1, w, 1)
		draw.SimpleText(cat.label, "OD_Title", PAD + 50, h/2 - 12, cat.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Décrivez votre urgence ci-dessous", "OD_Sub", PAD + 50, h/2 + 10, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local bannerIcon = vgui.Create("DImage", banner)
	bannerIcon:SetPos(PAD, 70/2 - 20)
	bannerIcon:SetSize(40, 40)
	bannerIcon:SetMaterial(GetMat(cat.icon))
	bannerIcon:SetImageColor(cat.color)

	-- Bouton retour (dans la bannière)
	local back = vgui.Create("DButton", banner)
	back:SetPos(W - PAD - 88, 70/2 - 14)
	back:SetSize(88, 28)
	back:SetText("← Retour")
	back:SetFont("OD_Back")
	back:SetTextColor(C.muted)
	back._h = 0
	back.Paint = function(s, w, h)
		s._h = Lerp(FrameTime()*10, s._h, s:IsHovered() and 1 or 0)
		draw.RoundedBox(6, 0, 0, w, h, LC(s._h, C.btn_back, C.btn_bhov))
	end
	back.DoClick = function()
		net.Start("OrionDispatch_RequestCounts") net.SendToServer()
	end

	-- Label champ
	local lbl = vgui.Create("DLabel", body)
	lbl:SetPos(PAD, 82)
	lbl:SetSize(W - PAD*2, 18)
	lbl:SetText("MESSAGE")
	lbl:SetFont("OD_MsgLabel")
	lbl:SetTextColor(C.muted)

	-- Zone de texte — grande et moderne
	local entry = vgui.Create("DTextEntry", body)
	entry:SetPos(PAD, 104)
	entry:SetSize(W - PAD*2, 170)
	entry:SetMultiline(true)
	entry:SetPlaceholderText("Décrivez la situation, la localisation, le nombre de personnes impliquées...")
	entry:SetFont("OD_MsgInput")
	entry:SetTextColor(C.text)
	entry:SetCursorColor(C.entry_foc)
	entry._f = 0
	entry.Paint = function(s, w, h)
		s._f = Lerp(FrameTime()*8, s._f, s:HasFocus() and 1 or 0)

		-- Fond
		draw.RoundedBox(8, 0, 0, w, h, C.entry_bg)

		-- Bordure (bleue au focus, grise sinon)
		local brd = LC(s._f, C.entry_brd, C.entry_foc)
		surface.SetDrawColor(brd)
		surface.DrawOutlinedRect(1, 1, w-2, h-2, 2)

		-- Coins arrondis sur la bordure
		draw.RoundedBox(8, 0, 0, w, h, Color(0,0,0,0))

		s:DrawTextEntryText(C.text, Color(90, 130, 255), C.white)
	end

	-- Compteur caractères
	local ctr = vgui.Create("DLabel", body)
	ctr:SetPos(PAD, 278)
	ctr:SetSize(W - PAD*2, 16)
	ctr:SetText("0 / 300")
	ctr:SetFont("OD_Sub")
	ctr:SetTextColor(C.muted)
	ctr:SetContentAlignment(6) -- droite
	entry.OnChange = function(s)
		local n = #s:GetValue()
		ctr:SetText(n .. " / 300")
		ctr:SetTextColor(n > 280 and C.danger or C.muted)
	end

	-- Bouton envoyer
	local btn = vgui.Create("DButton", body)
	btn:SetPos(PAD, 302)
	btn:SetSize(W - PAD*2, 48)
	btn:SetText("Envoyer l'appel")
	btn:SetFont("OD_Btn")
	btn:SetTextColor(C.white)
	btn._h = 0
	btn.Paint = function(s, w, h)
		s._h = Lerp(FrameTime()*10, s._h, s:IsHovered() and 1 or 0)
		draw.RoundedBox(8, 0, 0, w, h, LC(s._h, C.btn_g, C.btn_ghov))
		-- Highlight subtil en haut
		surface.SetDrawColor(255, 255, 255, math.floor(s._h * 22))
		surface.DrawRect(0, 0, w, 1)
		-- Icône envoi (triangle)
		surface.SetDrawColor(255, 255, 255, 180)
		local cx = w - 28
		local cy = h / 2
		surface.DrawLine(cx, cy - 6, cx + 10, cy)
		surface.DrawLine(cx, cy + 6, cx + 10, cy)
		surface.DrawLine(cx, cy - 6, cx, cy + 6)
	end
	btn.DoClick = function()
		local msg = entry:GetValue()
		if #msg < 3 then surface.PlaySound("buttons/button10.wav") return end
		net.Start("OrionDispatch_911Call")
			net.WriteString(cat.id)
			net.WriteString(msg)
		net.SendToServer()
		surface.PlaySound("buttons/button14.wav")
		if IsValid(activeMenu) then activeMenu:Remove() end
		if IsValid(overlay)    then overlay:Remove()    end
	end
end

-- ─── Vue liste ───────────────────────────────────────────────────────────────

local function ShowListView(frame, body, overlay, counts)
	body:Clear()

	local cats = {}
	for _, c in ipairs(OrionDispatch.Config.Categories) do
		if c.enabled ~= false then table.insert(cats, c) end
	end

	local bH = #cats * (ROW_H + ROW_GAP) + PAD
	frame:SetSize(W, HEADER_H + bH)
	frame:Center()
	body:SetSize(W, bH)

	for i, cat in ipairs(cats) do
		local count   = counts[cat.id] or 0
		local isEmpty = count == 0
		local yPos    = (i - 1) * (ROW_H + ROW_GAP) + PAD / 2

		local row = vgui.Create("DButton", body)
		row:SetPos(PAD, yPos)
		row:SetSize(W - PAD*2, ROW_H)
		row:SetText("")
		row:SetEnabled(not isEmpty)
		row:SetCursor(isEmpty and "arrow" or "hand")
		row._h = 0

		-- Icône via DImage (utilise le VMT)
		local icon = vgui.Create("DImage", row)
		icon:SetPos(16, ROW_H/2 - 18)
		icon:SetSize(36, 36)
		icon:SetMaterial(GetMat(cat.icon))
		icon:SetImageColor(isEmpty and C.icon_dis or cat.color)
		icon:SetMouseInputEnabled(false)

		row.Paint = function(s, w, h)
			if not isEmpty then
				s._h = Lerp(FrameTime()*10, s._h, s:IsHovered() and 1 or 0)
				icon:SetImageColor(LC(s._h, cat.color, C.white))
			end

			local bg = isEmpty and C.row_dis or LC(s._h, C.row, C.row_hov)
			draw.RoundedBox(8, 0, 0, w, h, bg)

			-- Barre accent gauche
			local barCol = isEmpty and C.icon_dis or cat.color
			draw.RoundedBox(3, 0, 12, 3, h - 24, barCol)

			-- Nom + statut
			local nameCol = isEmpty and Color(68, 72, 90) or LC(s._h, C.text, C.white)
			draw.SimpleText(cat.label, "OD_Label", 64, h/2 - 13, nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			if isEmpty then
				draw.SimpleText("Aucun disponible", "OD_Count", 64, h/2 + 6, C.danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			else
				draw.SimpleText(count .. " en service", "OD_Count", 64, h/2 + 6, C.success, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				local ax = w - PAD - 4
				local ay = h / 2
				surface.SetDrawColor(LC(s._h, C.sep, C.muted))
				surface.DrawLine(ax - 5, ay - 5, ax + 1, ay)
				surface.DrawLine(ax - 5, ay + 5, ax + 1, ay)
			end
		end

		if not isEmpty then
			row.DoClick = function()
				ShowMessageView(frame, body, overlay, cat)
			end
		end
	end
end

-- ─── Frame principal ─────────────────────────────────────────────────────────

local function Open911Menu(counts)
	if IsValid(activeMenu) then activeMenu:Remove() end

	-- Charger les icônes maintenant que les fichiers sont dispos
	matCache = {}

	local overlay = vgui.Create("DPanel")
	overlay:SetSize(ScrW(), ScrH())
	overlay:SetPos(0, 0)
	overlay:SetZPos(-1)
	overlay.Paint = function(s, w, h)
		surface.SetDrawColor(C.overlay)
		surface.DrawRect(0, 0, w, h)
	end
	overlay.OnMousePressed = function()
		if IsValid(activeMenu) then activeMenu:Remove() end
	end

	local frame = vgui.Create("DFrame")
	frame:SetTitle("")
	frame:SetDraggable(true)
	frame:ShowCloseButton(false)
	frame:MakePopup()
	frame._a = 0
	activeMenu = frame

	frame.OnRemove = function()
		if IsValid(overlay) then overlay:Remove() end
		activeMenu = nil
	end

	frame.Paint = function(s, w, h)
		s._a = Lerp(FrameTime()*14, s._a, 1)
		local alpha = math.floor(s._a * 255)

		Blur(s, 5)

		surface.SetDrawColor(C.bg.r, C.bg.g, C.bg.b, math.min(alpha, 250))
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(C.header.r, C.header.g, C.header.b, alpha)
		surface.DrawRect(0, 0, w, HEADER_H)
		surface.SetDrawColor(C.sep)
		surface.DrawRect(0, HEADER_H - 1, w, 1)

		draw.SimpleText("Appel d'urgence",              "OD_Title", PAD + 30, HEADER_H/2 - 11, Color(C.text.r,  C.text.g,  C.text.b,  alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Sélectionnez un service ci-dessous", "OD_Sub", PAD + 30, HEADER_H/2 + 8,  Color(C.muted.r, C.muted.g, C.muted.b, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- Icône sirène dans le header
	local sirenIcon = vgui.Create("DImage", frame)
	sirenIcon:SetPos(PAD, HEADER_H/2 - 12)
	sirenIcon:SetSize(24, 24)
	sirenIcon:SetMaterial(GetMat("orion_dispatch/icons/siren"))
	sirenIcon:SetImageColor(Color(220, 60, 60))

	-- Bouton fermer
	local closeBtn = vgui.Create("DButton", frame)
	closeBtn:SetPos(W - 40, HEADER_H/2 - 14)
	closeBtn:SetSize(28, 28)
	closeBtn:SetText("✕")
	closeBtn:SetFont("OD_Label")
	closeBtn:SetTextColor(C.muted)
	closeBtn._h = 0
	closeBtn.Paint = function(s, w, h)
		s._h = Lerp(FrameTime()*10, s._h, s:IsHovered() and 1 or 0)
		draw.RoundedBox(6, 0, 0, w, h, Color(C.close_hov.r, C.close_hov.g, C.close_hov.b, s._h * 220))
		s:SetTextColor(s._h > 0.3 and C.white or C.muted)
	end
	closeBtn.DoClick = function() frame:Remove() end

	-- Body
	local body = vgui.Create("DPanel", frame)
	body:SetPos(0, HEADER_H)
	body:SetSize(W, 0)
	body.Paint = function() end
	frame._body = body

	ShowListView(frame, body, overlay, counts)
end

-- ─── Net ─────────────────────────────────────────────────────────────────────

function OrionDispatch.Open911()
	net.Start("OrionDispatch_RequestCounts")
	net.SendToServer()
end

net.Receive("OrionDispatch_SendCounts", function()
	local counts = net.ReadTable()
	if IsValid(activeMenu) and IsValid(activeMenu._body) then
		ShowListView(activeMenu, activeMenu._body, nil, counts)
	else
		Open911Menu(counts)
	end
end)

-- Les alertes 911 sont maintenant gérées par cl_alert.lua via OrionDispatch_Alert_Show

