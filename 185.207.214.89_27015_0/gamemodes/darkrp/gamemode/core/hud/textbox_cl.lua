-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/hud/textbox_cl.lua
local PANEL = {}



function PANEL:Init()

	self.NextThink = 0

	self.UpdateRate = 0.1



	self.ColorPrimary = ui.col.FlatBlack:Copy()

	self.ColorSecondary = self.ColorPrimary:Copy()

	self.ColorSecondary.a = 65



	hook('Think', self, function() -- We need to think while not visible

		local shouldDraw = (hook.Call('HUDShouldDraw', GAMEMODE, 'SUPHUD') ~= false) and self:ShouldDraw()

		if (self:IsVisible() ~= shouldDraw) then

			self:SetVisible(shouldDraw)



			if shouldDraw then

				self:Update()

			end



			if IsValid(self:GetParent()) then

				self:GetParent():InvalidateLayout()

			end

		end

	end)



	self:SetMouseInputEnabled(false)

	self:SetKeyboardInputEnabled(false)

end



function PANEL:SetUpdateRate(rate)

	self.UpdateRate = rate

end



function PANEL:SetColor(color)

	self.ColorPrimary.r = color.r

	self.ColorPrimary.g = color.g

	self.ColorPrimary.b = color.b



	self.ColorSecondary.r = color.r

	self.ColorSecondary.g = color.g

	self.ColorSecondary.b = color.b

	self.ColorSecondary.a = 65

end



local materialCache = {}

function PANEL:SetMaterial(material)

	if isstring(material) then

		self.Material = WebMaterial(material, 'smooth')

	else

		self.Material = material

	end



	materialCache[material] = self.Material

end



function PANEL:ShouldDraw()

	return true

end



function PANEL:SetHook(name, callback)

	hook(name, self, function(...)

		callback(...)



		self:Update()

	end)

end



function PANEL:Update()

	self:OnUpdate()

end



function PANEL:OnUpdate()



end



function PANEL:Think()

	if (self.NextThink <= CurTime()) and self:ShouldDraw() then

		self:Update()

		self.NextThink = CurTime() + self.UpdateRate

	end

end



vgui.Register('rp_hud_base', PANEL, 'Panel')

local PANEL = {}



function PANEL:Init()

	self.BaseClass.Init(self)



	self.Title = ui.Create('DLabel', self)

	self.Title:SetFont('ui.18')

	self.Title:SetTextColor(ui.col.White)

	self.Title:Dock(TOP)

	self.Title:DockMargin(39, 5, 5, 5)

	--self.Title.PaintOver = function(s, w, h) draw.Box(0, 0, w, h, ui.col.Red) end



	self.Label = ui.Create('DLabel', self)

	self.Label:SetWrap(true)

	self.Label:SetAutoStretchVertical(true)

	self.Label:SetFont('ui.16')

	self.Label:SetTextColor(ui.col.White)

	self.Label:Dock(TOP)

	self.Label:DockMargin(5, 5, 5, 5)

	--self.Label.PaintOver = function(s, w, h) draw.Box(0, 0, w, h, ui.col.Red) end



	self:SetSize(ScrW() * .175, 200)

end



function PANEL:FindPos()

	return 5, 50

end



function PANEL:GetString()

	return 'This is some text\nIt is not set for some reason\nThat is not good!\naaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasssssssssssssssssssssssssssssaaaaaaaaaaa:('

end



function PANEL:PerformLayout(w, h)

	self.Title:SizeToContentsX()

	self.Title:SetTall(24)

end



function PANEL:SetTitle(title)

	self.Title:SetText(title)

end



function PANEL:Update()

	self.BaseClass.Update(self)



	local value = self:GetString()



	if (self.Value == value) then

		return

	end



	local standardWidth = (ScrW() * .175) - 10

	local minWdith

	local wrappedValues = string.Wrap('ui.16', value, standardWidth)

	for k, v in ipairs(wrappedValues) do

		local w, h = surface.GetTextSize(v)

		if (not minWdith) or (w > minWdith) then

			minWdith = w

		end

	end



	self.Label:SetText(value)

	self.Label:SizeToContents()



	local titleW, titleH = self.Title:GetContentSize()

	self:SetSize(math.Clamp(minWdith, titleW + 34, standardWidth) + 10)

	self:SetPos(self:FindPos())



	self.Value = value

end



function PANEL:Think()

	self.BaseClass.Think(self)



	local h = self.Label:GetTall() + 44

	if (self:GetTall() ~= h) then

		self:SetTall(h)

	end

end



function PANEL:Paint(w, h)

	--draw.Blur(self)



	draw.RoundedBox(5, 0, 0, w, h, ui.col.Background)

	draw.RoundedBox(5, 0, 0, 34, 34, self.ColorPrimary)

	draw.RoundedBox(5, 0, 0, w, 34, self.ColorSecondary)



	surface.SetDrawColor(255, 255, 255)

	surface.SetMaterial(self.Material)

	surface.DrawTexturedRect(5, 5, 24, 24)

end



vgui.Register('rp_hud_textbox', PANEL, 'rp_hud_base')

