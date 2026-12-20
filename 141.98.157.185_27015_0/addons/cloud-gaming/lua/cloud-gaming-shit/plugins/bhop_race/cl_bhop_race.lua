-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/bhop_race/cl_bhop_race.lua
Cloud.BHopRace = Cloud.BHopRace or {}
local BHopRace = Cloud.BHopRace

-- Very transparent GTA-style colors
local COLORS = {
	normal = {fill = Color(70, 160, 255, 16), fillStrong = Color(70, 160, 255, 34), outline = Color(70, 160, 255, 70), outlineZ = Color(70, 160, 255, 18), text = Color(130, 200, 255, 255), ring = Color(70, 160, 255, 55)},
	start = {fill = Color(255, 205, 50, 16), fillStrong = Color(255, 205, 50, 34), outline = Color(255, 205, 50, 75), outlineZ = Color(255, 205, 50, 18), text = Color(255, 225, 120, 255), ring = Color(255, 205, 50, 65)},
	finish = {fill = Color(255, 80, 80, 16), fillStrong = Color(255, 80, 80, 34), outline = Color(255, 80, 80, 80), outlineZ = Color(255, 80, 80, 18), text = Color(255, 150, 150, 255), ring = Color(255, 80, 80, 65)},
}
local MODE_NAME = "cloud_bhop_race"
local RING = Material("effects/select_ring")

net.Receive("BHopRace.Active", function()
	local enabled = net.ReadBool()
	if not enabled then
		BHopRace.Active = nil
		return
	end

	BHopRace.Active = {
		id = net.ReadUInt(32),
		name = net.ReadString(),
		total = net.ReadUInt(16),
		checkpoints = net.ReadTable() or {},
		started = net.ReadBool(),
		startTime = net.ReadFloat(),
		next = net.ReadUInt(16),
	}
end)

net.Receive("BHopRace.Builder.Sync", function()
	BHopRace.BuilderPoints = net.ReadTable() or {}
end)

-- Menu cache (client)
BHopRace.Menu = BHopRace.Menu or {
	races = {},
	top10 = {},
	runs = {}, -- raceId -> runs
	AwaitingMenuPayload = false,
}

net.Receive("BHopRace.Menu.Open", function()
	local payload = net.ReadTable() or {}
	BHopRace.Menu.map = payload.map
	BHopRace.Menu.races = payload.races or {}
	BHopRace.Menu.top10 = payload.top10 or {}
	BHopRace.Menu.AwaitingMenuPayload = false

	if IsValid(BHopRace.Menu.Frame) and BHopRace.Menu.RebuildRaceList then
		BHopRace.Menu.RebuildRaceList()
	end

	if IsValid(BHopRace.Menu.Frame) and BHopRace.Menu.SelectedRaceId and BHopRace.Menu.Refresh then
		BHopRace.Menu.Refresh()
	end
end)

-- Server -> client: open UI + include payload (used by Cloud command !race)
net.Receive("BHopRace.Menu.OpenUI", function()
	local payload = net.ReadTable() or {}
	BHopRace.Menu.map = payload.map
	BHopRace.Menu.races = payload.races or {}
	BHopRace.Menu.top10 = payload.top10 or {}
	BHopRace.Menu.AwaitingMenuPayload = false

	openMenu(true)
end)

net.Receive("BHopRace.Menu.RaceRuns", function()
	local raceId = net.ReadUInt(32)
	local runs = net.ReadTable() or {}
	BHopRace.Menu.runs[raceId] = runs
	if IsValid(BHopRace.Menu.Frame) and BHopRace.Menu.SelectedRaceId == raceId and BHopRace.Menu.Refresh then
		BHopRace.Menu.Refresh()
	end
end)

local function pickColorSet(idx, total)
	if idx == 1 then return COLORS.start end
	if total and idx == total then return COLORS.finish end
	return COLORS.normal
end

local function hsvToRgb(h, s, v)
	h = (h % 360) / 60
	local i = math.floor(h)
	local f = h - i
	local p = v * (1 - s)
	local q = v * (1 - s * f)
	local t = v * (1 - s * (1 - f))
	local r, g, b
	if i == 0 then r, g, b = v, t, p
	elseif i == 1 then r, g, b = q, v, p
	elseif i == 2 then r, g, b = p, v, t
	elseif i == 3 then r, g, b = p, q, v
	elseif i == 4 then r, g, b = t, p, v
	else r, g, b = v, p, q end
	return r, g, b
