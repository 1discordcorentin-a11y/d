-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/textscreen.lua
TOOL.Category = "Construction"
TOOL.Name = "#Tool.textscreen.name"
TOOL.Command = nil
TOOL.ConfigName = ""
local textBox = {}
local lineLabels = {}
local labels = {}
local sliders = {}
local fontsel = {}
local spacers = {}

for i = 1, Cloud.Textscreens.Max do
	TOOL.ClientConVar["text" .. i] = ""
	TOOL.ClientConVar["size" .. i] = 20
	TOOL.ClientConVar["r" .. i] = 255
	TOOL.ClientConVar["g" .. i] = 255
	TOOL.ClientConVar["b" .. i] = 255
	TOOL.ClientConVar["a" .. i] = 255
end

cleanup.Register("textscreens")

if (CLIENT) then
	language.Add("Tool.textscreen.name", "3D2D Textscreen")
	language.Add("Tool.textscreen.desc", "Create a textscreen with multiple lines, font colours and sizes.")
	language.Add("Tool.textscreen.0", "Left Click: Spawn a textscreen Right Click: Update textscreen with settings")
	language.Add("Tool_textscreen_0", "Left Click: Spawn a textscreen Right Click: Update textscreen with settings")
	language.Add("Undone.textscreens", "Undone textscreen")
	language.Add("Undone_textscreens", "Undone textscreen")
	language.Add("Cleanup.textscreens", "Textscreens")
	language.Add("Cleanup_textscreens", "Textscreens")
	language.Add("Cleaned.textscreens", "Cleaned up all textscreens")
	language.Add("Cleaned_textscreens", "Cleaned up all textscreens")
	language.Add("SBoxLimit.textscreens", "You've hit the textscreen limit!")
	language.Add("SBoxLimit_textscreens", "You've hit the textscreen limit!")
end

function TOOL:GetClientColor(i)
	local r = tonumber(self:GetClientInfo("r"..i))
	local g = tonumber(self:GetClientInfo("g"..i))
	local b = tonumber(self:GetClientInfo("b"..i))
	local a = tonumber(self:GetClientInfo("a"..i))
	return Color(r or 0, g or 0, b or 0, a or 0)
end

local BannedPosition = Cloud.Zone.BannedPosition

function TOOL:LeftClick(tr)
	if (tr.Entity:GetClass() == "player") then return false end
	if (CLIENT) then return true end
	local ply = self:GetOwner()
	if ply.NextTextScreen and ply.NextTextScreen > CurTime() then return false end
	ply.NextTextScreen = CurTime() + 1.5
	if (ply:HasItem("extra_textscreen") && ply:GetCount("textscreens") >= 4) || (!ply:HasItem("extra_textscreen") && ply:GetCount("textscreens") >= 2) then
		return self:GetWeapon():CheckLimit("textscreens")
	end
	if BannedPosition(tr.HitPos) then
		return
	end
	local textScreen = ents.Create("sammyservers_textscreen")
	textScreen:SetPos(tr.HitPos)
	local angle = tr.HitNormal:Angle()
	angle:RotateAroundAxis(tr.HitNormal:Angle():Right(), -90)
	angle:RotateAroundAxis(tr.HitNormal:Angle():Forward(), 90)
	textScreen:SetAngles(angle)
	textScreen:Spawn()
	textScreen:Activate()

	local set_count = 0
	local lines = ""
	for i = 1, Cloud.Textscreens.Max do
		local size = tonumber(self:GetClientInfo("size"..i)) or 60
		local text = self:GetClientInfo("text"..i)
		if Cloud.ContainsBadWord(text) || text == "" then
			continue
		end
		textScreen:SetLine(i, text, self:GetClientColor(i), size, self:GetClientInfo("font_cg"..i))
		lines = lines .. text .. "\n"
		set_count = set_count + 1
	end
	if set_count < 1 then
		textScreen:Remove()
		return
	end
	hook.Run("Textscreen", ply, tr.Entity, lines)

	-- Line
	-- text
	-- Color
	undo.Create("textscreens")
	undo.AddEntity(textScreen)
	undo.SetPlayer(ply)
	undo.Finish()
	ply:AddCount("textscreens", textScreen)
	ply:AddCleanup("textscreens", textScreen)

	return true
