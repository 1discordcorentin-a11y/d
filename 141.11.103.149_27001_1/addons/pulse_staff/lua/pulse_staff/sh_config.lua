-- oink.industries
-- lua source: addons/pulse_staff/lua/pulse_staff/sh_config.lua
-- ============================================================
--  PULSE STAFF  |  Configuration
-- ============================================================
PulseStaff = PulseStaff or {}

PulseStaff.Config = {
    ServerName = "PULSE Roleplay",       -- affiché dans le pied des embeds Discord
    Accent     = Color(139, 92, 246),    -- couleur principale de la tablette

    -- Ouverture du menu
    OpenKey        = KEY_F7,   -- ouvre / ferme le menu
    ChatCommands   = { ["!mod"] = true, ["/mod"] = true },
    ReportCommands = { ["!report"] = true, ["/report"] = true, ["///"] = true },

    -- ACCÈS PAR GRADES : mets ici les grades (noms exacts de SAM) qui ont accès au menu staff.
    -- Ajoute/retire des lignes, c'est tout. Rien à toucher dans le menu des permissions SAM.
    AllowedRanks = {
        superadmin = true,
        cofonda    = true,
        directeur  = true,
        respstaff  = true,
        adminsnr   = true,
        admin      = true,
        chefmodo   = true,
        modosnr    = true,
        modo       = true,
        modojnr    = true,
        helper     = true,
    },
    -- (Optionnel) accès individuel par SteamID, quel que soit le grade
    AllowedSteamIDs = {
        -- ["STEAM_0:1:12345678"] = true,
    },

    -- Temps minimum (secondes) à rester en mode admin avant de pouvoir le quitter
    MinStaffTime = 20, -- 20 secondes

    -- Retour en mode joueur :
    --   "job"  = setjob vers ReturnTeam
    --   "tp"   = téléportation vers ReturnPos / ReturnAng
    --   "both" = les deux (job puis TP)
    ReturnMode = "both",
    -- true = en quittant le mode staff, le staff réapparaît là où il l'a activé
    -- (ReturnPos / ReturnAng ne servent plus que de secours si la position est inconnue)
    ReturnToEntryPos = true,
    ReturnTeam = "TEAM_CITIZEN",
    ReturnPos  = Vector(1857.732666, 671.677368, -39.968750),
    ReturnAng  = Angle(-0.678044, 179.557816, 0),

    NearbyRadius    = 1500,  -- rayon (unités) du filtre "joueurs proches" (~28 m)
    HealAmount      = 100,   -- Heal = comme "!sethp <joueur> 100" : uniquement la vie, rien d'autre
    ReportMinLength = 5,     -- taille minimale de la raison d'un report

    -- ========================================================
    --  WEBHOOKS DISCORD  (PAS BESOIN DE BOT)
    --  1) Discord > ton salon > Modifier le salon > Intégrations > Webhooks > Nouveau webhook
    --  2) "Copier l'URL du webhook"
    --  3) Colle-la dans WebhookDefault ci-dessous : TOUT part dans ce salon.
    --  (Les URL par type plus bas sont optionnelles, pour séparer en plusieurs salons.)
    -- ========================================================
    WebhookName      = "PULSE Staff",
    -- Discord/Cloudflare renvoie une erreur 403 aux requêtes sans User-Agent valide : ne pas vider.
    WebhookUserAgent = "DiscordBot (https://pulse-roleplay.fr, 1.0)",
    -- Si ton hébergeur ne peut pas joindre discord.com, mets un proxy ici, ex. "webhook.lewisakura.moe"
    WebhookProxyHost = "",
    WebhookDefault   = "https://discord.com/api/webhooks/1569893344530931742/1WjJdzAxzdy7UgDYKGaklvBVuIRsUIon941mbLnWaYJWxakPtmo538FU9dDUtOGP6d1V",   -- <- colle ici ton webhook "tout-en-un"
    Webhooks = {
        ReportCreate = "https://discord.com/api/webhooks/1569893344530931742/1WjJdzAxzdy7UgDYKGaklvBVuIRsUIon941mbLnWaYJWxakPtmo538FU9dDUtOGP6d1V",   -- création d'un report
        ReportClaim  = "https://discord.com/api/webhooks/1569893344530931742/1WjJdzAxzdy7UgDYKGaklvBVuIRsUIon941mbLnWaYJWxakPtmo538FU9dDUtOGP6d1V",   -- prise en charge d'un report
        ReportClose  = "https://discord.com/api/webhooks/1569893344530931742/1WjJdzAxzdy7UgDYKGaklvBVuIRsUIon941mbLnWaYJWxakPtmo538FU9dDUtOGP6d1V",   -- clôture d'un report
        StaffOn      = "https://discord.com/api/webhooks/1569893467188895764/lEqzZlUvfMsE9ujRg9dBu9Fuqvdsu7ucwfQXMUUSxBa-0hOdyqJeYJgyXxI0ORzoR9b6",   -- activation du mode staff
        StaffOff     = "https://discord.com/api/webhooks/1569893467188895764/lEqzZlUvfMsE9ujRg9dBu9Fuqvdsu7ucwfQXMUUSxBa-0hOdyqJeYJgyXxI0ORzoR9b6",   -- désactivation du mode staff
        Rating       = "https://discord.com/api/webhooks/1570187811385253929/Cu8fayA8TyXlEnrl6ms6b751uZdAz_aGBznpHpe_dIOwMJKjbmpZ2aodNuoGsTwD-pc7",   -- chaque note donnée par un joueur (+ compteur de ce staff)
        Leaderboard  = "https://discord.com/api/webhooks/1570187811385253929/Cu8fayA8TyXlEnrl6ms6b751uZdAz_aGBznpHpe_dIOwMJKjbmpZ2aodNuoGsTwD-pc7",   -- message "classement des notes" MODIFIÉ EN DIRECT à chaque nouvelle note
    },

    RatingTimeout = 600,     -- temps (s) laissé au joueur pour noter après la clôture

    -- ========================================================
    --  MENU (style RageUI)
    --  Navigation aux flèches directionnelles uniquement (la molette reste libre pour changer d'arme) :
    --  haut/bas = naviguer, gauche/droite = listes,
    --  Entrée = valider, Retour arrière = retour, ESC ou OpenKey = fermer.
    -- ========================================================
    -- true  = le menu (reports, TP, heal...) n'est utilisable qu'en mode admin
    -- false = tout le menu est utilisable même sans mode admin
    -- (prendre un report exige toujours le mode admin : cloak + durée minimale)
    MenuNeedsStaffMode = true,

    -- Mode admin : cloak automatique à l'activation (retiré à la désactivation)
    AutoCloak = true,

    -- ESP staff : noms des joueurs au-dessus d'eux sur toute la map (seulement en mode admin)
    ESP = {
        Enabled     = true,
        ShowJob     = true,
        ShowHealth  = true,
        ShowDistance= true,
        MaxDistance = 0,      -- en mètres, 0 = illimité
        Interval    = 0.3,    -- fréquence (s) d'envoi des positions par le serveur
    },

    -- Bandeau en haut de l'écran quand le mode admin est actif
    HUD = {
        Enabled   = true,
        Text      = "MODE STAFF ACTIF",
        ShowTimer = true,   -- temps passé en mode admin (affiché sous le titre)
        -- Petit compteur rouge en haut à droite : nombre de reports non pris en charge
        -- (visible par tout le staff, en service ou non)
        UnclaimedCounter = true,
    },

    -- ========================================================
    --  HIÉRARCHIE & PERMISSIONS PAR GRADE
    --  Niveau : 1 = plus haut grade, 11 = plus bas (noms exacts SAM).
    -- ========================================================
    RankLevels = {
        superadmin = 1,
        cofonda    = 2,
        directeur  = 3,
        respstaff  = 4,
        adminsnr   = 5,
        admin      = 6,
        chefmodo   = 7,
        modosnr    = 8,
        modo       = 9,
        modojnr    = 10,
        helper     = 11,
    },

    -- Chaque commande = niveau MINIMUM requis (le plus bas grade autorisé).
    --   11 = tout le staff (helper et +)      10 = modojnr et +      9 = modo et +
    --    8 = modosnr et +                      7 = chefmodo et +      6 = admin et +
    -- Tu peux mettre plusieurs noms pour la même commande (alias SAM).
    Perms = {
        -- (le ban est géré à part, voir BanLimits)
        kick      = 11,
        bring     = 11,  goto      = 11,  noclip    = 11,
        spectate  = 11,  cloak     = 11,  warn      = 11,
        freeze    = 10,  stopsound = 10,
        god       = 9,   hp        = 9,   sethp     = 9,
        respawn   = 7,   setjob    = 7,   unban     = 7,
    },

    -- Durée max de ban (en minutes) par grade. Pas d'entrée = illimité (perma inclus).
    -- Ordre de lecture : on prend le grade du staff.
    BanLimits = {
        helper  = 12 * 60,        -- 12h
        modojnr = 24 * 60,        -- 24h
        modo    = 2 * 24 * 60,    -- 2 jours
        modosnr = 4 * 24 * 60,    -- 4 jours
        chefmodo= 7 * 24 * 60,    -- 7 jours
        -- admin et au-dessus : illimité
    },

    -- Actions du menu PULSE STAFF -> permission requise ci-dessus
    ActionPerms = {
        tpto = "goto", tpcar = "goto", bring = "bring", back = "bring",
        heal = "hp",   revive = "respawn",
    },

    -- Physgun
    PhysgunSameRank       = true,   -- peut porter un staff du MÊME grade que soi
    PropsNeedStaffMode    = false,  -- true = ne toucher les props des autres qu'en mode admin
    -- Donne automatiquement les permissions SAM aux grades au démarrage (utilise l'API SAM)
    AutoGrantSAM          = true,

    UI = {
        Title           = "PULSE STAFF",
        Side            = "left",   -- "left" ou "right"
        OffsetX         = 40,       -- marge (pixels, base 1080p)
        OffsetY         = 60,
        Width           = 431,
        MaxItems        = 10,       -- lignes visibles avant de défiler
        Sounds          = true,
    },
}

-- ------------------------------------------------------------
--  Helpers partagés
-- ------------------------------------------------------------
function PulseStaff.Rank(ply)
    if not IsValid(ply) then return "user" end
    if ply.sam_getrank then
        local ok, r = pcall(ply.sam_getrank, ply)
        if ok and r then return r end
    end
    return ply:GetUserGroup()
end

function PulseStaff.Job(ply)
    if not IsValid(ply) then return "?" end
    if ply.getDarkRPVar then
        local j = ply:getDarkRPVar("job")
        if j and j ~= "" then return j end
    end
    return team.GetName(ply:Team())
end

function PulseStaff.CanUse(ply)
    if not IsValid(ply) then return false end
    if CLIENT then return ply:GetNWBool("PulseStaffCan", false) end
    local cfg = PulseStaff.Config
    if cfg.AllowedSteamIDs and cfg.AllowedSteamIDs[ply:SteamID()] then return true end
    return cfg.AllowedRanks[string.lower(PulseStaff.Rank(ply))] == true
end


-- ------------------------------------------------------------
--  Hiérarchie / permissions par grade
-- ------------------------------------------------------------
-- Niveau du grade (1 = plus haut). nil si le joueur n'est pas staff.
function PulseStaff.RankLevel(ply)
    if not IsValid(ply) then return nil end
    local lvl = PulseStaff.Config.RankLevels[string.lower(PulseStaff.Rank(ply))]
    if not lvl and ply:IsSuperAdmin() then lvl = 1 end
    return lvl
end

-- Le joueur a-t-il accès à cette commande (clé de Config.Perms) ?
function PulseStaff.HasPerm(ply, key)
    local need = PulseStaff.Config.Perms[string.lower(key)]
    if not need then return true end -- commande non gérée ici : on ne bloque pas
    local lvl = PulseStaff.RankLevel(ply)
    return lvl ~= nil and lvl <= need
end

-- Durée max de ban en minutes pour ce joueur (nil = illimité)
function PulseStaff.BanLimit(ply)
    local r = string.lower(PulseStaff.Rank(ply))
    return PulseStaff.Config.BanLimits[r]
end

