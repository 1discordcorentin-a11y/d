-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/titles/cl_titles.lua
local Titles = Cloud.Titles

local WORLD_FONT = "dank_ui.large"
local FIT_FONTS = {"dank_ui.medium", "dank_ui.20", "dank_ui.small"}
local SHADOW = Color(0, 0, 0, 220)
local DISABLED_TEXT = Color(120, 120, 120, 180)
local BODY_BONE = "ValveBiped.Bip01_Spine2"
local layouts = {}
local pulseColor = Color(255, 255, 255)
local thirdPerson

local function readDef()
	local def = {}
	def.id = net.ReadUInt(32)
	def.kind = net.ReadString()
	def.name = net.ReadString()
	def.style = net.ReadString()
	def.color = net.ReadColor(false)
	def.price = net.ReadUInt(32)
	def.on_sale = net.ReadBool()
	return def
end

net.Receive("Titles.Defs", function()
	local defs = {}
	for _ = 1, net.ReadUInt(12) do
		local def = readDef()
		defs[def.id] = def
	end
	Titles.Defs = defs
	hook.Run("Titles.DefsChanged")
end)

net.Receive("Titles.Set", function()
	local ply = net.ReadPlayer()
	local loadout = {}
	loadout.title = net.ReadUInt(32)
	loadout.effect = net.ReadUInt(32)
	loadout.text = net.ReadString()
	loadout.color = net.ReadColor(false)
	if IsValid(ply) then
		ply.TitleLoadout = loadout
	end
end)

local function layout(text, font)
	local key = font .. "\n" .. text
	if layouts[key] then return layouts[key] end
	surface.SetFont(font)
	local letters, width = {}, 0
	for _, code in utf8.codes(text) do
		local letter = utf8.char(code)
		table.insert(letters, {text = letter, x = width})
		width = width + surface.GetTextSize(letter)
	end
	local _, height = surface.GetTextSize(text)
	layouts[key] = {letters = letters, width = width, height = height}
	return layouts[key]
end

local letterStyles = {
	rainbow = function(index, time, color, height)
		return HSVToColor((time * 90 + index * 18) % 360, 0.8, 1), 0
	end,
	wave = function(index, time, color, height)
		return color, math.sin(time * 5 + index * 0.6) * height * 0.12
	end,
}

local wholeStyles = {
	pulse = function(time, color, height)
		local brightness = 0.6 + 0.2 * (math.sin(time * 4) + 1)
		pulseColor.r, pulseColor.g, pulseColor.b = color.r * brightness, color.g * brightness, color.b * brightness
		return pulseColor, 0
	end,
	bounce = function(time, color, height)
		return color, -math.abs(math.sin(time * 3)) * height * 0.25
	end,
}

