-- oink.industries
-- lua source: addons/inf_hud/lua/autorun/inf_hud.lua
if(SERVER)then
	AddCSLuaFile()
	local function syncClock()
		SetGlobalInt('gmodrp_hud_unix', os.time())
		SetGlobalFloat('gmodrp_hud_curtime', CurTime())
	end
	syncClock()
	timer.Create('GmodRP_HUDClock', 30, 0, syncClock)
	return
end

local _b = ScrW()
local core, levelText, logo, ammo = {}, {}, {}, {}
local showLevels
local function ss(a)
	return a / 1920 * _b
end

local function getMat(path, params)
	return WebMaterial("hud/" .. path .. ".png", "smooth mips " .. (params || ""))
end

local function createFonts()
    surface.CreateFont('GmodRP.HUD.Text', {
        font = 'GmodRP HUD Medium', size = math.max(18, math.Round(ss(26))), weight = 500, extended = true,
    })
    surface.CreateFont('GmodRP.HUD.Levels', {
        font = 'GmodRP HUD Bold', size = math.max(14, math.Round(ss(18))), weight = 700, extended = true,
    })
    surface.CreateFont('GmodRP.HUD.Status', {
        font = 'GmodRP HUD Medium', size = math.max(18, math.Round(ss(26))), weight = 500, extended = true,
    })
    surface.CreateFont('GmodRP.HUD.Lockdown', {
        font = 'GmodRP HUD Medium', size = math.max(16, math.Round(ss(22))), weight = 500, extended = true,
    })
end

createFonts()
hook.Add('OnScreenSizeChanged', 'INFHUD', function()
    _b = ScrW()
    core, logo, ammo = {}, {}, {}
    createFonts()
end)

local function levelsEnabled()
	showLevels = showLevels or GetConVar("gmodrp_hud_levels")
	return showLevels and showLevels:GetBool()
end

local function refreshCoreText(ply)
	local frame = FrameNumber()
	if core.frame == frame and core.player == ply then return end
	core.frame, core.player = frame, ply
	local job, money, salary = ply:GetJobName(), ply:GetMoney(), ply:GetSalary()
	if core.job == job and core.amount == money and core.pay == salary then return end

	surface.SetFont("GmodRP.HUD.Text")
	if core.job ~= job then
		core.job, core.jobWidth = job, surface.GetTextSize(job)
	end
	if core.amount ~= money then
		core.amount, core.money = money, "$" .. string.Comma(money)
		core.moneyWidth = surface.GetTextSize(core.money)
	end
	if core.pay ~= salary then
		core.pay, core.salary = salary, "+" .. string.Comma(salary)
		core.salaryWidth = surface.GetTextSize(core.salary)
	end
end

local clr_bg, clr_hp, clr_ar, clr_en, clr_salary, clr_server1, clr_server2 = Color(0, 0, 0, 120), Color(255, 73, 73), Color(73, 124, 255), Color(255, 139, 73), Color(74, 255, 113), Color(96, 69, 16), Color(255, 181, 0)
local clr_alcohol_light, clr_alcohol_medium = Color(234, 193, 89), Color(255, 167, 78)
local mat_job, mat_hp, mat_ar, mat_wallet, mat_license = getMat("job"), getMat("health"), getMat("armor"), getMat("wallet"), getMat("licence")
local mat_cloak = getMat("cloak")

local mat_logo = getMat("gmodrp_logo")
local mat_bonus = WebMaterial('hud/bonus-star-v2.png', 'smooth mips noclamp')

local sw, sh
local height 	= 26
local left_x 	= 3
local right_x	= ScrW() - 3
local a = ScrH() - 40

