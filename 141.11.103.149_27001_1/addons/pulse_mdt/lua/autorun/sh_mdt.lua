-- oink.industries
-- lua source: addons/pulse_mdt/lua/autorun/sh_mdt.lua
--[[---------------------------------------------------------
    PULSE RP - Tablette MDT (Mobile Data Terminal)
    Fichier partagé : CONFIG + fonctions communes
-----------------------------------------------------------]]

MDT = MDT or {}

MDT.Config = {
    -- Jobs DarkRP autorisés à utiliser la tablette (noms des variables TEAM_*)
    PoliceTeams = { "TEAM_POLICIER", "TEAM_ACU" },

    -- Jobs "chef" (peuvent supprimer / modifier tous les dossiers, clôturer tous les appels)
    -- Adapte avec le vrai nom de ton job chef de police (ex : "TEAM_CHEF")
    ChiefTeams = { "TEAM_CHEF" },

    -- true  = tous les policiers voient la position des collègues
    -- false = seuls les chefs (et superadmins) voient les positions
    PositionsForEveryone = true,

    -- Identité visuelle de la tablette (logo Sheriff dessiné par le code)
    -- Logo = "materials/pulse/sheriff.png" pour utiliser ton propre logo (sinon l'étoile est dessinée automatiquement)
    Branding = {
        agency = "SHERIFF'S DEPARTMENT",
        county = "PULSE COUNTY",
        motto  = "TO PROTECT AND TO SERVE",
        system = "MOBILE DATA TERMINAL",
        Logo   = nil,
    },

    BadgeStart = 1000,         -- le 1er agent reçoit le badge 1001, puis 1002... (unique, définitif, lié au SteamID)

    -- Mandats de perquisition (page "Mandats perquisition")
    Warrant = {
        Range      = 200,        -- distance max pour viser la porte (unités Source, ~3,8 m)
        MinReason  = 5,          -- longueur minimale du motif
        Cooldown   = 10,         -- secondes entre deux mandats d'un même agent
        AllowManual = true,      -- permet de choisir le joueur dans une liste (sans viser de porte)
        MaxHistory = 500,        -- nombre de mandats conservés
        -- Commande exécutée : /wanted <cible> <motif>
        -- "steamid" = cible identifiée par SteamID (fiable même avec un nom RP "Prénom Nom")
        -- "nick"    = cible identifiée par le nom RP complet (ne marche que si ton /wanted accepte les espaces)
        TargetMode = "steamid",
    },

    CallCooldown = 5,          -- secondes entre deux appels d'un même policier
    CallLifetime = 30 * 60,    -- un appel non clôturé disparaît après 30 min
    MaxRecordsSent = 150,      -- nombre max de dossiers envoyés par recherche

    -- Fond de carte : 2 modes
    -- 1) AUTO (par défaut) : la tablette photographie ta map vue du dessus (rp_southside_day)
    --    directement dans le jeu, alignée sur les coordonnées du monde = position EXACTE.
    -- 2) IMAGE FIXE : mets ton propre PNG dans "Map" (ça désactive l'auto)
    AutoMap = {
        Enabled = true,
        Grid = 640,              -- finesse de l'analyse (512 / 640 / 768). Plus haut = plus précis mais plus long
        RTRes = 2048,            -- résolution de l'image (1024 / 2048 / 4096)
        ScanHeight = 1500,       -- les tirs partent à cette hauteur AU-DESSUS de toi (doit rester SOUS le plafond de ciel)
        ScanDepth = 5000,        -- profondeur des tirs
        ScanZ = nil,             -- OU hauteur Z absolue de départ (même carte pour tout le monde, recommandé)
        BuildingHeight = 200,    -- un relief plus haut que ça au-dessus de la rue = bâtiment
        MinBuildingCells = 10,   -- ignore les petits objets (arbres, poteaux...)
        Bounds = nil,            -- OU limites fixes : { mins = Vector(-9000,-9000,0), maxs = Vector(9000,9000,0) }
        StreetRange = 2500,      -- distance max d'un repère de rue pour nommer un lieu

        -- mots-clés cherchés dans le nom des textures (minuscules). Tu peux aussi apprendre au jeu :
        -- onglet Carte > clique sur une zone > "Calibrer" > "C'est une route".
        RoadPatterns     = { "road", "asphalt", "street", "highway", "tarmac", "bitume", "route", "parking" },
        SidewalkPatterns = { "sidewalk", "trottoir", "pavement", "curb", "bordure", "paving", "dalle", "cobble" },
        GrassPatterns    = { "grass", "gras", "herbe", "lawn", "pelouse", "dirt", "sand", "mud", "terre", "field" },
        WaterPatterns    = { "water", "eau", "ocean", "river", "lake" },
    },
    -- Map = {
    --     material = "materials/pulse/mdt_map.png",
    --     mins = Vector(-8000, -8000, 0),
    --     maxs = Vector( 8000,  8000, 0),
    -- },
    Map = nil,

    -- Unités de patrouille. maxPartners > 0 = on peut choisir des collègues dans la patrouille
    Units = {
        { id = "LINCOLN", name = "Lincoln", desc = "Patrouille solo",  color = Color(80, 140, 255), maxPartners = 0 },
        { id = "ADAM",    name = "Adam",    desc = "Patrouille",       color = Color(60, 190, 120), maxPartners = 3 },
        { id = "TANGO",   name = "Tango",   desc = "Patrouille",       color = Color(240, 170, 50), maxPartners = 3 },
        { id = "XRAY",    name = "Xray",    desc = "Patrouille",       color = Color(170, 100, 255), maxPartners = 3 },
        { id = "BRAVO",   name = "Bravo",   desc = "Bateau",           color = Color(40, 200, 220), maxPartners = 0 },
        { id = "ACU",     name = "ACU",     desc = "Banalisé",         color = Color(150, 150, 165), maxPartners = 0, teams = { "TEAM_ACU" } },
    },

    Statuses = {
        { id = "service", name = "En service", color = Color(60, 200, 110) },
        { id = "pause",   name = "En pause",   color = Color(240, 180, 50) },
        { id = "occupe",  name = "Occupé",     color = Color(235, 80, 70) },
    },

    -- Champs de la signature OBLIGATOIRES pour valider / publier un dossier
    SignatureRequired = {
        { "prenom",    "Prénom" },
        { "nom",       "Nom" },
        { "matricule", "Matricule / Badge" },
    },

    RecordTypes = {
        { id = "plainte", name = "Plainte",           plural = "Plaintes", color = Color(240, 170, 50),  statuses = { "En cours", "Classée", "Transmise" }, done = { "Classée", "Transmise" } },
        { id = "rapport", name = "Rapport",           plural = "Rapports", color = Color(52, 120, 246),  statuses = { "Brouillon", "Finalisé" }, done = { "Finalisé" } },
        { id = "casier",  name = "Casier judiciaire", plural = "Casiers",  color = Color(235, 80, 70),   statuses = { "Actif", "Purgé" } },
    },
}