end

local function spectrumColorSet(alphaMul)
	local cfg = BHopRace.CFG or {}
	local off = tonumber(cfg.CHECKPOINT_RAINBOW_HUE_OFFSET) or 55
	local spd = tonumber(cfg.CHECKPOINT_RAINBOW_HUE_PER_SEC) or 22
	local h = (off + CurTime() * spd) % 360
	local r, g, b = hsvToRgb(h, 0.72, 1)
	local ri, gi, bi = math.floor(r * 255), math.floor(g * 255), math.floor(b * 255)
	local function a(baseA)
		return math.floor(baseA * alphaMul)
	end
	return {
		fill = Color(ri, gi, bi, a(16)),
		fillStrong = Color(ri, gi, bi, a(34)),
		outline = Color(ri, gi, bi, a(75)),
		outlineZ = Color(ri, gi, bi, a(18)),
		text = Color(math.min(255, ri + 35), math.min(255, gi + 35), math.min(255, bi + 35), a(255)),
		ring = Color(ri, gi, bi, a(65)),
	}
end

local function pickActiveRaceColors(idx, total, alphaMul, raceNext)
	local nextIdx = tonumber(raceNext) or 1
	if idx < nextIdx then
		return COLORS.normal
	end
	if idx > nextIdx then
		return COLORS.normal
	end
	if total and idx == total then
		return COLORS.finish
	end
	if idx == 1 then
		return spectrumColorSet(alphaMul)
	end
	return COLORS.start
end

local function top10RunnerDisplayName(row)
	local stored = tostring(row and row.nick or ""):Trim()
	if stored ~= "" then return stored end
	local s64 = tostring(row and row.steam64 or "")
	if s64 ~= "" and Cloud and Cloud.FindPlayer then
		local p = Cloud.FindPlayer(s64)
		if IsValid(p) then return p:Nick() end
	end
	return s64 ~= "" and s64 or "Unknown"
end

