-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/shared/sh_config.lua
--[[-------------------------------------------------------------------------
    Pulse RP - Advanced Driver License
    FICHIER DE CONFIGURATION CENTRALISÉ

    - Les valeurs ci-dessous sont les valeurs PAR DÉFAUT.
    - Les catégories de permis et les questions sont copiées dans la base
      SQLite au premier démarrage. Ensuite, elles se modifient en jeu via
      /adminpermis (onglets Catégories / Questions). Pour réappliquer ce
      fichier, utilisez la commande console : pulse_dl_resetdefaults confirmer
    - Les "paramètres généraux" (section GÉNÉRAL plus bas) peuvent être
      surchargés en jeu (onglet Paramètres). Une valeur modifiée en jeu est
      prioritaire sur ce fichier.
---------------------------------------------------------------------------]]

PulseDL.Config = PulseDL.Config or {}
local C = PulseDL.Config

-- ===========================================================================
--  IDENTITÉ
-- ===========================================================================
C.ServerName   = "PULSE RP"                 -- affiché sur les cartes
C.AddonName    = "Auto-École Pulse"         -- titre des interfaces
C.CardCountry  = "RÉPUBLIQUE DE PULSE"      -- en-tête de la carte
C.NumberPrefix = "PRP"                      -- préfixe des numéros de permis
C.WorkshopID   = ""                         -- ID Workshop du contenu (icônes) si vous l'uploadez

-- ===========================================================================
--  INTERFACE (couleurs personnalisables)
-- ===========================================================================
C.Theme = {
    Accent      = Color(56, 132, 255),      -- couleur principale (surchargée par le paramètre AccentColor)
    Background  = Color(14, 16, 22, 245),
    Panel       = Color(22, 25, 34, 255),
    PanelLight  = Color(30, 34, 46, 255),
    Header      = Color(18, 20, 28, 255),
    Text        = Color(235, 238, 245),
    TextDim     = Color(150, 158, 175),
    Success     = Color(46, 204, 113),
    Danger      = Color(235, 77, 75),
    Warning     = Color(245, 166, 35),
    Info        = Color(52, 152, 219),
    Blur        = true,                     -- flou d'arrière-plan derrière les menus
}

-- ===========================================================================
--  COMMANDES (chat DarkRP, sans espace)
-- ===========================================================================
C.Commands = {
    School      = "/permis",                -- menu de l'auto-école
    MyLicense   = "/monpermis",             -- voir sa carte de permis
    Exam        = "/exampermis",            -- accès direct aux examens
    Check       = "/verifierpermis",        -- police : vérifier le joueur visé / le plus proche
    Admin       = "/adminpermis",           -- panel d'administration
    Show        = "/montrerpermis",         -- présenter sa carte au joueur visé
    Police      = "/policepermis",          -- menu police complet
}

-- ===========================================================================
--  PERMISSIONS ADMINISTRATEUR
--  Droits disponibles :
--    menu        : ouvrir le panel admin et consulter les joueurs
--    give        : donner un permis
--    revoke      : retirer un permis
--    edit        : modifier les informations d'un joueur / d'un permis
--    points      : modifier / réattribuer des points
--    suspend     : suspendre / réactiver un permis
--    history     : consulter les historiques et le journal
--    config      : catégories, prix, véhicules, questions, examens, parcours, paramètres
--  "all = true" donne tous les droits. Les superadmins ont toujours tous les droits.
-- ===========================================================================
C.AdminGroups = {
    ["superadmin"] = { all = true },
    ["admin"]      = { menu = true, give = true, revoke = true, edit = true, points = true, suspend = true, history = true, config = false },
    ["moderator"]  = { menu = true, history = true, points = true, suspend = true },
}

-- Si CAMI est installé (ULX, SAM, ServerGuard...), ces privilèges sont aussi
-- enregistrés : "PulseDL.<droit>" (ex. PulseDL.config).
C.UseCAMI = true

