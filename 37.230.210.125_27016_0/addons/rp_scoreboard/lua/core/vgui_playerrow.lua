-- oink.industries
-- lua source: addons/rp_scoreboard/lua/core/vgui_playerrow.lua
local Color, draw, vgui = Color, draw, vgui
local white = Color(220, 220, 220)

local ranks = {
	['user'] = 'icon16/user.png',
	['vip'] = 'icon16/heart.png',
	['dmoderator'] = 'icon16/heart_add.png',
	['dadmin'] = 'icon16/star.png',
	['sadmind'] = 'icon16/award_star_silver_2.png',
	['helper'] = 'icon16/user_add.png',
	['moderator'] = 'icon16/shield.png',
	['admin'] = 'icon16/shield_add.png',
	['stadmin'] = 'icon16/award_star_gold_3.png',
	['operator'] = 'icon16/award_star_add.png',
	['sponsor'] = 'icon16/money_dollar.png',
	['superadmin'] = 'icon16/lightning_add.png',
	['globaladmin'] = 'icon16/world.png',
	['sudoroot'] = 'icon16/tux.png',
    ['root'] = 'icon16/user.png',
}

local PANEL = {}
function PANEL:Init()
	self:SetText('')
	self.avatar = vgui.Create('AvatarImage', self)

	self.avatarbutton = vgui.Create('DButton', self)
	self.avatarbutton:SetText('')
	self.avatarbutton.Paint = function() end

	self.rank = vgui.Create('DImage', self)
	self.name = vgui.Create('DLabel', self)
	self.team = vgui.Create('DLabel', self)
	self.ping = vgui.Create('DLabel', self)
end

function PANEL:SetPlayer(pl)
	self.avatar:SetPlayer(pl, 32)
	self.avatarbutton.DoClick = function()
		pl:ShowProfile()
	end

	self.rank:SetImage(ranks[pl:GetUserGroup()] or 'icon16/user.png')
	self.name:SetText(pl:Name())
	self.team:SetText(pl:GetJobName()) -- [fastrp] маскировка: показываем профессию маскировки
	self.ping:SetText(pl:Ping())
	self.bg = pl:GetJobColor()
end

function PANEL:PerformLayout()
	self.avatar:SetSize(23, 23)
	self.avatar:SetPos(3, 4)

	self.avatarbutton:SetSize(23, 23)
	self.avatarbutton:SetPos(1, 4)

	self.rank:SetSize(16, 16)
	self.rank:SetPos(28, 6)

	self.name:SizeToContents()
	self.name:SetPos(47, 4)

	self.team:SizeToContents()
	self.team:SetPos(self:GetWide() / 2 - self.team:GetWide() / 2, 3)

	self.ping:SizeToContents()
	self.ping:SetPos(self:GetWide() - self.ping:GetWide() - 5, 4)
end


function PANEL:ApplySchemeSettings()
	self.name:SetTextColor(white)
	self.name:SetFont('ScoreBoardUI3Row')

	self.team:SetTextColor(white)
	self.team:SetFont('ScoreBoardUI3Row')

	self.ping:SetTextColor(white)
	self.ping:SetFont('ScoreBoardUI3Row')
end

function PANEL:Paint(w, h)
	draw.RoundedBox(2, 0, 0, w, h, self.bg)
	draw.OutlinedBox(0, 0, w, h, Color(0, 0, 0, 0), Color(24, 24, 24, 200))
end

vgui.Register('ScoreBoardRow', PANEL, 'DButton')
