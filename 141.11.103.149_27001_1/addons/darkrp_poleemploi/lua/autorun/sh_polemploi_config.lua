-- oink.industries
-- lua source: addons/darkrp_poleemploi/lua/autorun/sh_polemploi_config.lua
-- ============================================================
--  POLE EMPLOI - CONFIGURATION (DarkRP)
-- ============================================================
if SERVER then AddCSLuaFile() end

PolEmploi = PolEmploi or {}
MsgC(Color(0, 200, 255), "[Pôle Emploi] Config chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

PolEmploi.Types = {
    police = {
        Title      = "Devenir Sheriff",
        Model      = "models/eliot/lssd/male/male_03.mdl",
        Categories = { ["Police"] = true, ["ACU"] = true },
        Commands   = {
            ["policier"] = true,
            ["acu"] = true,
        },
    },
    medecin = {
        Title      = "Devenir Médecin",
        Model      = "models/player/bbxid/medic/ac_medic_07.mdl",
        Categories = { ["Médecin"] = true, ["Medecin"] = true },
        Commands   = {
            ["medecin"] = true,
        },
    },
    general = {
        Title = "Trouver un emploi",
        Model = "models/player/suits/group3/male_09_open_tie.mdl",
        Rest  = true, -- tout le reste (Civil, Illégal, ...)
    },
}

-- Metiers qui n'apparaissent dans AUCUN PNJ (ex : citoyen par defaut)
PolEmploi.Blacklist = {
    -- ["citizen"] = true,
}

PolEmploi.UseDistance = 200
PolEmploi.AdminGroups = { ["superadmin"] = true }

function PolEmploi.JobMatches(typeKey, job)
    local t = PolEmploi.Types[typeKey]
    if not t or not job then return false end
    if PolEmploi.Blacklist[job.command] then return false end

    local function explicit(tt)
        return (tt.Commands and tt.Commands[job.command])
            or (tt.Categories and tt.Categories[job.category])
    end

    if t.Rest then
        for k, other in pairs(PolEmploi.Types) do
            if not other.Rest and explicit(other) then return false end
        end
        return true
    end
    return explicit(t) and true or false
end
