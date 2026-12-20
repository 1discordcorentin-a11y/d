-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_crosshair.lua
Cloud.Crosshair = Cloud.Crosshair or {}

local Crosshair = Cloud.Crosshair

Crosshair.PresetDir = "cloud_gaming/crosshair_presets"

Crosshair.Defaults = {
	enabled = 0,
	dot = 0,
	length = 5,
	thickness = 2,
	gap = 9,
	outline = 0,
	outline_thickness = 1,
	r = 255,
	g = 0,
	b = 0,
	a = 255,
	teammate_warn = 0,
}

local legacyColours = {
	red = {255, 0, 0},
	green = {0, 255, 0},
	purple = {128, 0, 128},
	blue = {0, 0, 255},
	orange = {255, 165, 0},
	pink = {255, 105, 180},
	lblue = {173, 216, 230},
}

CreateClientConVar("cg_crosshair", tostring(Crosshair.Defaults.enabled), true, false)
CreateClientConVar("cg_crosshair_dot", tostring(Crosshair.Defaults.dot), true, false)
CreateClientConVar("cg_crosshair_size", tostring(Crosshair.Defaults.length), true, false)
CreateClientConVar("cg_crosshair_thickness", tostring(Crosshair.Defaults.thickness), true, false)
CreateClientConVar("cg_crosshair_gap", tostring(Crosshair.Defaults.gap), true, false)
CreateClientConVar("cg_crosshair_outline", tostring(Crosshair.Defaults.outline), true, false)
CreateClientConVar("cg_crosshair_outline_thickness", tostring(Crosshair.Defaults.outline_thickness), true, false)
CreateClientConVar("cg_crosshair_r", tostring(Crosshair.Defaults.r), true, false)
CreateClientConVar("cg_crosshair_g", tostring(Crosshair.Defaults.g), true, false)
CreateClientConVar("cg_crosshair_b", tostring(Crosshair.Defaults.b), true, false)
CreateClientConVar("cg_crosshair_a", tostring(Crosshair.Defaults.a), true, false)
CreateClientConVar("cg_crosshair_teammate_warn", tostring(Crosshair.Defaults.teammate_warn), true, false)

local cvEnabled = GetConVar("cg_crosshair")
local cvDot = GetConVar("cg_crosshair_dot")
local cvLength = GetConVar("cg_crosshair_size")
local cvThickness = GetConVar("cg_crosshair_thickness")
local cvGap = GetConVar("cg_crosshair_gap")
local cvOutline = GetConVar("cg_crosshair_outline")
local cvOutlineThickness = GetConVar("cg_crosshair_outline_thickness")
local cvR = GetConVar("cg_crosshair_r")
local cvG = GetConVar("cg_crosshair_g")
local cvB = GetConVar("cg_crosshair_b")
local cvA = GetConVar("cg_crosshair_a")
local cvTeammateWarn = GetConVar("cg_crosshair_teammate_warn")

local function clampInt(value, minVal, maxVal)
	return math.Clamp(math.Round(tonumber(value) or minVal), minVal, maxVal)
end

local function asBool(value)
	return value == true || value == 1 || value == "1"
end

function Crosshair.NormalizeSettings(settings)
	if !settings then return table.Copy(Crosshair.Defaults) end

	return {
		enabled = asBool(settings.enabled),
		dot = asBool(settings.dot),
		length = clampInt(settings.length, 1, 40),
		thickness = clampInt(settings.thickness, 1, 12),
		gap = clampInt(settings.gap, -20, 40),
		outline = asBool(settings.outline),
		outline_thickness = clampInt(settings.outline_thickness, 1, 6),
		r = clampInt(settings.r, 0, 255),
		g = clampInt(settings.g, 0, 255),
		b = clampInt(settings.b, 0, 255),
		a = clampInt(settings.a, 0, 255),
		teammate_warn = asBool(settings.teammate_warn),
	}
end

local function migrateLegacyColour()
	local legacy = GetConVar("cg_crosshair_color")
	if !legacy then return end

	local name = string.lower(legacy:GetString() || "")
	local rgb = legacyColours[name]
	if !rgb then return end
	if cvR:GetInt() != Crosshair.Defaults.r || cvG:GetInt() != Crosshair.Defaults.g || cvB:GetInt() != Crosshair.Defaults.b then
		return
	end

	RunConsoleCommand("cg_crosshair_r", rgb[1])
	RunConsoleCommand("cg_crosshair_g", rgb[2])
	RunConsoleCommand("cg_crosshair_b", rgb[3])
