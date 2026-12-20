-- oink.industries
-- lua source: addons/pulse_superette_robbery/lua/autorun/client/cl_superette_robbery.lua
--[[---------------------------------------------------------
    BRAQUAGE DE SUPÉRETTE - CLIENT
-----------------------------------------------------------]]

if not CLIENT then return end

include("superette_robbery/sh_config.lua")

local cfg = SuperetteRobbery.Config

surface.CreateFont("SR_HUD_Big",   { font = "Roboto", size = 30, weight = 800, antialias = true })
surface.CreateFont("SR_HUD_Mid",   { font = "Roboto", size = 22, weight = 700, antialias = true })
surface.CreateFont("SR_HUD_Small", { font = "Roboto", size = 17, weight = 600, antialias = true })

local function FormatMoney(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return "$" .. string.Comma(math.floor(n))
end

local rob   = { active = false, start = 0, duration = 0, money = 0 }
local alert = nil -- { pos, expire }

---------------------------------------------------------------
-- Réception réseau
---------------------------------------------------------------
net.Receive("SuperetteRobbery_Start", function()
    rob.active   = true
    rob.start    = CurTime()
    rob.duration = net.ReadFloat()
    rob.money    = net.ReadInt(32)
    surface.PlaySound("buttons/button17.wav")
end)

net.Receive("SuperetteRobbery_Stop", function()
    rob.active = false
end)

net.Receive("SuperetteRobbery_Alert", function()
    local pos = net.ReadVector()
    local dur = net.ReadFloat()
    alert = { pos = pos, expire = CurTime() + dur, total = dur }
    surface.PlaySound("ambient/alarms/klaxon1.wav")
end)

net.Receive("SuperetteRobbery_Gesture", function()
    local ply = net.ReadEntity()
    if IsValid(ply) then
        ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_PLACE, true)
    end
end)

---------------------------------------------------------------
-- Menu de confirmation
---------------------------------------------------------------
local confirmPanel

