-- oink.industries
-- lua source: addons/pulse_chat/lua/autorun/sh_pulse_chat_lock.lua
--[[---------------------------------------------------------
    PULSE - Verrouillage du chat (DarkRP)
    Personne ne peut parler : seuls les messages qui commencent
    par un préfixe autorisé passent (/me, /report, /911, ///, ...).

    Le contrôle est fait côté client (message d'erreur immédiat)
    ET côté serveur (impossible à contourner avec "say" en console).
-----------------------------------------------------------]]

if SERVER then AddCSLuaFile() end

PULSE_CHATLOCK = PULSE_CHATLOCK or {}
local L = PULSE_CHATLOCK

---------------------------------------------------------
-- CONFIG
---------------------------------------------------------
L.Enabled          = true

-- Un message est autorisé s'il commence par un de ces préfixes,
-- suivi directement d'un caractère (donc "/me" ou "!menu" OK, mais "/ salut" bloqué).
-- "/" = commandes DarkRP, "!" = commandes ULX/SAM, "@" = chat admin (ULX/SAM).
L.AllowedPrefixes  = { "/", "!", "@" }

-- Commandes interdites même si elles commencent par un préfixe autorisé
-- (comparées en minuscules, sur le premier mot du message).
-- "///" reste autorisé : seul "//" exact est bloqué.
L.BlockedCommands  = { "//", "/ooc", "/a", "/advert" }

-- true = les superadmins peuvent parler normalement
L.BypassSuperAdmin = false

L.BlockedMessage   = "Le chat est désactivé : utilise une commande RP (/me, /report, /911...) ou un message @. // /ooc et /advert sont interdits."

---------------------------------------------------------
-- TEST PARTAGÉ
---------------------------------------------------------
function L.IsAllowed(text, ply)
    if not L.Enabled then return true end
    if L.BypassSuperAdmin and IsValid(ply) and ply:IsSuperAdmin() then return true end

    text = string.Trim(tostring(text or ""))
    if text == "" then return true end

    -- commandes interdites (// /ooc /a /advert)
    local firstWord = string.lower(string.match(text, "^(%S+)") or "")
    for _, cmd in ipairs(L.BlockedCommands) do
        if firstWord == cmd then return false end
    end

    for _, prefix in ipairs(L.AllowedPrefixes) do
        if string.sub(text, 1, #prefix) == prefix then
            local nextChar = string.sub(text, #prefix + 1, #prefix + 1)
            if nextChar ~= "" and not string.find(nextChar, "%s") then
                return true
            end
        end
    end

    return false
end

---------------------------------------------------------
-- SERVEUR : blocage réel
---------------------------------------------------------
if SERVER then
    hook.Add("PlayerSay", "PULSE_ChatLock", function(ply, text)
        if L.IsAllowed(text, ply) then return end -- on laisse DarkRP gérer la commande

        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 1, 5, L.BlockedMessage)
        else
            ply:ChatPrint(L.BlockedMessage)
        end

        return "" -- message supprimé
    end)
end