function Titles.DrawText(display, x, y, font)
	local info = layout(display.text, font)
	local time = RealTime()
	local letterStyle = letterStyles[display.style]
	if letterStyle then
		local left = x - info.width / 2
		for index, letter in ipairs(info.letters) do
			local color, offset = letterStyle(index, time, display.color, info.height)
			draw.SimpleText(letter.text, font, left + letter.x + 1, y + offset + 1, SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(letter.text, font, left + letter.x, y + offset, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		return
	end
	local color, offset = display.color, 0
	local wholeStyle = wholeStyles[display.style]
	if wholeStyle then
		color, offset = wholeStyle(time, display.color, info.height)
	end
	draw.SimpleText(display.text, font, x + 1, y + offset + 1, SHADOW, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(display.text, font, x, y + offset, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function Titles.FitFont(text, room)
	for _, font in ipairs(FIT_FONTS) do
		if layout(text, font).width <= room then return font end
	end
	return FIT_FONTS[#FIT_FONTS]
end

function Titles.TextWidth(text, font)
	return layout(text, font).width
end

function Titles.Display(loadout)
	local def = Titles.Defs[loadout.title]
	if not def then return end
	local text, color = def.name, def.color
	if def.kind == "custom" then
		if loadout.text == "" then return end
		text, color = loadout.text, loadout.color
	end
	local effect = Titles.Defs[loadout.effect]
	return {text = text, color = color, style = effect and effect.style or "static"}
end

local function chestPosition(ent)
	local bone = ent:LookupBone(BODY_BONE)
	local pos = bone and ent:GetBonePosition(bone) or ent:WorldSpaceCenter()
	pos.z = pos.z + Titles.Height
	return pos
end

function Titles.DrawOnBody(ent, display, yaw)
	local forward = Angle(0, yaw, 0):Forward()
	cam.Start3D2D(chestPosition(ent) + forward * Titles.Depth, Angle(0, yaw + 90, 90), Titles.Scale)
		Titles.DrawText(display, 0, 0, WORLD_FONT)
	cam.End3D2D()
end

local function inThirdPerson()
	thirdPerson = thirdPerson or GetConVar("cg_thirdperson")
	return thirdPerson ~= nil and thirdPerson:GetBool()
end

local function seesOwnBody()
	local me = LocalPlayer()
	return inThirdPerson() or me:GetViewEntity() ~= me
end

local function shouldDraw(ply)
	local inView = LocalPlayer().PlayersInView
	return inView and inView[ply] and (ply ~= LocalPlayer() or seesOwnBody())
end

local function facesViewer(ply, yaw)
	return (EyePos() - ply:GetPos()):Dot(Angle(0, yaw, 0):Forward()) > 0
end

hook.Add("PostPlayerDraw", "Titles.Draw", function(ply)
	local loadout = ply.TitleLoadout
	if not loadout or loadout.title == 0 or not shouldDraw(ply) then return end
	local yaw = ply:EyeAngles().y
	local display = Titles.Display(loadout)
	if display and facesViewer(ply, yaw) then
		Titles.DrawOnBody(ply, display, yaw)
	end
end)

function Titles.SetEnabled(button, enabled)
	button:SetEnabled(enabled)
	if not enabled then
		button:SetTextColor(DISABLED_TEXT)
	end
end

function Titles.Confirm(question, onYes)
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion(question)
	confirm.OnYes = function()
		confirm:Remove()
		onYes()
	end
end

function Titles.CreateLabel(parent, text, color, font)
	local label = DankUI.CreateLabel(parent, text, font or "dank_ui.small")
	label:SetTextColor(color or DankUI.TextColor)
	return label
end

function Titles.OpenTextEditor(options)
	if IsValid(Titles.Editor) then
		Titles.Editor:Remove()
	end
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(420, 455)
	frame:Center()
	frame:SetTitle(options.title)
	Titles.Editor = frame

	local preview = vgui.Create("DPanel", frame)
	preview:SetPos(10, 40)
	preview:SetSize(400, 60)

	local entry = vgui.Create("DTextEntry", frame)
	entry:SetPos(10, 110)
	entry:SetSize(400, 30)
	entry:SetFont("dank_ui.small")
	entry:SetPlaceholderText(Titles.PreviewText)
	entry:SetText(options.text)
	entry:SetUpdateOnType(true)

	local problem = Titles.CreateLabel(frame, "", DankUI.Red)
	problem:SetPos(10, 145)

	local mixer = vgui.Create("DColorMixer", frame)
	mixer:SetPos(10, 170)
	mixer:SetSize(400, 220)
	mixer:SetPalette(false)
	mixer:SetAlphaBar(false)
	mixer:SetWangs(true)
	mixer:SetColor(options.color)

	local save = vgui.Create("DButton", frame)
	save:SetPos(10, 400)
	save:SetSize(400, 35)
	save:SetText(options.saveText)

	local function currentText()
		return Titles.CleanText(entry:GetValue())
	end

	local function refresh()
		local message = Titles.CustomTextError(currentText(), options.allowBlocked) or ""
		problem:SetText(message)
		problem:SizeToContents()
		Titles.SetEnabled(save, message == "")
	end

	preview.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
		local text = currentText()
		Titles.DrawText({text = text ~= "" and text or Titles.PreviewText, color = mixer:GetColor(), style = options.style}, w / 2, h / 2, "dank_ui.medium")
	end
	entry.OnValueChange = refresh
	refresh()

	save.DoClick = function()
		local text = currentText()
		if Titles.CustomTextError(text, options.allowBlocked) then return end
		Titles.Confirm("Set the custom title to " .. text .. "?", function()
			options.onSave(text, mixer:GetColor())
			frame:Close()
		end)
	end
end

function Titles.SendEquip(id, wear)
	net.Start("Titles.Equip")
		net.WriteUInt(id, 32)
		net.WriteBool(wear)
	net.SendToServer()
end

