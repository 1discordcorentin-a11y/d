-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/games/vgui/versus_row.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("dank_ui")
	self.Background = vgui.Create("DPanel", self)
	self.HostImage = vgui.Create("AvatarImage", self.Background)
	self.VS = DankUI.CreateLabel(self.Background, "VS", "dank_ui.medium")
	self.OpponentImage = vgui.Create("AvatarImage", self.Background)
	self.Amount = 0
	self.AmountLbl = DankUI.CreateLabel(self.Background, self.Amount .. " TKN", "dank_ui.medium")
	self.ActionBTN = vgui.Create("DButton", self.Background)
	self.WinnerLbl = DankUI.CreateLabel(self.Background, "Winner: ", "dank_ui.medium")
	self.WinnerImage = vgui.Create("AvatarImage", self.Background)
	self.WinnerLbl:SetVisible(false)
	self.WinnerImage:SetVisible(false)
end

function PANEL:SetHost(ply)
	self.Host = ply
	self.HostImage:SetPlayer(ply, 64)
	self.ActionBTN:SetText(LocalPlayer() == self.Host and "Cancel" or "Join")
	self.ActionBTN.DoClick = function()
		if LocalPlayer() == self.Host then
            RunConsoleCommand("_versus_cancel", amount)
		else
			if LocalPlayer():GetTokens() >= self.Amount then
				net.Start("Versus.Join")
					net.WriteEntity(self.Host)
				net.SendToServer()
			end
		end
	end
end

function PANEL:GetHost()
	return self.Host
end

function PANEL:UpdateImage()
	self.WinnerImage:SetPlayer(self.NextImage, 64)
	if self.NextImage == self.Host then
		self.NextImage = self.Opponent
	else
		self.NextImage = self.Host
	end
end

function PANEL:End()
	surface.PlaySound("buttons/blip1.wav")
	self.WinnerImage:SetPlayer(self.Winner, 64)
	timer.Simple(10, function()
		if IsValid(self) then
            self:AlphaTo(0, 0.25, 0, function()
				self:Remove()
			end)
		end
	end)
end

function PANEL:Timer()
	self.Time = self.Time * 1.25
	self:UpdateImage()
	if self.Time >= 0.7 then
		self:End()
	else
		self:DoAnimation()
	end
end

function PANEL:DoAnimation()
	timer.Simple(self.Time, function()
		if !IsValid(self) then return end
		self:Timer()
		surface.PlaySound("buttons/lightswitch2.wav")
	end)
end

function PANEL:SetInProgress(opponent, winner)
	self.Opponent = opponent
	self.OpponentImage:SetPlayer(opponent, 64)
	self.ActionBTN:SetVisible(false)
	self.WinnerLbl:SetVisible(true)
	local tbl = {winner, opponent}
	self.NextImage = tbl[math.random(#tbl)]
	self.WinnerImage:SetVisible(true)
	self.Winner = winner
	self.Time = 0.05
	self:DoAnimation()
end

function PANEL:SetAmount(amount)
	self.Amount = amount
	self.AmountLbl:Remove()
	self.AmountLbl = DankUI.CreateLabel(self.Background, self.Amount .. " TKN", "dank_ui.medium")
end

function PANEL:PerformLayout()
	self.Background:Dock(FILL)
	self.HostImage:SetSize(64, 64)
	self.HostImage:SetPos(10, self:GetTall() / 2 - 64 / 2)
	self.VS:SetPos(self.HostImage.x + self.HostImage:GetWide() + 10, self:GetTall() / 2 - self.VS:GetTall() / 2)
	self.OpponentImage:SetSize(64, 64)
	self.OpponentImage:SetPos(self.VS.x + self.VS:GetWide() + 10, self:GetTall() / 2 - 64 / 2)
	self.AmountLbl:Center()
	self.ActionBTN:SetSize(self:GetWide() * 0.2, self:GetTall() - 20)
	self.ActionBTN:SetPos(self:GetWide() - self.ActionBTN:GetWide() - 10, 10)
	self.WinnerImage:SetSize(64, 64)
	self.WinnerImage:SetPos(self:GetWide() - self.WinnerImage:GetWide() - 10, self:GetTall() / 2 - 64 / 2)
	local space_left = self:GetWide() - (self.AmountLbl.x + self.AmountLbl:GetWide() + self.WinnerImage:GetWide())
	self.WinnerLbl:SetPos(self.WinnerImage.x - self.WinnerLbl:GetWide() - 5, self.AmountLbl.y)
end
vgui.Register("versus_row", PANEL, "Panel")
