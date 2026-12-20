-- oink.industries
-- lua source: addons/pulse_anonyme/lua/autorun/client/cl_newg_anonyme.lua
--[[---------------------------------------------------------
    PULSE - Anonymat (version légère)
-----------------------------------------------------------]]


---------------------------------------------------------
-- CLIENT
---------------------------------------------------------

-- Hooks PostPlayerDraw a NE PAS supprimer (on compare le debut du nom du hook)
local PreservedPostPlayerDraw = {
    "SH_ACC", -- sh_accessory_system (affichage des accessoires)
}

-- Cache nom / métier / vie / healing au-dessus des têtes (une seule fois, sans boucle)
local function KillOverhead()
    if GAMEMODE then
        GAMEMODE.PostPlayerDraw  = function() end
        GAMEMODE.DrawPlayerInfo  = function() end
        GAMEMODE.HUDDrawTargetID = function() return false end
    end

    for name in pairs(hook.GetTable()["PostPlayerDraw"] or {}) do
        -- On garde les hooks des addons qui n'affichent PAS d'infos au-dessus de la tete
        -- (ex: accessoires). Ajoutez un prefixe dans PreservedPostPlayerDraw pour en garder d'autres.
        local keep = false
        if isstring(name) then
            for _, prefix in ipairs(PreservedPostPlayerDraw) do
                if string.StartWith(name, prefix) then keep = true break end
            end
        end

        if not keep then
            hook.Remove("PostPlayerDraw", name)
        end
    end
end

hook.Add("HUDDrawTargetID", "NEWG_HideTargetID", function() return false end)

hook.Add("InitPostEntity", "NEWG_NoOverhead", function()
    KillOverhead()
    timer.Simple(5, KillOverhead) -- au cas où un addon se charge en retard
end)

-- Panneau vocal anonyme (bas droite)
surface.CreateFont("NEWG_Voice", { font = "Roboto", size = 18, weight = 500, extended = true })

-- Nom affiché dans le panneau vocal : nom du contact (addon Téléphone) ou "Inconnu(e)"
local function NEWG_VoiceLabel(ply)
    local label = "Inconnu(e)"
    if PulsePhone and PulsePhone.GetDisplayName then
        label = PulsePhone.GetDisplayName(ply) or label
    end

    surface.SetFont("NEWG_Voice")
    local maxw = 185
    if surface.GetTextSize(label) > maxw then
        while #label > 1 and surface.GetTextSize(label .. "…") > maxw do
            label = string.sub(label, 1, (utf8.offset(label, -1) or 2) - 1)
        end
        label = label .. "…"
    end
    return label
end

local Speakers = {}

hook.Add("PlayerStartVoice", "NEWG_Voice_Start", function(ply)
    if IsValid(ply) then Speakers[ply] = true end
    return true -- cache le panneau jaune de base
end)

hook.Add("PlayerEndVoice", "NEWG_Voice_End", function(ply)
    Speakers[ply] = nil
    return true
end)

hook.Add("HUDPaint", "NEWG_Voice_Paint", function()
    if next(Speakers) == nil then return end

    local x, y = ScrW() - 270, ScrH() - 140
    local bh, gap = 44, 6

    for ply in pairs(Speakers) do
        if not IsValid(ply) then
            Speakers[ply] = nil
        else
            local vol = math.Clamp(ply:VoiceVolume() or 0, 0, 1)

            draw.RoundedBox(6, x, y, 250, bh, Color(14, 14, 16, 225))
            draw.RoundedBox(4, x + 4, y + 4, bh - 8, bh - 8, Color(0, 0, 0, 255))
            draw.SimpleText(NEWG_VoiceLabel(ply), "NEWG_Voice", x + bh + 6, y + bh / 2, Color(235, 235, 240), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.RoundedBox(2, x + 242, y + 6 + (bh - 12) * (1 - vol), 3, math.max(2, (bh - 12) * vol), Color(120, 130, 150))

            y = y - (bh + gap)
        end
    end
end)




























-- Mini indicateur vocal au-dessus de la tête (3 petites barres)
hook.Add("HUDPaint", "NEWG_Voice_Overhead", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    for ply in pairs(Speakers) do
        if IsValid(ply) and ply ~= lp and ply:Alive() then
            local pos = ply:GetPos() + Vector(0, 0, ply:OBBMaxs().z + 8)

            if lp:GetPos():DistToSqr(pos) < 800 * 800 then
                local s = pos:ToScreen()

                if s.visible then
                    local vol = math.Clamp(ply:VoiceVolume() or 0, 0, 1)
                    local w, gap = 2, 2
                    local x = math.floor(s.x - (w * 3 + gap * 2) / 2)
                    local y = math.floor(s.y)

                    surface.SetDrawColor(255, 255, 255, 200)

                    for i = 0, 2 do
                        -- hauteur entre 2 et ~8 px selon le volume, légèrement différente par barre
                        local h = 2 + math.floor(vol * (4 + i * 2))
                        surface.DrawRect(x + i * (w + gap), y - h, w, h)
                    end
                end
            end
        end
    end
end)
