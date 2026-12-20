-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/cl_killstreak.lua
FFA = FFA or {}
FFA.Killstreak = FFA.Killstreak or {}

FFA.Killstreak.CurrentProgress = 0
FFA.Killstreak.IndividualProgress = {}
FFA.Killstreak.AvailableStreaks = {}
FFA.Killstreak.SelectedStreaks = { 0, 0, 0 }

FFA.Killstreak.ActivatingStreak = nil
FFA.Killstreak.ActivationStartTime = 0
FFA.Killstreak.ActivationDuration = 3
FFA.Killstreak.ActivationSent = false
FFA.Killstreak.SlotSelectionMode = false
FFA.Killstreak.SlotSelectionTime = 0

FFA.Killstreak.MenuOpen = false

local COLOR_BG = Color(20, 20, 20, 200)
local COLOR_BG_DARK = Color(20, 20, 20, 240)
local COLOR_WHITE = Color(240, 240, 240)
local COLOR_ACCENT = DankUI.CloudBlue
local COLOR_GREEN = Color(0, 255, 0)
local COLOR_RED = Color(160, 50, 50)
local COLOR_GREY = Color(150, 150, 150)
local COLOR_DARK_GREEN = Color(0, 100, 0, 200)
local COLOR_RADAR_BG = Color(0, 20, 0, 180)
local COLOR_THERMAL_TINT = Color(0, 40, 0, 100)

local COLOR_RADAR_DOT = Color(255, 50, 50, 255)
local COLOR_HUD_GREEN = Color(0, 255, 0)
local COLOR_HUD_GREEN_DIM = Color(0, 255, 0, 180)
local COLOR_HUD_GREEN_SOFT = Color(0, 200, 0, 180)
local COLOR_HUD_GREEN_FAINT = Color(0, 200, 0, 150)
local COLOR_HUD_GREEN_TITLE = Color(0, 255, 0, 200)
local COLOR_SEL_ACTIVE_BG = Color(0, 100, 0, 180)
local COLOR_SEL_IDLE_BG = Color(0, 20, 0, 120)
local COLOR_SEL_IDLE_TEXT = Color(0, 150, 0, 180)
local COLOR_SLOT_READY = Color(0, 80, 0, 200)
local COLOR_SLOT_IDLE = Color(20, 20, 20, 200)
local COLOR_SLOT_BADGE = Color(40, 40, 40, 220)
local COLOR_SLOT_EMPTY = Color(20, 20, 20, 100)
local COLOR_SLOT_EMPTY_TEXT = Color(80, 80, 80)
local COLOR_PROMPT_BG = Color(0, 0, 0, 200)
local COLOR_PROMPT_TEXT = Color(255, 255, 100)
local COLOR_ACTIVATION_TRACK = Color(30, 30, 30)
local COLOR_ACTIVATION_FILL = DankUI.CloudBlue

local col_text = DankUI.TextColor
local col_panel = DankUI.Panel
local col_line = DankUI.Outline
local col_surface = Color(38, 38, 38)
local col_sunken = DankUI.Background
local col_hover = Color(55, 55, 55, 110)
local col_dim = Color(150, 150, 150)
local col_accent = DankUI.CloudBlue
local col_selected = DankUI.CloudBlue

local function IsStreakAvailable(killsRequired)
    for _, v in ipairs(FFA.Killstreak.AvailableStreaks) do
        if v == killsRequired then return true end
    end
    return false
end

local function GetEffectiveProgress(killsRequired)
    local offset = FFA.Killstreak.IndividualProgress[killsRequired] or 0
    return FFA.Killstreak.CurrentProgress - offset
end

local selectedAirstrikeWeapon = nil

local function GetAirstrikeWeapon(ply)
    return selectedAirstrikeWeapon or ply:GetNetVar("ffaAirstrikeWeapon") or 1
end

local ffaTargets = {}
local ffaTargetsNextRebuild = 0

local function GetFFATargets(ply)
    if CurTime() > ffaTargetsNextRebuild then
        ffaTargets = {}
        for _, target in ipairs(player.GetAll()) do
            if IsValid(target) and target ~= ply and target.InFFA and target:InFFA() then
                table.insert(ffaTargets, target)
            end
        end
        ffaTargetsNextRebuild = CurTime() + 0.5
    end
    return ffaTargets
