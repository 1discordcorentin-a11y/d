-- oink.industries
-- lua source: addons/pulse_policeprogression/lua/pprog/sh_config.lua
--[[---------------------------------------------------------
    POLICE PROGRESSION - CONFIG
    Tout ce que tu veux modifier est ici.
-----------------------------------------------------------]]

PPROG = PPROG or {}

PPROG.Config = {
    -- Noms des variables de job (celles dans ton jobs.lua) qui comptent comme "police"
    Jobs = { "TEAM_POLICIER","TEAM_ACU" },

    -- Secondes sans bouger avant que le joueur soit AFK (progression bloquee)
    AFKTime = 180,

    -- Barre de progression : false = visible par tous les policiers, true = superadmin uniquement
    BarOnlyForSuperAdmin = false,

    -- Grade maximum atteignable AUTOMATIQUEMENT avec le temps de jeu.
    -- Les grades au-dessus ne se donnent que via le menu (!policerank).
    AutoPromoteUntil = "LIEUTENANT",

    -- Grades qui ne montent JAMAIS automatiquement, meme avec assez d'heures.
    -- Une fois le temps du grade fait, le joueur doit aller sur le Discord Police
    -- et le passage au grade au-dessus se fait a la main (!policerank).
    ManualFromRanks = { "ROOKIE" },

    -- Message affiche quand le joueur a termine un de ces grades
    ManualMessage = "Tu as termine le grade %s ! Rends-toi sur le Discord Police du serveur pour passer au grade superieur.",

    -- Qui peut ouvrir le menu de gestion des grades
    CanManage = function(ply) return ply:IsSuperAdmin() end,

    -- Commandes (chat avec ! ou /  +  console)
    MenuCommand = "policerank",
    CardCommand = "carte",

    -- Carte de police
    CardDistance = 250,   -- distance (unites) des joueurs qui voient la carte
    CardDuration = 5,     -- duree d'affichage (secondes)

    -- Sauvegarde auto (secondes)
    SaveInterval = 60,
}

--[[ GRADES : du PLUS BAS au PLUS HAUT (l'ordre compte !)
     hours = heures de jeu EN POLICE (cumulees) necessaires pour avoir ce grade.
     Tu peux mettre des decimales (ex: 0.5 = 30 min).
     Pour les grades au-dessus de AutoPromoteUntil, "hours" sert juste de
     base de temps quand tu donnes le grade manuellement.                    ]]
PPROG.Ranks = {
    { name = "ROOKIE",                hours = 0   },
    { name = "RECRUIT SHERIFF",       hours = 2   },
    { name = "DEPUTY SHERIFF I",      hours = 5   },
    { name = "DEPUTY SHERIFF II",     hours = 10  },
    { name = "DEPUTY SHERIFF III",    hours = 18  },
    { name = "CAPORAL",               hours = 28  },
    { name = "CAPORAL CHEF",          hours = 40  },
    { name = "SERGEANT",              hours = 55  },
    { name = "SERGEANT CHEF",         hours = 75  },
    { name = "LIEUTENANT",            hours = 100 },
    { name = "CAPTAIN",               hours = 130 },
    { name = "ASSISTANT SHERIFF",          hours = 280 },
    { name = "UNDERSHERIFF",       hours = 350 },
    { name = "SHERIFF",   hours = 450 },
}

--[[---------------------------------------------------------
    Fonctions partagees (ne pas toucher)
-----------------------------------------------------------]]

function PPROG.IsPolice(ply)
    if not IsValid(ply) then return false end
    local t = ply:Team()
    for _, name in ipairs(PPROG.Config.Jobs) do
        if _G[name] ~= nil and _G[name] == t then return true end
    end
    return false
end

function PPROG.GetRankIndex(ply)
    return math.Clamp(ply:GetNWInt("PPRank", 1), 1, #PPROG.Ranks)
end

function PPROG.AutoMax()
    for i, r in ipairs(PPROG.Ranks) do
        if r.name == PPROG.Config.AutoPromoteUntil then return i end
    end
    return #PPROG.Ranks
end

-- true si le grade (index) ne peut pas monter tout seul (passage via Discord)
function PPROG.IsManualRank(idx)
    local r = PPROG.Ranks[idx]
    if not r then return false end
    for _, name in ipairs(PPROG.Config.ManualFromRanks or {}) do
        if name == r.name then return true end
    end
    return false
end

function PPROG.FormatTime(sec)
    sec = math.floor(sec or 0)
    return string.format("%dh%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60))
end