MDT.UnitByID, MDT.StatusByID, MDT.TypeByID = {}, {}, {}
for _, u in ipairs(MDT.Config.Units) do MDT.UnitByID[u.id] = u end
for _, s in ipairs(MDT.Config.Statuses) do MDT.StatusByID[s.id] = s end
for _, t in ipairs(MDT.Config.RecordTypes) do MDT.TypeByID[t.id] = t end

local function InList(ply, list)
    local t = ply:Team()
    for _, name in ipairs(list) do
        local v = _G[name]
        if v ~= nil and v == t then return true end
    end
    return false
end

function MDT.IsChiefJob(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return InList(ply, MDT.Config.ChiefTeams)
end

function MDT.IsChief(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return InList(ply, MDT.Config.ChiefTeams) or ply:IsSuperAdmin()
end

-- Unité réservée à certains jobs (champ "teams" dans Units) : ex. ACU -> TEAM_ACU uniquement
function MDT.CanUseUnit(ply, def)
    if not IsValid(ply) or not def then return false end
    if not def.teams then return true end
    return InList(ply, def.teams)
end

function MDT.IsCop(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return InList(ply, MDT.Config.PoliceTeams) or InList(ply, MDT.Config.ChiefTeams)
end

-- Grade AUTOMATIQUE : lu depuis l'addon police_progression (variable réseau PPRank)
-- Retourne "" si l'addon n'est pas chargé ou si le joueur n'est pas policier.
function MDT.GetRank(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return "" end
    if PPROG and PPROG.Ranks and PPROG.GetRankIndex then
        local r = PPROG.Ranks[PPROG.GetRankIndex(ply)]
        if r then return r.name end
    end
    return ""
end

-- Numéro de badge AUTOMATIQUE et UNIQUE par personne (attribué par le serveur, jamais réutilisé)
function MDT.GetBadge(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return "" end
    return ply:GetNWString("MDT_Badge", "")
end

function MDT.SID(ply)
    return ply:SteamID64() or ("bot" .. ply:EntIndex())
end

-- Retourne la liste des libellés manquants dans une signature (vide = signature valide)
function MDT.SigMissing(sig)
    local miss = {}
    for _, f in ipairs(MDT.Config.SignatureRequired) do
        local v = istable(sig) and sig[f[1]] or ""
        if string.Trim(tostring(v or "")) == "" then miss[#miss + 1] = f[2] end
    end
    return miss
end

