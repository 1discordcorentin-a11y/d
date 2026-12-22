-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/hud/hud_cl.lua
local surface_CreateFont = surface.CreateFont
local surface_SetFont = surface.SetFont
local surface_SetTextColor = surface.SetTextColor
local surface_GetTextSize = surface.GetTextSize
local math_rad = math.rad
local Angle = Angle
local cam_PushModelMatrix = cam.PushModelMatrix
local surface_SetTextPos = surface.SetTextPos
local surface_DrawText = surface.DrawText
local cam_PopModelMatrix = cam.PopModelMatrix
local Color = Color
local pairs = pairs
local CurTime = CurTime
local draw = draw
local DarkRP = DarkRP
local LocalPlayer = LocalPlayer
local IsValid = IsValid
local ipairs = ipairs
local isstring = isstring
local hook_Add = hook.Add
local Material = Material
local draw_RoundedBox = draw.RoundedBox
local ColorAlpha = ColorAlpha
local render_SetStencilWriteMask = render.SetStencilWriteMask
local render_SetStencilTestMask = render.SetStencilTestMask
local render_SetStencilReferenceValue = render.SetStencilReferenceValue
local render_SetStencilPassOperation = render.SetStencilPassOperation
local render_SetStencilZFailOperation = render.SetStencilZFailOperation
local render_ClearStencil = render.ClearStencil
local render_SetStencilEnable = render.SetStencilEnable
local render_SetStencilCompareFunction = render.SetStencilCompareFunction
local render_SetStencilFailOperation = render.SetStencilFailOperation
local math_Clamp = math.Clamp
local draw_SimpleTextOutlined = draw.SimpleTextOutlined
local surface_SetDrawColor = surface.SetDrawColor
local surface_SetMaterial = surface.SetMaterial
local surface_DrawTexturedRect = surface.DrawTexturedRect
local team_GetColor = team.GetColor
local os_date = os.date
local os_time = os.time
local draw_SimpleText = draw.SimpleText
local FindMetaTable = FindMetaTable
local hook_Remove = hook.Remove
local timer_Create = timer.Create
local table = table
local surface_DrawRect      = surface.DrawRect
local render_UpdateScreenEffectTexture = render.UpdateScreenEffectTexture
local ScrW = ScrW
local ScrH = ScrH
local SysTime = SysTime
local FrameTime = FrameTime
local Vector = Vector
local Matrix = Matrix
local w=ScrW()
local h=ScrH()

surface_CreateFont("TextHUDOverhide", {
	font = "Segoe UI",
	size = 50,
	weight = 700,
	antialias = true
})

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



local function DrawRect(x, y, w, h, t)
	if not t then t = 1 end
	surface_DrawRect(x, y, w, t)
	surface_DrawRect(x, y + (h - t), w, t)
	surface_DrawRect(x, y, t, h)
	surface_DrawRect(x + (w - t), y, t, h)
end

function draw.Box(x, y, w, h, col)
	surface_SetDrawColor(col)
	surface_DrawRect(x, y, w, h)
end

function draw.Outline(x, y, w, h, col, thickness)
	surface_SetDrawColor(col)
	DrawRect(x, y, w, h, thickness)
end

function draw.OutlinedBox(x, y, w, h, col, bordercol, thickness)
	surface_SetDrawColor(col)
	surface_DrawRect(x + 1, y + 1, w - 2, h - 2)

	surface_SetDrawColor(bordercol)
	DrawRect(x, y, w, h, thickness)
end

local blur = Material 'pp/blurscreen'
function draw.Blur(panel, amount)
	local x, y = panel:LocalToScreen(0, 0)
	surface_SetDrawColor(color_white)
	surface_SetMaterial(blur)
	for i = 1, 3 do
		blur:SetFloat('$blur', (i / 3) * (amount or 8))
		blur:Recompute()
		render_UpdateScreenEffectTexture()
		surface_DrawTexturedRect(x * -1, y * -1, w, h)
	end
end

function draw.TextRotated(text, x, y, color, font, ang)
	--render.PushFilterMag(TEXFILTER.ANISOTROPIC)
	--render.PushFilterMin(TEXFILTER.ANISOTROPIC)
	surface_SetFont(font)
	surface_SetTextColor(color)
	local textWidth, textHeight = surface_GetTextSize(text)
	local rad = -math_rad(ang)
	local halvedPi = math.pi / 2
	local m = Matrix()
	m:SetAngles(Angle(0, ang, 0))
	m:SetTranslation(Vector(x, y, 0))
	cam_PushModelMatrix(m)
		surface_SetTextPos(0, 0)
		surface_DrawText(text)
	cam_PopModelMatrix()
	--render.PopFilterMag()
	--render.PopFilterMin()
end

surface_CreateFont("HUD_Def", { size = 21, weight = 350, antialias = true, extended = true, font = "Roboto"})
surface_CreateFont("HUD_24", { size = 24, weight = 350, antialias = true, extended = true, font = "Roboto"})
surface_CreateFont("HUD_28", { size = 28, weight = 350, antialias = true, extended = true, font = "Roboto"})
surface_CreateFont("HUD_20", { size = 20, weight = 350, antialias = true, extended = true, font = "Roboto"})
surface_CreateFont("HUD_32", { size = 32, weight = 350, antialias = true, extended = true, font = "Roboto"})

hook.Add( "HUDDrawTargetID", "HidePlayerInfo", function()

	return false -- or whatever you want

end )

local hideHUDElements = {
  ["DarkRP_HUD"]        = true,
  ["DarkRP_ZombieInfo"]     = true,
  ["DarkRP_Hungermod"]    = true,
  ["DarkRP_Agenda"]       = true,
  ["DarkRP_LocalPlayerHUD"] = true,
  ["HUDDrawTargetID"] = true,
  ["CHudHealth"] = true,
  ["CHudBattery"] = true,
  ["CHudSuitPower"] = true,
  ["CHudAmmo"] = true,
  ["CHudSecondaryAmmo"] = true,
  ["CHudWeaponSelection"] = true,
  ["CHudCrosshair"] = true,
}

/*-- Hide HUD Elements --*/
local function hideElements(name)

  if name == "CHudHealth" or name == "CHudBattery" or name == "CHudSuitPower" or name == "CHudAmmo" then
	return false
  end

  if hideHUDElements[name] then
	return false
  end

end
hook_Add("HUDShouldDraw", "hideElements", hideElements)

local LP = LocalPlayer()

surface_CreateFont("HUD_Bar", {
	font = "Codec Pro ExtraBold",
	extended = true,
	size = 21
})

surface_CreateFont("HUD_Bar1", {
	font = "Codec Pro ExtraBold",
	extended = true,
	size = 30
})



