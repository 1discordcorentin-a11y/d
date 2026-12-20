-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/autorun/sh_pulse_driverlicense.lua
--[[-------------------------------------------------------------------------
    Pulse RP - Advanced Driver License
    Loader principal : charge les fichiers partagés, serveur et client
    dans un ordre déterministe.
---------------------------------------------------------------------------]]

PulseDL = PulseDL or {}
PulseDL.Version = "1.0.0"
PulseDL.Root = "advanced_license/"

local SHARED = {
    "shared/sh_config.lua",
    "shared/sh_util.lua",
    "shared/sh_net.lua",
    "shared/sh_commands.lua",
}

local SERVER_FILES = {
    -- Les questions par défaut restent côté serveur : les bonnes réponses
    -- ne sont jamais envoyées aux clients.
    "server/sv_default_questions.lua",
    "server/sv_database.lua",
    "server/sv_core.lua",
    "server/sv_licenses.lua",
    "server/sv_theory.lua",
    "server/sv_practical.lua",
    "server/sv_police.lua",
    "server/sv_admin.lua",
    "server/sv_card.lua",
    "server/sv_commands.lua",
}

local CLIENT_FILES = {
    "client/cl_theme.lua",
    "client/cl_widgets.lua",
    "client/cl_core.lua",
    "client/cl_notify.lua",
    "client/cl_card.lua",
    "client/cl_school.lua",
    "client/cl_theory.lua",
    "client/cl_practical.lua",
    "client/cl_police.lua",
    "client/cl_admin.lua",
    "client/cl_admin_tabs.lua",
}

local function Log(msg)
    MsgC(Color(80, 160, 255), "[Pulse RP - Permis] ", Color(230, 230, 230), msg .. "\n")
end
PulseDL.Log = Log

local function Load(path, realm)
    local full = PulseDL.Root .. path
    if realm == "sh" then
        if SERVER then AddCSLuaFile(full) end
        include(full)
    elseif realm == "sv" then
        if SERVER then include(full) end
    elseif realm == "cl" then
        if SERVER then
            AddCSLuaFile(full)
        else
            include(full)
        end
    end
end

for _, f in ipairs(SHARED) do Load(f, "sh") end
for _, f in ipairs(SERVER_FILES) do Load(f, "sv") end
for _, f in ipairs(CLIENT_FILES) do Load(f, "cl") end

-- Ressources (icônes, fond de carte) envoyées aux clients
if SERVER then
    local files = file.Find("materials/pulse_license/*.png", "GAME")
    for _, f in ipairs(files or {}) do
        resource.AddSingleFile("materials/pulse_license/" .. f)
    end
    local icons = file.Find("materials/pulse_license/icons/*.png", "GAME")
    for _, f in ipairs(icons or {}) do
        resource.AddSingleFile("materials/pulse_license/icons/" .. f)
    end
    if PulseDL.Config and PulseDL.Config.WorkshopID and PulseDL.Config.WorkshopID ~= "" then
        resource.AddWorkshop(PulseDL.Config.WorkshopID)
    end
end

Log("Version " .. PulseDL.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ").")

