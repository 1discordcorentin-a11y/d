-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/vgui/label.lua
local PANEL = {}

local COLOR_BACKGROUND = Color(255, 63, 63)

local DOCK_LABEL

AccessorFunc(PANEL, "m_sText", "Text", FORCE_STRING)

function PANEL:Init()
	DOCK_LABEL = BATTLEPASS.ScreenScale(16)

	self:SetMouseInputEnabled(false)
end

function PANEL:PerformLayout(w, h)
	local text = self:GetText()
	if not text then
		return
	end

	do
		surface.SetFont("BATTLEPASS_Category_Label")

		local tw, th = surface.GetTextSize(text)
		tw = tw + DOCK_LABEL
		th = th + (DOCK_LABEL / 2)

		self:SetWide(tw)
		self:SetTall(th)
	end

	local parent = self.Parent
	if IsValid(parent) then
		self:SetPos(parent.PosX + parent:GetWide() - self:GetWide() + (DOCK_LABEL / 2), parent.PosY - (self:GetTall() / 2) + (DOCK_LABEL / 2))
	end
end

function PANEL:Paint(w, h)
	surface.SetDrawColor(COLOR_BACKGROUND)
	surface.DrawRect(0, 0, w, h)

	local text = self:GetText()
	if text then
		draw.SimpleText(text, "BATTLEPASS_Category_Label", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("BATTLEPASS_Label", PANEL, "EditablePanel")