end

hook.Add("InitPostEntity", "Cloud.Crosshair.MigrateColour", migrateLegacyColour)
timer.Simple(0, migrateLegacyColour)

function Crosshair.GetSettings()
	return Crosshair.NormalizeSettings({
		enabled = cvEnabled:GetBool(),
		dot = cvDot:GetBool(),
		length = cvLength:GetInt(),
		thickness = cvThickness:GetInt(),
		gap = cvGap:GetInt(),
		outline = cvOutline:GetBool(),
		outline_thickness = cvOutlineThickness:GetInt(),
		r = cvR:GetInt(),
		g = cvG:GetInt(),
		b = cvB:GetInt(),
		a = cvA:GetInt(),
		teammate_warn = cvTeammateWarn:GetBool(),
	})
end

function Crosshair.ApplySettings(settings)
	settings = Crosshair.NormalizeSettings(settings)

	RunConsoleCommand("cg_crosshair", settings.enabled and 1 or 0)
	RunConsoleCommand("cg_crosshair_dot", settings.dot and 1 or 0)
	RunConsoleCommand("cg_crosshair_size", settings.length)
	RunConsoleCommand("cg_crosshair_thickness", settings.thickness)
	RunConsoleCommand("cg_crosshair_gap", settings.gap)
	RunConsoleCommand("cg_crosshair_outline", settings.outline and 1 or 0)
	RunConsoleCommand("cg_crosshair_outline_thickness", settings.outline_thickness)
	RunConsoleCommand("cg_crosshair_r", settings.r)
	RunConsoleCommand("cg_crosshair_g", settings.g)
	RunConsoleCommand("cg_crosshair_b", settings.b)
	RunConsoleCommand("cg_crosshair_a", settings.a)
	RunConsoleCommand("cg_crosshair_teammate_warn", settings.teammate_warn and 1 or 0)
end

function Crosshair.ResetDefaults()
	Crosshair.ApplySettings(Crosshair.Defaults)
end

function Crosshair.ExportCode(settings)
	local s = Crosshair.NormalizeSettings(settings || Crosshair.GetSettings())
	return table.concat({
		s.enabled and 1 or 0,
		s.dot and 1 or 0,
		s.length,
		s.thickness,
		s.gap,
		s.outline and 1 or 0,
		s.outline_thickness,
		s.r,
		s.g,
		s.b,
		s.a,
		s.teammate_warn and 1 or 0,
	}, ";")
end

function Crosshair.ParseCode(code)
	if !isstring(code) || code == "" then
		return nil, "Paste a crosshair code first."
	end

	code = string.Trim(code)
	local parts = string.Explode(";", code)
	if #parts < 7 then
		return nil, "Invalid crosshair code."
	end

	local settings = {
		enabled = clampInt(parts[1], 0, 1) == 1,
		dot = clampInt(parts[2], 0, 1) == 1,
		length = clampInt(parts[3], 1, 40),
		thickness = clampInt(parts[4], 1, 12),
		gap = clampInt(parts[5], -20, 40),
	}

	if #parts >= 12 then
		settings.outline = clampInt(parts[6], 0, 1) == 1
		settings.outline_thickness = clampInt(parts[7], 1, 6)
		settings.r = clampInt(parts[8], 0, 255)
		settings.g = clampInt(parts[9], 0, 255)
		settings.b = clampInt(parts[10], 0, 255)
		settings.a = clampInt(parts[11], 0, 255)
		settings.teammate_warn = clampInt(parts[12], 0, 1) == 1
	else
		settings.outline = Crosshair.Defaults.outline
		settings.outline_thickness = Crosshair.Defaults.outline_thickness
		settings.r = clampInt(parts[6], 0, 255)
		settings.g = clampInt(parts[7], 0, 255)
		settings.b = parts[8] && clampInt(parts[8], 0, 255) || Crosshair.Defaults.b
		settings.a = parts[9] && clampInt(parts[9], 0, 255) || Crosshair.Defaults.a
		settings.teammate_warn = Crosshair.Defaults.teammate_warn
	end

	return Crosshair.NormalizeSettings(settings)