end

net.Receive("FFA.SyncSelectedKillstreaks", function()
    FFA.Killstreak.SelectedStreaks[1] = net.ReadUInt(8)
    FFA.Killstreak.SelectedStreaks[2] = net.ReadUInt(8)
    FFA.Killstreak.SelectedStreaks[3] = net.ReadUInt(8)
end)

net.Receive("FFA.SyncKillstreakProgress", function()
    FFA.Killstreak.CurrentProgress = net.ReadUInt(16)

    FFA.Killstreak.IndividualProgress = {}
    local indivCount = net.ReadUInt(8)
    for i = 1, indivCount do
        local kills = net.ReadUInt(8)
        local offset = net.ReadUInt(16)
        FFA.Killstreak.IndividualProgress[kills] = offset
    end

    FFA.Killstreak.AvailableStreaks = {}
    local availCount = net.ReadUInt(8)
    for i = 1, availCount do
        table.insert(FFA.Killstreak.AvailableStreaks, net.ReadUInt(8))
    end
end)

local radarBlips = {}
local radarLastSweep = 0

local function SweepPassed(prevAngle, curAngle, bearing)
    if prevAngle <= curAngle then
        return bearing > prevAngle and bearing <= curAngle
    end
    return bearing > prevAngle or bearing <= curAngle
end

