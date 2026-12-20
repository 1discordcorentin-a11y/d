-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/jackpot/cl_jackpot_player.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("dank_ui")
	self.panel = vgui.Create("DPanel", self)
	self.avatar = vgui.Create("AvatarImage", self.panel)
	self.name = DankUI.CreateLabel(self.panel, "Unknown", "cg.font.18")
	self.amount = DankUI.CreateLabel(self.panel, "£0", "cg.font.24")
	self.chance = DankUI.CreateLabel(self.panel, "0%", "cg.font.24")
	self.colorBar = vgui.Create("DPanel", self.panel)
end

function PANEL:SetPlayer(ply, amount, color, chance, id)
	self.avatar:SetPlayer(ply, 64)
	self.name:SetText(IsValid(ply) and ply:Nick() or "Unknown")
	self.amount:SetText(Jackpot.Pots[id].format(amount))
	self.chance:SetText(math.Round(chance, 3) .. "%")
	self.colorBar.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, color)
	end
end

function PANEL:PerformLayout()
	self.panel:SetSize(self:GetWide(), self:GetTall())
	self.avatar:SetSize(64, 64)
	self.avatar:SetPos(5, self:GetTall() / 2 - self.avatar:GetTall() / 2)
	self.name:SizeToContents()
	self.name:SetPos(self.avatar:GetWide() + self.avatar.x + 5, 5)
	self.amount:SizeToContents()
	self.amount:SetPos(self.name.x, self.name.y + self.name:GetTall())
	self.chance:SizeToContents()
	self.chance:SetPos(self.amount.x, self.amount.y + self.amount:GetTall())
	self.colorBar:SetSize(self.panel:GetWide() * 0.1 - 2, self.panel:GetTall() - 2)
	self.colorBar:SetPos(self.panel:GetWide() - self.colorBar:GetWide() - 1, 1)
end
vgui.Register("jackpot_player", PANEL, "Panel") 