end

function TOOL.BuildCPanel(CPanel)
	CPanel:AddControl("Header", {
		Text = "#Tool.textscreen.name",
		Description = "#Tool.textscreen.desc"
	})

	resetall = vgui.Create("DButton", resetbuttons)
	resetall:SetSize(100, 25)
	resetall:SetText("Reset all")

	resetall.DoClick = function()
		local menu = DermaMenu()

		menu:AddOption("Reset colors", function()
			for i = 1, Cloud.Textscreens.Max do
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
			end
		end)

		menu:AddOption("Reset sizes", function()
			for i = 1, Cloud.Textscreens.Max do
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
			end
		end)

		menu:AddOption("Reset textboxes", function()
			for i = 1, Cloud.Textscreens.Max do
				RunConsoleCommand("textscreen_text" .. i, "")
				textBox[i]:SetValue("")
			end
		end)

		menu:AddOption("Reset everything", function()
			for i = 1, Cloud.Textscreens.Max do
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
				RunConsoleCommand("textscreen_text" .. i, "")
				textBox[i]:SetValue("")
			end
		end)

		menu:Open()
	end

	CPanel:AddItem(resetall)
	resetline = vgui.Create("DButton")
	resetline:SetSize(100, 25)
	resetline:SetText("Reset line")

	resetline.DoClick = function()
		local menu = DermaMenu()

		for i = 1, Cloud.Textscreens.Max do
			menu:AddOption("Reset line " .. i, function()
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
				RunConsoleCommand("textscreen_text" .. i, "")
				textBox[i]:SetValue("")
			end)
		end

		menu:AddOption("Reset all lines", function()
			for i = 1, Cloud.Textscreens.Max do
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
				RunConsoleCommand("textscreen_text" .. i, "")
				textBox[i]:SetValue("")
			end
		end)

		menu:Open()
	end

	CPanel:AddItem(resetline)

	for i = 1, Cloud.Textscreens.Max do

		lineLabels[i] = CPanel:AddControl("Label", {
			Text = "Line " .. i,
			Description = "Line " .. i
		})

		lineLabels[i]:SetFont("Default")

		CPanel:AddControl("Color", {
			Label = "Line " .. i .. " font color",
			Red = "textscreen_r" .. i,
			Green = "textscreen_g" .. i,
			Blue = "textscreen_b" .. i,
			Alpha = "textscreen_a" .. i,
			ShowHSV = 1,
			ShowRGB = 1,
			Multiplier = 255
		})

		sliders[i] = vgui.Create("DNumSlider")
		sliders[i]:SetText("Font size")
		sliders[i]:SetMinMax(20, 100)
		sliders[i]:SetDecimals(0)
		sliders[i]:SetValue(20)
		sliders[i]:SetConVar("textscreen_size" .. i)

		sliders[i].OnValueChanged = function(panel, value)
			labels[i]:SetFont("V" .. math.Round(value))
		end

		CPanel:AddItem(sliders[i])
		textBox[i] = vgui.Create("DTextEntry")
		textBox[i]:SetUpdateOnType(true)
		textBox[i]:SetEnterAllowed(true)
		textBox[i]:SetConVar("textscreen_text" .. i)
		textBox[i]:SetValue( GetConVar("textscreen_text" .. i):GetString() )

		textBox[i].OnTextChanged = function()
			labels[i]:SetText(textBox[i]:GetValue())
		end

		CPanel:AddItem(textBox[i])

		labels[i] = CPanel:AddControl("Label", {
			Text = GetConVar("textscreen_text"..i):GetString(),
			Description = GetConVar("textscreen_text"..i):GetString(),
		})

		labels[i]:SetFont("Default")

		labels[i]:SetSize(500,75)

		labels[i].Think = function()
			labels[i]:SetColor(
				Color(
					GetConVar("textscreen_r" .. i):GetInt(),
					GetConVar("textscreen_g" .. i):GetInt(),
					GetConVar("textscreen_b" .. i):GetInt(),
					GetConVar("textscreen_a" .. i):GetInt()
				)
			)
		end
	end
end
