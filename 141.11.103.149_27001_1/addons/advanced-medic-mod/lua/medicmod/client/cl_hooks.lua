-- oink.industries
-- lua source: addons/advanced-medic-mod/lua/medicmod/client/cl_hooks.lua
---------------------------------------------------------------------
-- CAMERA D'ANIMATION (original MedicMod)
---------------------------------------------------------------------
hook.Add( "CalcView", "CalcView.MedicMod", function( ply, pos, ang, fov )
    if ( !IsValid( ply ) or !ply:Alive() or ply:GetViewEntity() != ply ) then return end
    if ply:GetMedicAnimation() == 0 then return end

    local view = {}

    view.origin = pos - ( ang:Forward()*20 )
    view.angles = ang
    view.fov = fov
    view.drawviewer = true

    return view

end)

---------------------------------------------------------------------
-- EFFETS D'ECRAN (original MedicMod)
---------------------------------------------------------------------
hook.Add("RenderScreenspaceEffects", "RenderScreenspaceEffects.MedicMod", function()
    if LocalPlayer():IsBleeding() then
        MedicMod.BleedingEffect()
    end
    if LocalPlayer():IsPoisoned() then
        MedicMod.PoisonEffect()
    end
end)

---------------------------------------------------------------------
-- DEATH SCREEN : etat, polices, couleurs
---------------------------------------------------------------------
local active = false
local startTime, total, lastSeconds
local heartSnd
local chatOpen = false
local lastSend = 0

surface.CreateFont("DeathScreen_Title",  { font = "Roboto", size = 84, weight = 900, extended = true })
surface.CreateFont("DeathScreen_Sub",    { font = "Roboto", size = 24, weight = 500, extended = true })
surface.CreateFont("DeathScreen_Timer",  { font = "Roboto", size = 64, weight = 800, extended = true })
surface.CreateFont("DeathScreen_Hint",   { font = "Roboto", size = 26, weight = 700, extended = true })

local C_RED   = Color(200, 40, 50)
local C_GREEN = Color(70, 200, 110)
local C_BLUE  = Color(0, 157, 230)
local C_WHITE = Color(240, 240, 245)
local C_GREY  = Color(170, 170, 180)

local function WithAlpha(c, a)
    return Color(c.r, c.g, c.b, a)
end

-- Etat MedicMod
local function IsCPR()
    return MedicMod and MedicMod.seconds == -1
end

local function Remaining()
    if not MedicMod or not MedicMod.seconds or MedicMod.seconds == -1 then return 0 end
    return math.max(0, MedicMod.seconds - CurTime())
end

local function CanRespawn()
    return active and MedicMod and MedicMod.seconds ~= nil and not IsCPR() and Remaining() <= 0
end

-- Sons
local function StopHeart()
    if heartSnd then
        heartSnd:Stop()
        heartSnd = nil
    end
end

local function StartHeart()
    StopHeart()
    local lp = LocalPlayer()
    if IsValid(lp) then
        heartSnd = CreateSound(lp, "player/heartbeat1.wav")
        if heartSnd then heartSnd:PlayEx(1, 100) end
    end
end

local function StopAll()
    local wasActive = active

    active = false
    startTime, total, lastSeconds = nil, nil, nil
    StopHeart()

    if wasActive then
        RunConsoleCommand("stopsound")
        timer.Simple(0.3, function() RunConsoleCommand("stopsound") end)
    end
end

hook.Add("ShutDown", "MedicDeathScreen_Shutdown", StopHeart)

-- Activation / desactivation
hook.Add("Think", "MedicDeathScreen_Watch", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if lp:Alive() then
        if active then StopAll() end
        return
    end

    if active then return end
    if not MedicMod or not MedicMod.seconds then return end
    if not hook.Run("HUDShouldDraw", "MedicMod_DeathPanel") then return end

    -- Comme l'original : pas d'ecran si le timer est deja expire (sauf CPR)
    if MedicMod.seconds ~= -1 and MedicMod.seconds < CurTime() then return end

    active = true
    startTime = CurTime()
    lastSeconds = MedicMod.seconds
    total = (MedicMod.seconds == -1) and 1 or math.max(MedicMod.seconds - CurTime(), 0.001)
    StartHeart()
end)