surface_CreateFont("HUD_LockDown", {
	font = "Codec Pro ExtraBold",
	extended = true,
	size = 30
})

surface_CreateFont("HUD_Logo", {
	font = "Codec Pro ExtraBold",
	extended = true,
	size = 40
})

surface_CreateFont("HUD_Subscription", {
	font = "MicrogrammaDBolExt",
	antialias = true,
	extended = true,
	size = 26
})

surface_CreateFont("HUD_Subscription_Shadow", {
	font = "MicrogrammaDBolExt",
	antialias = true,
	extended = true,
	size = 26,
	blursize = 3
})

surface_CreateFont("HUD_Subscription_Time", {
	font = "MicrogrammaDBolExt",
	antialias = true,
	extended = true,
	size = 19
})

surface_CreateFont("HUD_Subscription_Time_Shadow", {
	font = "MicrogrammaDBolExt",
	antialias = true,
	extended = true,
	size = 19,
	blursize = 3
})

local health_mat = WebMaterial('gmodrp/newhud/health.png')
local armor_mat = WebMaterial('gmodrp/newhud/armor.png')
local job_mat = WebMaterial('gmodrp/newhud/job.png')
local license_mat = WebMaterial('gmodrp/newhud/license.png')
local cloak_eye_mat = Material('icon16/eye.png')
local salary_mat = WebMaterial('gmodrp/newhud/money.png')
local clock_mat = WebMaterial('gmodrp/newhud/clock.png')

local color_black=color_black
local STENCIL_KEEP=STENCIL_KEEP
local STENCIL_NEVER=STENCIL_NEVER
local STENCIL_REPLACE=STENCIL_REPLACE
local STENCIL_NOTEQUAL=STENCIL_NOTEQUAL

local function DrawRoundedBar(x, y, text, amount, clr, material)
	draw_RoundedBox(2, x, y, 303, 27, ColorAlpha(clr, 90))
	render_SetStencilWriteMask(0xFF)
	render_SetStencilTestMask(0xFF)
	render_SetStencilReferenceValue(0)
	render_SetStencilPassOperation(STENCIL_KEEP)
	render_SetStencilZFailOperation(STENCIL_KEEP)
	render_ClearStencil()
	render_SetStencilEnable(true)
	render_SetStencilReferenceValue(1)
	render_SetStencilCompareFunction(STENCIL_NEVER)
	render_SetStencilFailOperation(STENCIL_REPLACE)
	draw_RoundedBox(0, x + 1, y + 1, 301, 25, color_black)
	draw_RoundedBox(0, x + 1, y, 301, 1, color_black)
	draw_RoundedBox(0, x + 1, y + 26, 301, 1, color_black)
	draw_RoundedBox(0, x, y + 1, 1, 25, color_black)
	draw_RoundedBox(0, x + 302, y + 1, 1, 25, color_black)
	render_SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render_SetStencilFailOperation(STENCIL_KEEP)
	draw_RoundedBox(6, x - 1, y - 1, 305, 29, clr)
	render_SetStencilEnable(false)
	draw_RoundedBox(2, x, y, math_Clamp(amount, 0, 100) * 3.03, 27, clr)
	draw_SimpleTextOutlined(text .. ": " .. amount, "HUD_Bar", x + 30, y + 11, color_white, _, 1, 1, Color(0, 0, 0, 150))
	surface_SetDrawColor(color_white)
	surface_SetMaterial(material)
	surface_DrawTexturedRect( x, y - 1, 28, 30 )
end

local function DrawTextIcon(x, y, text, clr, material)
	draw_SimpleTextOutlined(text, "HUD_Bar", x + 30, y + 11, clr, _, 1, 1, Color(0, 0, 0, 150))
	surface_SetDrawColor(color_white)
	surface_SetMaterial(material)
	surface_DrawTexturedRect( x, y - 1, 28, 30 )
end

local function DrawTextIconAdd(x, y, text, text2, clr, clr2, material)
	if not text then text = '' end
	draw_SimpleTextOutlined(text, "HUD_Bar", x + 30, y + 11, clr, _, 1, 1, Color(0, 0, 0, 150))
	draw_SimpleTextOutlined(text2, "HUD_Bar", x + 30 + surface_GetTextSize(text .. " "), y + 11, clr2, _, 1, 1, Color(0, 0, 0, 150))
	surface_SetDrawColor(color_white)
	surface_SetMaterial(material)
	surface_DrawTexturedRect( x, y - 1, 28, 30 )
end

local y = h - 32
--vars
local hp=0
local armor=0
local teamname=''
local teamcol=color_white
local mstext1=''
local mstext2=''
local time=''
local c1=Color(210, 74, 67)
local c2=Color(67, 90, 210)
local c3=Color(255, 188, 6)
local c4=Color(55, 55, 55, 100)
local c5=Color(182, 182, 182)
surface_SetFont("HUD_Logo")
local slash_w = surface_GetTextSize("/")
local ammo1_w = 10--surface_GetTextSize(ammo1)
local ammo2_w = 10-- surface_GetTextSize(ammo2)
local rp_w = surface_GetTextSize("RP")
local number_w = surface_GetTextSize("#1")
local color_white=color_white
local wep = nil--LocalPlayer():GetActiveWeapon()
--   if not IsValid(wep) or wep:GetPrimaryAmmoType() < 0 then
--       return
--   end
local nowep = true

local ammo1 = 0--wep:Clip1()
local ammo2 = 0--LocalPlayer():GetAmmoCount(wep:GetPrimaryAmmoType())

timer.Create('delayedhud1',0.2,0,function()
	if not IsValid(LocalPlayer()) then return end
	hp=LocalPlayer():Health()
	armor=LocalPlayer():Armor()
	teamname=LocalPlayer():GetJobName()
	teamcol=team_GetColor(LocalPlayer():Team())
	mstext1=rp.FormatMoney(LocalPlayer():GetMoney())
	mstext2= "+" .. rp.FormatMoney(LocalPlayer():GetSalary())
	time=os_date("%H:%M:%S" , os_time())
	wep = LocalPlayer():GetActiveWeapon()
	if not IsValid(wep) or wep:GetPrimaryAmmoType() < 0 then
		nowep=true
		return
	end
	 nowep=false
	 surface_SetFont("HUD_Logo")
	ammo1 = wep:Clip1()
	ammo2 = LocalPlayer():GetAmmoCount(wep:GetPrimaryAmmoType())

	ammo1_w = surface_GetTextSize(ammo1)
	ammo2_w = surface_GetTextSize(ammo2)

end)
local TEXT_ALIGN_RIGHT=TEXT_ALIGN_RIGHT
local TEXT_ALIGN_CENTER=TEXT_ALIGN_CENTER
local color_black=color_black
--
local servers = {}
servers["185.207.214.89:27015"] = "1"
function GetCurrectServerNum(ip)
	local adress = ip or game.GetIPAddress()
	return servers[adress] or "?"
