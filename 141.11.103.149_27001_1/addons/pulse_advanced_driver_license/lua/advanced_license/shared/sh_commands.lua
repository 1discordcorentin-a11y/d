-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/shared/sh_commands.lua
--[[-------------------------------------------------------------------------
    Déclaration des commandes chat (partagé, requis par DarkRP)
    La logique serveur est dans server/sv_commands.lua
---------------------------------------------------------------------------]]

local C = PulseDL.Config

PulseDL.CommandDefs = {
    { key = "School",    desc = "Ouvrir le menu de l'auto-école." },
    { key = "MyLicense", desc = "Afficher votre carte de permis." },
    { key = "Exam",      desc = "Accéder à vos examens de permis." },
    { key = "Check",     desc = "Police : vérifier les permis du joueur visé ou le plus proche." },
    { key = "Admin",     desc = "Ouvrir le panel d'administration des permis." },
    { key = "Show",      desc = "Présenter votre carte de permis au joueur visé." },
    { key = "Police",    desc = "Police : ouvrir le menu de contrôle des permis." },
}

-- "/permis" -> "permis"
function PulseDL.CommandName(key)
    local raw = C.Commands[key]
    if not isstring(raw) or raw == "" then return nil end
    raw = string.Trim(raw)
    raw = string.gsub(raw, "^[/!]", "")
    return string.lower(raw)
end

function PulseDL.DeclareDarkRPCommands()
    if not (DarkRP and DarkRP.declareChatCommand) then return false end
    if PulseDL.CommandsDeclared then return true end
    for _, def in ipairs(PulseDL.CommandDefs) do
        local name = PulseDL.CommandName(def.key)
        if name then
            DarkRP.declareChatCommand({
                command = name,
                description = def.desc,
                delay = 1.5,
            })
        end
    end
    PulseDL.CommandsDeclared = true
    return true
end

hook.Add("PostGamemodeLoaded", "PulseDL_DeclareCommands", function()
    PulseDL.DeclareDarkRPCommands()
end)

-- Rechargement à chaud
if GAMEMODE then PulseDL.DeclareDarkRPCommands() end