local function drawCheckpointMarker(cp, idx, total, height, radius, alphaMul, raceNext)
	if not cp or not isvector(cp.pos) then return end

	local pos = cp.pos
	local cpAng = (cp.ang and isangle(cp.ang)) and cp.ang or angle_zero

	height = tonumber(height) or 160
	radius = tonumber(radius) or 140
	alphaMul = tonumber(alphaMul) or 1
	total = tonumber(total) or 0

	local cs = raceNext and pickActiveRaceColors(tonumber(idx) or 0, total, alphaMul, raceNext) or pickColorSet(tonumber(idx) or 0, total)

	local mins = Vector(-radius, -radius, 0)
	local maxs = Vector(radius, radius, height)

	-- Main translucent volume (depth-tested) - same OBB as server Cloud.BHopRace.PlayerIntersectsCheckpointVolume
	render.SetColorMaterial()
	render.DrawBox(pos, cpAng, mins, maxs, Color(cs.fill.r, cs.fill.g, cs.fill.b, math.floor(cs.fill.a * alphaMul)), false)
	render.DrawBox(pos, cpAng, mins, Vector(maxs.x, maxs.y, maxs.z * 0.45), Color(cs.fillStrong.r, cs.fillStrong.g, cs.fillStrong.b, math.floor(cs.fillStrong.a * alphaMul)), false)
	render.DrawWireframeBox(pos, cpAng, mins, maxs, Color(cs.outline.r, cs.outline.g, cs.outline.b, math.floor(cs.outline.a * alphaMul)), false)

	-- Faint "through walls" outline so you can still see it at distance
	render.DrawWireframeBox(pos, cpAng, mins, maxs, Color(cs.outlineZ.r, cs.outlineZ.g, cs.outlineZ.b, math.floor(cs.outlineZ.a * alphaMul)), true)

	-- Base ring like GTA checkpoint (follows yaw so it stays readable on rotated volumes)
	render.SetMaterial(RING)
	local ringPos = pos + cpAng:Up() * 2
	render.DrawQuadEasy(ringPos, cpAng:Up(), radius * 2, radius * 2, Color(cs.ring.r, cs.ring.g, cs.ring.b, math.floor(cs.ring.a * alphaMul)), 0)

	-- Bigger + centered vertically in the marker (local Z toward box top)
	local labelPos = pos + cpAng:Up() * (height * 0.55)
	local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)

	cam.Start3D2D(labelPos, ang, 0.18)
		draw.SimpleTextOutlined(
			tostring(idx),
			"dank_ui.large",
			0,
			0,
			Color(cs.text.r, cs.text.g, cs.text.b, math.floor(cs.text.a * alphaMul)),
			TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER,
			2,
			Color(0, 0, 0, math.floor(220 * alphaMul))
		)
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "BHopRace.DrawCheckpoints", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local radius = (BHopRace.CFG and BHopRace.CFG.CHECKPOINT_RADIUS) or 96
	local height = (BHopRace.CFG and BHopRace.CFG.CHECKPOINT_HEIGHT) or 128

	-- Active race markers (always visible when race is running)
	if BHopRace.Active and istable(BHopRace.Active.checkpoints) then
		local total = tonumber(BHopRace.Active.total) or #BHopRace.Active.checkpoints
		local nextIdx = tonumber(BHopRace.Active.next) or 1
		for i = 1, total do
			local cp = BHopRace.Active.checkpoints[i]
			if cp and isvector(cp.pos) then
				drawCheckpointMarker(cp, i, total, height, radius, 1.0, nextIdx)
			end
		end
	end

	-- Builder preview markers
	local wep = ply:GetActiveWeapon()
	local holdingToolgun = IsValid(wep) and wep:GetClass() == "gmod_tool"
	local mode = holdingToolgun and (wep.GetMode and wep:GetMode()) or nil
	local toolSelected = holdingToolgun and mode == MODE_NAME

	-- Fallback: if GMod API differs, still show preview when holding toolgun and we have points.
	local points = BHopRace.BuilderPoints or {}
	local shouldDrawBuilder = toolSelected or (holdingToolgun and #points > 0)

	if shouldDrawBuilder then
		local total = #points
		for i = 1, total do
			local cp = points[i]
			if cp and isvector(cp.pos) then
				drawCheckpointMarker(cp, i, total, height, radius, 0.85)
			end
		end
	end
end)