-- ===========================================================================
--  POLICE
--  Clé = commande DarkRP du métier (TEAM.command). Droits par métier :
--    removePoints  : peut retirer des points
--    maxPoints     : points maximum retirés en une seule fois
--    suspend       : peut suspendre un permis
--    maxSuspendH   : durée maximum de suspension (heures)
--    history       : peut consulter l'historique des infractions
--    verify        : peut vérifier l'authenticité d'un numéro de permis
-- ===========================================================================
C.PoliceJobs = {
    ["cp"]     = { removePoints = true, maxPoints = 4, suspend = false, maxSuspendH = 0,  history = true, verify = true },
    ["chief"]  = { removePoints = true, maxPoints = 6, suspend = true,  maxSuspendH = 72, history = true, verify = true },
    ["mayor"]  = { removePoints = false, maxPoints = 0, suspend = false, maxSuspendH = 0, history = true, verify = true },
}

-- Motifs proposés lors d'un retrait de points (le motif reste obligatoire).
C.PoliceReasons = {
    { "Excès de vitesse (< 20 km/h)", 1 },
    { "Excès de vitesse (20 à 50 km/h)", 3 },
    { "Excès de vitesse (> 50 km/h)", 6 },
    { "Feu rouge grillé", 4 },
    { "Refus de priorité", 4 },
    { "Stop non respecté", 4 },
    { "Usage du téléphone au volant", 3 },
    { "Conduite dangereuse", 3 },
    { "Délit de fuite", 6 },
    { "Conduite sous l'emprise de l'alcool", 6 },
    { "Stationnement dangereux", 1 },
}

C.SuspendDurations = { 1, 6, 12, 24, 48, 72, 168 }   -- heures proposées dans les menus

-- ===========================================================================
--  VÉHICULES : types supportés pour l'examen pratique
--  Le champ "vehicle" d'une catégorie accepte :
--    - un nom de la liste "Vehicles" de GMod (ex. "Jeep", "Airboat")
--    - un nom simfphys (liste "simfphys_vehicles") si simfphys est installé
--    - une classe d'entité scriptée (LVS, Glide, etc.)
-- ===========================================================================
C.VehicleYawOffset = 0          -- corrige l'orientation au spawn (0 / 90 / -90 / 180)

