-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/textscreen.lua
TOOL.Category = "RP"
TOOL.Name = "#tool.textscreen.name"

local TextBox = {}
local linelabels = {}
local labels = {}
local sliders = {}
for i = 1, 5 do
	TOOL.ClientConVar["text" .. i] = ""
	TOOL.ClientConVar["size" .. i] = 20
	TOOL.ClientConVar["r" .. i] = 255
	TOOL.ClientConVar["g" .. i] = 255
	TOOL.ClientConVar["b" .. i] = 255
	TOOL.ClientConVar["a" .. i] = 255
end
TOOL.ClientConVar.twoway = 0
TOOL.ClientConVar.font = "Tahoma"

cleanup.Register("textscreens")

if CLIENT then
	language.Add("tool.textscreen.name", "3D2D Textscreen")
	language.Add("tool.textscreen.desc", "Create a textscreen with multiple lines, font colours and sizes.")
	language.Add("tool.textscreen.0", "Left: Spawn a textscreen, Right: Update textscreen with settings, Reload: Copy settings from existing")

	language.Add("Undone_textscreens", "Undone textscreen")
	language.Add("Cleanup_textscreens", "Textscreens")
	language.Add("Cleaned_textscreens", "Cleaned up all textscreens")

	language.Add("SBoxLimit_textscreens", "You've hit the textscreen limit!")
end

function TOOL:LeftClick(tr)
	if CLIENT then return true end
	if not self:GetWeapon():CheckLimit("textscreens") then return false end

	local text = {}
	for n = 1, 5 do
		text[n] = {
			text = self:GetClientInfo("text" .. n):Left(255),
			color = Color(tonumber(self:GetClientInfo("r" .. n)), tonumber(self:GetClientInfo("g" .. n)), tonumber(self:GetClientInfo("b" .. n)), tonumber(self:GetClientInfo("a" .. n))),
			size = math.Clamp(tonumber(self:GetClientInfo("size" .. n)), 20, 100)
		}
	end

	local ent = ents.Create("sammyservers_textscreen")
	ent:SetPos(tr.HitPos)
	local angle = tr.HitNormal:Angle()
	angle:RotateAroundAxis(tr.HitNormal:Angle():Right(), -90)
	angle:RotateAroundAxis(tr.HitNormal:Angle():Forward(), 90)
	ent:SetAngles(angle)
	ent:Spawn()
	ent:UpdateSettings(text, tobool(self:GetClientInfo("twoway")), self:GetClientInfo("font"))

	local ply = self:GetOwner()

	if tr.Entity:IsValid() then
		tr.Entity:PropLink(ent)
	end

	undo.Create("textscreens")
	undo.AddEntity(ent)
	undo.SetPlayer(ply)
	undo.Finish()

	ply:AddCount("textscreens", ent)
	ply:AddCleanup("textscreens", ent)

	return true
end

function TOOL:RightClick(tr)
	if tr.Entity:GetClass() ~= "sammyservers_textscreen" then return false end
	if CLIENT then return true end

	local text = {}
	for n = 1, 5 do
		text[n] = {
			text = self:GetClientInfo("text" .. n):Left(255),
			color = Color(math.Clamp(tonumber(self:GetClientInfo("r" .. n)), 0, 255), math.Clamp(tonumber(self:GetClientInfo("g" .. n)), 0, 255), math.Clamp(tonumber(self:GetClientInfo("b" .. n)), 0, 255), math.Clamp(tonumber(self:GetClientInfo("a" .. n)), 0, 255)),
			size = math.Clamp(tonumber(self:GetClientInfo("size" .. n)), 20, 100)
		}
	end
	tr.Entity:UpdateSettings(text, tobool(self:GetClientInfo("twoway")), self:GetClientInfo("font"))

	return true
end

function TOOL:Reload(tr)
	if tr.Entity:GetClass() ~= "sammyservers_textscreen" then return false end
	if SERVER then return true end

	local ent = tr.Entity

	for n = 1, 5 do
		local line = ent:GetNWString("text" .. n)
		if line ~= "" then
			RunConsoleCommand("textscreen_text" .. n, line)
			RunConsoleCommand("textscreen_r" .. n, ent:GetNWInt("r" .. n))
			RunConsoleCommand("textscreen_g" .. n, ent:GetNWInt("g" .. n))
			RunConsoleCommand("textscreen_b" .. n, ent:GetNWInt("b" .. n))
			RunConsoleCommand("textscreen_a" .. n, ent:GetNWInt("a" .. n))
			RunConsoleCommand("textscreen_size" .. n, ent:GetNWInt("size" .. n))
			RunConsoleCommand("textscreen_twoway", ent:GetNWBool("twoway") and 1 or 0)
			RunConsoleCommand("textscreen_font", ent:GetNWString("font", "Tahoma"))
		else
			RunConsoleCommand("textscreen_text" .. n, "")
		end
	end

end

local bgmat = CLIENT and CreateMaterial("textscreen_bg", "UnlitGeneric", {})
if CLIENT then
	bgmat:SetTexture("$basetexture", "agency/wall/brick_white")
end

