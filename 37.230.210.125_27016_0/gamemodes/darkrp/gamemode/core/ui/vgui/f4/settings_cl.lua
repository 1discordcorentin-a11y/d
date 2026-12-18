-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f4/settings_cl.lua
local PANEL = {}

function PANEL:Init()
	self.Settings = ui.Create('ui_settingspanel', self)
	self.Settings.Paint = function(s, w, h)
		draw.Outline(0, 0, w, h, ui.col.Outline)
	end
	self.Settings:Populate({'Медиа-плейер', 'Чат', 'HUD', 'Другое'})
end

function PANEL:PerformLayout()
	self.Settings:SetPos(0, 0)
	self.Settings:SetSize(self:GetWide() - (self:GetWide() * 0.5) + 1, self:GetTall())
end

vgui.Register('rp_settings', PANEL, 'Panel')