local function OpenConfirm()
    if IsValid(confirmPanel) then confirmPanel:Remove() end

    local w, h = 480, 270
    local f = vgui.Create("DFrame")
    confirmPanel = f
    f:SetSize(w, h)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:MakePopup()
    f:SetAlpha(0)
    f:AlphaTo(255, 0.2, 0)

    local closeAt = CurTime() + 30
    f.Think = function(self)
        if CurTime() > closeAt then self:Remove() end
    end

    local function Answer(yes)
        net.Start("SuperetteRobbery_ConfirmAnswer")
            net.WriteBool(yes)
        net.SendToServer()
        if IsValid(f) then f:Remove() end
    end

    f.Paint = function(self, pw, ph)
        draw.RoundedBox(10, 0, 0, pw, ph, Color(20, 20, 24, 245))
        draw.RoundedBoxEx(10, 0, 0, pw, 56, Color(220, 130, 20, 255), true, true, false, false)
        draw.SimpleText("BRAQUER LA SUPÉRETTE ?", "SR_HUD_Big", pw / 2, 28, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText("Êtes-vous vraiment sûr ?", "SR_HUD_Mid", pw / 2, 84, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Cette action est IRRÉVERSIBLE.", "SR_HUD_Small", pw / 2, 114, Color(255, 90, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("La police sera alertée immédiatement.", "SR_HUD_Small", pw / 2, 136, Color(210, 210, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Restez près de la caisse pendant " .. cfg.RobDuration .. " secondes,", "SR_HUD_Small", pw / 2, 158, Color(210, 210, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("sinon le braquage échoue.", "SR_HUD_Small", pw / 2, 178, Color(210, 210, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local function MakeBtn(text, x, col, hover, yes)
        local b = vgui.Create("DButton", f)
        b:SetPos(x, h - 62)
        b:SetSize(200, 44)
        b:SetText("")
        b.Paint = function(self, bw, bh)
            draw.RoundedBox(8, 0, 0, bw, bh, self:IsHovered() and hover or col)
            draw.SimpleText(text, "SR_HUD_Mid", bw / 2, bh / 2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() surface.PlaySound("buttons/button14.wav") Answer(yes) end
    end

    MakeBtn("OUI, BRAQUER", 30, Color(40, 150, 70), Color(55, 190, 90), true)
    MakeBtn("ANNULER", w - 230, Color(160, 50, 50), Color(200, 65, 65), false)
end

net.Receive("SuperetteRobbery_Confirm", OpenConfirm)

---------------------------------------------------------------
-- Pendant le braquage : le joueur s'accroupit et ne peut plus bouger
---------------------------------------------------------------
hook.Add("CreateMove", "SuperetteRobbery_Crouch", function(cmd)
    if not rob.active then return end
    cmd:SetForwardMove(0)
    cmd:SetSideMove(0)
    cmd:SetUpMove(0)
    local btn = cmd:GetButtons()
    btn = bit.band(btn, bit.bnot(bit.bor(IN_JUMP, IN_SPEED)))
    btn = bit.bor(btn, IN_DUCK)
    cmd:SetButtons(btn)
end)

-- Léger tremblement de la vue pendant le braquage
hook.Add("CalcView", "SuperetteRobbery_Shake", function(ply, origin, angles, fov)
    if not rob.active then return end
    local t = CurTime() * 14
    return {
        origin = origin,
        angles = angles + Angle(math.sin(t) * 0.15, math.cos(t * 0.8) * 0.15, 0),
        fov = fov,
    }
end)

---------------------------------------------------------------
-- HUD
---------------------------------------------------------------
local function DrawProgress()
    if not rob.active then return end

    local sw, sh = ScrW(), ScrH()
    local frac = math.Clamp((CurTime() - rob.start) / rob.duration, 0, 1)

    local w, h = 460, 30
    local x, y = sw / 2 - w / 2, sh - 190

    draw.RoundedBox(8, x - 10, y - 70, w + 20, h + 130, Color(0, 0, 0, 190))

    local pulse = 180 + math.abs(math.sin(CurTime() * 5)) * 75
    draw.SimpleText("BRAQUAGE EN COURS", "SR_HUD_Big", sw / 2, y - 45, Color(255, 60, 60, pulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    draw.RoundedBox(6, x, y, w, h, Color(40, 40, 40, 255))
    draw.RoundedBox(6, x, y, math.max(12, w * frac), h, Color(60 + 160 * (1 - frac), 200 * frac + 40, 70, 255))

    draw.SimpleText(math.floor(frac * 100) .. "%", "SR_HUD_Mid", sw / 2, y + h / 2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    draw.SimpleText(FormatMoney(rob.money * frac) .. " récupérés", "SR_HUD_Mid", sw / 2, y + h + 30, Color(90, 230, 110), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Restez près de la caisse !", "SR_HUD_Small", sw / 2, y + h + 55, Color(220, 220, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawAlert()
    if not alert then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    -- Disparition : après 1 minute, ou si on est proche (30 m)
    local radius = cfg.AlertRadiusMeters * cfg.UnitsPerMeter
    if CurTime() >= alert.expire or lp:GetPos():Distance(alert.pos) <= radius then
        alert = nil
        return
    end

    local sw, sh = ScrW(), ScrH()
    local remain = alert.expire - CurTime()
    local meters = math.floor(lp:GetPos():Distance(alert.pos) / cfg.UnitsPerMeter)

    -- Bandeau en haut de l'écran
    local flash = 150 + math.abs(math.sin(CurTime() * 6)) * 105
    draw.RoundedBox(8, sw / 2 - 230, 20, 460, 70, Color(0, 0, 0, 190))
    draw.RoundedBox(8, sw / 2 - 230, 20, 6, 70, Color(255, 40, 40, flash))
    draw.SimpleText("ALERTE POLICE", "SR_HUD_Mid", sw / 2, 38, Color(80, 140, 255, flash), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Braquage de supérette en cours - " .. meters .. " m", "SR_HUD_Mid", sw / 2, 66, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Marqueur monde (visible à travers les murs)
    local scr = (alert.pos + Vector(0, 0, 40)):ToScreen()
    local mx, my = scr.x, scr.y
    local onScreen = scr.visible

    if not onScreen or mx < 40 or mx > sw - 40 or my < 40 or my > sh - 40 then
        local ang = (alert.pos - lp:EyePos()):Angle()
        local diff = math.AngleDifference(ang.y, lp:EyeAngles().y)
        mx = math.Clamp(sw / 2 - math.sin(math.rad(diff)) * sw, 40, sw - 40)
        my = math.Clamp(my, 120, sh - 40)
        if not onScreen then my = sh / 2 end
    end

    local s = 14 + math.sin(CurTime() * 6) * 2
    surface.SetDrawColor(255, 160, 20, 255)
    draw.NoTexture()
    surface.DrawPoly({
        { x = mx,     y = my - s },
        { x = mx + s, y = my },
        { x = mx,     y = my + s },
        { x = mx - s, y = my },
    })
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawOutlinedRect(mx - 2, my - 2, 4, 4)

    draw.SimpleTextOutlined("BRAQUAGE DE SUPÉRETTE", "SR_HUD_Small", mx, my - s - 14, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0))
    draw.SimpleTextOutlined(meters .. " m  -  " .. math.ceil(remain) .. "s", "SR_HUD_Small", mx, my + s + 14, Color(255, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0))
end

hook.Add("HUDPaint", "SuperetteRobbery_HUD", function()
    DrawProgress()
    DrawAlert()
end)

-- Si le joueur meurt, on coupe l'effet
hook.Add("OnPlayerDeath", "SuperetteRobbery_ClientDeath", function() rob.active = false end)