-- Respawn : n'importe quelle touche quand le timer est fini
hook.Add("StartChat",  "MedicDeathScreen_ChatOpen",  function() chatOpen = true end)
hook.Add("FinishChat", "MedicDeathScreen_ChatClose", function() chatOpen = false end)

hook.Add("PlayerButtonDown", "MedicDeathScreen_Respawn", function(ply, btn)
    if ply ~= LocalPlayer() then return end
    if not CanRespawn() or chatOpen then return end
    if btn == MOUSE_WHEEL_UP or btn == MOUSE_WHEEL_DOWN then return end
    if CurTime() - lastSend < 0.5 then return end

    lastSend = CurTime()
    net.Start("MedicMod.Respawn")
    net.SendToServer()
end)

-- Arc de cercle (anneau)
local function Arc(cx, cy, r, th, a0, a1, col)
    local segs = math.max(2, math.floor(math.abs(a1 - a0) / 4))
    surface.SetDrawColor(col)
    draw.NoTexture()

    for i = 0, segs - 1 do
        local s = math.rad(a0 + (a1 - a0) * i / segs - 90)
        local e = math.rad(a0 + (a1 - a0) * (i + 1) / segs - 90)

        surface.DrawPoly({
            { x = cx + math.cos(s) * r,        y = cy + math.sin(s) * r },
            { x = cx + math.cos(e) * r,        y = cy + math.sin(e) * r },
            { x = cx + math.cos(e) * (r - th), y = cy + math.sin(e) * (r - th) },
            { x = cx + math.cos(s) * (r - th), y = cy + math.sin(s) * (r - th) },
        })
    end
end

-- Effets d'ecran : noir et blanc + flou
hook.Add("RenderScreenspaceEffects", "MedicDeathScreen_FX", function()
    if not active or not startTime then return end

    local f = math.Clamp((CurTime() - startTime) / 1.5, 0, 1)

    DrawColorModify({
        ["$pp_colour_addr"]       = 0.12 * f,
        ["$pp_colour_addg"]       = 0,
        ["$pp_colour_addb"]       = 0,
        ["$pp_colour_brightness"] = -0.08 * f,
        ["$pp_colour_contrast"]   = 1 + 0.1 * f,
        ["$pp_colour_colour"]     = 1 - 0.9 * f,
        ["$pp_colour_mulr"]       = 0,
        ["$pp_colour_mulg"]       = 0,
        ["$pp_colour_mulb"]       = 0,
    })

    DrawToyTown(math.floor(3 * f), ScrH() * 0.5 * f)
end)

