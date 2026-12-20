-- oink.industries
-- lua source: addons/pulse_balle_son_effet/lua/autorun/pulse_suppression.lua
--[[---------------------------------------------------------
    PULSE SUPPRESSION
    Effet quand des balles te frôlent ou te touchent :
      - secousse de caméra gauche / droite
      - flou de mouvement + flou radial (zoom) comme sur la capture
      - son étouffé pendant quelques secondes
      - petit sifflement de balle (optionnel)

    Installation : garrysmod/addons/pulse_suppression/lua/autorun/pulse_suppression.lua
-----------------------------------------------------------]]

PulseSupp = PulseSupp or {}

-- =========================================================
--  CONFIG
-- =========================================================
PulseSupp.Config = {
    GrazeRadius   = 150,    -- distance max (unités) pour qu'une balle "frôle" (~3 m)
    MinDistance   = 40,     -- ignore les balles tirées quasi sur toi
    Cooldown      = 0.20,   -- anti-spam par joueur (fusil à pompe / rafales)

    GrazeDuration = 1.6,    -- durée visuelle d'un frôlement (s)
    HitDuration   = 3.0,    -- durée visuelle quand tu es touché (s)

    GrazeMuffle   = 2.0,    -- durée du son étouffé (frôlement)
    HitMuffle     = 4.5,    -- durée du son étouffé (touché)
    DSPPreset     = 34,     -- preset DSP source (34 = étouffé). Teste 31 / 35 / 36 / 37 si tu veux un autre rendu

    WhizSound     = true,   -- sifflement de balle (nécessite le contenu CS:S pour les sons)
}

-- =========================================================
--  SERVEUR
-- =========================================================
if SERVER then
    util.AddNetworkString("PulseSupp_Effect")

    local cvEnabled = CreateConVar("pulse_suppression_enabled", "1", FCVAR_ARCHIVE + FCVAR_NOTIFY,
        "Active l'effet de balles frôlées/touchées (serveur)")

    local function SendEffect(ply, strength, side, isHit)
        local cfg = PulseSupp.Config
        local now = CurTime()
        if (ply.PulseSuppNext or 0) > now and not isHit then return end
        ply.PulseSuppNext = now + cfg.Cooldown

        net.Start("PulseSupp_Effect")
            net.WriteFloat(strength)   -- 0..1
            net.WriteFloat(side)       -- -1 (gauche) .. 1 (droite)
            net.WriteBool(isHit)
        net.Send(ply)
    end

    -- Balle tirée : on regarde qui passe près de la trajectoire
    hook.Add("EntityFireBullets", "PulseSupp_Graze", function(attacker, data)
        if not cvEnabled:GetBool() then return end
        if not data or not data.Src or not data.Dir then return end

        local cfg  = PulseSupp.Config
        local src  = data.Src
        local dir  = data.Dir:GetNormalized()
        local maxD = data.Distance or 56756
        if maxD <= 0 then maxD = 56756 end

        for _, ply in ipairs(player.GetAll()) do
            if ply == attacker or not ply:Alive() then continue end

            local center = ply:WorldSpaceCenter()
            local along  = (center - src):Dot(dir)

            if along > cfg.MinDistance and along < maxD then
                local closest = src + dir * along
                local dist    = center:Distance(closest)

                if dist < cfg.GrazeRadius then
                    -- un mur entre le tireur et le point de passage ? alors pas d'effet
                    local tr = util.TraceLine({
                        start  = src,
                        endpos = closest,
                        mask   = MASK_SOLID_BRUSHONLY,
                    })

                    if not tr.Hit then
                        local strength = 1 - (dist / cfg.GrazeRadius)
                        strength = math.Clamp(0.35 + strength * 0.65, 0, 1)

                        -- la balle passe à gauche ou à droite de toi ?
                        local side = (closest - center):Dot(ply:GetRight())
                        side = math.Clamp(side / 40, -1, 1)

                        SendEffect(ply, strength, side, false)
                    end
                end
            end
        end
    end)

    -- Balle qui te touche vraiment
    hook.Add("EntityTakeDamage", "PulseSupp_Hit", function(target, dmg)
        if not cvEnabled:GetBool() then return end
        if not IsValid(target) or not target:IsPlayer() then return end
        if not dmg:IsBulletDamage() then return end

        SendEffect(target, 1, (math.random() > 0.5) and 1 or -1, true)
    end)
end

