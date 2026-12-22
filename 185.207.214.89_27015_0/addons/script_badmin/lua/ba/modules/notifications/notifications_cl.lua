-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/notifications/notifications_cl.lua
-- Modified notification.AddLegacy

cvar.Register 'notification_sound'

	:SetDefault(true, true)

	:AddMetadata('Catagory', 'Другое')

	:AddMetadata('Menu', 'Звук Оповещения')



notification = {}



local function m(m)
	return WebMaterial(m, 'smooth')
end

local colod = Color(0, 89, 255)

local colof = Color(225, 57, 57)

local colog = Color(234, 193, 89)

local coloh = Color(170, 234, 89)


local notifyTypes = {

	[NOTIFY_GENERIC] = {

		Color = colod,

		Icon = m 'sup/ui/notifications/info.png'

	},

	[NOTIFY_ERROR] = {

		Color = colof,

		Icon = m 'sup/ui/notifications/error.png'

	},

	[NOTIFY_UNDO] = {

		Color = colog,

		Icon = m 'sup/ui/notifications/undo.png',

	},

	[NOTIFY_SUCCESS] = {

		Color = coloh,

		Icon = m 'sup/ui/notifications/info.png'

	},

	[NOTIFY_HINT] = {

		Color = colod,

		Icon = m 'sup/ui/notifications/hint.png'

	}

}



for k, v in pairs(notifyTypes) do
	v.BarColor = v.Color:Copy()

	v.BarColor.a = 25
end



local Notices = {}



function notification.AddProgress(uid, text) end

function notification.Kill(uid)
	if IsValid(Notices[uid]) then
		Notices[uid].StartTime = SysTime()

		Notices[uid].Length    = 0.8
	end
end

function notification.AddLegacy(text, type, length)
	type = math.Clamp(type or 0, 0, 4)

	text = tostring(text):Trim()

	if (text:sub(1, 1) == '#') then
		text = language.GetPhrase(text)
	end



	local parent

	if GetOverlayPanel then parent = GetOverlayPanel() end



	table.insert(Notices, ui.Create('NoticePanel', function(self, p)
		self.NotifyType = type

		self.StartTime  = SysTime()

		self.Length     = length

		self.VelX       = 0

		self.VelY       = 0

		self.fx         = ScrW() + 200

		self.fy         = ScrH()

		self:SetText(text)

		self:SetPos(self.fx, self.fy)

		self:SetMouseInputEnabled(false)
	end, parent))



	MsgC(ui.col.White, '[', notifyTypes[type].Color, 'Notification', ui.col.White, '] ', ui.col.White, text .. '\n')



	if (cvar.GetValue("notification_sound")) then
		surface.PlaySound('ambient/water/drip1.wav')
	end
end

-- This is ugly because it's ripped straight from the old notice system

local function UpdateNotice(number, panel, count)
	local x = panel.fx

	local y = panel.fy



	local w = panel:GetWide() + 16

	local h = panel:GetTall() + 16



	local ideal_y = ScrH() - (count - number) * (h - 12) - 150

	local ideal_x = ScrW() - w - 20



	local timeleft = panel.StartTime - (SysTime() - panel.Length)



	if (timeleft < 0.2) then
		ideal_x = ideal_x + w * 2
	end



	local spd = FrameTime() * 15



	y = y + panel.VelY * spd

	x = x + panel.VelX * spd



	local dist = ideal_y - y

	panel.VelY = panel.VelY + dist * spd * 1

	if (math.abs(dist) < 2 && math.abs(panel.VelY) < 0.1) then panel.VelY = 0 end

	local dist = ideal_x - x

	panel.VelX = panel.VelX + dist * spd * 1

	if (math.abs(dist) < 2 && math.abs(panel.VelX) < 0.1) then panel.VelX = 0 end





	panel.VelX = panel.VelX * (0.9 - FrameTime() * 8)

	panel.VelY = panel.VelY * (0.9 - FrameTime() * 8)



	panel.fx = x

	panel.fy = y

	panel:SetPos(panel.fx, panel.fy)
end



hook.Add('Think', 'NotificationThink', function()
	for k, v in ipairs(Notices) do
		UpdateNotice(k, v, #Notices)

		if IsValid(v) and v:KillSelf() then
			table.remove(Notices, k)
		end
	end
end)





local PANEL = {}



function PANEL:Init()
	self.NotifyType = NOTIFY_GENERIC
	self:DockPadding(ww(14), 0, ww(14), 0)
	self:SetTall(hh(38))

	self.Label = ui.Create('DLabel', self)

	self.Label:SetFont('donate.regular.16')

	self.Label:SetTextColor(ui.col.White)

	self.Label:Dock(FILL)
end

local function find_player(nick)
	for _, pl in ipairs(player.GetAll()) do 
		if pl:Nick() == nick then return pl end
	end
end

function PANEL:SetText(txt)
	self.Label:SetText(txt)
	self.Label:SizeToContentsX()

	local t = {txt:match("^(.+) стал (.+)$")}
	self.Player = find_player(t[1])
	self:SetWide(self.Label:GetWide() + ww(28))
	-- self:SizeToContents()
end

function PANEL:SizeToContents()
	-- self.Label:SizeToContents()



	-- self:SetWidth(self.Label:GetWide())

	-- self:SetHeight(hh(38))

	-- self:InvalidateLayout()
end

function PANEL:KillSelf()
	if (self.StartTime + self.Length < SysTime()) then
		self:Remove()

		return true
	end

	return false
end

function PANEL:Paint(w, h)
	if (hook.Call('HUDShouldDraw', GAMEMODE, 'Notifications') == false) then return end



	local timeleft = self.StartTime - (SysTime() - self.Length)



	local inf = notifyTypes[self.NotifyType]

	local clr, clr2
	if IsValid(self.Player) and isplayer(self.Player) then
		local job_color = self.Player:GetJobColor()
		clr, clr2 = job_color:WithAlpha(0.48), job_color:WithAlpha(0)
	else
		clr, clr2 = inf.Color:WithAlpha(0.48), inf.Color:WithAlpha(0)
	end

	RNDX.Draw(h / 2, 0, 0, w, h, nil, RNDX.SHAPE_FIGMA + RNDX.BLUR)

	paint.startPanel(self)
	paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, { clr2, clr, clr, clr2 })
	paint.endPanel()
	RNDX.Draw(h / 2, 0, 0, w, h, HexColor('202020'):WithAlpha(0.24), RNDX.SHAPE_FIGMA)

	RNDX.DrawOutlined(h / 2, 0, 0, w, h, HexColor('FFFFFF'):WithAlpha(0.24), 1.75, RNDX.SHAPE_FIGMA)
end

vgui.Register('NoticePanel', PANEL, 'ui_panel')



concommand.Add('ntest', function()
	for i = 0, 4 do
		notification.AddLegacy(('This is a test notification.'):rep(math.random(1, 3)), i, 5)
	end
end)