-- ===========================================================================
--  GÉNÉRAL (surchargé en jeu dans l'onglet Paramètres)
-- ===========================================================================
C.AccentColor            = Color(56, 132, 255)
C.RequireNPC             = false    -- les examens ne se lancent qu'à proximité d'un moniteur
C.NPCDistance            = 250
C.NPCModel               = "models/breen.mdl"
C.EnforceLicenses        = true     -- interdire la conduite sans le permis requis
C.AdminBypassEnforcement = true
C.CardPhoto              = "avatar" -- "avatar" (Steam) ou "model" (modèle du joueur)
C.GiveCardWeapon         = true     -- donne la carte physique (SWEP) aux titulaires d'un permis
C.CardShowDistance       = 150      -- distance max pour présenter sa carte

-- Points
C.SuspensionHours        = 72       -- durée de suspension automatique à 0 point (0 = jusqu'à décision d'un admin)
C.PointsAfterSuspension  = 6        -- points rendus à la fin d'une suspension automatique (0 = tous)
C.PointRecoveryEnabled   = true     -- récupération automatique de points
C.PointRecoveryHours     = 24       -- +X point(s) toutes les N heures sans infraction (temps réel)
C.PointRecoveryAmount    = 1
C.PointCourseEnabled     = true     -- stage de récupération de points payant à l'auto-école
C.PointCoursePrice       = 1500
C.PointCoursePoints      = 4
C.PointCourseCooldownH   = 48

-- Police
C.PoliceRange            = 400      -- distance pour la liste "à proximité" et /verifierpermis
C.PoliceRequireProximity = true     -- retrait / suspension uniquement sur un joueur proche

-- Examen pratique
C.ExitVehicleGrace       = 8        -- secondes autorisées hors du véhicule
C.EndExamAction          = "return" -- "return" (point de retour / position initiale), "start" (départ), "none"
C.PenaltySpeed           = 3        -- pénalité par excès de vitesse
C.PenaltyCollision       = 5        -- pénalité par collision
C.PenaltyOffroad         = 4        -- pénalité par sortie de route
C.PenaltyCorridor        = 4        -- pénalité si on s'éloigne trop du parcours
C.SpeedTolerance         = 5        -- km/h tolérés au-dessus de la limite
C.CollisionMinSpeed      = 180      -- vitesse d'impact minimale (unités/s) pour compter une collision
C.OffroadCheck           = true     -- détection des sols "hors route" (herbe, terre, sable...)
C.CorridorWidth          = 1400     -- distance max au tracé avant pénalité (0 = désactivé)
C.FailOnPedestrian       = true     -- échec immédiat si un piéton est percuté
C.PracticalDurationMin   = 0        -- durée max de l'examen de conduite en minutes (0 = durée propre à chaque catégorie)
C.NavTurnDistance        = 900      -- distance (unités) à laquelle l'indication de virage s'affiche

-- Examen du code : chronomètre par question (secondes), selon la difficulté
-- (la difficulté se règle question par question, ou est estimée automatiquement)
C.TheoryTimeEasy         = 15
C.TheoryTimeMedium       = 20
C.TheoryTimeHard         = 30

-- Liste des paramètres modifiables en jeu (onglet Paramètres)
-- type : bool / number / string / color / choice
C.SettingsSchema = {
    { key = "AccentColor",            type = "color",  label = "Couleur principale de l'interface",            group = "Interface" },
    { key = "CardPhoto",              type = "choice", label = "Photo sur la carte", choices = { avatar = "Avatar Steam", model = "Modèle du joueur" }, group = "Interface" },
    { key = "RequireNPC",             type = "bool",   label = "Examens uniquement auprès d'un moniteur",      group = "Général" },
    { key = "NPCDistance",            type = "number", label = "Distance au moniteur", min = 50, max = 2000,   group = "Général" },
    { key = "EnforceLicenses",        type = "bool",   label = "Interdire la conduite sans permis",            group = "Général" },
    { key = "AdminBypassEnforcement", type = "bool",   label = "Les admins ignorent l'obligation",             group = "Général" },
    { key = "GiveCardWeapon",         type = "bool",   label = "Donner la carte physique (arme)",              group = "Général" },
    { key = "CardShowDistance",       type = "number", label = "Distance pour présenter sa carte", min = 50, max = 600, group = "Général" },
    { key = "SuspensionHours",        type = "number", label = "Suspension auto à 0 point (h, 0 = illimitée)", min = 0, max = 8760, group = "Points" },
    { key = "PointsAfterSuspension",  type = "number", label = "Points rendus après suspension (0 = tous)",   min = 0, max = 100, group = "Points" },
    { key = "PointRecoveryEnabled",   type = "bool",   label = "Récupération automatique de points",           group = "Points" },
    { key = "PointRecoveryHours",     type = "number", label = "Intervalle de récupération (heures)", min = 1, max = 8760, group = "Points" },
    { key = "PointRecoveryAmount",    type = "number", label = "Points récupérés par intervalle", min = 1, max = 12, group = "Points" },
    { key = "PointCourseEnabled",     type = "bool",   label = "Stage de récupération de points",              group = "Points" },
    { key = "PointCoursePrice",       type = "number", label = "Prix du stage", min = 0, max = 100000000,      group = "Points" },
    { key = "PointCoursePoints",      type = "number", label = "Points rendus par le stage", min = 1, max = 12, group = "Points" },
    { key = "PointCourseCooldownH",   type = "number", label = "Délai entre deux stages (heures)", min = 0, max = 8760, group = "Points" },
    { key = "PoliceRange",            type = "number", label = "Portée police (unités)", min = 100, max = 5000, group = "Police" },
    { key = "PoliceRequireProximity", type = "bool",   label = "Sanctions uniquement à proximité",             group = "Police" },
    { key = "TheoryTimeEasy",         type = "number", label = "Temps par question simple (s)", min = 5, max = 300, group = "Examen du code" },
    { key = "TheoryTimeMedium",       type = "number", label = "Temps par question moyenne (s)", min = 5, max = 300, group = "Examen du code" },
    { key = "TheoryTimeHard",         type = "number", label = "Temps par question complexe (s)", min = 5, max = 300, group = "Examen du code" },
    { key = "PracticalDurationMin",   type = "number", label = "Durée maximale de l'examen de conduite (minutes)", min = 0, max = 120, group = "Examen pratique",
      help = "0 = durée réglée dans chaque catégorie. Sinon, s'applique à tous les permis." },
    { key = "NavTurnDistance",        type = "number", label = "Distance d'annonce des virages (unités)", min = 200, max = 5000, group = "Examen pratique" },
    { key = "ExitVehicleGrace",       type = "number", label = "Temps hors véhicule toléré (s)", min = 0, max = 120, group = "Examen pratique" },
    { key = "EndExamAction",          type = "choice", label = "Fin d'examen", choices = { ["return"] = "Retour à l'auto-école", start = "Point de départ", none = "Aucune téléportation" }, group = "Examen pratique" },
    { key = "PenaltySpeed",           type = "number", label = "Pénalité excès de vitesse", min = 0, max = 100,  group = "Examen pratique" },
    { key = "PenaltyCollision",       type = "number", label = "Pénalité collision", min = 0, max = 100,         group = "Examen pratique" },
    { key = "PenaltyOffroad",         type = "number", label = "Pénalité sortie de route", min = 0, max = 100,   group = "Examen pratique" },
    { key = "PenaltyCorridor",        type = "number", label = "Pénalité écart au parcours", min = 0, max = 100, group = "Examen pratique" },
    { key = "SpeedTolerance",         type = "number", label = "Tolérance de vitesse (km/h)", min = 0, max = 50, group = "Examen pratique" },
    { key = "CollisionMinSpeed",      type = "number", label = "Vitesse d'impact minimale", min = 50, max = 2000, group = "Examen pratique" },
    { key = "OffroadCheck",           type = "bool",   label = "Détecter les sorties de route",                group = "Examen pratique" },
    { key = "CorridorWidth",          type = "number", label = "Écart max au parcours (0 = off)", min = 0, max = 10000, group = "Examen pratique" },
    { key = "FailOnPedestrian",       type = "bool",   label = "Échec si un piéton est percuté",               group = "Examen pratique" },
}

-- Icônes disponibles (materials/pulse_license/icons/<nom>.png)
C.Icons = { "car", "moto", "truck", "bus", "boat", "briefcase", "star", "heli", "card", "shield" }

-- ===========================================================================
--  CATÉGORIES DE PERMIS PAR DÉFAUT
--  Champs :
--    id, name, short, description, icon, color, order, enabled
--    price          : prix d'inscription (débité au lancement du code)
--    practicalPrice : prix de chaque tentative de conduite
--    renewPrice     : prix du renouvellement d'un permis expiré
--    validityDays   : durée de validité en jours (0 = permanent)
--    points         : nombre de points initial (et maximum)
--    vehicle        : véhicule d'examen (voir section VÉHICULES)
--    vehicles       : véhicules qui nécessitent ce permis (nom de liste, classe ou modèle)
--    requirements   : licenses (permis requis), jobs (commandes DarkRP autorisées), usergroups
--    theory         : enabled, questions, passPercent, timeLimit (s), cooldown (s)
--    practical      : enabled, speedLimit (km/h), maxPenalty, timeLimit (s), cooldown (s), radius
-- ===========================================================================
C.DefaultCategories = {
    {
        id = "b", name = "Permis B", short = "B", icon = "car", color = { 56, 132, 255 }, order = 1, enabled = true,
        description = "Voitures et véhicules légers jusqu'à 3,5 tonnes.",
        price = 2500, practicalPrice = 500, renewPrice = 800, validityDays = 0, points = 12,
        vehicle = "Jeep", vehicles = { "Jeep" },
        requirements = { licenses = {}, jobs = {}, usergroups = {} },
        theory = { enabled = true, questions = 10, passPercent = 80, timeLimit = 300, cooldown = 120 },
        practical = { enabled = true, speedLimit = 70, maxPenalty = 15, timeLimit = 480, cooldown = 180, radius = 260 },
    },
    {
        id = "a", name = "Permis A", short = "A", icon = "moto", color = { 235, 77, 75 }, order = 2, enabled = true,
        description = "Motocyclettes de toutes cylindrées.",
        price = 1800, practicalPrice = 400, renewPrice = 600, validityDays = 0, points = 12,
        vehicle = "Jeep", vehicles = {},
        requirements = { licenses = {}, jobs = {}, usergroups = {} },
        theory = { enabled = true, questions = 10, passPercent = 80, timeLimit = 300, cooldown = 120 },
        practical = { enabled = true, speedLimit = 70, maxPenalty = 12, timeLimit = 420, cooldown = 180, radius = 240 },
    },
    {
        id = "c", name = "Permis C", short = "C", icon = "truck", color = { 245, 166, 35 }, order = 3, enabled = true,
        description = "Poids lourds de plus de 3,5 tonnes. Nécessite le permis B.",
        price = 5000, practicalPrice = 1000, renewPrice = 1500, validityDays = 30, points = 12,
        vehicle = "Jeep", vehicles = {},
        requirements = { licenses = { "b" }, jobs = {}, usergroups = {} },
        theory = { enabled = true, questions = 12, passPercent = 85, timeLimit = 360, cooldown = 300 },
        practical = { enabled = true, speedLimit = 60, maxPenalty = 10, timeLimit = 600, cooldown = 300, radius = 300 },
    },
    {
        id = "bateau", name = "Permis Bateau", short = "BT", icon = "boat", color = { 26, 188, 156 }, order = 4, enabled = true,
        description = "Navigation des embarcations à moteur.",
        price = 2000, practicalPrice = 400, renewPrice = 500, validityDays = 0, points = 12,
        vehicle = "Airboat", vehicles = { "Airboat" },
        requirements = { licenses = {}, jobs = {}, usergroups = {} },
        theory = { enabled = true, questions = 8, passPercent = 75, timeLimit = 240, cooldown = 120 },
        practical = { enabled = true, speedLimit = 80, maxPenalty = 15, timeLimit = 420, cooldown = 180, radius = 400 },
    },
}

-- Catégories retirées du serveur : au prochain démarrage, elles sont supprimées
-- une seule fois de la base (catégorie, parcours, questions dédiées, permis,
-- progression et historique liés). Un admin peut ensuite recréer librement
-- une catégorie avec le même identifiant.
C.RemovedCategories = { "d", "pro" }

-- Parcours de secours : tant qu'une catégorie n'a pas son propre parcours sur
-- la map, l'examen pratique utilise celui de la catégorie indiquée.
-- Dès que le parcours dédié est placé, il est utilisé à la place.
-- Le bateau n'a pas de secours : son parcours doit être placé sur l'eau.
-- Mettre C.RouteFallbacks = {} pour exiger un parcours dédié partout.
C.RouteFallbacks = { a = "b", c = "b" }

-- Gabarit utilisé lorsqu'un admin crée une nouvelle catégorie personnalisée
C.CategoryTemplate = {
    id = "", name = "Nouveau permis", short = "N", icon = "star", color = { 56, 132, 255 }, order = 99, enabled = false,
    description = "Permis personnalisé.",
    price = 1000, practicalPrice = 0, renewPrice = 0, validityDays = 0, points = 12,
    vehicle = "Jeep", vehicles = {},
    requirements = { licenses = {}, jobs = {}, usergroups = {} },
    theory = { enabled = true, questions = 10, passPercent = 80, timeLimit = 300, cooldown = 120 },
    practical = { enabled = true, speedLimit = 70, maxPenalty = 15, timeLimit = 480, cooldown = 180, radius = 260 },
}




C.PoliceJobs = {
    ["policier"] = { removePoints = true, maxPoints = 12, suspend = false, maxSuspendH = 72,  history = true, verify = true },
    ["acu"]    = { removePoints = true, maxPoints = 12, suspend = true,  maxSuspendH = 72, history = true, verify = true },
    -- ...
}