-- HUD du death screen
hook.Add("HUDPaint", "MedicDeathScreen_HUD", function()
    if not active or not startTime then return end

    local sw, sh = ScrW(), ScrH()
    local cx = sw / 2
    local now = CurTime()

    -- Si MedicMod change la valeur (CPR termine, nouveau timer...), on recalcule
    if MedicMod.seconds ~= lastSeconds then
        lastSeconds = MedicMod.seconds
        if MedicMod.seconds and MedicMod.seconds ~= -1 then
            total = math.max(MedicMod.seconds - now, 0.001)
        end
    end

    local cpr = IsCPR()
    local remaining = Remaining()
    local canRespawn = (not cpr) and remaining <= 0
    local f = math.Clamp((now - startTime) / 1.5, 0, 1)

    -- Le coeur s'arrete quand le timer est fini
    if canRespawn then StopHeart() end

    -- Voile sombre
    surface.SetDrawColor(0, 0, 0, 150 * f)
    surface.DrawRect(0, 0, sw, sh)

    -- Vignette rouge pulsante
    local pulse = (math.sin(now * 2.2) + 1) / 2
    local vig = 60 + 40 * pulse
    for i = 0, 7 do
        local a = (vig * f) * (1 - i / 8) * 0.55
        local t = i * (sh * 0.025)

        surface.SetDrawColor(140, 0, 15, a)
        surface.DrawRect(0, t, sw, sh * 0.025)
        surface.DrawRect(0, sh - t - sh * 0.025, sw, sh * 0.025)
        surface.DrawRect(t * 1.6, 0, sw * 0.025, sh)
        surface.DrawRect(sw - t * 1.6 - sw * 0.025, 0, sw * 0.025, sh)
    end

    -- Bandes cinema
    local bar = sh * 0.09 * f
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, sw, bar)
    surface.DrawRect(0, sh - bar, sw, bar)

    -- Titre
    local tf = math.Clamp((now - startTime - 0.4) / 1.0, 0, 1)
    local ty = sh * 0.24 - (1 - tf) * 30 + math.sin(now * 1.5) * 3

    draw.SimpleText("VOUS AVEZ PERDU CONNAISSANCE", "DeathScreen_Title", cx + 3, ty + 3, Color(0, 0, 0, 200 * tf), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("VOUS AVEZ PERDU CONNAISSANCE", "DeathScreen_Title", cx, ty, WithAlpha(C_RED, 255 * tf), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Ligne decorative
    local lw = 320 * tf
    surface.SetDrawColor(C_RED.r, C_RED.g, C_RED.b, 255 * tf)
    surface.DrawRect(cx - lw / 2, ty + 55, lw, 3)

    draw.SimpleText("Vous devez être secouru par un médecin, ou attendre.", "DeathScreen_Sub", cx, ty + 90, WithAlpha(C_GREY, 255 * tf), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Timer circulaire
    local sf = math.Clamp((now - startTime - 0.9) / 0.8, 0, 1)
    if sf > 0 then
        local ccx, ccy, r = cx, sh * 0.58, 110
        local frac = (canRespawn or cpr) and 1 or math.Clamp(remaining / total, 0, 1)
        local ringCol = cpr and C_BLUE or (canRespawn and C_GREEN or C_RED)

        Arc(ccx, ccy, r, 10, 0, 360, Color(255, 255, 255, 25 * sf))
        Arc(ccx, ccy, r, 10, 0, 360 * frac, WithAlpha(ringCol, 255 * sf))

        -- Point lumineux au bout de l'arc
        if not canRespawn and not cpr then
            local a = math.rad(360 * frac - 90)
            local px = ccx + math.cos(a) * (r - 5)
            local py = ccy + math.sin(a) * (r - 5)
            draw.RoundedBox(8, px - 8, py - 8, 16, 16, Color(255, 255, 255, 255 * sf))
        end

        -- Texte du timer
        local txt
        if cpr then
            txt = "--:--"
        else
            local secs = math.ceil(remaining)
            txt = canRespawn and "0:00" or string.format("%d:%02d", math.floor(secs / 60), secs % 60)
        end

        local sub = cpr and "RÉANIMATION" or (canRespawn and "PRÊT" or "RÉAPPARITION")

        draw.SimpleText(txt, "DeathScreen_Timer", ccx, ccy - 8, Color(255, 255, 255, 255 * sf), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sub, "DeathScreen_Sub", ccx, ccy + 40, WithAlpha(C_GREY, 255 * sf), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Message sous le timer
        local hy = ccy + r + 70
        if cpr then
            local p = 150 + 105 * ((math.sin(now * 3) + 1) / 2)
            draw.SimpleText("Un médecin vous réanime, vous ne pouvez pas réapparaître", "DeathScreen_Hint", cx, hy, WithAlpha(C_BLUE, p * sf), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif canRespawn then
            local p = 150 + 105 * ((math.sin(now * 4) + 1) / 2)
            draw.SimpleText("Appuie sur une touche pour réapparaître", "DeathScreen_Hint", cx, hy, WithAlpha(C_GREEN, p), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Attends la fin du timer pour réapparaître", "DeathScreen_Hint", cx, hy, WithAlpha(C_WHITE, 160 * sf), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end)

-- Cache certains elements du HUD pendant la mort
hook.Add("HUDShouldDraw", "MedicDeathScreen_Hide", function(name)
    if active and (name == "CHudDamageIndicator" or name == "CHudCrosshair") then
        return false
    end
end)

---------------------------------------------------------------------
-- ICONES / MARQUEURS (original MedicMod, sans l'ancien panneau de mort)
---------------------------------------------------------------------
local bleedingIcon = Material("materials/bleeding.png")
local poisonedIcon = Material("materials/poisoned.png")
local hattackIcon = Material("materials/heart_attack_icon.png")
local morphIcon = Material("materials/morphine_icon.png")
local breakIcon = Material("materials/break_icon.png")
local notifIcon = Material("materials/heart_attack_icon.png")

hook.Add("HUDPaint", "HUDPaint.MedicMod", function()

    if ConfigurationMedicMod.ShowDeathMarkers ~= false and ConfigurationMedicMod.MedicTeams and table.HasValue(ConfigurationMedicMod.MedicTeams, LocalPlayer():Team()) then
        for k, v in pairs(ents.FindByClass("prop_ragdoll")) do

            if not v:IsDeathRagdoll() then continue end

            local pos = ( v:GetPos() + Vector(0,0,10) ):ToScreen()
            local dist = v:GetPos():Distance(LocalPlayer():GetPos())

            surface.SetDrawColor( 255, 255, 255, 255 )
            surface.SetMaterial( notifIcon )
            surface.DrawTexturedRect( pos.x - 25, pos.y, 50, 50 )

            draw.SimpleTextOutlined( math.floor(math.sqrt(dist/3)).."m", "MedicModFont30", pos.x, pos.y + 50, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0, 255 ) )

        end
    end

    local shouldDrawHUD = hook.Run("HUDShouldDraw", "MedicMod_HUD")

    if not shouldDrawHUD then return end

    local nbStat = 1

    if LocalPlayer():IsBleeding() then
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( bleedingIcon )
        surface.DrawTexturedRect( ScrW() - 300, ScrH() - 150 - 50 * nbStat, 50, 50 )

        draw.SimpleTextOutlined( ConfigurationMedicMod.Sentences["Bleeding"][ConfigurationMedicMod.Language], "MedicModFont30", ScrW() - 240, ScrH() - 140 - 50 * nbStat, Color( 255, 0, 0, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0, 255 ) )
        nbStat = nbStat + 1
    end
    if LocalPlayer():IsPoisoned() then
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( poisonedIcon )
        surface.DrawTexturedRect( ScrW() - 300, ScrH()  - 150 - 50 * nbStat, 50, 50 )

        draw.SimpleTextOutlined( ConfigurationMedicMod.Sentences["Poisoned"][ConfigurationMedicMod.Language], "MedicModFont30", ScrW() - 240, ScrH() - 140 - 50 * nbStat, Color( 153, 201, 158, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0, 255 ) )
        nbStat = nbStat + 1
    end
    if LocalPlayer():GetHeartAttack() then
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( hattackIcon )
        surface.DrawTexturedRect( ScrW() - 300, ScrH()  - 150 - 50 * nbStat, 50, 50 )

        draw.SimpleTextOutlined( ConfigurationMedicMod.Sentences["Heart Attack"][ConfigurationMedicMod.Language], "MedicModFont30", ScrW() - 240, ScrH() - 140 - 50 * nbStat , Color( 255, 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0, 255 ) )
        nbStat = nbStat + 1
    end
    if LocalPlayer():IsMorphine() then
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( morphIcon )
        surface.DrawTexturedRect( ScrW() - 300, ScrH()  - 150 - 50 * nbStat, 50, 50 )

        draw.SimpleTextOutlined( ConfigurationMedicMod.Sentences["Morphine"][ConfigurationMedicMod.Language], "MedicModFont30", ScrW() - 240, ScrH() - 140 - 50 * nbStat, Color( 255, 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0, 255 ) )
        nbStat = nbStat + 1
    end
    if LocalPlayer():IsFractured() then
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( breakIcon )
        surface.DrawTexturedRect( ScrW() - 300, ScrH()  - 150 - 50 * nbStat, 50, 50 )

        draw.SimpleTextOutlined( ConfigurationMedicMod.Sentences["Fracture"][ConfigurationMedicMod.Language], "MedicModFont30", ScrW() - 240, ScrH() - 140 - 50 * nbStat, Color( 255, 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0, 255 ) )
        nbStat = nbStat + 1
    end

end)