end

function Crosshair.ImportCode(code)
	local settings, err = Crosshair.ParseCode(code)
	if !settings then return false, err end

	Crosshair.ApplySettings(settings)
	return true
end

function Crosshair.EnsurePresetDir()
	if !file.Exists("cloud_gaming", "DATA") then
		file.CreateDir("cloud_gaming")
	end
	if !file.Exists(Crosshair.PresetDir, "DATA") then
		file.CreateDir(Crosshair.PresetDir)
	end
end

function Crosshair.SanitizePresetName(name)
	name = string.Trim(name || "")
	name = string.gsub(name, "[^%w_%-]", "_")
	if name == "" then name = "preset" end
	return string.sub(name, 1, 32)
end

function Crosshair.ListPresets()
	Crosshair.EnsurePresetDir()
	local files = file.Find(Crosshair.PresetDir .. "/*.txt", "DATA") || {}
	local names = {}

	for _, fileName in ipairs(files) do
		table.insert(names, string.StripExtension(fileName))
	end

	table.sort(names)
	return names
end

function Crosshair.SavePresetFile(name, settings)
	Crosshair.EnsurePresetDir()
	local safeName = Crosshair.SanitizePresetName(name)
	local path = Crosshair.PresetDir .. "/" .. safeName .. ".txt"
	file.Write(path, Crosshair.ExportCode(settings))
	return safeName, path
end

function Crosshair.LoadPresetFile(name)
	local safeName = Crosshair.SanitizePresetName(name)
	local path = Crosshair.PresetDir .. "/" .. safeName .. ".txt"
	if !file.Exists(path, "DATA") then
		return nil, "Preset not found."
	end

	local code = file.Read(path, "DATA")
	return Crosshair.ParseCode(code)
end

local function passesCpFilter(localPly, target)
	if !localPly:isCP() && target:isCP() then return false end
	if !target:isCP() && localPly:isCP() then return false end
	return true
end

function Crosshair.IsFriendlyPlayer(target)
	local ply = LocalPlayer()
	if !IsValid(ply) || !IsValid(target) || !target:IsPlayer() || target == ply then return false end
	if target:Team() == TEAM_ADMIN || target:Team() == TEAM_MOD then return false end

	local myGang = ply:GetGang()
	if myGang && target:GetGang() == myGang && passesCpFilter(ply, target) then
		return true
	end

	local allyGang = ply:GetNetVar("gangAllyName")
	if allyGang && allyGang != "" && target:GetGang() == allyGang && passesCpFilter(ply, target) then
		return true
	end

	local keypadGangs = ply:GetNetVar("KeypadGangs")
	if istable(keypadGangs) && target:GetGang() && keypadGangs[target:GetGang()] then
		return true
	end

	local keypadPlayers = ply:GetNetVar("KeypadPlayers")
	if istable(keypadPlayers) && keypadPlayers[target] then
		return true
	end

	if ply:isCP() && target:isCP() then
		return true
	end

	return false
end

function Crosshair.IsAimingAtTeammate(settings)
	settings = settings || Crosshair.GetSettings()
	if !settings.teammate_warn then return false end

	local ply = LocalPlayer()
	if !IsValid(ply) || !ply:Alive() then return false end

	local trace = ply:GetEyeTrace()
	if !trace.Hit || !IsValid(trace.Entity) || !trace.Entity:IsPlayer() then return false end

	return Crosshair.IsFriendlyPlayer(trace.Entity)
end