-- =========================================================
--  CLIENT
-- =========================================================
if CLIENT then
    local cvCl = CreateClientConVar("pulse_suppression_cl", "1", true, false,
        "Active/désactive l'effet visuel et sonore de balles frôlées (client)")

    local state = { start = 0, dur = 0, str = 0 }
    local muffleUntil = 0
    local dspActive   = false

    -- matériau qui lit l'écran (pour le flou radial)
    local zoomMat = CreateMaterial("PulseSupp_ZoomBlur", "UnlitGeneric", {
        ["$basetexture"]  = "_rt_FullFrameFB",
        ["$translucent"]  = 1,
        ["$vertexalpha"]  = 1,
        ["$vertexcolor"]  = 1,
        ["$ignorez"]      = 1,
    })

    -- intensité courante (0..1) avec décroissance douce
    local function Factor()
        if state.dur <= 0 then return 0 end
        local p = (CurTime() - state.start) / state.dur
        if p >= 1 then return 0 end
        return state.str * (1 - p) ^ 2
    end

    -- secousse gauche/droite : plusieurs petits coups alternés qui s'amortissent
    local function DoShake(str, side, isHit)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local dir = (side ~= 0) and (side > 0 and 1 or -1) or (math.random() > 0.5 and 1 or -1)
        local steps = isHit and 5 or 3

        for i = 0, steps - 1 do
            timer.Simple(i * 0.07, function()
                if not IsValid(ply) then return end
                local k = (1 - i / steps) * str
                local s = dir * ((i % 2 == 0) and 1 or -1)
                ply:ViewPunch(Angle(-0.4 * k, 2.2 * k * s, 3.0 * k * s))
            end)
        end

        util.ScreenShake(ply:GetPos(), (isHit and 6 or 3) * str, 18, isHit and 0.8 or 0.45, 0)
    end

    -- son étouffé
    local function DoMuffle(duration)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        muffleUntil = math.max(muffleUntil, CurTime() + duration)
        if not dspActive then
            ply:SetDSP(PulseSupp.Config.DSPPreset, false)
            dspActive = true
        end
    end

    hook.Add("Think", "PulseSupp_MuffleEnd", function()
        if dspActive and CurTime() > muffleUntil then
            local ply = LocalPlayer()
            if IsValid(ply) then ply:SetDSP(0, false) end
            dspActive = false
        end
    end)

    net.Receive("PulseSupp_Effect", function()
        if not cvCl:GetBool() then return end

        local str   = net.ReadFloat()
        local side  = net.ReadFloat()
        local isHit = net.ReadBool()
        local cfg   = PulseSupp.Config

        -- on ne remplace l'effet en cours que s'il est plus fort
        if str >= Factor() then
            state.start = CurTime()
            state.dur   = isHit and cfg.HitDuration or cfg.GrazeDuration
            state.str   = str
        end

        DoShake(str, side, isHit)
        DoMuffle(isHit and cfg.HitMuffle or cfg.GrazeMuffle)

        if cfg.WhizSound and not isHit then
            local file = (side >= 0)
                and ("weapons/fx/nearmiss/bulletLtoR%02d.wav"):format(math.random(3, 14))
                or  ("weapons/fx/nearmiss/bulletRtoL%02d.wav"):format(math.random(3, 14))
            LocalPlayer():EmitSound(file, 70, math.random(95, 108), 0.8)
        end
    end)

    -- rendu : flou de mouvement + flou radial + couleurs ternes
    hook.Add("RenderScreenspaceEffects", "PulseSupp_FX", function()
        if not cvCl:GetBool() then return end

        local f = Factor()
        if f <= 0.01 then return end

        -- couleurs désaturées / un peu sombres
        DrawColorModify({
            ["$pp_colour_addr"]       = 0,
            ["$pp_colour_addg"]       = 0,
            ["$pp_colour_addb"]       = 0,
            ["$pp_colour_brightness"] = -0.05 * f,
            ["$pp_colour_contrast"]   = 1 + 0.12 * f,
            ["$pp_colour_colour"]     = 1 - 0.55 * f,
            ["$pp_colour_mulr"]       = 0,
            ["$pp_colour_mulg"]       = 0,
            ["$pp_colour_mulb"]       = 0,
        })

        -- flou de mouvement
        DrawMotionBlur(0.15, 0.55 * f, 0.012)

        -- flou radial (effet "zoom" comme sur ta photo)
        render.UpdateScreenEffectTexture()
        surface.SetMaterial(zoomMat)

        local w, h = ScrW(), ScrH()
        for i = 1, 7 do
            local s = 1 + i * 0.014 * f
            surface.SetDrawColor(255, 255, 255, 38 * f)
            surface.DrawTexturedRect(w * (1 - s) * 0.5, h * (1 - s) * 0.5, w * s, h * s)
        end
    end)

    -- sécurité : on remet le son normal si on meurt / si l'addon est rechargé
    hook.Add("PlayerDeath", "PulseSupp_ResetOnDeath", function(victim)
        if victim == LocalPlayer() and dspActive then
            LocalPlayer():SetDSP(0, false)
            dspActive = false
            state.dur = 0
        end
    end)

    -- commande de test : pulse_suppression_test [hit]
    concommand.Add("pulse_suppression_test", function(_, _, args)
        local isHit = args[1] == "hit"
        local side  = (math.random() > 0.5) and 1 or -1
        local cfg   = PulseSupp.Config
        state.start = CurTime()
        state.dur   = isHit and cfg.HitDuration or cfg.GrazeDuration
        state.str   = 1
        DoShake(1, side, isHit)
        DoMuffle(isHit and cfg.HitMuffle or cfg.GrazeMuffle)
    end)
end