local ConVarsDefault = TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)
	local font
	CPanel:AddControl("Header", {Text = "#Tool.textscreen.name", Description = "#Tool.textscreen.desc"})
	CPanel:AddControl("ComboBox", {MenuButton = 1, Folder = "textscreen", Options = {}, CVars = table.GetKeys(ConVarsDefault)})

	local resetall = vgui.Create("DButton")
	resetall:SetSize(100, 25)
	resetall:SetText("Reset all")
	resetall.DoClick = function()
		local menu = DermaMenu()
		menu:AddOption("Reset colors", function()
			for i = 1, 5 do
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
			end
		end)
		menu:AddOption("Reset sizes", function()
			for i = 1, 5 do
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
			end
		end)
		menu:AddOption("Reset textboxes", function()
			for i = 1, 5 do
				RunConsoleCommand("textscreen_text" .. i, "")
				TextBox[i]:SetValue("")
			end
		end)
		menu:AddOption("Reset everything", function()
			RunConsoleCommand("textscreen_font", "Tahoma")
			font:SetValue("Tahoma")
			for i = 1, 5 do
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
				RunConsoleCommand("textscreen_text" .. i, "")
				TextBox[i]:SetValue("")
				labels[i]:SetFont("TS " .. "Tahoma" .. " " .. 20)
			end
		end)
		menu:Open()
	end
	CPanel:AddItem(resetall)

	local resetline = vgui.Create("DButton")
	resetline:SetSize(100, 25)
	resetline:SetText("Reset line")
	resetline.DoClick = function()
		local menu = DermaMenu()
		for i = 1, 5 do
			menu:AddOption("Reset line " .. i, function()
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
				RunConsoleCommand("textscreen_text" .. i, "")
				TextBox[i]:SetValue("")
			end)
		end
		menu:AddOption("Reset all lines", function()
			for i = 1, 5 do
				RunConsoleCommand("textscreen_r" .. i, 255)
				RunConsoleCommand("textscreen_g" .. i, 255)
				RunConsoleCommand("textscreen_b" .. i, 255)
				RunConsoleCommand("textscreen_a" .. i, 255)
				RunConsoleCommand("textscreen_size" .. i, 20)
				sliders[i]:SetValue(20)
				RunConsoleCommand("textscreen_text" .. i, "")
				TextBox[i]:SetValue("")
			end
		end)
		menu:Open()
	end
	CPanel:AddItem(resetline)

	local fontname = GetConVarString("textscreen_font")
	fontname = fontname == "" and "Tahoma" or fontname
	font = vgui.Create("DComboBox")
	font:SetText("Show text on both sides")
	--font:SetConVar("textscreen_font")

	for fontname in pairs(TSFonts) do
		font:AddChoice(fontname, nil)
	end
	font:SetValue(fontname)
	CPanel:AddItem(font)

	function font:OnSelect( index, value, data )
		fontname = value
		RunConsoleCommand("textscreen_font", value)
		for i = 1, 5 do
			local size = GetConVarString("textscreen_size" .. i)
			labels[i]:SetFont("TS " .. fontname .. " " .. math.Clamp(math.Round(size), 1, 100))
		end
	end

	cvars.RemoveChangeCallback("textscreen_font", "textscreen_font")
	cvars.AddChangeCallback("textscreen_font", function(_, _, value)
		fontname = value
		font:SetValue(fontname)
		for i = 1, 5 do
			local size = GetConVarString("textscreen_size" .. i)
			labels[i]:SetFont("TS " .. fontname .. " " .. math.Clamp(math.Round(size), 1, 100))
		end
	end, "textscreen_font")

	local twoway = vgui.Create("DCheckBoxLabel")
	twoway:SetText("Show text on both sides")
	twoway:SetConVar("textscreen_twoway")
	twoway:SizeToContents()
	CPanel:AddItem(twoway)

	for i = 1, 5 do
		linelabels[i] = CPanel:AddControl("Label", {
			Text = "Line " .. i,
			Description = "Line " .. i
		})
		linelabels[i]:SetFont("Default")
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
			labels[i]:SetFont("TS " .. fontname .. " " ..  math.Clamp(math.Round(value), 1, 100))
			labels[i]:SetTall(math.Round(value))
		end
		CPanel:AddItem(sliders[i])
		TextBox[i] = vgui.Create("DTextEntry")
		TextBox[i]:SetUpdateOnType(true)
		TextBox[i]:SetEnterAllowed(true)
		TextBox[i]:SetConVar("textscreen_text" .. i)
		TextBox[i]:SetValue(GetConVarString("textscreen_text" .. i))
		TextBox[i].OnTextChanged = function()
			labels[i]:SetText(TextBox[i]:GetValue())
		end
		CPanel:AddItem(TextBox[i])
		labels[i] = CPanel:AddControl("Label", {
			Text = "Line " .. i,
			Description = "Line " .. i
		})
		labels[i]:SetFont("TS " .. fontname .. " " .. math.Clamp(math.Round(GetConVarString("textscreen_size" .. i)), 1, 100))
		labels[i]:SetTall(GetConVarString("textscreen_size" .. i))
		labels[i]:SetText(GetConVarString("textscreen_text" .. i))
		labels[i].Think = function()
			labels[i]:SetColor(Color(GetConVarNumber("textscreen_r" .. i), GetConVarNumber("textscreen_g" .. i), GetConVarNumber("textscreen_b" .. i), GetConVarNumber("textscreen_a" .. i)))
		end
		labels[i].Paint = function(s, w, h)
			surface.SetDrawColor(color_white)
			surface.SetMaterial(bgmat)
			surface.DrawTexturedRect(0, 0, w, w)
		end
	end
end