local function drawBar(x, y, icon, val, maxVal, clr, w, h, textX, textY, o2, s)
	surface.SetDrawColor(clr)
	surface.DrawRect(x, y + h - ss(1), w * math.Clamp(val / maxVal, 0, 1), ss(2))

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(icon)
	surface.DrawTexturedRect(x, y + o2, s, s)

	draw.SimpleText(math.Clamp(math.Round(val), 0, 999) .. "%", "GmodRP.HUD.Text", x + textX, y + textY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function LockDown()
	if GetGlobalBool('lockdown') and GetGlobalString('lockdown_reason') then
		color_outline = CurTime() % 2 < 1 and color_red or color_white
		surface.SetFont('GmodRP.HUD.Lockdown')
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
		draw.SimpleText(textcom, 'GmodRP.HUD.Lockdown', xs, y + 23, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		render.SetStencilEnable(false)
		draw.SimpleText(math.Truncate(GetGlobalInt("LockdownTime") - CurTime()), 'GmodRP.HUD.Lockdown', ScrW()/2 - 2, y + 53, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

	end
	color_outline = Color(rp.col.Outline.r, rp.col.Outline.g, rp.col.Outline.b, rp.col.Outline.a)
end

local function War()
	if GetGlobalBool('war') and GetGlobalString('war_reason') then
		color_outline = CurTime() % 2 < 1 and color_red or color_white
		surface.SetFont('GmodRP.HUD.Lockdown')
		local w = 500
		local x, y = 0 * .5 - w * .5, 0
		local borderscolor = ColorAlpha(color_outline, 220)
		draw.RoundedBox(0, ScrW()/2.7 - 2, y + height, w + 4, 2, borderscolor)
		draw.RoundedBox(0, ScrW()/2.7 - 2, y, 2, 2 + height, borderscolor)
		draw.RoundedBox(0, ScrW()/2.7 + w, y, 2, 2 + height, borderscolor)
		draw.Box(ScrW()/2.7, y, w, height, Color(25, 25, 25, 200))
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
		if GetGlobalString('war_reason') ~= nil then
			textcom = 'В городе военное положение! Причина: ' .. GetGlobalString('war_reason')
		else
			textcom = 'В городе военное положение! Причина: Не указана!'
		end
		local ww,hh = surface.GetTextSize(textcom)
		local multiplier = 100
		local xs = (math.fmod(SysTime() * multiplier, ScrW() / 2 + ww / 2)) + w / 2
		draw.SimpleText(textcom, 'GmodRP.HUD.Lockdown', xs, y + 23, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		render.SetStencilEnable(false)

	end
	color_outline = Color(rp.col.Outline.r, rp.col.Outline.g, rp.col.Outline.b, rp.col.Outline.a)
end

local lerp_hp, lerp_ar, lerp_alcohol = 0, 0, 0
hook.Add("HUDPaint", "INFHUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local x, y, h, s, o1, o2, o3, valw = ss(20), ScrH() - ss(74), ss(54), ss(30), ss(12), ss(12), ss(10), ss(92)
	local h2 = h / 2 + ss(1)

	surface.SetFont("GmodRP.HUD.Text")

	local disquise = ply:IsDisguised()

	if disquise then
		local statusY = y - ss(8)
		if levelsEnabled() and LEVELS and ply.GetLevelData and ply:GetLevelData() then
			statusY = statusY - ss(LEVELS:IsNightTime() and 56 or 38) - ss(8)
		end

		draw.SimpleText("Маскировка: ".. math.Round(ply:GetNetVar("DisguiseTime") - CurTime()) .. " сек.", "GmodRP.HUD.Text", x, statusY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
	local mplus = false
	local www=ScrW()
	local hhh=ScrH()
	local draw_SimpleTextOutlined = draw.SimpleTextOutlined
	if ply:IsBanned() then
		draw_SimpleTextOutlined("Вы забанены!", "GmodRP.HUD.Status", www/2, hhh/1.11, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
		draw_SimpleTextOutlined("Причина: "..(LocalPlayer():GetBanReason() or "NULL"), "GmodRP.HUD.Status", www/2, hhh/1.09, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
		draw_SimpleTextOutlined("Администратор: "..(LocalPlayer():GetBanAdmin() or "Console"), "GmodRP.HUD.Status", www/2, hhh/1.07, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
		draw_SimpleTextOutlined("Вы будете разбанены: "..(LocalPlayer():GetBanTime() or "NULL"), "GmodRP.HUD.Status", www/2, hhh/1.05, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
		if mplus then
			draw_SimpleTextOutlined("Время бана сокращено в 2 раза благодаря подписке Infinity+", "GmodRP.HUD.Status", www/2, hhh/1.03, HSVToColor(  ( CurTime() * 100 ) % 360, 1, 1 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0 ))
		end
	end

	refreshCoreText(ply)
	local curW = o2 + s + o1 + core.jobWidth + o2
	draw.RoundedBox(o1, x, y, curW, h, clr_bg)

	x = x + o2

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(mat_job)
	surface.DrawTexturedRect(x, y + o2, s, s)

	draw.SimpleText(core.job, "GmodRP.HUD.Text", x + s + o1, y + h2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	x = x + curW - o2 + o3

	local textX, ft = ss(64), math.min(FrameTime() * 8, 1)
	lerp_hp, lerp_ar = Lerp(ft, lerp_hp, ply:Health()), Lerp(ft, lerp_ar, ply:Armor())

	draw.RoundedBox(o1, x, y, o2 * 4 + valw * 2, h, clr_bg)

	x = x + o2
	drawBar(x, y, mat_hp, lerp_hp, ply:GetMaxHealth(), clr_hp, valw, h, textX, h2, o2, s)

	x = x + o2 + valw
	drawBar(x, y, mat_ar, lerp_ar, ply:GetMaxArmor(), clr_ar, valw, h, textX, h2, o2, s)

	x = x + o2

	x = x + o2 + valw + o3

	local moneyW, salaryW = core.moneyWidth, core.salaryWidth
	draw.RoundedBox(o1, x, y, o2 * 2 + s + moneyW + o1 + o3 + salaryW, h, clr_bg)

	x = x + o2

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(mat_wallet)
	surface.DrawTexturedRect(x, y + o2, s, s)

	local curY = y + h2

	x = x + s + o1
	draw.SimpleText(core.money, "GmodRP.HUD.Text", x, curY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	x = x + moneyW + o3
	draw.SimpleText(core.salary, "GmodRP.HUD.Text", x, curY, clr_salary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	x = x + salaryW + o2 + o3

	if RPBar and RPBar.GetDrunkLevel then
		local level, remaining = RPBar.GetDrunkLevel(ply)
		lerp_alcohol = Lerp(math.min(1, FrameTime()*2), lerp_alcohol, level)
		if level > 0 then
			local stage = level < .3 and "Лёгкое" or level < .65 and "Опьянение" or "Сильное"
			local label = stage .. " " .. math.Round(lerp_alcohol*100) .. "%"
			local seconds = math.ceil(remaining)
			local timer = string.format("%d:%02d", math.floor(seconds/60), seconds%60)
			local color = level < .3 and clr_alcohol_light or level < .65 and clr_alcohol_medium or clr_hp
			surface.SetFont("GmodRP.HUD.Text")
			local width = surface.GetTextSize(label)+surface.GetTextSize(timer)+o2*2+o3*2
			local ay = y
			local ax = x
			if ax+width > ScrW()-ss(20) then ax, ay = ss(20), y-ss(146) end
			draw.RoundedBox(o1, ax, ay, width, h, clr_bg)
			draw.SimpleText(label, "GmodRP.HUD.Text", ax+o2, ay+h2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(timer, "GmodRP.HUD.Text", ax+width-o2, ay+h2, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(255, 255, 255, 40)
			surface.DrawRect(ax+o2, ay+h-ss(5), width-o2*2, ss(3))
			surface.SetDrawColor(color)
			surface.DrawRect(ax+o2, ay+h-ss(5), (width-o2*2)*lerp_alcohol, ss(3))
			if ay == y then x = x+width+o3 end
		else
			lerp_alcohol = 0
		end
	end

	if ply:GetNetVar("HasGunlicense") then
		draw.RoundedBox(o1, x, y, h, h, clr_bg)

		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(mat_license)
		surface.DrawTexturedRect(x + o2, y + o2, s, s)
        x = x + h + o3
	end

    if ply:GetNoDraw() then
        draw.RoundedBox(o1, x, y, h, h, clr_bg)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(mat_cloak)
        surface.DrawTexturedRect(x + o2, y + o2, s, s)
    end

    if not ply:Alive() then
        draw.SimpleTextOutlined('Нажмите ПРОБЕЛ для возрождения', 'GmodRP.HUD.Status', ScrW() / 2, ScrH() * 0.7, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    end

	LockDown()

	War()

	local ent = ply:GetEyeTrace().Entity
	if IsValid(ent) and not ent:IsPlayer() then
		if ent:GetPos():DistToSqr(ply:GetPos()) > 12960000 then return end
		local owner = ent:GetNWString('PropOwnedd')
		if tobool(owner) then
			draw.SimpleText(owner, "GmodRP.HUD.Status", ScrW() - ss(20), ScrH() * 0.42, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
end)

if rp and IsValid(rp.BonusPanel) then rp.BonusPanel:Remove() end

local logoGold = Color(250, 197, 103)
local logoTextColor = Color(52, 39, 17)
local logoTextShadow = Color(0, 0, 0, 160)
local serverName = 'GModRP #1'

hook.Add("HUDPaint", "GmodRP_Logo", function()
    if not IsValid(LocalPlayer()) then return end
    local timestamp = GetGlobalInt('gmodrp_hud_unix', 0)
    local now = CurTime()
    local current = timestamp + math.max(0, now - GetGlobalFloat('gmodrp_hud_curtime', now))
    local minute = timestamp > 0 and math.floor((current + 10800) / 60) or false
    if logo.minute ~= minute then
        logo.minute = minute
        logo.text = (minute and os.date('!%H:%M', minute * 60) or '--:--') .. ' МСК'
        logo.scale = math.min(ScrW() / 1920, ScrH() / 1080)
        logo.nameFont = vg.font('Montserrat', 'Bold', 20)
        logo.nameShadow = vg.font('Montserrat', 'Bold', 20, 2)
        logo.clockFont = vg.font('Montserrat', 'SemiBold', 14)

        surface.SetFont(logo.nameFont)
        local nameWidth = surface.GetTextSize(serverName)
        surface.SetFont(logo.clockFont)
        logo.clockWidth = surface.GetTextSize(logo.text) + 20 * logo.scale
        logo.right = ScrW() - 20 * logo.scale
        logo.x = logo.right - math.max(nameWidth, logo.clockWidth) - 76 * logo.scale
    end

    local scale, right, logoX = logo.scale, logo.right, logo.x
    local x, y = logoX - 80 * scale, 24 * scale
    local starSize, angle = 68 * scale, now * 25
    surface.SetMaterial(mat_bonus)
    surface.SetDrawColor(0, 0, 0, 100)
    surface.DrawTexturedRectRotated(x + 23 * scale, y + 34 * scale, starSize, starSize, angle)
    surface.SetDrawColor(logoGold)
    surface.DrawTexturedRectRotated(x + 22 * scale, y + 32 * scale, starSize, starSize, angle)
    draw.SimpleText('×2', logo.nameFont, x + 19 * scale, y + 32 * scale, logoTextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    RNDX.DrawMaterial(0, logoX, y, 64 * scale, 64 * scale, color_white, mat_logo)
    draw.SimpleText(serverName, logo.nameShadow, right, y + 12 * scale, logoTextShadow, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText(serverName, logo.nameFont, right, y + 12 * scale, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    RNDX.Draw(14 * scale, right - logo.clockWidth, y + 32 * scale, logo.clockWidth, 28 * scale, logoGold, RNDX.SHAPE_FIGMA)
    draw.SimpleText(logo.text, logo.clockFont, right - logo.clockWidth / 2, y + 46 * scale, logoTextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

local hide = { ["CHudHealth"] = true, ["CHudBattery"] = true, ["CHudAmmo"] = true, ["CHudSecondaryAmmo"] = true, ["CHudCrosshair"] = true }
hook.Add("HUDShouldDraw", "INFHUD", function(hud) if(hide[hud])then return false end end)

hook.Add("HUDPaint", "INFHUD_Levels", function()
	if not levelsEnabled() then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not LEVELS or not ply.GetLevelData then return end

	local data = ply:GetLevelData()
	if not data then return end

	local level = ply:GetLevel()
	local exp = data.exp or 0
	local now = CurTime()
	if levelText.data ~= data or levelText.level ~= level or levelText.exp ~= exp or now >= levelText.nextUpdate then
		local needed = LEVELS:GetNeededExp(level)
		local night = LEVELS:IsNightTime()
		local text = string.format("Уровень %s (L)  |  %s / %s XP", level, string.Comma(exp), string.Comma(needed))
		if data.nextGiveTime then
			local gain = LEVELS:GetTickExp(ply)
			local minutes = math.max(0, math.ceil((data.nextGiveTime - now) / 60))
			text = text .. string.format("  (+%s XP через %s мин)", gain, minutes)
		end
		levelText.data, levelText.level, levelText.exp = data, level, exp
		levelText.needed, levelText.night, levelText.text = needed, night, text
		levelText.nextUpdate = now + 0.2
	end
	refreshCoreText(ply)
	local w = core.jobWidth + core.moneyWidth + core.salaryWidth + ss(394)
	local night = levelText.night
	local panelHeight = ss(night and 56 or 38)
	local x, y, h = ss(20), ScrH() - ss(82) - panelHeight, ss(8)
	local barY = y + panelHeight - ss(12)

	draw.RoundedBox(ss(3), x, y, w, panelHeight, clr_bg)
	if night then
		draw.SimpleText('Активен ночной бонус опыта', 'GmodRP.HUD.Levels', x + ss(8), y + ss(4), clr_salary)
	end
	draw.SimpleText(levelText.text, "GmodRP.HUD.Levels", x + ss(8), y + ss(night and 22 or 4), color_white)
	surface.SetDrawColor(255, 255, 255, 40)
	surface.DrawRect(x + ss(8), barY, w - ss(16), h)
	surface.SetDrawColor(clr_salary)
	surface.DrawRect(x + ss(8), barY, (w - ss(16)) * math.Clamp(exp / math.max(levelText.needed, 1), 0, 1), h)
end)


local function getAmmoLines()
    local client = LocalPlayer()
    if not IsValid(client) or not client:Alive() then return end
    local weapon = client:GetActiveWeapon()
    if not IsValid(weapon) or weapon.DrawAmmo == false then return end

    local primary = weapon:GetPrimaryAmmoType()
    local secondary = weapon:GetSecondaryAmmoType()
    local clip1, reserve1, clip2, reserve2
    if primary >= 0 then
        clip1, reserve1 = weapon:Clip1(), client:GetAmmoCount(primary)
    end
    if secondary >= 0 and secondary ~= primary then
        clip2, reserve2 = weapon:Clip2(), client:GetAmmoCount(secondary)
    end

    if ammo.lines and ammo.clip1 == clip1 and ammo.reserve1 == reserve1 and ammo.clip2 == clip2 and ammo.reserve2 == reserve2 then
        return ammo.lines, ammo.width, client
    end

    local lines = {}
    if clip1 then
        lines[#lines + 1] = clip1 >= 0 and string.format('Патроны: %s / %s', clip1, reserve1) or 'Патроны: ' .. reserve1
    end
    if clip2 then
        lines[#lines + 1] = clip2 >= 0 and string.format('Доп. боезапас: %s / %s', clip2, reserve2) or 'Доп. боезапас: ' .. reserve2
    end

    local width = 0
    if #lines > 0 then
        surface.SetFont('GmodRP.HUD.Text')
        for _, line in ipairs(lines) do
            width = math.max(width, (surface.GetTextSize(line)))
        end
    end
    ammo.clip1, ammo.reserve1, ammo.clip2, ammo.reserve2 = clip1, reserve1, clip2, reserve2
    ammo.lines, ammo.width = lines, width
    return lines, width, client
end

hook.Add('HUDPaint', 'INFHUD_Ammo', function()
    local lines, width, client = getAmmoLines()
    if not lines or #lines == 0 then return end

    local row = math.max(24, ss(32))
    local padding = math.max(10, ss(12))
    width = width + padding * 2
    local height = row * #lines + padding * 2
    local x, y = ScrW() - width - ss(20), ScrH() - height - ss(20)
    local hintsTop = hook.Run('GmodRPHintsTop', client)
    if hintsTop then y = math.min(y, hintsTop - height - padding) end
    draw.RoundedBox(ss(6), x, y, width, height, clr_bg)
    for index, line in ipairs(lines) do
        draw.SimpleText(line, 'GmodRP.HUD.Text', x + padding, y + padding + row * (index - 0.5), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end)

