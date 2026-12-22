-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/voice_vis/init_cl.lua
local AVATAR = {}

function AVATAR:Init()
	self.base = vgui.Create("AvatarImage", self)
	self.base:Dock(FILL)
	self.base:SetPaintedManually(true)
end

function AVATAR:GetBase()
	return self.base
end

function AVATAR:PushMask(mask)
	render.ClearStencil()
	render.SetStencilEnable(true)

	render.SetStencilWriteMask(1)
	render.SetStencilTestMask(1)

	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(STENCILOPERATION_ZERO)
	render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
	render.SetStencilReferenceValue(1)

	mask()

	render.SetStencilFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
	render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
	render.SetStencilReferenceValue(1)
end

function AVATAR:PopMask()
	render.SetStencilEnable(false)
	render.ClearStencil()
end

function AVATAR:SetPlayer(ply, size)
	self.base:SetPlayer(ply, size)
end

function AVATAR:Paint(w, h)
	self:PushMask(function()
		local poly = {}

		local x, y = w / 2, h / 2
		for angle = 1, 360 do
			local rad = math.rad(angle)

			local cos = math.cos(rad) * y
			local sin = math.sin(rad) * y

			poly[#poly + 1] = {
				x = x + cos,
				y = y + sin
			}
		end

		draw.NoTexture()
		surface.SetDrawColor(255, 255, 255)
		surface.DrawPoly(poly)
	end)
	self.base:PaintManual()
	self:PopMask()
end

vgui.Register("CircularAvatar", AVATAR)


local PANEL             = {}
local VoicePanels       = {}
local PlayerVoicePanels = {}

local material_mic      = Material 'justrp/pinfo/istalking'
local material_muted    = Material 'icons/micoff.png'

local voice_panel_width = ww(300)

function PANEL:Init()
	local parent = self:GetParent()
	parent:SetSize(voice_panel_width, hh(1080 - 28))
	parent:SetPos(ww(1920 - 14) - voice_panel_width, hh(14))
	// Сорри за костыль сверху.

	-- self.Avatar = ui.Create('ui_imagebutton', self)
	self.Avatar = self:Add('CircularAvatar')

	self.Name = ui.Create('DLabel', self)
	self.Name:SetFont('donate.regular.16')
	self.Name:SetTextColor(ui.col.White)

	self.Info = ui.Create('DLabel', self)
	self.Info:SetFont('ui.12')
	self.Info:SetTextColor(ui.col.LightGrey)

	self:SetTall(hh(48))
	self:DockPadding(ww(8), ww(8), ww(16), ww(8))
	self:DockMargin(0, hh(8), 0, 0)
	self:Dock(BOTTOM)
	self:SetAlpha(0)

	hook('PlayerEndVoice', self, function(self, pl)
		if (pl == self.Player) and (not self.FadeOutAnim) then
			self:FadeOut()
		end
	end)

	self.AnimatedIcon = self:Add('Panel')
	self.AnimatedIcon:Dock(RIGHT)
	self.AnimatedIcon:SetWide(ww(16))

	function self.AnimatedIcon:Paint(w, h)
		self.progress = (self.progress or 0) + FrameTime() * 1
		self.progress = self.progress % 1

		local delays = { 0, 0.2, 0.4 }
		local min_height, max_height = hh(4), hh(16)

		for i = 1, 3 do
			local local_progress = (self.progress - delays[i] + 1) % 1
			local alpha = math.abs(local_progress * 2 - 1)
			local height = Lerp(alpha, min_height, max_height)
			local x = 6 * (i - 1)
			local y = h / 2 - height / 2

			RNDX.Draw(3 / 2, x, y, 3, height, color_white, RNDX.SHAPE_FIGMA)
		end
	end
end

function PANEL:PerformLayout(w, h)
	-- self.Avatar:SetPos(4, 4)
	self.Avatar:Dock(LEFT)
	self.Avatar:SetWide(32)
	-- self.Avatar:SetSize(h - 8, h - 8)

	local x, y = self.Avatar:GetPos()
	x, y = h * 0.5, y + self.Avatar:GetWide() + 4

	-- self.Name:SetPos(y, x - ((self.Info:GetText() == "") and (self.Name:GetTall() * 0.5) or (self.Name:GetTall() - 2)))
	self.Name:Dock(LEFT)
	self.Name:DockMargin(8, 0, 0, 0)


	local total_width = self.Name:GetWide() + self.Avatar:GetWide() + self.AnimatedIcon:GetWide() + 16 * 2 + 8 * 2
	-- self:DockMargin(voice_panel_width - (math.Clamp(total_width, ww(150), voice_panel_width)), 0, 0, 0) // Адаптивная версия
	self:DockMargin(voice_panel_width - total_width, 0, 0, 0)
	-- self.Info:Dock(LEFT)
	-- self.Info:SetPos(y, x)