end

--[[local Laws = vgui.Create 'rp_hud_textbox'
Laws:SetTitle('Законы города')
Laws:SetMaterial('sup/gui/hud/zcourt.png')
Laws:SetColor(Color(135, 33, 33))
rp.LawsPanel = Laws

function Laws:GetString()
	return rp.cfg.DefaultLaws .. ('\n'.. (nw.GetGlobal('TheLaws') or ''))
end

function Laws:ShouldDraw()

	return true

end

function Laws:FindPos()

	return ScrW() - self:GetWide() - 5, 60

end]]

if IsValid(rp.BonusPanel) then
	rp.BonusPanel:Remove()
end

surface.CreateFont('LockdownFont', {
	font = 'Codec Pro News',
	extended = true,
	size = 22,
	-- weight = 400
})

local sw, sh
local height    = 26
local left_x    = 3
local right_x   = ScrW() - 3
local a = ScrH() - 40

local function LockDown()
	if GetGlobalBool('lockdown') == true then
		color_outline = CurTime() % 2 < 1 and color_red or color_white
		surface.SetFont('LockdownFont')
		local w = 500
		local x, y = 0 * .5 - w * .5, 0
		local borderscolor = ColorAlpha(color_outline, 220)
		draw.RoundedBox(0, ScrW()/2.7 - 2, y + height, w + 4, 2, borderscolor)
		draw.RoundedBox(0, ScrW()/2.7 - 2, y, 2, 2 + height, borderscolor)
		draw.RoundedBox(0, ScrW()/2.7 + w, y, 2, 2 + height, borderscolor)
		draw.Box(ScrW()/2.7, y, w, height, Color(25, 25, 25, 200))


		draw.RoundedBox(0, ScrW()/2 - 2 - 50, y + height + 30, 104, 2, borderscolor)
		draw.RoundedBox(0, ScrW()/2 - 2 - 50, y + 30, 2, 2 + height, borderscolor)
		draw.RoundedBox(0, ScrW()/2 + 100 - 50, y + 30, 2, 2 + height, borderscolor)
		draw.Box(ScrW()/2- 50, y + 30, 100, 25, Color(25, 25, 25, 200))


		render.SetStencilWriteMask(0xFF)
		render.SetStencilTestMask(0xFF)
		render.SetStencilReferenceValue(0)
		render.SetStencilPassOperation(STENCIL_KEEP)
		render.SetStencilZFailOperation(STENCIL_KEEP)
		render.ClearStencil()
		render.SetStencilEnable(true)
		render.SetStencilReferenceValue(1)
		render.SetStencilCompareFunction(STENCIL_NEVER)
		render.SetStencilFailOperation(STENCIL_REPLACE)
		draw.OutlinedBox(ScrW()/2.7, y, w, height, Color(25, 25, 25, 200), color_outline)
		render.SetStencilCompareFunction(STENCIL_EQUAL)
		render.SetStencilFailOperation(STENCIL_KEEP)
		local textcom
		if GetGlobalString('lockdown_reason') ~= nil then
			textcom = 'Начался комендантский час по причине: ' .. GetGlobalString('lockdown_reason')
		else
			textcom = 'Начался комендантский час по причине: ПНН'
		end
		local ww,hh = surface.GetTextSize(textcom)
		local multiplier = 100
		local xs = (math.fmod(SysTime() * multiplier, ScrW() / 2 + ww / 2)) + w / 2
		draw.SimpleText(textcom, 'ui.22.b', xs, y + 23, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		render.SetStencilEnable(false)
		draw.SimpleText(math.Truncate(GetGlobalInt("LockdownTime") - CurTime()), 'ui.22.b', ScrW()/2 - 2, y + 53, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		--draw.SimpleText("Заканчивается через " .. time .. " секунд", 'LockdownFont', ScrW( )/2, y + 53, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
	color_outline = Color(rp.col.Outline.r, rp.col.Outline.g, rp.col.Outline.b, rp.col.Outline.a)
end

local function GetRemainingTime(exp)
	local remainingSeconds = exp - os.time()
	if remainingSeconds <= 0 then
		return "< 10м"
	end

	if remainingSeconds < 60 * 60 then
		return "< 1ч"
	end

	local days = math.floor(remainingSeconds / (24 * 60 * 60))
	local hours = math.floor((remainingSeconds % (24 * 60 * 60)) / (60 * 60))

	return string.format("%dд %02dч", days, hours)
end

local col_sub = Color(255, 204, 0)
local mat_banner = WebMaterial("plus/banner.png")
local timeLeft = 0
local timeReq = 30
local total_earned = 0
--[[net.Receive("SendPlayTimeToClient", function()
    timeLeft = net.ReadUInt(16)
    timeReq = net.ReadUInt(16)
	total_earned = net.ReadUInt(16)
    --print("Ваше время на сервере: " .. playerPlayTime .. "/" .. playerIntervalFlag)
end)]]
local function GmodRPPlus()
	local sub = ply:GetNetVar("GmodRPPlus")
	if not sub then
		return
	end

	local tw, th
	local sub_x, sub_y = w - 5, 8 + Laws:GetTall() * 2 - 12
	local sub_w, sub_h = Laws:GetWide() + 6, 84

	surface.SetFont("HUD_Subscription")

	do
		surface.SetDrawColor(color_white)
		surface.SetMaterial(mat_banner)
		surface.DrawTexturedRect(sub_x - sub_w, sub_y - sub_h, sub_w, sub_h, sub_w, sub_h)
	end

	do
		local text = "GMODRP+"
		tw, th = surface.GetTextSize(text)

		draw.SimpleText(text, "HUD_Subscription_Shadow", sub_x - (sub_w / 2) + 8, sub_y - (sub_h / 2) - (th / 2), ColorAlpha(color_black, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(text, "HUD_Subscription", sub_x - (sub_w / 2) + 8, sub_y - (sub_h / 2) - (th / 2), col_sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	do
		local text = GetRemainingTime(sub)

		surface.SetFont("HUD_Subscription_Time")
		tw, th = surface.GetTextSize(text)

		draw.SimpleText(text, "HUD_Subscription_Time_Shadow", sub_x - (sub_w / 2) - 7, sub_y - (sub_h / 2) + (th / 2) - 4, ColorAlpha(color_black, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(text, "HUD_Subscription_Time", sub_x - (sub_w / 2) - 7, sub_y - (sub_h / 2) + (th / 2) - 4, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	do
		local text = timeLeft .. "/" .. timeReq .. " мин до Бонуса"
		draw.SimpleText(text, "HUD_Subscription_Time", sub_x - 7, sub_y - (sub_h / 2) + (th / 2) + 25, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		local text = total_earned .. "/" .. 1000 .. " руб"
		draw.SimpleText(text, "HUD_Subscription_Time", sub_x - 7, sub_y - (sub_h / 2) + (th / 2) + 40, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		--draw.SimpleText(text, "HUD_Subscription_Time_Shadow", sub_x - (sub_w / 2) - 7, sub_y - (sub_h / 2) + (th / 2) + 25, ColorAlpha(color_black, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end


for name, value in pairs({
    gmodrp_crosshair = "circle",
    gmodrp_crosshair_size = "6",
    gmodrp_crosshair_r = "255",
    gmodrp_crosshair_g = "255",
    gmodrp_crosshair_b = "255"
}) do
    CreateClientConVar(name, value, true, false)
end

local crosshair_data = {
	crosshair = GetConVar("gmodrp_crosshair"):GetString(),
	size = GetConVar("gmodrp_crosshair_size"):GetInt(),
	color = Color(GetConVar("gmodrp_crosshair_r"):GetInt(), GetConVar("gmodrp_crosshair_g"):GetInt(), GetConVar("gmodrp_crosshair_b"):GetInt())
}

do
	local types = {
		["gmodrp_crosshair"] = "crosshair",
		["gmodrp_crosshair_size"] = "size"
	}

	for cvar, lvar in pairs(types) do
		cvars.AddChangeCallback(cvar, function(_, _, new)
			crosshair_data[lvar] = new
		end)
	end

	local colors = {"r", "g", "b"}
	for _, t in ipairs(colors) do
		cvars.AddChangeCallback("gmodrp_crosshair_" .. t, function(_, _, new)
			crosshair_data.color[t] = tonumber(new)
		end)
	end
end

local vec, size, color
hook_Add("PostDrawTranslucentRenderables", "GmodRP_HUD", function()
	if not ply or not IsValid(ply) or not ply.third_person_state or not ply.Health or ply:Health() <= 0 then
		return
	end

	render.SetColorMaterial()

	vec = ply:GetEyeTrace()
	if ply:GetPos():DistToSqr(vec.HitPos) > 4000000 then
		return
	end

	size = crosshair_data.size
	color = crosshair_data.color
	render.DrawQuadEasy(vec.HitPos + Vector(1, 1, 1) * vec.HitNormal, vec.HitNormal, size, size, color, 180)
end)

local crosshair
hook_Add("HUDPaint" , "GmodRP_HUD" , function()
	if true then return end
	LockDown()

	local td = {}
	td.start = ply:GetShootPos()
	td.endpos = td.start + ply:GetAimVector() * 3000
	td.filter = ply
	tr = util.TraceLine(td)
	local data2D = tr.HitPos:ToScreen()

	wep = ply:GetActiveWeapon()
	if not ply.third_person_state and (wep and IsValid(wep) and wep.DrawCrosshair == nil or wep.DrawCrosshair == true) then
		crosshair = crosshair_data.crosshair
		size = crosshair_data.size
		color = crosshair_data.color

		surface.SetDrawColor(color)
		if crosshair == "circle" then
			draw.RoundedBox(100, w / 2 - (size / 2), h / 2 - (size / 2), size, size, color)
		elseif crosshair == "circle_empty" then
			surface.DrawCircle(w / 2, h / 2, size, color)
			surface.DrawCircle(w / 2, h / 2, size + 1, color)
		elseif crosshair == "circle_empty_cross" then
			surface.DrawCircle(w / 2, h / 2, size, color)
			surface.DrawCircle(w / 2, h / 2, size + 1, color)

			surface.DrawRect(w / 2 - 1, h / 2 - size, 2, size * 2)
			surface.DrawRect(w / 2 - size, h / 2 - 1, size * 2, 2)
		elseif crosshair == "rect_empty" then
			surface.DrawOutlinedRect((w / 2) - (size / 2), (h / 2) - (size / 2), size, size, 2)
		elseif crosshair == "rect" then
			surface.DrawRect((w / 2) - (size / 2), (h / 2) - (size / 2), size, size)
		elseif crosshair == "cross" then
			surface.DrawRect(w / 2 - 1, h / 2 - size, 2, size * 2)
			surface.DrawRect(w / 2 - size, h / 2 - 1, size * 2, 2)
		end
	end

	DrawRoundedBar(5, y, "Здоровье", hp, c1, health_mat)
	DrawRoundedBar(5, y - 32, "Броня", armor, c2, armor_mat)

	DrawTextIcon(5, y - 32 * 2, teamname, teamcol, job_mat)
	DrawTextIconAdd(5, y - 32 * 3, mstext1, mstext2, color_white, c3, salary_mat)
	DrawTextIcon(5, y - 32 * 4, time, color_white, clock_mat)
	local lic = "❌"
	if(LocalPlayer():GetNetVar('HasGunlicense')) then
		lic = "✓"
	end
	DrawTextIcon(5, y - 32 * 5, "Лицензия: " .. lic, color_white, license_mat)
	if LocalPlayer():GetNoDraw() then
		draw_SimpleTextOutlined("Невидимость", "HUD_Bar", 5 + 30, y - 32 * 6 + 11, color_white, _, 1, 1, Color(0, 0, 0, 150))
		surface_SetDrawColor(color_white)
		surface_SetMaterial(cloak_eye_mat)
		surface_DrawTexturedRect( 11, y - 31 * 6, 16, 16 )
	end

	DrawTextIcon(5, y - 32 * 2, teamname, teamcol, job_mat)
	DrawTextIconAdd(5, y - 32 * 3, mstext1, mstext2, color_white, c3, salary_mat)
	DrawTextIcon(5, y - 32 * 4, time, color_white, clock_mat)

   //if GetGlobalBool("lockdown") then
   //    draw.SimpleTextOutlined("Комендантский Час!", "HUD_LockDown", w/1.9, 15, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0))
   //    draw.SimpleTextOutlined("По Причине: "..GetGlobalString("lockdown_reason"), "HUD_LockDown", w/1.9, 47, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0))
   //    draw.SimpleTextOutlined("До конца: "..math.Truncate(GetGlobalInt("LockdownTime") - CurTime()), "HUD_LockDown", w/1.9, 77, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0))
   //end

   local mplus = LocalPlayer():GetNetVar('GmodRPPlus')
   if LocalPlayer():IsBanned() then
	   draw_SimpleTextOutlined("Вы забанены!", "HUD_Bar", w/2, h/1.11, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   draw_SimpleTextOutlined("Причина: "..(LocalPlayer():GetBanReason() or "NULL"), "HUD_Bar", w/2, h/1.09, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   draw_SimpleTextOutlined("Администратор: "..LocalPlayer():GetBanAdmin() or "Console", "HUD_Bar", w/2, h/1.07, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   draw_SimpleTextOutlined("Вы будете разбанены: "..(LocalPlayer():GetBanTime() or "NULL"), "HUD_Bar", w/2, h/1.05, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   if mplus then
		   draw_SimpleTextOutlined("Время бана сокращено в 2 раза благодаря подписке GmodRP+", "HUD_Bar", w/2, h/1.03, HSVToColor(  ( CurTime() * 100 ) % 360, 1, 1 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   end


   end

   if LocalPlayer():IsArrested() then
	   local release = LocalPlayer():GetArrestInfo().Release
	   local last = release - CurTime()
	   local last_real = release+150 - CurTime()
	   draw_SimpleTextOutlined("Вы арестованы!", "HUD_Bar", w/2, h/1.09, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   if mplus then
		   draw_SimpleTextOutlined("Осталось: "..math.Round(last).." секунд вместо "..math.Round(last_real), "HUD_Bar", w/2, h/1.07, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
		   draw_SimpleTextOutlined("Время сокращено в 2 раза благодаря подписке GmodRP+", "HUD_Bar", w/2, h/1.05, HSVToColor(  ( CurTime() * 100 ) % 360, 1, 1 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   else
		   draw_SimpleTextOutlined("Осталось: "..math.Round(last).." секунд", "HUD_Bar", w/2, h/1.07, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	   end
   end

	if LocalPlayer():IsDisguised() then
		local last = LocalPlayer():GetDisguiseTime()
		draw_SimpleTextOutlined("Вы под маскировкой", "HUD_Bar", w/2, h/1.09, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
		draw_SimpleTextOutlined("Осталось: "..math.Round(last).." секунд", "HUD_Bar", w/2, h/1.07, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
	end

	surface_SetFont("HUD_Logo")
	local tw = surface.GetTextSize("GmodRP #1")
	draw_SimpleText("Gmod", "HUD_Logo", w - 19 - rp_w - number_w, 8, c4, 2)
	draw_SimpleText("RP", "HUD_Logo", w - 19 - number_w, 8, c4, 2)
	draw_SimpleText("Gmod", "HUD_Logo", w - 20 - rp_w - number_w, 7, Color(53, 168, 248), 2)
	draw_SimpleText("RP", "HUD_Logo", w - 20 - number_w, 7, color_white, 2)

	draw_SimpleText("#" .. GetCurrectServerNum(), "HUD_Logo", w - 19 + 12, 8, c4, 2)
	draw_SimpleText("#" .. GetCurrectServerNum(), "HUD_Logo", w - 20 + 12, 7, color_white, 2)

	GmodRPPlus()

	if not nowep then
		if ammo2 > 0 then
			draw_SimpleTextOutlined("/", "HUD_Logo", w / 2 + 45 - ammo2_w, h - 35, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)

			if ammo2 <= 10 and ammo1 <= 4 then
				draw_SimpleTextOutlined(ammo1, "HUD_Logo", w / 2 + 45 - ammo2_w - slash_w, h - 35, c5, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
				draw_SimpleTextOutlined(ammo2, "HUD_Logo", w / 2 + 45, h - 35, c5, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
			elseif ammo2 <= 10 then
				draw_SimpleTextOutlined(ammo1, "HUD_Logo", w / 2 + 45 - ammo2_w - slash_w, h - 35, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
				draw_SimpleTextOutlined(ammo2, "HUD_Logo", w / 2 + 45, h - 35, c5, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
			elseif ammo1 <= 4 then
				draw_SimpleTextOutlined(ammo1, "HUD_Logo", w / 2 + 45 - ammo2_w - slash_w, h - 35, c5, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
				draw_SimpleTextOutlined(ammo2, "HUD_Logo", w / 2 + 45, h - 35, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
			elseif ammo2 >= 11 and ammo1 >= 4 then
				draw_SimpleTextOutlined(ammo1, "HUD_Logo", w / 2 + 45 - ammo2_w - slash_w, h - 35, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
				draw_SimpleTextOutlined(ammo2, "HUD_Logo", w / 2 + 45, h - 35, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
			end
		else
			if ammo1 <= 4 then
				draw_SimpleTextOutlined(ammo1, "HUD_Logo", w / 2 + 45, h - 35, c5, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
			elseif ammo1 >= 4 then
				draw_SimpleTextOutlined(ammo1, "HUD_Logo", w / 2 + 45, h - 35, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
			end
		end
	end

	local ent = LocalPlayer():GetEyeTrace().Entity

	if IsValid(ent) and !ent:IsPlayer() then
		if ent:GetPos():Distance(LocalPlayer():GetPos()) > 3600 then return end
		if tobool(ent:GetNWString('PropOwnedd')) then
			draw_SimpleText(ent:GetNWString('PropOwnedd'), "HUD_Bar", w - 20, h * 0.42, Color(255, 255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	if LocalPlayer():GetNWBool("TaseredBool") then
		surface.SetDrawColor(ColorAlpha(color_black, 180))
		surface.DrawRect(0, 0, w, h)

		draw.SimpleTextOutlined("Вы под эффектом электрошокера!", "HUD_Logo", w / 2, 128, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
	end
end)

function Hits()
	if LocalPlayer():IsHitman() then
		local w = (ScrW() * .175)
		local x = 10
		local hits = table.Filter(player.GetAll(), function(pl) return pl:HasHit() and (pl ~= LocalPlayer()) end)

		if (#hits >= 1) then
			draw.Box(5, 50, w, 27, Color(24, 24, 24, 255))
			local c = 1

			for k, v in ipairs(hits) do
				if (k == 6) and (not vgui.CursorVisible()) then
					draw.Box(5, 52 + (c * 25), w, 25, Color(35, 35, 35, 245))
					draw.SimpleText('И еще ' ..  #hits - 6 .. ' заказов!', 'ui.22', x, 63 + (c * 25), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					break
				end
				if IsValid(v) then
					draw.Box(5, 52 + (c * 25), w, 25, v:GetJobColor(), Color(55, 55, 55))
					draw.SimpleText(v:Name(), 'ui.22', x, 65 + (c * 25), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					local cost = rp.FormatMoney(v:GetHitPrice())
					draw.SimpleText(cost, 'ui.22', (w - 5 - surface.GetTextSize(cost)), 65 + (c * 25), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					c = c + 1
				end
			end
		else

			draw.Box(5, 50, w, 27, Color(24, 24, 24, 255))
			draw.Box(5, 67 + 10, w, (#hits * 18) + 23, Color(35, 35, 35, 245))
			draw.SimpleText('Нет заказов.', 'ui.22', x, 87, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText('Заказы: ', 'ui.22', x, 63, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

// hook.Add("HUDPaint", "HitHUD", Hits)

//HIDE DEFAULT HUD
local hideHUDElements = {
	["DarkRP_LocalPlayerHUD"] = true,
}
hook_Add("HUDShouldDraw", "flatHUD_HideDefaultDarkRPHud", function(name)
	if hideHUDElements[name] then return false end
end)


local plyMeta = FindMetaTable("Player")
local camS = cam.Start3D2D
local camE = cam.End3D2D
local playerGA = player.GetAll
local drawST = draw.SimpleText
local teamGC = team.GetColor
local abs, sin, floor, Round = math.abs, math.sin, math.floor, math.Round
local curtime = CurTime
local Color = Color
local Vector = Vector
local Angle = Angle
local surface = surface

local function DrawText(txt, color, x, y)
  drawST(txt, "PlayerInfo", x, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local players = {}
local simpleMathVecOffset = Vector(0, 0, 18)
local pang = Angle(0, 90, 90)

function table.Filter(tab, callback)
	local i, e, c = 0, #tab, 1

	if (e == 0) then
		goto abort
	end

	::startfilter::
	i = i + 1
	if callback(tab[i]) then
		tab[c] = tab[i]
		c = c + 1
	end

	if (i < e) then
		goto startfilter
	end

	i = c - 1
	::startprune::
	i = i + 1
	tab[i] = nil

	if (i < e) then
		goto startprune
	end

	::abort::

	return tab
end

function table.FilterCopy(tab, callback)
	local ret = {}

	local i, e, c = 0, #tab, 1

	if (e == 0) then
		goto abort
	end

	::startfilter::
	i = i + 1
	if callback(tab[i]) then
		ret[c] = tab[i]
		c = c + 1
	end

	if (i < e) then
		goto startfilter
	end

	::abort::

	return ret
end

function table.ConcatKeys(tab, concatenator)
	concatenator = concatenator or ''
	local str = ''

	for k, v in pairs(tab) do
		str = (str ~= '' and concatenator or str) .. k
	end

	return str
end

local ENTITY = FindMetaTable("Entity")
local PLAYER = FindMetaTable("Player")
local VECTOR = FindMetaTable("Vector")

-- I try too hard
local LocalPlayer           = LocalPlayer
local GetPos                = ENTITY.GetPos
local EyePos                = ENTITY.EyePos
local DistToSqr             = VECTOR.DistToSqr
local IsLineOfSightClear    = ENTITY.IsLineOfSightClear
local util_TraceLine        = util.TraceLine
local GetAimVector          = PLAYER.GetAimVector
local DotProduct            = VECTOR.DotProduct

local lp
local trace = {
	mask    = -1,
	filter  = {},
}

-- Check if the ent is in your line of sight, fastish
function ENTITY:InSight()
	return false
end

function PLAYER:InSight()
	return false
end

-- Check if the ent is in your line of sight, very slow
function ENTITY:InTrace()
	return false
end

function PLAYER:InTrace()
	return false
end

-- Check if the ent is on your screen, very fast
function ENTITY:InView()
	return false
end

function ENTITY:InDistance()
	return false
end

hook_Add('Think', 'VisChecks', function()
	if IsValid(LocalPlayer()) then
		lp = LocalPlayer()
		trace.filter[1] = LocalPlayer()

		function ENTITY:InSight()
			if (DistToSqr(GetPos(self), GetPos(lp)) < 250000) then
				return IsLineOfSightClear(lp, self)
			end
			return false
		end

		function PLAYER:InSight()
			if (DistToSqr(EyePos(self), EyePos(lp)) < 250000) then
				return IsLineOfSightClear(lp, self)
			end
			return false
		end

		function ENTITY:InTrace()
			trace.start     = EyePos(lp)
			trace.endpos    = GetPos(self)
			trace.filter[2] = self

			return not util_TraceLine(trace).Hit
		end

		function PLAYER:InTrace()
			trace.start     = EyePos(lp)
			trace.endpos    = EyePos(self)
			trace.filter[2] = self

			return not util_TraceLine(trace).Hit
		end

		function ENTITY:InView()
			return (DotProduct(GetPos(self) - GetPos(lp), GetAimVector(lp)) > 0)
		end

		function ENTITY:InDistance(maxDistance)
			local dist = DistToSqr(GetPos(self), GetPos(lp))
			return (dist < (maxDistance or 250000)), dist
		end

		hook_Remove('Think', 'VisChecks')
	end
end)

timer_Create('rp.hud.DrawCache', 0.5, 0, function()
  local LP = LocalPlayer()

  players = table.Filter(playerGA(), function(pl)
	if IsValid(pl) then
	  local insight = pl:Alive() and (pl == LP) or (pl:InTrace() and pl:InDistance(100000))

	  return (pl ~= LP and insight) or (LP and DarkRP.thirdPersonEnabled and insight)
	end
  end)
end)

local draw_RoundedBox = draw_RoundedBox

local modify = {

	['$pp_colour_addr'] = 0,

	['$pp_colour_addg'] = 0,

	['$pp_colour_addb'] = 0,

	['$pp_colour_brightness'] = 0,

	['$pp_colour_contrast' ] = 1,

	['$pp_colour_colour'] = 0,

	['$pp_colour_mulr'] = 0.05,

	['$pp_colour_mulg'] = 0.05,

	['$pp_colour_mulb'] = 0.05

}



function GM:RenderScreenspaceEffects()

	if (LocalPlayer():Health() <= 15) and LocalPlayer():GetNetVar('HasInitSpawn') then

		DrawColorModify(modify)

	end

end



-- TODO: Move this somewhere else

local scrW, scrH = ScrW(), ScrH()

hook('Think', 'rp.hud.Think', function()

	if (ScrW() ~= scrW) or (ScrH() ~= scrH) then

		hook.Call('ScreenSizeChanged', GAMEMODE, scrW, scrH)



		scrW, scrH = ScrW(), ScrH()

	end

end)


cvar.Register 'default_crosshair'
	:SetDefault(false, true)
	:AddMetadata('Catagory', 'Другое')
	:AddMetadata('Menu', 'Стандартный прицел')

cvar.Register 'disable_complicated_playertags'
	:SetDefault(false)
	:AddMetadata('State', 'RPMenu')
	:AddMetadata('Menu', 'Отключить сложный игрок код имя тега (увеличивается FPS)')

surface.CreateFont('PlayerInfo', {
	font = 'VK Sans Display',
	extended = true,
	antialias = true,
	shadow = true,
	size = 112,
	weight = 750
})

surface.CreateFont('GmodRP.PlayerLevel', {
	font = 'VK Sans Display',
	extended = true,
	antialias = true,
	shadow = true,
	size = 80,
	weight = 700
})

surface.CreateFont('GmodRP.PlayerName', {
	font = 'VK Sans Display',
	extended = true,
	antialias = true,
	shadow = true,
	size = 144,
	weight = 750
})

surface.CreateFont('PlayerSub', {
	font = 'Tahoma',
	extended = true,
	outline = true,
	shadow = true,
	size = 64,
	weight = 750
})

local surface_GetTextSize = surface.GetTextSize
local surface_SetTextColor = surface.SetTextColor
local surface_SetTextPos = surface.SetTextPos
local surface_DrawText = surface.DrawText
local surface_SetMaterial = surface.SetMaterial
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawTexturedRect = surface.DrawTexturedRect
local surface_SetFont = surface.SetFont
local rp_FormatMoney = rp.FormatMoney
local hook_Call = hook.Call
local cvar_Get = cvar.Get


timer.Create('rp.hud.DrawCache', 0.5, 0, function()
	local LP = LocalPlayer()
	players = table.Filter(player.GetAll(), function(pl)
		if IsValid(pl) then
			local insight = pl:Alive() and (pl == LP) or (pl:InSight() and pl:InTrace())
			pl.IsCurrentlyVisible = insight
			return (pl ~= LP or (cvar_Get('enable_localplayerinfotag') and third_person_state)) and insight and (hook_Call('HUDShouldDraw', nil, 'PlayerDisplay', pl) ~= false) and not pl:GetNoDraw()
		end
	end)
end)

local infoy = 0
local function drawinfo(text, color, offsetX)
	local w, h = surface_GetTextSize(text)

	surface_SetTextColor(color.r, color.g, color.b, color.a)
	local x = -(w * 0.5) + (offsetX or 0)
	local y = infoy
	surface_SetTextPos(x, infoy)
	surface_DrawText(text)

	infoy = infoy - (h - 20)

	return x, y, w, h, infoy
end

local talkingplayers = {}
--[[hook('PlayerStartVoice', 'rp.hud.PlayerStartVoice', function(pl)
	talkingplayers[pl] = true
end)

hook('PlayerEndVoice', 'rp.hud.PlayerEndVoice', function(pl)
	talkingplayers[pl] = nil
end)]]

timer.Simple(1, function()
	Material('voice/icntlk_pl'):SetFloat('$alpha', 0) -- hacky voice bubble fix
end)

local simpleMathVecOffset = Vector(0, 0, -0)
local pang = Angle(0,90,90)
local disableBannerOverhead = false

local mat_license = WebMaterial( "infinityrp/hud/license.png" )
local material_mic      = Material 'sup/hud/istalking'
local material_typing   = Material 'sup/hud/istyping'
local material_presse   = WebMaterial 'sup/hud/button.png'

local sub_color = Color(238, 224, 65)

local offsets = {}

for name, data in pairs(MCrafts.Models) do
	offsets[string.lower(data.model)] = 10
end

local overrides = {
	["models/nya/dipper.mdl"] = 20,
	["models/shadow_the_hedgehog/shadow/shadow_pm.mdl"] = 20,
	["models/pacagma/seishun_buta_yarou_wa_bunny_girl_senpai_no_yume_wo_minai/mai_sakurajima_bunny/mai_sakurajima_bunny_player.mdl"] = 10,
	["models/player/dewobedil/maid_dragon/lucoa/default_p.mdl"] = 5,
	["models/sansplayer/sansplayer.mdl"] = 5,
	["models/cyanblue/darlingfranxx/zerotwo/zerotwo.mdl"] = 5,
	["models/cyanblue/genshin_impact/ganyu/ganyu.mdl"] = 5,
	["models/durandal/honkai/durandal.mdl"] = 5,
	["models/hopwire/tokyoghoul/kanekitorturepm.mdl"] = 5,
	["models/jazzmcfly/muffler/muffler.mdl"] = 5,
	["models/tnrp/player/mushroomgirl/mycena.mdl"] = 15,
	["models/player_kiritosao.mdl"] = 5,
	["models/konnie/jumpforce/lightyagami.mdl"] = 5,
	["models/levi/levi.mdl"] = 5,
	["models/player/meliodas/meliodas.mdl"] = 5,
	["models/kryptonite/shoto_todoroki/shoto_todoroki.mdl"] = 5,
	["models/kaesar/saitama/saitama.mdl"] = 5,
	["models/marin_kitagawa/bisque_doll/rstar/marin_kitagawa/marin_kitagawa.mdl"] = 5,
	["models/esdeath/akame_ga_kill/rstar/esdeath/esdeath.mdl"] = 5,
	["models/players/artel/alucard/alucard2.mdl"] = 5,
	["models/player/mkx_kitana.mdl"] = 5,
	["models/kryptonite/spiderman_miles_morales/spiderman_miles_morales.mdl"] = 5,
	["models/marisa_r/marisa_r_pm.mdl"] = 10,
	["models/cyanblue/opm/tatsumaki/tatsumaki.mdl"] = 5,
	["models/silverwolf/honkai_star_rail/rstar/silverwolf/silverwolf.mdl"] = 5,
	["models/a_thing/pvzgw2/discozombie_pm.mdl"] = 15,
	["models/croissant/dokodemo/toro_pm.mdl"] = 15,
	["models/hellinspector/homerharm/homerfm_pm.mdl"] = 20,
	["models/kapuyas/honkai/starrail/pompom/hsr_pompom_pm.mdl"] = 20,
	["models/amni3d/inabakumori/inabakumori.mdl"] = 5,
	["models/amni3d/inabakumori/ina_invert.mdl"] = 5,
	["models/amni3d/inabakumori/ina_shade.mdl"] = 5,
	["models/player/demonic/minato.mdl"] = 5,
	["models/azimuth/bluearchive/hina/sorasaki_hina.mdl"] = 20,
	["models/player/blockdude.mdl"] = 25,
	["models/pm/sahur.mdl"] = 20,
	["models/siren_head_player_jq1991.mdl"] = 73,
	["models/spyxfamily/Anya Forger.mdl"] = 5,
	["models/player/Ciel/Megumin/megumin.mdl"] = 10,
	["models/player/naruto_sixpath/naruto_sixpath.mdl"] = 5,
}

for model, value in pairs(overrides) do
	offsets[string.lower(model)] = value
end

local headBones, viewer = {}, {}
local tagRed, tagOrange, tagBlue = Color(255,0,0), Color(255,165,0), Color(0,0,255)

function GM:DrawPlayerInfo(pl, simpleMath)
	if not pl:Alive() then return end

	local frame = FrameNumber()
	if viewer.frame ~= frame then
		local lp = LocalPlayer()
		local role = lp:Team()
		local isadmin = role == TEAM_ADMIN or role == TEAM_MODER
		local teamtbl = lp:GetTeamTable()
		viewer.frame, viewer.player = frame, lp
		viewer.hits = isadmin or lp:IsHitman()
		viewer.health = isadmin or teamtbl.medic
		viewer.armor = isadmin or teamtbl.bmidealer
		viewer.rainbow = nil
		pang.y = lp:EyeAngles().y - 90
	end

	local model = pl:GetModel():lower()
	local pos
	if model == "models/zekkriel/headcrab.mdl" then
		pos = pl:GetPos()
		pos.z = pos.z + 41 * pl:GetModelScale()
	elseif simpleMath then
		pos = pl:EyePos() + simpleMathVecOffset
	else
		local bone = headBones[model]
		if not bone then
			bone = pl:LookupBone('ValveBiped.Bip01_Head1') or pl:LookupBone("Head")
			headBones[model] = bone
		end
		if bone then pos = pl:GetBonePosition(bone) end
	end

	if (not pos) then
		pos = pl:GetPos() + Vector(0, 0, 85)
	end

	local offset = offsets[model]
	if offset then
		pos.z = pos.z + offset
	else
		if (pl:Team() == TEAM_ADMIN and pos) then
			pos.z = pos.z + 10
		end
	end

	infoy = 0
	if pl.InfoOffset then
		pos.z = pos.z + pl.InfoOffset + 7.5
	else
		pos.z = pos.z + 14
	end
	if pl.vgAccessoryHeadTopFrame == frame then
		pos.z = math.max(pos.z, pl.vgAccessoryHeadTop + 7.5)
	end

	cam.Start3D2D(pos, pang, 0.03)
		local x, y, w, h, y2
		local org = pl:GetOrg()

		local hasSub = pl:GetNetVar("GmodRPPlus")
		local hasLicense = pl:HasLicense()
		if hasSub and not viewer.rainbow then
			viewer.rainbow = HSVToColor((CurTime() * 40) % 360, 1, 1)
		end

		surface_SetFont('GmodRP.PlayerName')
		x, y, w, h, y2 = drawinfo(pl:Name(), hasSub and viewer.rainbow or color_white)
		local levelSize = h + 64
		local levelGap = 8
		infoy = infoy - 12
		local level = pl:GetLevel()
		local icon = LEVELS:GetLevelIcon(level)
		surface_SetMaterial(icon)
		surface_SetDrawColor(255, 255, 255, 255)
		local levelX = x - levelSize - levelGap
		local levelY = y + h / 2
		surface_DrawTexturedRect(levelX, levelY - levelSize / 2, levelSize, levelSize)
		draw_SimpleText(level, 'GmodRP.PlayerLevel', levelX + levelSize / 2, levelY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if hasSub then -- sub rect
			surface_SetFont("PlayerSub")

			local text = "GmodRP+"
			local _w, _h = surface_GetTextSize(text)
			local subX = x + w + 32 + (hasLicense and 134 or 0)
			draw_SimpleText(text, "PlayerSub", subX, y + (_h / 2), sub_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			surface_SetDrawColor(sub_color)
			surface.DrawOutlinedRect(subX, y + (_h / 2), _w, _h, 2)
		end

		surface_SetFont("PlayerInfo")

		if hasLicense then
			surface_SetMaterial(mat_license)
			surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
			surface_DrawTexturedRect(x + w + 10, y2 + 118, 128, 128)
		end

		if pl:IsWanted() then
			x, y, w, h, y2 = drawinfo('Разыскивается', tagRed)

			--surface_SetMaterial(material_lockdown)
			--surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
			--surface_DrawTexturedRect(x + w + 10, y2 + 118, 128, 128)
			--surface_DrawTexturedRect(x - 138, y2 + 118, 128, 128)
		elseif pl:IsArrested() then
			x, y, w, h, y2 = drawinfo('Арестован', tagOrange)
		end

		x, y, w, h, y2 = drawinfo(pl:GetJobName(), pl:GetJobColor())

		if (org ~= nil) then
			x, y, w, h, y2 = drawinfo(org, pl:GetOrgColor())
		end

		local gang = pl.GetGangName and pl:GetGangName()
		if gang then
			x, y, w, h, y2 = drawinfo(gang, pl:GetGangColor())
		end

		if viewer.hits and pl ~= viewer.player and pl:HasHit() then
			x, y, w, h, y2 = drawinfo('Заказ ' .. rp_FormatMoney(pl:GetHitPrice()), tagRed)
		end

		if viewer.health then
			x, y, w, h, y2 = drawinfo(pl:Health() .. ' HP', tagRed)
		end

		if viewer.armor then
			local armor = pl:Armor()
			if armor > 0 then x, y, w, h, y2 = drawinfo(armor .. ' Armor', tagBlue) end
		end

		if (pl:GetNWBool("IsTalkingPhone")) then
			x, y, w, h, y2 = drawinfo('Разговаривает по телефону' .. string.rep( '.', CurTime()%4 ), tagBlue)
		end

		if talkingplayers[pl] then
			surface_SetMaterial(material_mic)
			surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
			surface_DrawTexturedRect(-128, y2 - 138, 256, 256)
		elseif pl:IsTyping() then
			surface_SetMaterial(material_typing)
			surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
			surface_DrawTexturedRect(-128, y2 - 64, 256, 256)
		elseif org then
			local flag = pl:GetOrgData().Flag
			if flag then
				local mat = surface.GetWeb("https://i.imgur.com/" .. flag .. ".png")
				if not mat:IsError() then
					surface.SetDrawColor(color_white)
					surface.SetMaterial(mat)
					surface.DrawTexturedRect(-128, -510, 276, 276)
				end
			end
		end
	cam.End3D2D()
end

function GM:PostDrawTranslucentRenderables(depth, _, skybox3d)
	if depth or skybox3d or not players[1] or not IsValid(LocalPlayer()) then return end
	local eye, forward = _G.EyePos(), EyeVector()
	local simpleMath = cvar_Get('disable_niceinfomath') == true
	disableBannerOverhead = cvar_Get('disable_playerinfoorgbanner') == true

	surface_SetFont('PlayerInfo')
	for k, v in ipairs(players) do
		if IsValid(v) and not v:IsDormant() then
			local delta = v:GetPos()
			delta:Sub(eye)
			delta.z = delta.z + 90
			if delta:Dot(forward) >= -64 then self:DrawPlayerInfo(v, simpleMath) end
		end
	end
end

