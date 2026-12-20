-- oink.industries
-- lua source: addons/orion_dispatch/lua/orion_dispatch/client/cl_alert.lua
-- Orion Dispatch - Client: panneau d'alerte + HUD waypoint

-- ─── Fonts ───────────────────────────────────────────────────────────────────

surface.CreateFont("OD_Alert_Title",  { font = "Roboto", size = 17, weight = 800 })
surface.CreateFont("OD_Alert_Sub",    { font = "Roboto", size = 14, weight = 400 })
surface.CreateFont("OD_Alert_Caller", { font = "Roboto", size = 14, weight = 600 })
surface.CreateFont("OD_Alert_Btn",    { font = "Roboto", size = 15, weight = 700 })
surface.CreateFont("OD_HUD_Dist",     { font = "Roboto", size = 14, weight = 700 })
surface.CreateFont("OD_HUD_Label",    { font = "Roboto", size = 12, weight = 500 })

-- ─── Palette ─────────────────────────────────────────────────────────────────

local CA = {
	bg      = Color(20, 23, 32, 240),
	border  = Color(50, 56, 76),
	title   = Color(232, 236, 250),
	sub     = Color(140, 148, 175),
	caller  = Color(180, 185, 210),
	accept  = Color(34, 140, 75),
	acc_hov = Color(44, 170, 95),
	decline = Color(150, 35, 35),
	dec_hov = Color(185, 45, 45),
	white   = Color(255, 255, 255),
}

-- ─── Constantes ──────────────────────────────────────────────────────────────

local PANEL_W  = 340
local MARGIN   = 14
local PAD      = MARGIN + 8
local ANIM_DUR = 0.3
local LINE_H   = 18   -- hauteur d'une ligne de description
local BTN_H    = 52   -- zone boutons

-- ─── Word wrap manuel (appelé dans Paint, surface.GetTextSize valide ici) ────

local function WrapText(text, font, maxW)
	surface.SetFont(font)
	local lines = {}
	local words = string.Explode(" ", text)
	local line  = ""
	for _, word in ipairs(words) do
		local test = line == "" and word or (line .. " " .. word)
		if surface.GetTextSize(test) > maxW and line ~= "" then
			table.insert(lines, line)
			line = word
		else
			line = test
		end
	end
	if line ~= "" then table.insert(lines, line) end
	return lines
end

-- ─── Pile de notifications ───────────────────────────────────────────────────

local alertStack = {}

local function RefreshStack()
	local cfg   = OrionDispatch.Config.Alert
	local baseY = ScrH() - cfg.OffsetBottom
	for i, entry in ipairs(alertStack) do
		if IsValid(entry.panel) then
			entry.targetY = baseY - entry.panelH * i - cfg.Spacing * (i - 1)
		end
	end
end

local function RemoveFromStack(panel)
	for i, entry in ipairs(alertStack) do
		if entry.panel == panel then
			table.remove(alertStack, i)
			break
		end
	end
	RefreshStack()
end

-- ─── Waypoint ────────────────────────────────────────────────────────────────

local activeWaypoint = nil

local function GetCatColor(id)
	for _, cat in ipairs(OrionDispatch.Config.Categories) do
		if cat.id == id then return cat.color end
	end
	return Color(255, 255, 255)
end

