-- oink.industries
-- lua source: addons/pulse_policeradio/lua/autorun/cl_radiopolice.lua
--[[
    RADIO POLICE - sans item
    Emplacement : garrysmod/addons/police_radio/lua/autorun/police_radio.lua

    G = couper / remettre le son de la radio (ce que TU entends)
    P = te muter / démuter sur la radio (ce que les AUTRES entendent de toi)
]]

PoliceRadio = PoliceRadio or {}

-- ===================== CONFIG =====================
PoliceRadio.KeyToggle = KEY_G   -- couper / remettre la radio
PoliceRadio.KeyMute   = KEY_P   -- se muter / démuter

-- Bips de début / fin de transmission
PoliceRadio.SndOn  = "npc/metropolice/vo/on1.wav"
PoliceRadio.SndOff = "npc/metropolice/vo/off1.wav"

-- Petits grésillements pendant qu'on parle
PoliceRadio.CrackleEnabled = true
PoliceRadio.CrackleVolume  = 0.2   -- 0 à 1
PoliceRadio.CrackleSounds  = {
    "npc/metropolice/vo/off2.wav",
    "npc/metropolice/vo/off3.wav",
    "npc/metropolice/vo/off4.wav",
}
-- ==================================================

function PoliceRadio.IsPolice(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if TEAM_POLICIER and ply:Team() == TEAM_POLICIER then return true end
    if TEAM_ACU and ply:Team() == TEAM_ACU then return true end
    return false
end

------------------------------------------------------------------
-- SERVEUR
------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("PoliceRadio_Toggle")
    util.AddNetworkString("PoliceRadio_Mute")

    local function MakeReceiver(nwvar)
        return function(_, ply)
            if not PoliceRadio.IsPolice(ply) then return end
            if (ply.PR_NextUse or 0) > CurTime() then return end
            ply.PR_NextUse = CurTime() + 0.3
            ply:SetNWBool(nwvar, not ply:GetNWBool(nwvar, false))
        end
    end

    net.Receive("PoliceRadio_Toggle", MakeReceiver("PoliceRadioOff"))
    net.Receive("PoliceRadio_Mute",   MakeReceiver("PoliceRadioMuted"))

    hook.Add("PlayerCanHearPlayersVoice", "PoliceRadio_Voice", function(listener, talker)
        if listener == talker then return end
        if not PoliceRadio.IsPolice(listener) or not PoliceRadio.IsPolice(talker) then return end
        if listener:GetNWBool("PoliceRadioOff", false) then return end
        if talker:GetNWBool("PoliceRadioMuted", false) then return end
        return true, false
    end)

    hook.Add("OnPlayerChangedTeam", "PoliceRadio_Reset", function(ply)
        ply:SetNWBool("PoliceRadioOff", false)
        ply:SetNWBool("PoliceRadioMuted", false)
    end)
end

------------------------------------------------------------------
-- CLIENT
------------------------------------------------------------------
if CLIENT then
    local talking = {}

    local function LP() return LocalPlayer() end

    local function RadioActive(talker)
        local lp = LP()
        if not PoliceRadio.IsPolice(lp) or not PoliceRadio.IsPolice(talker) then return false end
        if lp:GetNWBool("PoliceRadioOff", false) then return false end
        if talker:GetNWBool("PoliceRadioMuted", false) then return false end
        return true
    end

    local function Send(name)
        net.Start(name)
        net.SendToServer()
    end

    -- Touches G et P (aucun son à l'appui)
    hook.Add("PlayerButtonDown", "PoliceRadio_Keys", function(ply, key)
        if not IsFirstTimePredicted() then return end
        local lp = LP()
        if ply ~= lp or not PoliceRadio.IsPolice(lp) then return end
        if gui.IsGameUIVisible() or lp:IsTyping() or vgui.GetKeyboardFocus() then return end

        if key == PoliceRadio.KeyToggle then
            Send("PoliceRadio_Toggle")
        elseif key == PoliceRadio.KeyMute then
            Send("PoliceRadio_Mute")
        end
    end)

    -- Grésillements pendant qu'un policier parle
    local function CrackleLoop(ply)
        if not talking[ply] or not IsValid(ply) then return end
        if PoliceRadio.CrackleEnabled and #PoliceRadio.CrackleSounds > 0 then
            LP():EmitSound(table.Random(PoliceRadio.CrackleSounds), 60, math.random(95, 110), PoliceRadio.CrackleVolume, CHAN_STATIC)
        end
        timer.Simple(math.Rand(0.5, 1.1), function() CrackleLoop(ply) end)
    end

    hook.Add("PlayerStartVoice", "PoliceRadio_Start", function(ply)
        if RadioActive(ply) then
            talking[ply] = true
            surface.PlaySound(PoliceRadio.SndOn)
            timer.Simple(math.Rand(0.3, 0.6), function() CrackleLoop(ply) end)
        end
    end)

    hook.Add("PlayerEndVoice", "PoliceRadio_End", function(ply)
        if talking[ply] then
            talking[ply] = nil
            surface.PlaySound(PoliceRadio.SndOff)
        end
    end)

    -- Petit onglet HUD en haut à gauche
    local colBG   = Color(15, 15, 20, 220)
    local colHead = Color(30, 80, 200, 255)
    local colOn   = Color(60, 220, 90)
    local colOff  = Color(230, 60, 60)
    local colTxt  = Color(235, 235, 235)

    hook.Add("HUDPaint", "PoliceRadio_HUD", function()
        local lp = LP()
        if not PoliceRadio.IsPolice(lp) then return end

        local off   = lp:GetNWBool("PoliceRadioOff", false)
        local muted = lp:GetNWBool("PoliceRadioMuted", false)

        local names = {}
        for ply in pairs(talking) do
            if IsValid(ply) then names[#names + 1] = ply:Nick() else talking[ply] = nil end
        end

        local x, y, w = 5, 5, 140
        local h = 18 + 28 + 6 + #names * 13

        draw.RoundedBox(4, x, y, w, h, colBG)
        draw.RoundedBoxEx(4, x, y, w, 16, colHead, true, true, false, false)
        draw.SimpleText("RADIO POLICE", "DermaDefaultBold", x + w / 2, y + 8, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText("Radio [" .. input.GetKeyName(PoliceRadio.KeyToggle) .. "]", "DermaDefault", x + 5, y + 20, colTxt)
        draw.SimpleText(off and "COUPEE" or "ACTIVE", "DermaDefaultBold", x + w - 5, y + 20, off and colOff or colOn, TEXT_ALIGN_RIGHT)

        draw.SimpleText("Micro [" .. input.GetKeyName(PoliceRadio.KeyMute) .. "]", "DermaDefault", x + 5, y + 33, colTxt)
        draw.SimpleText(muted and "MUTE" or "OUVERT", "DermaDefaultBold", x + w - 5, y + 33, muted and colOff or colOn, TEXT_ALIGN_RIGHT)

        for i, name in ipairs(names) do
            draw.SimpleText("> " .. name, "DermaDefault", x + 5, y + 36 + i * 13, colOn)
        end
    end)
end