function Crosshair.DrawAt(centerX, centerY, settings, forceTeammateRed)
	settings = Crosshair.NormalizeSettings(settings || Crosshair.GetSettings())

	local length = settings.length
	local gap = settings.gap
	local thickness = settings.thickness
	local useOutline = settings.outline
	local outlineThickness = settings.outline_thickness

	local color = Color(settings.r, settings.g, settings.b, settings.a)
	if forceTeammateRed || (settings.teammate_warn && Crosshair.IsAimingAtTeammate(settings)) then
		color = Color(255, 0, 0, 255)
	end

	local function drawSegment(x, y, w, h)
		if useOutline then
			local ot = outlineThickness
			surface.SetDrawColor(0, 0, 0, color.a)
			surface.DrawRect(x - ot, y - ot, w + ot * 2, h + ot * 2)
		end
		surface.SetDrawColor(color)
		surface.DrawRect(x, y, w, h)
	end

	local topY = centerY - gap - length
	local bottomY = centerY + gap
	local leftX = centerX - gap - length
	local rightX = centerX + gap

	drawSegment(centerX - thickness / 2, topY, thickness, length)
	drawSegment(centerX - thickness / 2, bottomY, thickness, length)
	drawSegment(leftX, centerY - thickness / 2, length, thickness)
	drawSegment(rightX, centerY - thickness / 2, length, thickness)

	if settings.dot then
		local dotSize = math.max(1, thickness)
		drawSegment(centerX - dotSize / 2, centerY - dotSize / 2, dotSize, dotSize)
	end
end

hook.Add("HUDPaint", "Cloud.Crosshair", function()
	if !cvEnabled:GetBool() then return end
	Crosshair.DrawAt(ScrW() / 2, ScrH() / 2)
end)

local function paintPreviewBackground(panel, w, h)
	draw.RoundedBox(0, 0, 0, w, h, Color(35, 35, 35, 255))

	local tile = 12
	for x = 0, w, tile do
		for y = 0, h, tile do
			local light = ((x / tile) + (y / tile)) % 2 == 0
			draw.RoundedBox(0, x, y, tile, tile, light && Color(220, 220, 220, 255) || Color(120, 120, 120, 255))
		end
	end

	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

