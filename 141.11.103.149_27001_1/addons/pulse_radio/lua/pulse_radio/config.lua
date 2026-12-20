-- oink.industries
-- lua source: addons/pulse_radio/lua/pulse_radio/config.lua
--[[---------------------------------------------------------
    PULSE RADIO - CONFIGURATION
    Tout se règle ici. Redémarre le serveur après modification.
-----------------------------------------------------------]]

PulseRadio = PulseRadio or {}

PulseRadio.Config = {

    -- Plage de fréquences autorisées
    MinFrequency     = 1,
    MaxFrequency     = 1000,
    DefaultFrequency = 100,

    -- Touche pour allumer / éteindre (IN_USE = touche E)
    ToggleKey = IN_USE,

    -- Mode "appuyer pour parler" :
    -- false = tout ce que tu dis radio en main (allumée + connectée) passe en radio
    -- true  = il faut maintenir la touche ci-dessous pour émettre
    PushToTalk    = false,
    PushToTalkKey = IN_RELOAD, -- touche R

    ---------------------------------------------------------
    -- FRÉQUENCES PAR JOB
    -- Nom de la constante du job (TEAM_xxx) => fréquence de service
    -- Le joueur est placé automatiquement sur cette fréquence
    -- quand il prend le job / réapparaît.
    ---------------------------------------------------------
    JobFrequencies = {
        ["TEAM_POLICIER"] = 911,
        ["TEAM_ACU"]      = 911,
        -- ["TEAM_MEDECIN"]  = 112,
        -- ["TEAM_POMPIER"]  = 18,
    },

    -- Connecte automatiquement le joueur à sa fréquence de service
    AutoConnectJobFrequency = true,

    ---------------------------------------------------------
    -- FRÉQUENCES RÉSERVÉES
    -- Fréquence => liste des jobs autorisés à s'y connecter.
    -- Une fréquence absente de cette liste est libre pour tous.
    ---------------------------------------------------------
    RestrictedFrequencies = {
        [911] = { "TEAM_POLICIER", "TEAM_ACU" },
        -- [112] = { "TEAM_MEDECIN" },
    },

    -- Jobs qui reçoivent automatiquement la radio à l'apparition
    -- (laisse vide {} si tu la vends via F4 / shipment / armurerie)
    GiveToJobs = {
        "TEAM_POLICIER",
        "TEAM_ACU",
    },

    -- Petit indicateur à l'écran quand tu es connecté
    ShowHUD = true,

    -- Sons (mets "" pour désactiver)
    Sounds = {
        PowerOn    = "buttons/blip1.wav",
        PowerOff   = "buttons/blip2.wav",
        Connect    = "buttons/button14.wav",
        Disconnect = "buttons/button10.wav",
    },

    ---------------------------------------------------------
    -- HUD "RADIO EN LIGNE : fréquence" (en haut à droite)
    -- Marges en pixels par rapport au coin de l'écran
    ---------------------------------------------------------
    HUD = {
        MarginX = 40,
        MarginY = 40,
    },

    ---------------------------------------------------------
    -- VISUEL DU TALKIE-WALKIE
    -- View  = vue 1ère personne (Pos : avant, gauche, haut)
    -- World = vu par les autres joueurs, relatif à la main droite
    -- Scale = taille globale de la radio
    ---------------------------------------------------------
    Label = "PULSE RP",   -- texte sur le dessus de la radio
    Scale = 0.8,

    View = {
        Pos = Vector(14, -5.2, -3.6),  -- y négatif = vers la droite
        Ang = Angle(10, -14, -4),
    },

    World = {
        Pos = Vector(3.5, 1.5, 3),
        Ang = Angle(0, 0, 0),
    },
}