hook.Add("HUDPaint", "BHopRace.HUD", function()
	if not BHopRace.Active then return end

	surface.SetFont("dank_ui.small")
	local _, lineH = surface.GetTextSize("Mg")
	local lineGap = 6
	local lineStep = lineH + lineGap
	local padX, padY = 14, 12
	local radius = 6
	local x, y = 20, 20

	local title = "BHOP Race: " .. (BHopRace.Active.name or "")
	local cpLine = "Checkpoints: " .. tostring(BHopRace.Active.total or 0)
	local started = BHopRace.Active.started and (BHopRace.Active.startTime or 0) > 0
	local statusLine = started
		and ("Time: " .. string.format("%.3fs", math.max(0, CurTime() - BHopRace.Active.startTime)))
		or "Waiting at start..."

	local function textW(s)
		return select(1, surface.GetTextSize(s))
	end
	local maxTextW = math.max(textW(title), textW(cpLine), textW(statusLine))
	local boxW = math.ceil(maxTextW + padX * 2 + 6)
	local boxH = math.ceil(padY * 2 + lineH * 3 + lineGap * 2)
	local bx, by = x - padX, y - padY

	local accent = started and Color(80, 175, 255, 230) or Color(255, 200, 75, 220)

	draw.RoundedBox(radius, bx + 1, by + 1, boxW, boxH, Color(0, 0, 0, 90))
	draw.RoundedBox(radius, bx, by, boxW, boxH, Color(22, 24, 30, 238))
	surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(accent.a * 0.45))
	surface.DrawRect(bx +3, by +4, 3, boxH - 8)
	surface.SetDrawColor(accent.r, accent.g, accent.b, 95)
	surface.DrawOutlinedRect(bx, by, boxW, boxH)

	local tx = x + 5
	draw.SimpleText(title, "dank_ui.small", tx, y, Color(255, 248, 240), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(cpLine, "dank_ui.small", tx, y + lineStep, Color(228, 232, 240), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	local statusCol = started and Color(140, 220, 255) or Color(168, 172, 182)
	draw.SimpleText(statusLine, "dank_ui.small", tx, y + lineStep * 2, statusCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end)

local function fmtTime(t)
	t = tonumber(t) or 0
	return string.format("%.3fs", t)
end

local function fmtDate(at)
	at = tonumber(at) or 0
	if at <= 0 then return "" end
	return os.date("%Y-%m-%d", at)
end

function openMenu(skipRequest)
	if IsValid(BHopRace.Menu.Frame) then
		BHopRace.Menu.Frame:Remove()
	end

	if not skipRequest then
		BHopRace.Menu.AwaitingMenuPayload = true
		net.Start("BHopRace.Menu.Open")
		net.SendToServer()
	end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetTitle("BHOP Races - !race")
	fr:SetSize(ScrW() * 0.42, ScrH() * 0.62)
	fr:Center()
	fr:MakePopup()
	BHopRace.Menu.Frame = fr

	local leftW = math.floor(fr:GetWide() * 0.40)
	local rightW = fr:GetWide() - leftW - 30

	local list = vgui.Create("dank_ui.scroll", fr)
	list:SetPos(10, 40)
	list:SetSize(leftW, fr:GetTall() - 50)

	local right = vgui.Create("DPanel", fr)
	right:SetPos(20 + leftW, 40)
	right:SetSize(rightW, fr:GetTall() - 50)
	right.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local title = DankUI.CreateLabel(right, "Select a race", "dank_ui.medium")
	title:SetPos(10, 8)

	local fee = tonumber(BHopRace.CFG and BHopRace.CFG.ENTRY_FEE) or 0
	local feeLineH = 0
	if fee > 0 and DarkRP and DarkRP.formatMoney then
		feeLineH = 22
		local feeLbl = DankUI.CreateLabel(right, "Starting a run: " .. DarkRP.formatMoney(fee), "dank_ui.small")
		feeLbl:SetPos(10, 36)
		feeLbl:SetTextColor(Color(200, 210, 220))
	end

	local startBtn = vgui.Create("DButton", right)
	startBtn:SetText("Start run")
	startBtn:SetSize(110, 26)
	startBtn:SetPos(right:GetWide() - startBtn:GetWide() - 10, 6)
	startBtn:SetEnabled(false)
	startBtn:SetSkin("material_dark")
	startBtn.DoClick = function()
		local raceId = BHopRace.Menu.SelectedRaceId
		if not raceId then return end
		local raceName = nil
		for _, r in ipairs(BHopRace.Menu.races or {}) do
			if tonumber(r.id) == tonumber(raceId) then
				raceName = r.name
				break
			end
		end
		if not raceName or raceName == "" then return end
		RunConsoleCommand("bhop_race_run", raceName)
	end

	local stopBtn = vgui.Create("DButton", right)
	stopBtn:SetText("Stop")
	stopBtn:SetSize(70, 26)
	stopBtn:SetPos(right:GetWide() - startBtn:GetWide() - stopBtn:GetWide() - 16, 6)
	stopBtn:SetSkin("material_dark")
	stopBtn.DoClick = function()
		RunConsoleCommand("bhop_race_stop")
	end

	local topLbl = DankUI.CreateLabel(right, "Top 10", "dank_ui.small")
	topLbl:SetPos(10, 50 + feeLineH)

	local topScroll = vgui.Create("dank_ui.scroll", right)
	topScroll:SetPos(10, 70 + feeLineH)
	topScroll:SetSize(right:GetWide() - 20, math.floor((right:GetTall() - 90 - feeLineH) * 0.45))

	local runsLbl = DankUI.CreateLabel(right, "Your runs", "dank_ui.small")
	runsLbl:SetPos(10, 80 + topScroll:GetTall() + feeLineH)

	local runsScroll = vgui.Create("dank_ui.scroll", right)
	runsScroll:SetPos(10, 100 + topScroll:GetTall() + feeLineH)
	runsScroll:SetSize(right:GetWide() - 20, right:GetTall() - (110 + topScroll:GetTall() + feeLineH))

	local function clearScroll(sc)
		local canvas = sc:GetCanvas()
		for _, ch in ipairs(canvas:GetChildren() or {}) do
			ch:Remove()
		end
	end

	local function rebuildRaceList()
		clearScroll(list)

		local races = BHopRace.Menu.races or {}
		if #races == 0 then
			local pnl = vgui.Create("DPanel")
			pnl:SetTall(32)
			pnl.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local msg = BHopRace.Menu.AwaitingMenuPayload and "Loading races..." or "No races on this map yet."
			local lbl = DankUI.CreateLabel(pnl, msg, "dank_ui.small")
			lbl:SetPos(8, 8)
			list:AddItem(pnl)
			return
		end

		for _, r in ipairs(races) do
			local btn = vgui.Create("DButton")
			btn:SetText("")
			btn:SetTall(36)
			btn.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				if BHopRace.Menu.SelectedRaceId == r.id then
					draw.RoundedBox(0, 0, 0, w, h, Color(0, 80, 140, 60))
				end
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local lbl = DankUI.CreateLabel(btn, r.name, "dank_ui.small")
			lbl:SetPos(8, 10)
			btn.DoClick = function()
				BHopRace.Menu.SelectedRaceId = r.id
				if IsValid(startBtn) then
					startBtn:SetEnabled(true)
				end
				if not BHopRace.Menu.runs[r.id] then
					net.Start("BHopRace.Menu.RaceRuns")
						net.WriteUInt(tonumber(r.id) or 0, 32)
					net.SendToServer()
				end
				BHopRace.Menu.Refresh()
			end
			list:AddItem(btn)
		end
	end

	BHopRace.Menu.RebuildRaceList = rebuildRaceList

	BHopRace.Menu.Refresh = function()
		local raceId = BHopRace.Menu.SelectedRaceId
		if not raceId then return end

		local raceName = "Race"
		for _, r in ipairs(BHopRace.Menu.races or {}) do
			if tonumber(r.id) == tonumber(raceId) then
				raceName = r.name
				break
			end
		end
		title:SetText(raceName)
		title:SizeToContents()

		clearScroll(topScroll)
		clearScroll(runsScroll)

		local top = (BHopRace.Menu.top10 and BHopRace.Menu.top10[raceId]) or {}
		for i, row in ipairs(top) do
			local pnl = vgui.Create("DPanel")
			pnl:SetTall(28)
			pnl.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 80))
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local txt = ("#%d  %s  (%s)"):format(i, fmtTime(row.time), top10RunnerDisplayName(row))
			local lbl = DankUI.CreateLabel(pnl, txt, "dank_ui.small")
			lbl:SetPos(8, 6)
			topScroll:AddItem(pnl)
		end

		if #top == 0 then
			local pnl = vgui.Create("DPanel")
			pnl:SetTall(28)
			pnl.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 80))
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local lbl = DankUI.CreateLabel(pnl, "No times yet (or still loading Top 10).", "dank_ui.small")
			lbl:SetPos(8, 6)
			topScroll:AddItem(pnl)
		end

		local runs = BHopRace.Menu.runs[raceId]
		if not runs then
			local pnl = vgui.Create("DPanel")
			pnl:SetTall(28)
			pnl.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 80))
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local lbl = DankUI.CreateLabel(pnl, "Loading...", "dank_ui.small")
			lbl:SetPos(8, 6)
			runsScroll:AddItem(pnl)
			return
		end

		if #runs == 0 then
			local pnl = vgui.Create("DPanel")
			pnl:SetTall(28)
			pnl.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 80))
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local lbl = DankUI.CreateLabel(pnl, "No runs recorded for you on this race yet.", "dank_ui.small")
			lbl:SetPos(8, 6)
			runsScroll:AddItem(pnl)
			return
		end

		for i, row in ipairs(runs) do
			local pnl = vgui.Create("DPanel")
			pnl:SetTall(28)
			pnl.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 80))
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local txt = ("%s  %s"):format(fmtTime(row.time), fmtDate(row.at))
			local lbl = DankUI.CreateLabel(pnl, txt, "dank_ui.small")
			lbl:SetPos(8, 6)
			runsScroll:AddItem(pnl)
		end
	end

	rebuildRaceList()

	if skipRequest and BHopRace.Menu.SelectedRaceId and BHopRace.Menu.Refresh then
		BHopRace.Menu.Refresh()
	end
end

concommand.Add("bhop_race_menu", openMenu)