end

function PANEL:Setup(pl)
	local data = hook.Call('PlayerGetVoiceData', nil, pl) or {}

	self.Avatar:SetPlayer(pl)

	self.Name:SetText(data.Name or pl:Name())
	self.Name:SizeToContents()

	-- self.Info:SetText(data.Info or pl:GetOrg() or "")
	self.Info:SetText('')
	-- self.Info:SizeToContents()

	-- local total_width = self.Name:GetWide() + self.Avatar:GetWide() + self.AnimatedIcon:GetWide() + 16 * 2 + 8 * 2
	-- print(total_width, self:GetWide())

	self.OutlineColor = data.OutlineColor or pl:GetJobColor()

	self.Player = pl
	VoicePanels[self.Player] = self

	self:InvalidateLayout()
end

function PANEL:Paint(w, h)
	if not IsValid(self.Player) or (hook.Call('HUDShouldDraw', nil, 'VoiceBox') == false) then return end

	local clr1, clr2 = HexColor('121212'):WithAlpha(0), self.OutlineColor:WithAlpha(0.48)

	RNDX.Draw(h / 2, 0, 0, w, h, nil, RNDX.BLUR + RNDX.SHAPE_FIGMA)

	paint.startPanel(self)
	paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, { clr1, clr2, clr2, clr1 })
	paint.endPanel()
	RNDX.Draw(h / 2, 0, 0, w, h, HexColor('202020'):WithAlpha(0.24), RNDX.SHAPE_FIGMA)

	RNDX.DrawOutlined(h / 2, 0, 0, w, h, HexColor('FFFFFF'):WithAlpha(0.24), 1.75, RNDX.SHAPE_FIGMA)

	-- draw.RoundedBox(5, 3, 3, w - 6, h - 6, ui.col.Black)

	local muted = self.Player:IsVoiceMuted()
end

function PANEL:Think()
	if self.FadeInAnim then
		self.FadeInAnim:Run()
	end

	if self.FadeOutAnim then
		self.FadeOutAnim:Run()
	end

	if (not IsValid(self.Player)) and (not self.FadeOutAnim) then
		self:FadeOut()
	end
end

function PANEL:FadeIn()
	self.FadeInAnim = Derma_Anim('Fade Panel', self, function(panel, animation, delta, data)
		panel:SetAlpha(delta * 255)
		if (animation.Finished) then
			self.FadeInAnim = nil
		end
	end)

	if (self.FadeInAnim) then
		self.FadeInAnim:Start(0.2)
	end
end

function PANEL:FadeOut()
	self.FadeOutAnim = Derma_Anim('Fade Panel', self, function(panel, animation, delta, data)
		panel:SetAlpha(255 - (delta * 255))
		if (animation.Finished) then
			self:Remove()
			VoicePanels[self.Player] = nil
		end
	end)

	if (self.FadeOutAnim) then
		self.FadeOutAnim:Start(0.2)
	end
end

derma.DefineControl('ba_VoiceNotify', '', PANEL, 'DPanel')


hook('PlayerStartVoice', 'ba.voicevis.PlayerStartVoice', function(pl)
	if (not IsValid(g_VoicePanelList)) or (not IsValid(pl)) then return end

	local pnl = VoicePanels[pl]
	if IsValid(pnl) then
		if pnl.FadeOutAnim then
			pnl.FadeOutAnim:Stop()
			pnl.FadeOutAnim = nil
			pnl:FadeIn()
		end
	else
		local pnl = g_VoicePanelList:Add('ba_VoiceNotify')
		pnl:Setup(pl)
		pnl:FadeIn()
	end
end)

hook('InitPostEntity', 'ba.voicevis.InitPostEntity', function()
	timer.Simple(0, function()
		g_VoicePanelList:SetSize(voice_panel_width, hh(1080 - 28))
		g_VoicePanelList:SetPos(ww(1920 - 14) - voice_panel_width, hh(14))
	end)
end)

