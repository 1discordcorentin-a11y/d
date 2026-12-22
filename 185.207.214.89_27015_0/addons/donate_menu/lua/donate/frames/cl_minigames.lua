-- oink.industries
-- lua source: addons/donate_menu/lua/donate/frames/cl_minigames.lua
local cfg = donate.config

local minigames = {
	{
		name = 'Сапер',
		icon = cfg.mats.bomb,
		panel = 'donate.pages.miner'
	},
	{
		name = 'Рулетка',
		icon = cfg.mats.minigames_wheel,
		panel = 'donate.pages.spin'
	}
}

local panel = {}

function panel:Init()
	print(LocalPlayer():GetPlayTime())
	local need_time = 60 * 60 * 20
	local player_time = LocalPlayer():GetPlayTime()
	if (player_time < need_time) and not LocalPlayer():IsSuperAdmin() then
		function self:Paint(w, h)
			local need_time = need_time - player_time
			local time = string.FormattedTime(need_time)
			draw.SimpleText('Мини-игры недоступны', 'donate.bold.88', w / 2, h / 2,
				color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			draw.SimpleText('До разблокировки: ' .. (time.h > 0 and time.h .. 'ч' or '') .. time.m .. 'мин',
				'donate.bold.50',
				w / 2,
				h / 2 + hh(20), cfg.clrs.red,
				TEXT_ALIGN_CENTER,
				TEXT_ALIGN_TOP)
		end

		return
	end
	self:DockMargin(ww(96), hh(48), ww(96), hh(48))
	self.scroll = self:Add('DScrollPanel')
	self.scroll:GetVBar():SetHideButtons(true)
	self.scroll:DockMargin(0, hh(48), ww(18), 0)
	self.scroll:Dock(FILL)

	function self.scroll:Paint(w, h)
		paint.startPanel(self, false, true)
	end

	function self.scroll:PaintOver()
		paint.endPanel(false, true)
	end

	local vbar = self.scroll:GetVBar()

	function vbar:Paint(w, h)
		RNDX.Draw(2, ww(1), 0, ww(2), h, Color(77, 77, 77, 60))
	end

	vbar.btnGrip:SetCursor('hand')
	function vbar.btnGrip:Paint(w, h)
		RNDX.Draw(2, 0, 0, w, h, color_white:WithAlpha(0.1))
	end

	vbar.btnUp.Paint = nil
	vbar:SetWide(5)

	self.scroll.list = self.scroll:Add('DIconLayout')
	---@type DIconLayout
	local item_list = self.scroll.list
	do
		item_list:Dock(FILL)
		local gap = ww(20)
		item_list:SetSpaceX(gap)
		item_list:SetSpaceY(hh(20))
		local cardW = ww(1920 - 86 * 2 - gap * (4 - 1)) / 4 - ww(10)

		for k, obj in ipairs(minigames) do
			-- local btn = vgui.Create('DButton')
			local btn = item_list:Add('DButton')
			btn:SetText('')
			btn:SetSize(cardW, hh(266))

			btn.Paint = function(s, w, h)
				s.backColor = (s.backColor or cfg.clrs.tab_back):Lerp(s:IsHovered() and cfg.clrs.tab_back_hover or
					cfg.clrs.tab_back, FrameTime() * 8)
				RNDX.Draw(16, 0, 0, w, h, s.backColor)
				RNDX.DrawOutlined(16, 0, 0, w, h, cfg.clrs.tab_border, 1)

				surface.SetDrawColor(color_white)
				surface.SetMaterial(obj.icon)
				surface.DrawTexturedRect(w / 2 - hh(64), hh(32), hh(128), hh(128))

				draw.SimpleText(obj.name, 'donate.bold.24', w / 2, h - hh(48), color_white, TEXT_ALIGN_CENTER,
					TEXT_ALIGN_CENTER)
			end

			btn.DoClick = function()
				self:SetTab(obj.name, obj.panel)
			end

			-- item_list:AddItem(btn)
		end
	end
	self.scroll:InvalidateLayout(false)
	self.scroll:InvalidateChildren(true)
end

function panel:SetTab(text, class)
	local frame = self:GetParent()

	local function create()
		frame.content = frame:Add(class or 'donate.page')
		frame.content:Dock(FILL)
		-- frame.content:DockMargin(0, hh(48), 0, 0)
		if frame.content.Setup then frame.content:Setup(text, class) end
		if frame.content.CreateAnim then frame.content:CreateAnim() end
	end

	if IsValid(frame.content) then
		if frame.content.CloseAnim then
			frame.content:CloseAnim(function() end)
		else
			frame.content:Remove()
		end
	end

	create()

	return frame.content
end

vgui.Register('donate.minigames.panel', panel, 'EditablePanel')

local switcher = {}

function switcher:Init()
	self:Dock(LEFT)
	self:DockPadding(hh(10), 0, 0, 0)
	self:DockMargin(ww(20), hh(10), 0, hh(10))
	self:SetWide(ww(80))
	self:SetText('')
	self.enable = false
end

function switcher:OnSwitch(bool)
	local frame = self:GetParent():GetParent()
	local header = self:GetParent()

	if bool then
		self:SetTab('Мини-игры', 'donate.minigames.panel')
		self:GetParent().active = nil

		if not IsValid(header.home) then
			header.home = header:Add('donate.minigames.home')
		end
	else
		self:SetTab('Привилегии', 'donate.page')
		header.active = frame.privileges
		if IsValid(header.home) then
			header.home:Remove()
		end
	end
end

function switcher:SetTab(text, class)
	local frame = self:GetParent():GetParent()

	local function create()
		frame.content = frame:Add(class or 'donate.page')
		frame.content:Dock(FILL)
		frame.content:DockMargin(ww(96), hh(48), ww(96), hh(48))
		if frame.content.Setup then frame.content:Setup(text, class) end
		if frame.content.CreateAnim then frame.content:CreateAnim() end
	end

	if IsValid(frame.content) then
		if frame.content.CloseAnim then
			frame.content:CloseAnim(function() end)
		else
			frame.content:Remove()
		end
	end

	create()

	return frame.content
end

function switcher:DoClick()
	self.enable = ! self.enable
	self:OnSwitch(self.enable)
end

function switcher:Switch()
	self:DoClick()
end

local activeColor = HexToColor('413619')
local golden = HexToColor('EAC159')

function switcher:Paint(w, h)
	local size = ww(32)
	local iconSize = hh(18)
	local isEnable = self.enable
	local frac = FrameTime() * 8

	self._x = Lerp(frac, self._x or ww(7), self.enable and ww(40) or ww(7))
	self.backColor = (self.backColor or cfg.clrs.back_hover):Lerp(
		isEnable and golden or cfg.clrs.back_hover,
		frac
	)

	local grad1 = golden:WithAlpha(0)
	self.gradAlpha = Lerp(frac, self.gradAlpha or 0, isEnable and 0.25 or 0)
	local grad2 = golden:WithAlpha(self.gradAlpha)

	RNDX.Draw(h / 2, 0, 0, w, h, cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
	RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)

	RNDX.Draw(size / 2, self._x, h / 2 - size / 2, size, size, self.backColor, RNDX.SHAPE_CIRCLE)
	RNDX.DrawMaterial(0, self._x + size / 2 - iconSize / 2, h / 2 - iconSize / 2, iconSize, iconSize,
		isEnable and activeColor or color_white,
		cfg.mats.minigames)


	RNDX.DrawGradient(self, h / 2, 0, 0, w, h, { grad1, grad2, grad2, grad1 })
end

vgui.Register('donate.minigames.switcher', switcher, 'DButton')

local home = {}

function home:Init()
	self:Dock(LEFT)
	self:DockPadding(hh(10), 0, 0, 0)
	self:DockMargin(ww(10), hh(10), 0, hh(10))
	self:SetWide(ww(50))
	self:SetText('')
	self.enable = false
end

function home:DoClick()
	local frame = self:GetParent():GetParent()

	local function create()
		frame.content = frame:Add('donate.minigames.panel')
		frame.content:Dock(FILL)
		if frame.content.Setup then frame.content:Setup('Мини-игры', 'donate.minigames.panel') end
		if frame.content.CreateAnim then frame.content:CreateAnim() end
	end

	if IsValid(frame.content) then
		if frame.content.CloseAnim then
			frame.content:CloseAnim(function() end)
		else
			frame.content:Remove()
		end
	end

	create()

	return frame.content
end

function home:Paint(w, h)
	local size = ww(24)

	RNDX.Draw(h / 2, 0, 0, w, h, cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
	RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)

	surface.SetDrawColor(ColorAlpha(color_white, 255 * (self:IsHovered() and 0.1 or 1)))
	surface.SetMaterial(cfg.mats.home)
	surface.DrawTexturedRect(w / 2 - size / 2, h / 2 - size / 2, size, size)
end

vgui.Register('donate.minigames.home', home, 'DButton')