hook.Add("HUDPaint", "FFA.DrawUAV", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:InFFA() then return end
    if not ply:Alive() then return end
    if not ply:GetNetVar("ffaHasUAV") then
        if next(radarBlips) then radarBlips = {} end
        return
    end

    local scrW, scrH = ScrW(), ScrH()
    local radarSize = math.min(280, math.floor(scrH * 0.25))
    local radarX = scrW - radarSize - 20
    local radarY = scrH - radarSize - 100
    local centerX = radarX + radarSize / 2
    local centerY = radarY + radarSize / 2
    local radarRange = 6000
    local sweepPeriod = 3

    draw.RoundedBox(6, radarX, radarY, radarSize, radarSize, COLOR_RADAR_BG)

    surface.SetDrawColor(0, 200, 0, 150)
    surface.DrawOutlinedRect(radarX, radarY, radarSize, radarSize, 2)

    surface.SetDrawColor(0, 100, 0, 80)
    surface.DrawLine(centerX, radarY, centerX, radarY + radarSize)
    surface.DrawLine(radarX, centerY, radarX + radarSize, centerY)

    draw.SimpleText("UAV", "cg.font.14", centerX, radarY + 5, Color(0, 200, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    draw.RoundedBox(6, centerX - 3, centerY - 3, 6, 6, COLOR_GREEN)

    local sweepAngle = (CurTime() % sweepPeriod) / sweepPeriod * 360
    local prevSweep = radarLastSweep
    radarLastSweep = sweepAngle

    local myPos = ply:GetPos()
    local myYaw = math.rad(-ply:EyeAngles().y + 90)
    local scale = (radarSize / 2 - 10) / radarRange

    for _, target in ipairs(GetFFATargets(ply)) do
        if IsValid(target) and target:Alive() then
            local diff = target:GetPos() - myPos

            local rotX = diff.x * math.cos(myYaw) - diff.y * math.sin(myYaw)
            local rotY = diff.x * math.sin(myYaw) + diff.y * math.cos(myYaw)

            local dotX = math.Clamp(centerX + rotX * scale, radarX + 5, radarX + radarSize - 5)
            local dotY = math.Clamp(centerY - rotY * scale, radarY + 5, radarY + radarSize - 5)

            local bearing = (math.deg(math.atan2(dotY - centerY, dotX - centerX)) + 360) % 360

            if not radarBlips[target] or SweepPassed(prevSweep, sweepAngle, bearing) then
                radarBlips[target] = { x = dotX, y = dotY, time = CurTime() }
            end
        end
    end

    for target, blip in pairs(radarBlips) do
        local age = CurTime() - blip.time
        if not IsValid(target) or age > sweepPeriod then
            radarBlips[target] = nil
        else
            COLOR_RADAR_DOT.a = 255 * (1 - (age / sweepPeriod) * 0.7)
            draw.RoundedBox(0, blip.x - 3, blip.y - 3, 6, 6, COLOR_RADAR_DOT)
        end
    end

    local sweepLen = radarSize / 2 - 4
    for i = 5, 0, -1 do
        local trail = math.rad(sweepAngle - i * 4)
        surface.SetDrawColor(0, 255, 0, i == 0 and 200 or 60 - i * 8)
        surface.DrawLine(centerX, centerY, centerX + math.cos(trail) * sweepLen, centerY + math.sin(trail) * sweepLen)
    end
end)

hook.Add("CalcView", "FFA.AirstrikeView", function(ply, pos, angles, fov)
    if not IsValid(ply) then return end
    if not ply:InFFA() then return end
    if not ply:GetNetVar("ffaInAirstrike") then return end

    local eyeAng = ply:EyeAngles()

    eyeAng.p = math.Clamp(eyeAng.p, 55, 88)
    eyeAng.r = 0

    local weaponType = GetAirstrikeWeapon(ply)
    local weaponFOV
    if weaponType == 1 then
        weaponFOV = 40
    elseif weaponType == 2 then
        weaponFOV = 55
    else
        weaponFOV = 30
    end

    return {
        origin = ply:GetPos(),
        angles = eyeAng,
        fov = weaponFOV,
        drawviewer = false,
    }
end)

hook.Add("HUDPaint", "FFA.AirstrikeHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:InFFA() then return end
    if not ply:GetNetVar("ffaInAirstrike") then return end

    local scrW, scrH = ScrW(), ScrH()
    local centerX, centerY = scrW / 2, scrH / 2
    local weaponType = GetAirstrikeWeapon(ply)

    surface.SetDrawColor(0, 40, 0, 60)
    surface.DrawRect(0, 0, scrW, scrH)

    local borderSize = 80
    surface.SetDrawColor(0, 0, 0, 200)
    surface.DrawRect(0, 0, scrW, borderSize)
    surface.DrawRect(0, scrH - borderSize, scrW, borderSize)
    surface.DrawRect(0, 0, borderSize, scrH)
    surface.DrawRect(scrW - borderSize, 0, borderSize, scrH)

    surface.SetDrawColor(0, 50, 0, 15)
    for i = 0, scrH, 4 do
        surface.DrawLine(0, i, scrW, i)
    end

    if weaponType == 1 then

        local size = 30
        surface.SetDrawColor(0, 255, 0, 200)
        surface.DrawLine(centerX - size, centerY, centerX + size, centerY)
        surface.DrawLine(centerX, centerY - size, centerX, centerY + size)
        draw.RoundedBox(0, centerX - 2, centerY - 2, 4, 4, COLOR_HUD_GREEN)
    elseif weaponType == 2 then

        local size = 40
        surface.SetDrawColor(0, 255, 0, 200)
        surface.DrawLine(centerX, centerY - size, centerX + size, centerY)
        surface.DrawLine(centerX + size, centerY, centerX, centerY + size)
        surface.DrawLine(centerX, centerY + size, centerX - size, centerY)
        surface.DrawLine(centerX - size, centerY, centerX, centerY - size)
        draw.RoundedBox(0, centerX - 2, centerY - 2, 4, 4, COLOR_HUD_GREEN)
    else

        local radius = 60
        local segments = 32
        surface.SetDrawColor(0, 255, 0, 200)
        for i = 0, segments - 1 do
            local a1 = (i / segments) * math.pi * 2
            local a2 = ((i + 1) / segments) * math.pi * 2
            surface.DrawLine(
                centerX + math.cos(a1) * radius,
                centerY + math.sin(a1) * radius,
                centerX + math.cos(a2) * radius,
                centerY + math.sin(a2) * radius
            )
        end

        local innerSize = 15
        surface.DrawLine(centerX - innerSize, centerY, centerX + innerSize, centerY)
        surface.DrawLine(centerX, centerY - innerSize, centerX, centerY + innerSize)
    end

    local eyePos = ply:GetPos()
    local eyeAng = ply:EyeAngles()

    for _, target in ipairs(GetFFATargets(ply)) do
        if IsValid(target) and target:Alive() then
            local targetPos = target:GetPos() + Vector(0, 0, 40)
            local screenPos = targetPos:ToScreen()

            if screenPos.visible then
                local dist = eyePos:Distance(target:GetPos())
                local boxSize = math.Clamp(600000 / dist, 10, 60)
                local halfBox = boxSize / 2

                local sx, sy = screenPos.x, screenPos.y

                local dx = sx - centerX
                local dy = sy - centerY
                local crossDist = math.sqrt(dx * dx + dy * dy)

                if crossDist < 80 then

                    surface.SetDrawColor(255, 255, 0, 220)
                else

                    surface.SetDrawColor(0, 255, 0, 150)
                end

                surface.DrawOutlinedRect(sx - halfBox, sy - halfBox, boxSize, boxSize, 2)

                local bracketLen = boxSize * 0.3

                surface.DrawLine(sx - halfBox, sy - halfBox, sx - halfBox + bracketLen, sy - halfBox)
                surface.DrawLine(sx - halfBox, sy - halfBox, sx - halfBox, sy - halfBox + bracketLen)

                surface.DrawLine(sx + halfBox, sy - halfBox, sx + halfBox - bracketLen, sy - halfBox)
                surface.DrawLine(sx + halfBox, sy - halfBox, sx + halfBox, sy - halfBox + bracketLen)

                surface.DrawLine(sx - halfBox, sy + halfBox, sx - halfBox + bracketLen, sy + halfBox)
                surface.DrawLine(sx - halfBox, sy + halfBox, sx - halfBox, sy + halfBox - bracketLen)

                surface.DrawLine(sx + halfBox, sy + halfBox, sx + halfBox - bracketLen, sy + halfBox)
                surface.DrawLine(sx + halfBox, sy + halfBox, sx + halfBox, sy + halfBox - bracketLen)

                draw.SimpleText(math.floor(dist) .. "m", "cg.font.14", sx, sy + halfBox + 4, COLOR_HUD_GREEN_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        end
    end

    local weaponNames = { "25mm Cannon", "40mm Cannon", "105mm Howitzer" }
    local selX, selY = 40, scrH - 200
    local selW, selH = 180, 40

    for i = 1, 3 do
        local isActive = (weaponType == i)
        local bgColor = isActive and COLOR_SEL_ACTIVE_BG or COLOR_SEL_IDLE_BG
        local textColor = isActive and COLOR_HUD_GREEN or COLOR_SEL_IDLE_TEXT
        local y = selY + (i - 1) * (selH + 5)

        draw.RoundedBox(6, selX, y, selW, selH, bgColor)

        if isActive then
            surface.SetDrawColor(0, 255, 0, 150)
            surface.DrawOutlinedRect(selX, y, selW, selH, 2)
        end

        draw.SimpleText("[" .. i .. "] " .. weaponNames[i], "cg.font.18", selX + 10, y + selH / 2, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    draw.SimpleText("Click to fire | 1/2/3 to switch weapons", "cg.font.14", centerX, scrH - 40, COLOR_HUD_GREEN_SOFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    draw.SimpleText("AC-130 GUNSHIP", "cg.font.24", centerX, 30, COLOR_HUD_GREEN_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    draw.SimpleText("ALT: " .. math.floor(ply:GetPos().z) .. "ft", "cg.font.14", scrW - 40, 60, COLOR_HUD_GREEN_FAINT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end)

local airstrikeFireCooldowns = { 0.15, 0.5, 2.0 }
local lastAirstrikeFireTime = 0

hook.Add("CreateMove", "FFA.AirstrikeControls", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:InFFA() then return end
    if not ply:GetNetVar("ffaInAirstrike") then return end

    cmd:SetForwardMove(0)
    cmd:SetSideMove(0)
    cmd:SetUpMove(0)

    local weaponType = GetAirstrikeWeapon(ply)

    if input.IsKeyDown(KEY_1) then
        selectedAirstrikeWeapon = 1
    elseif input.IsKeyDown(KEY_2) then
        selectedAirstrikeWeapon = 2
    elseif input.IsKeyDown(KEY_3) then
        selectedAirstrikeWeapon = 3
    end

    if cmd:KeyDown(IN_ATTACK) then
        local curTime = CurTime()
        local cooldown = airstrikeFireCooldowns[weaponType] or 1

        if curTime - lastAirstrikeFireTime >= cooldown then
            lastAirstrikeFireTime = curTime

            local eyePos = ply:GetPos()
            local eyeAng = ply:EyeAngles()
            local traceResult = util.TraceLine({
                start = eyePos,
                endpos = eyePos + eyeAng:Forward() * 20000,
                filter = ply,
            })

            if traceResult.Hit then
                net.Start("FFA.AirstrikeShoot")
                    net.WriteUInt(weaponType, 4)
                    net.WriteVector(traceResult.HitPos)
                net.SendToServer()
            end
        end
    end

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
end)

hook.Add("HUDPaint", "FFA.KillstreakHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:InFFA() then return end
    if not ply:Alive() then return end
    if ply:GetNetVar("ffaInAirstrike") then return end

    local scrW, scrH = ScrW(), ScrH()
    local slotW, slotH = 160, 50
    local slotX = scrW - slotW - 20
    local startY = scrH / 2 - (slotH * 3 + 10) / 2

    for i = 1, 3 do
        local killsRequired = FFA.Killstreak.SelectedStreaks[i] or 0
        local y = startY + (i - 1) * (slotH + 5)

        if killsRequired > 0 then
            local ksConfig = FFA.Config.Killstreaks[killsRequired]
            if ksConfig then
                local available = IsStreakAvailable(killsRequired)
                local progress = GetEffectiveProgress(killsRequired)

                local bgColor
                if available then
                    local pulse = math.abs(math.sin(CurTime() * 4)) * 40
                    COLOR_SLOT_READY.g = 80 + pulse
                    bgColor = COLOR_SLOT_READY
                else
                    bgColor = COLOR_SLOT_IDLE
                end

                draw.RoundedBox(6, slotX, y, slotW, slotH, bgColor)

                if available then
                    surface.SetDrawColor(0, 255, 0, 150)
                    surface.DrawOutlinedRect(slotX, y, slotW, slotH, 2)
                end

                local badgeW = 28
                draw.RoundedBox(6, slotX + 4, y + 4, badgeW, slotH - 8, COLOR_SLOT_BADGE)
                draw.SimpleText(killsRequired, "cg.font.18", slotX + 4 + badgeW / 2, y + slotH / 2, COLOR_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                draw.SimpleText(ksConfig.name, "cg.font.18", slotX + badgeW + 10, y + 8, COLOR_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

                if available then
                    draw.SimpleText("READY", "cg.font.14", slotX + badgeW + 10, y + slotH - 10, COLOR_GREEN, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                else
                    local progressText = math.max(0, progress) .. "/" .. killsRequired
                    draw.SimpleText(progressText, "cg.font.14", slotX + badgeW + 10, y + slotH - 10, COLOR_GREY, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                end
            end
        else

            draw.RoundedBox(6, slotX, y, slotW, slotH, COLOR_SLOT_EMPTY)
            draw.SimpleText("Empty Slot", "cg.font.14", slotX + slotW / 2, y + slotH / 2, COLOR_SLOT_EMPTY_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    if FFA.Killstreak.SlotSelectionMode then
        local promptY = startY - 35
        local pulse = math.abs(math.sin(CurTime() * 5)) * 50

        COLOR_PROMPT_TEXT.b = 100 + pulse
        draw.RoundedBox(6, slotX - 10, promptY, slotW + 20, 28, COLOR_PROMPT_BG)
        draw.SimpleText("Press 1/2/3 to activate", "cg.font.14", slotX + slotW / 2, promptY + 14, COLOR_PROMPT_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if FFA.Killstreak.ActivatingStreak and FFA.Killstreak.ActivatingStreak > 0 then
        local elapsed = CurTime() - FFA.Killstreak.ActivationStartTime
        local frac = math.Clamp(elapsed / FFA.Killstreak.ActivationDuration, 0, 1)
        local ksConfig = FFA.Config.Killstreaks[FFA.Killstreak.ActivatingStreak]
        local ksName = ksConfig and ksConfig.name or "Killstreak"

        local barW, barH = 300, 30
        local barX = scrW / 2 - barW / 2
        local barY = scrH / 2 + 60

        draw.RoundedBox(6, barX - 2, barY - 2, barW + 4, barH + 4, COLOR_BG_DARK)
        draw.RoundedBox(6, barX, barY, barW, barH, COLOR_ACTIVATION_TRACK)

        local fillColor = COLOR_ACTIVATION_FILL
        if frac >= 1 then
            fillColor = COLOR_GREEN
        end
        draw.RoundedBox(6, barX, barY, barW * frac, barH, fillColor)

        draw.SimpleText("Activating " .. ksName .. "...", "cg.font.18", scrW / 2, barY + barH / 2, COLOR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(math.ceil((1 - frac) * FFA.Killstreak.ActivationDuration) .. "s", "cg.font.14", scrW / 2, barY + barH + 8, COLOR_GREY, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        if frac >= 1 and not FFA.Killstreak.ActivationSent then
            FFA.Killstreak.ActivationSent = true

            net.Start("FFA.ActivateKillstreak")
                net.WriteUInt(FFA.Killstreak.ActivatingStreak, 8)
            net.SendToServer()

            FFA.Killstreak.ActivatingStreak = nil
            FFA.Killstreak.ActivationStartTime = 0
        end
    end
end)

local function IsInputBlocked(ply)
    if ply.IsTyping and ply:IsTyping() then return true end
    if vgui.CursorVisible() then return true end
    local keyboardFocus = vgui.GetKeyboardFocus and vgui.GetKeyboardFocus()
    if IsValid(keyboardFocus) then return true end
    if gui.IsGameUIVisible and gui.IsGameUIVisible() then return true end
    if gui.IsConsoleVisible and gui.IsConsoleVisible() then return true end
    return false
end

hook.Add("PlayerButtonDown", "FFA.ActivateKillstreakKey", function(ply, button)
    if button ~= KEY_G then return end
    if ply ~= LocalPlayer() then return end
    if not ply:InFFA() then return end
    if not ply:Alive() then return end
    if ply:GetNetVar("ffaInAirstrike") then return end
    if IsInputBlocked(ply) then return end

    if #FFA.Killstreak.AvailableStreaks == 0 then return end

    if FFA.Killstreak.ActivatingStreak then return end

    FFA.Killstreak.SlotSelectionMode = true
    FFA.Killstreak.SlotSelectionTime = CurTime()
end)

hook.Add("PlayerButtonDown", "FFA.KillstreakSlotSelect", function(ply, button)
    if ply ~= LocalPlayer() then return end
    if not ply:InFFA() then return end
    if ply:GetNetVar("ffaInAirstrike") then return end
    if IsInputBlocked(ply) then return end

    if not FFA.Killstreak.SlotSelectionMode then return end

    local slotIndex = nil
    if button == KEY_1 then slotIndex = 1
    elseif button == KEY_2 then slotIndex = 2
    elseif button == KEY_3 then slotIndex = 3
    else return end

    FFA.Killstreak.SlotSelectionMode = false

    local killsRequired = FFA.Killstreak.SelectedStreaks[slotIndex]
    if not killsRequired or killsRequired == 0 then return end
    if not IsStreakAvailable(killsRequired) then return end

    FFA.Killstreak.ActivatingStreak = killsRequired
    FFA.Killstreak.ActivationStartTime = CurTime()
    FFA.Killstreak.ActivationSent = false
end)

hook.Add("Think", "FFA.KillstreakSlotTimeout", function()
    if not FFA.Killstreak.SlotSelectionMode then return end

    if CurTime() - FFA.Killstreak.SlotSelectionTime > 5 then
        FFA.Killstreak.SlotSelectionMode = false
    end
end)

hook.Add("Think", "FFA.KillstreakActivationCancel", function()
    if not FFA.Killstreak.ActivatingStreak then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not ply:InFFA() then
        FFA.Killstreak.ActivatingStreak = nil
        FFA.Killstreak.ActivationStartTime = 0
        FFA.Killstreak.ActivationSent = false
        FFA.Killstreak.SlotSelectionMode = false
    end
end)

function FFA.Killstreak.OpenSelectionMenu()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:InFFA() then return end

    if IsValid(FFA.Killstreak.SelectionMenu) then
        FFA.Killstreak.SelectionMenu:Remove()
    end

    net.Start("FFA.RequestSelectedKillstreaks")
    net.SendToServer()
    net.Start("FFA.RequestKillstreakProgress")
    net.SendToServer()

    local w, h = 880, 600
    local pad, top, railW = 12, 40, 300

    local frame = vgui.Create("dank_ui.frame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("Killstreak Loadout")
    frame:MakePopup()
    FFA.Killstreak.SelectionMenu = frame
    FFA.Killstreak.MenuOpen = true

    frame.OnClose = function()
        FFA.Killstreak.MenuOpen = false
    end

    local bodyH = h - top - pad
    local listX = pad + railW + 10
    local listW = w - listX - pad

    local rail = vgui.Create("DPanel", frame)
    rail:SetPos(pad, top)
    rail:SetSize(railW, bodyH)
    rail.Paint = function(_, pw, ph)
        draw.RoundedBox(0, 0, 0, pw, ph, col_surface)
        surface.SetDrawColor(col_line)
        surface.DrawOutlinedRect(0, 0, pw, ph)
        draw.SimpleText("YOUR LOADOUT", "dank_ui.small", 12, 15, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(col_line)
        surface.DrawRect(0, 30, pw, 1)
        draw.SimpleText("Press G in game to use a ready streak", "dank_ui.small", 12, ph - 18, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    for slotIndex = 1, 3 do
        local slot = vgui.Create("DButton", rail)
        slot:SetPos(10, 40 + (slotIndex - 1) * 78)
        slot:SetSize(railW - 20, 70)
        slot:SetText("")
        slot:SetCursor("hand")
        slot.Paint = function(s, pw, ph)
            local killsRequired = FFA.Killstreak.SelectedStreaks[slotIndex] or 0
            local hovered = s:IsHovered()

            draw.RoundedBox(0, 0, 0, pw, ph, hovered and col_hover or col_panel)
            draw.SimpleText("SLOT " .. slotIndex, "dank_ui.small", 12, 12, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            if killsRequired > 0 then
                local ksConfig = FFA.Config.Killstreaks[killsRequired]
                if ksConfig then
                    draw.RoundedBox(0, 0, 0, 4, ph, col_accent)
                    draw.RoundedBox(0, 12, 32, 28, 26, col_sunken)
                    draw.SimpleText(killsRequired, "dank_ui.small", 26, 45, col_accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    draw.SimpleText(ksConfig.name, "dank_ui.small", 50, 38, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    if hovered then
                        draw.SimpleText("REMOVE", "dank_ui.small", pw - 12, 45, col_accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end
            else
                draw.SimpleText("Empty", "dank_ui.small", 12, 40, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            surface.SetDrawColor(col_line)
            surface.DrawOutlinedRect(0, 0, pw, ph)
        end
        slot.DoClick = function()
            local killsRequired = FFA.Killstreak.SelectedStreaks[slotIndex] or 0
            if killsRequired <= 0 then return end

            net.Start("FFA.SelectKillstreak")
                net.WriteUInt(killsRequired, 8)
            net.SendToServer()

            FFA.Killstreak.SelectedStreaks[slotIndex] = 0
            table.sort(FFA.Killstreak.SelectedStreaks, function(a, b)
                if a == 0 then return false end
                if b == 0 then return true end
                return a < b
            end)
            surface.PlaySound("buttons/button14.wav")
        end
    end

    local header = vgui.Create("DPanel", frame)
    header:SetPos(listX, top)
    header:SetSize(listW, 30)
    header.Paint = function(_, pw, ph)
        draw.SimpleText("AVAILABLE KILLSTREAKS", "dank_ui.small", 0, ph / 2, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Level " .. ply:GetFFALevel(), "dank_ui.small", pw, ph / 2, col_text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(col_line)
        surface.DrawRect(0, ph - 1, pw, 1)
    end

    local scroll = vgui.Create("dank_ui.scroll", frame)
    scroll:SetPos(listX, top + 36)
    scroll:SetSize(listW, bodyH - 36)
    scroll:SetSpacing(6)
    scroll:SetPadding(0)

    for killsRequired, ksData in SortedPairs(FFA.Config.Killstreaks) do
        local card = vgui.Create("DButton", scroll)
        card:SetTall(74)
        card:SetText("")
        card:SetCursor("hand")

        card.Paint = function(s, pw, ph)
            local unlocked = ply:GetFFALevel() >= ksData.level
            local hovered = s:IsHovered()

            local isSelected = false
            for i = 1, 3 do
                if FFA.Killstreak.SelectedStreaks[i] == killsRequired then
                    isSelected = true
                    break
                end
            end

            draw.RoundedBox(0, 0, 0, pw, ph, unlocked and col_panel or col_sunken)
            if hovered and unlocked then
                draw.RoundedBox(0, 0, 0, pw, ph, col_hover)
            end

            local blockCol = unlocked and col_accent or col_dim
            draw.RoundedBox(0, 0, 0, 4, ph, blockCol)
            draw.RoundedBox(0, 16, ph / 2 - 16, 32, 32, col_sunken)
            draw.SimpleText(killsRequired, "dank_ui.small", 32, ph / 2, blockCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText(ksData.name, "dank_ui.20", 60, 12, unlocked and col_text or col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(ksData.description, "dank_ui.small", 60, 38, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            if isSelected then
                draw.SimpleText("EQUIPPED", "dank_ui.small", pw - 12, 24, col_selected, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif not unlocked then
                draw.SimpleText("LEVEL " .. ksData.level, "dank_ui.small", pw - 12, 24, col_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif hovered then
                draw.SimpleText("EQUIP", "dank_ui.small", pw - 12, 24, col_accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            surface.SetDrawColor(isSelected and col_selected or (hovered and unlocked and col_accent or col_line))
            surface.DrawOutlinedRect(0, 0, pw, ph)
        end

        card.DoClick = function()
            if ply:GetFFALevel() < ksData.level then
                surface.PlaySound("buttons/button10.wav")
                return
            end

            net.Start("FFA.SelectKillstreak")
                net.WriteUInt(killsRequired, 8)
            net.SendToServer()

            local wasSelected = false
            for i = 1, 3 do
                if FFA.Killstreak.SelectedStreaks[i] == killsRequired then
                    FFA.Killstreak.SelectedStreaks[i] = 0
                    wasSelected = true
                    break
                end
            end

            if not wasSelected then
                for i = 1, 3 do
                    if FFA.Killstreak.SelectedStreaks[i] == 0 then
                        FFA.Killstreak.SelectedStreaks[i] = killsRequired
                        break
                    end
                end
            end

            table.sort(FFA.Killstreak.SelectedStreaks, function(a, b)
                if a == 0 then return false end
                if b == 0 then return true end
                return a < b
            end)

            surface.PlaySound("garrysmod/ui_click.wav")
        end

        scroll:AddItem(card)
    end
end

hook.Add("PlayerButtonDown", "FFA.KillstreakMenuKey", function(ply, button)
    if button ~= KEY_P then return end
    if ply ~= LocalPlayer() then return end
    if not ply:InFFA() then return end
    if IsInputBlocked(ply) then return end

    FFA.Killstreak.OpenSelectionMenu()
end)

concommand.Add("ffa_killstreaks", function()
    if not LocalPlayer():InFFA() then return end
    FFA.Killstreak.OpenSelectionMenu()
end)

hook.Add("Think", "FFA.Killstreak.ResetOnLeave", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if selectedAirstrikeWeapon and not ply:GetNetVar("ffaInAirstrike") then
        selectedAirstrikeWeapon = nil
    end

    if not ply:InFFA() then
        if FFA.Killstreak.MenuOpen then
            if IsValid(FFA.Killstreak.SelectionMenu) then
                FFA.Killstreak.SelectionMenu:Remove()
            end
            FFA.Killstreak.MenuOpen = false
        end

        FFA.Killstreak.ActivatingStreak = nil
        FFA.Killstreak.SlotSelectionMode = false
    end
end)