hook.Add("HUDPaint", "OrionDispatch_Waypoint", function()
	if not activeWaypoint then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local dist = ply:GetPos():Distance(activeWaypoint.pos)
	if dist < OrionDispatch.Config.Alert.DespawnDist then
		activeWaypoint = nil
		surface.PlaySound("buttons/button14.wav")
		return
	end

	local col  = activeWaypoint.catColor
	local scrW = ScrW()
	local scrH = ScrH()
	local sp   = activeWaypoint.pos:ToScreen()
	local sx, sy

	if sp.visible then
		sx, sy = sp.x, sp.y
	else
		local ang   = (activeWaypoint.pos - EyePos()):Angle()
		local delta = ang - EyeAngles()
		delta:Normalize()
		local mg = 40
		sx = math.Clamp(scrW/2 + math.tan(math.rad(delta.y))  * (scrW/2), mg, scrW - mg)
		sy = math.Clamp(scrH/2 + math.tan(math.rad(-delta.p)) * (scrH/2), mg, scrH - mg)
	end

	local size = 18
	surface.SetDrawColor(col.r, col.g, col.b, 220)
	surface.DrawRect(sx - size/2, sy - size/2, size, size)
	surface.SetDrawColor(col.r, col.g, col.b, 80)
	surface.DrawOutlinedRect(sx - size/2 - 2, sy - size/2 - 2, size + 4, size + 4, 1)
	surface.SetDrawColor(255, 255, 255, 200)
	surface.DrawRect(sx - 1, sy - 6, 2, 12)
	surface.DrawRect(sx - 6, sy - 1, 12, 2)

	local distText = string.format("%.0fm", dist * 0.01905)
	draw.SimpleText(distText,             "OD_HUD_Dist",  sx, sy + size,      Color(col.r, col.g, col.b, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	draw.SimpleText(activeWaypoint.title, "OD_HUD_Label", sx, sy + size + 16, Color(200, 205, 220, 180),       TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

-- ─── Panel d'alerte ──────────────────────────────────────────────────────────

local function CreateAlertPanel(categoryId, caller, pos, title, description)
	local cfg      = OrionDispatch.Config.Alert
	local catColor = GetCatColor(categoryId)
	local hasTitle = title ~= ""
	local hasDesc  = description ~= ""
	local textW    = PANEL_W - PAD - MARGIN

	-- Hauteur fixe selon contenu connu
	-- Le wrap sera calculé au premier Paint et mis en cache
	local descLines = nil  -- calculé au premier Paint

	-- Estimation initiale pour créer le panel (sera ajusté si besoin)
	-- On estime ~40 chars par ligne à cette taille de font
	local estLines = hasDesc and math.ceil(#description / 42) or 0
	estLines = math.max(estLines, 1)

	local PANEL_H = MARGIN
		+ 16                                          -- caller
		+ (hasTitle and 20 or 0)                      -- titre
		+ (hasDesc and (4 + estLines * LINE_H) or 0)  -- description
		+ MARGIN
		+ BTN_H

	-- Limite MaxVisible
	if #alertStack >= cfg.MaxVisible then
		local oldest = alertStack[1]
		if IsValid(oldest.panel) then
			local op = oldest.panel
			local oy = oldest.targetY
			local ox = ScrW() - PANEL_W - cfg.OffsetRight
			local st = RealTime()
			op:SetMouseInputEnabled(false)
			op.Think = function(s)
				if not IsValid(s) then return end
				local t = math.Clamp((RealTime() - st) / ANIM_DUR, 0, 1)
				s:SetPos(Lerp(t * t, ox, ScrW() + PANEL_W), oy)
				if t >= 1 then RemoveFromStack(s) s:Remove() end
			end
		end
		table.remove(alertStack, 1)
	end

	local targetX = ScrW() - PANEL_W - cfg.OffsetRight
	local targetY = ScrH() - cfg.OffsetBottom - PANEL_H

	local frame = vgui.Create("DPanel")
	frame:SetSize(PANEL_W, PANEL_H)
	frame:SetPos(ScrW() + PANEL_W, targetY)
	frame:SetZPos(100)
	frame:SetMouseInputEnabled(true)
	frame:SetKeyboardInputEnabled(false)

	local entry = { panel = frame, targetY = targetY, panelH = PANEL_H }
	table.insert(alertStack, entry)
	RefreshStack()

	-- Déclaration anticipée pour que Paint puisse les repositionner
	local btnAccept, btnDecline
	local btnW = (PANEL_W - PAD - MARGIN - 6) / 2
	local btnY = PANEL_H - BTN_H + 10

	frame.Paint = function(s, w, h)
		-- Calcul du wrap au premier Paint (surface.GetTextSize valide ici)
		if not descLines then
			descLines = hasDesc and WrapText(description, "OD_Alert_Sub", textW) or {}

			-- Recalcule la vraie hauteur et redimensionne
			local realH = MARGIN
				+ 18                                          -- caller
				+ (hasTitle and 22 or 0)                     -- titre
				+ (hasDesc and (6 + #descLines * LINE_H) or 0)
				+ MARGIN
				+ BTN_H

			s:SetTall(realH)
			entry.panelH = realH

			local newBtnY = realH - BTN_H + 10
			btnAccept:SetPos(PAD, newBtnY)
			btnDecline:SetPos(PAD + btnW + 6, newBtnY)

			RefreshStack()
		end

		-- Fond
		draw.RoundedBox(8, 0, 0, w, h, CA.bg)
		draw.RoundedBox(4, 0, 10, 4, h - 20, catColor)
		surface.SetDrawColor(CA.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.RoundedBoxEx(8, 0, 0, w, 3, catColor, true, true, false, false)

		local ty = MARGIN
		draw.SimpleText(caller, "OD_Alert_Caller", PAD, ty, CA.caller, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		ty = ty + 18

		if hasTitle then
			draw.SimpleText(title, "OD_Alert_Title", PAD, ty, CA.title, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			ty = ty + 20
		end

		if hasDesc and descLines then
			ty = ty + 4
			for _, line in ipairs(descLines) do
				draw.SimpleText(line, "OD_Alert_Sub", PAD, ty, CA.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				ty = ty + LINE_H
			end
		end
	end

	-- Think : slide-in puis suivi Y
	local slideInDone = false
	local slideInStart = RealTime()
	frame.Think = function(s)
		if not IsValid(s) then return end
		if not slideInDone then
			local t    = math.Clamp((RealTime() - slideInStart) / ANIM_DUR, 0, 1)
			local ease = 1 - math.pow(1 - t, 3)
			s:SetPos(Lerp(ease, ScrW() + PANEL_W, targetX), entry.targetY)
			if t >= 1 then slideInDone = true end
			return
		end
		local cx, cy = s:GetPos()
		s:SetPos(cx, Lerp(FrameTime() * 12, cy, entry.targetY))
	end

	-- Slide-out
	local function SlideOut(onDone)
		frame:SetMouseInputEnabled(false)
		frame.Think = nil
		local fromX = frame:GetX()
		local fromY = frame:GetY()
		local st    = RealTime()
		frame.Think = function(s)
			if not IsValid(s) then return end
			local t = math.Clamp((RealTime() - st) / ANIM_DUR, 0, 1)
			s:SetPos(Lerp(t * t, fromX, ScrW() + PANEL_W), fromY)
			if t >= 1 then
				RemoveFromStack(s)
				s:Remove()
				if onDone then onDone() end
			end
		end
	end

	btnAccept = vgui.Create("DButton", frame)
	btnAccept:SetPos(PAD, btnY)
	btnAccept:SetSize(btnW, 32)
	btnAccept:SetText("Accepter")
	btnAccept:SetFont("OD_Alert_Btn")
	btnAccept:SetTextColor(CA.white)
	btnAccept._h = 0
	btnAccept.Paint = function(s, w, h)
		s._h = Lerp(FrameTime()*10, s._h, s:IsHovered() and 1 or 0)
		draw.RoundedBox(6, 0, 0, w, h, s._h > 0.5 and CA.acc_hov or CA.accept)
	end
	btnAccept.DoClick = function()
		net.Start("OrionDispatch_Alert_Response")
			net.WriteBool(true)
			net.WriteVector(pos)
		net.SendToServer()
		surface.PlaySound("buttons/button14.wav")
		activeWaypoint = { pos = pos, title = hasTitle and title or caller, catColor = catColor }
		SlideOut()
	end

	btnDecline = vgui.Create("DButton", frame)
	btnDecline:SetPos(PAD + btnW + 6, btnY)
	btnDecline:SetSize(btnW, 32)
	btnDecline:SetText("Décliner")
	btnDecline:SetFont("OD_Alert_Btn")
	btnDecline:SetTextColor(CA.white)
	btnDecline._h = 0
	btnDecline.Paint = function(s, w, h)
		s._h = Lerp(FrameTime()*10, s._h, s:IsHovered() and 1 or 0)
		draw.RoundedBox(6, 0, 0, w, h, s._h > 0.5 and CA.dec_hov or CA.decline)
	end
	btnDecline.DoClick = function()
		net.Start("OrionDispatch_Alert_Response")
			net.WriteBool(false)
			net.WriteVector(pos)
		net.SendToServer()
		surface.PlaySound("buttons/button10.wav")
		SlideOut()
	end

	timer.Simple(OrionDispatch.Config.Alert.Duration, function()
		if IsValid(frame) then SlideOut() end
	end)
end

-- ─── Net ─────────────────────────────────────────────────────────────────────

net.Receive("OrionDispatch_Alert_Show", function()
	local categoryId  = net.ReadString()
	local caller      = net.ReadString()
	local pos         = net.ReadVector()
	local title       = net.ReadString()
	local description = net.ReadString()
	surface.PlaySound("ambient/alarms/warningbell1.wav")
	CreateAlertPanel(categoryId, caller, pos, title, description)
end)

net.Receive("OrionDispatch_Alert_Waypoint", function()
	net.ReadVector()
end)