function Crosshair.OpenMenu()
	if IsValid(Crosshair.MenuFrame) then
		Crosshair.MenuFrame:MakePopup()
		Crosshair.MenuFrame:Center()
		return
	end

	local draft = Crosshair.GetSettings()
	local syncingControls = false

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(math.min(ScrW() * 0.38, 520), math.min(ScrH() * 0.86, 720))
	frame:Center()
	frame:SetTitle("Crosshair Customizer")
	frame:MakePopup()
	Crosshair.MenuFrame = frame

	function frame:OnRemove()
		if Crosshair.MenuFrame == self then
			Crosshair.MenuFrame = nil
		end
	end

	local preview = vgui.Create("DPanel", frame)
	preview:SetPos(10, 40)
	preview:SetSize(frame:GetWide() - 20, 120)
	preview.Paint = function(self, w, h)
		paintPreviewBackground(self, w, h)
		Crosshair.DrawAt(w / 2, h / 2, draft)
	end

	local footerHeight = 168
	local scrollTop = preview.y + preview:GetTall() + 10
	local scroll = vgui.Create("dank_ui.scroll", frame)
	scroll:SetPos(10, scrollTop)
	scroll:SetSize(frame:GetWide() - 20, frame:GetTall() - scrollTop - footerHeight - 10)
	scroll:SetPadding(0)
	scroll:SetSpacing(2)

	local controls = {}

	local function setDraftField(field, value)
		if syncingControls then return end
		if field == "enabled" || field == "dot" || field == "outline" || field == "teammate_warn" then
			draft[field] = asBool(value)
		else
			draft[field] = value
		end
		draft = Crosshair.NormalizeSettings(draft)
	end

	local function syncControlsFromDraft()
		syncingControls = true
		controls.enabled:SetChecked(draft.enabled)
		controls.dot:SetChecked(draft.dot)
		controls.length:SetValue(draft.length)
		controls.thickness:SetValue(draft.thickness)
		controls.gap:SetValue(draft.gap)
		controls.outline:SetChecked(draft.outline)
		controls.outline_thickness:SetValue(draft.outline_thickness)
		controls.r:SetValue(draft.r)
		controls.g:SetValue(draft.g)
		controls.b:SetValue(draft.b)
		controls.a:SetValue(draft.a)
		controls.teammate_warn:SetChecked(draft.teammate_warn)
		syncingControls = false
	end

	local function addSlider(scrollPanel, text, field, minVal, maxVal)
		local slider = vgui.Create("DNumSlider", scrollPanel)
		slider:SetSize(scrollPanel:GetWide(), 32)
		slider:SetText(text)
		slider:SetMin(minVal)
		slider:SetMax(maxVal)
		slider:SetDecimals(0)
		slider:SetValue(draft[field])
		slider.OnValueChanged = function(_, val)
			setDraftField(field, val)
		end
		scrollPanel:AddItem(slider)
		controls[field] = slider
		return slider
	end

	local function addToggle(scrollPanel, text, field)
		local check = vgui.Create("DCheckBoxLabel", scrollPanel)
		check:SetSize(scrollPanel:GetWide(), 22)
		check:SetText(text)
		check:SetChecked(draft[field])
		function check:OnChange(val)
			setDraftField(field, val)
		end
		scrollPanel:AddItem(check)
		controls[field] = check
		return check
	end

	addToggle(scroll, "Enable custom crosshair", "enabled")
	addToggle(scroll, "Center dot", "dot")
	addSlider(scroll, "Length", "length", 1, 40)
	addSlider(scroll, "Thickness", "thickness", 1, 12)
	addSlider(scroll, "Gap", "gap", -20, 40)
	addToggle(scroll, "Outline", "outline")
	addSlider(scroll, "Outline thickness", "outline_thickness", 1, 6)
	addSlider(scroll, "Red", "r", 0, 255)
	addSlider(scroll, "Green", "g", 0, 255)
	addSlider(scroll, "Blue", "b", 0, 255)
	addSlider(scroll, "Alpha", "a", 0, 255)
	addToggle(scroll, "Teammate warning (red when aiming at friend)", "teammate_warn")

	local footer = vgui.Create("DPanel", frame)
	footer:SetPos(10, frame:GetTall() - footerHeight)
	footer:SetSize(frame:GetWide() - 20, footerHeight)
	footer.Paint = function() end

	local importEntry = vgui.Create("DTextEntry", footer)
	importEntry:SetPos(0, 0)
	importEntry:SetSize(footer:GetWide(), 24)
	importEntry:SetPlaceholderText("Paste a crosshair share code here")

	local presetNameEntry = vgui.Create("DTextEntry", footer)
	presetNameEntry:SetPos(0, 30)
	presetNameEntry:SetSize(footer:GetWide() * 0.55 - 5, 24)
	presetNameEntry:SetPlaceholderText("Preset file name")

	local presetCombo = vgui.Create("DComboBox", footer)
	presetCombo:SetPos(0, 60)
	presetCombo:SetSize(footer:GetWide() * 0.55 - 5, 24)
	presetCombo:SetValue("Select saved preset")

	local function refreshPresetList(selectName)
		presetCombo:Clear()
		presetCombo:SetValue("Select saved preset")

		for _, presetName in ipairs(Crosshair.ListPresets()) do
			presetCombo:AddChoice(presetName)
			if selectName && presetName == selectName then
				presetCombo:SetValue(presetName)
			end
		end
	end

	refreshPresetList()

	local saveFileBtn = vgui.Create("DButton", footer)
	saveFileBtn:SetPos(footer:GetWide() * 0.55 + 5, 30)
	saveFileBtn:SetSize(footer:GetWide() * 0.45 - 5, 24)
	saveFileBtn:SetText("Save to file")

	local loadFileBtn = vgui.Create("DButton", footer)
	loadFileBtn:SetPos(footer:GetWide() * 0.55 + 5, 60)
	loadFileBtn:SetSize(footer:GetWide() * 0.45 - 5, 24)
	loadFileBtn:SetText("Load from file")

	local applyBtn = vgui.Create("DButton", footer)
	applyBtn:SetPos(0, 92)
	applyBtn:SetSize(footer:GetWide(), 32)
	applyBtn:SetText("Apply changes")

	local actionY = 130
	local actionBtnW = (footer:GetWide() - 10) / 3

	local shareBtn = vgui.Create("DButton", footer)
	shareBtn:SetPos(0, actionY)
	shareBtn:SetSize(actionBtnW, 28)
	shareBtn:SetText("Share code")

	local importBtn = vgui.Create("DButton", footer)
	importBtn:SetPos(actionBtnW + 5, actionY)
	importBtn:SetSize(actionBtnW, 28)
	importBtn:SetText("Import to editor")

	local resetBtn = vgui.Create("DButton", footer)
	resetBtn:SetPos((actionBtnW + 5) * 2, actionY)
	resetBtn:SetSize(actionBtnW, 28)
	resetBtn:SetText("Reset editor")

	saveFileBtn.DoClick = function()
		local savedName, path = Crosshair.SavePresetFile(presetNameEntry:GetValue(), draft)
		presetNameEntry:SetValue(savedName)
		refreshPresetList(savedName)
		chat.AddText(Color(140, 200, 255), "[Crosshair] ", color_white, "Saved preset '" .. savedName .. "' to data/" .. path)
	end

	loadFileBtn.DoClick = function()
		local selected = presetCombo:GetValue()
		if !selected || selected == "Select saved preset" then
			chat.AddText(Color(255, 120, 120), "[Crosshair] ", color_white, "Choose a saved preset to load.")
			return
		end

		local settings, err = Crosshair.LoadPresetFile(selected)
		if !settings then
			chat.AddText(Color(255, 120, 120), "[Crosshair] ", color_white, err || "Could not load preset.")
			return
		end

		draft = settings
		syncControlsFromDraft()
		importEntry:SetValue(Crosshair.ExportCode(draft))
		chat.AddText(Color(140, 200, 255), "[Crosshair] ", color_white, "Loaded '" .. selected .. "' into the editor. Press Apply changes to use it in-game.")
	end

	applyBtn.DoClick = function()
		Crosshair.ApplySettings(draft)
		chat.AddText(Color(140, 200, 255), "[Crosshair] ", color_white, "Applied crosshair settings.")
	end

	shareBtn.DoClick = function()
		local code = Crosshair.ExportCode(draft)
		SetClipboardText(code)
		importEntry:SetValue(code)
		chat.AddText(Color(140, 200, 255), "[Crosshair] ", color_white, "Editor code copied to clipboard.")
	end

	importBtn.DoClick = function()
		local settings, err = Crosshair.ParseCode(importEntry:GetValue())
		if !settings then
			chat.AddText(Color(255, 120, 120), "[Crosshair] ", color_white, err || "Import failed.")
			return
		end

		draft = settings
		syncControlsFromDraft()
		chat.AddText(Color(140, 200, 255), "[Crosshair] ", color_white, "Imported into the editor. Press Apply changes to use it in-game.")
	end

	resetBtn.DoClick = function()
		draft = Crosshair.NormalizeSettings(Crosshair.Defaults)
		syncControlsFromDraft()
		importEntry:SetValue(Crosshair.ExportCode(draft))
		chat.AddText(Color(140, 200, 255), "[Crosshair] ", color_white, "Editor reset to defaults. Press Apply changes to use them in-game.")
	end

	frame.PerformLayout = function(self, w, h)
		preview:SetWide(w - 20)
		scrollTop = preview.y + preview:GetTall() + 10
		footer:SetPos(10, h - footerHeight)
		footer:SetWide(w - 20)
		scroll:SetPos(10, scrollTop)
		scroll:SetSize(w - 20, h - scrollTop - footerHeight - 10)

		importEntry:SetWide(footer:GetWide())
		presetNameEntry:SetWide(footer:GetWide() * 0.55 - 5)
		presetCombo:SetWide(footer:GetWide() * 0.55 - 5)
		saveFileBtn:SetPos(footer:GetWide() * 0.55 + 5, 30)
		saveFileBtn:SetSize(footer:GetWide() * 0.45 - 5, 24)
		loadFileBtn:SetPos(footer:GetWide() * 0.55 + 5, 60)
		loadFileBtn:SetSize(footer:GetWide() * 0.45 - 5, 24)
		applyBtn:SetWide(footer:GetWide())

		actionBtnW = (footer:GetWide() - 10) / 3
		shareBtn:SetSize(actionBtnW, 28)
		importBtn:SetPos(actionBtnW + 5, actionY)
		importBtn:SetSize(actionBtnW, 28)
		resetBtn:SetPos((actionBtnW + 5) * 2, actionY)
		resetBtn:SetSize(actionBtnW, 28)
	end
end

concommand.Add("crosshair_menu", function()
	Crosshair.OpenMenu()
end)

concommand.Add("crosshair_import", function(_, _, args)
	Crosshair.ImportCode(table.concat(args, " "))
end)

