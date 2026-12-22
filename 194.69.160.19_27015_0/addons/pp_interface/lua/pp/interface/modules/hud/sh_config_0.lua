-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/sh_config.lua
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.HUD.Config = PP.HUD.Config or {}

PP.HUD.Config.ServerName = "Projet Patate"
PP.HUD.Config.ServerAbbreviation = "PP"
PP.HUD.Config.ThemeName = "Fondation SCP / Mil-Sim"

PP.HUD.Config.Currency = {
    Name = "Points de Réquisitions",
    Short = "PR",
    PassiveGain = 1000,
    PassiveGainDelay = 10 * 60,

    UsePPCore = true
}

PP.HUD.Config.Visual = {

    Font = "Tahoma",
    CornerRadius = 6,
    PanelAlpha = 92,
    PanelAlphaSoft = 54,
    ReadablePanelAlpha = 138,
    ReadablePanelAlphaSelected = 150,
    AccentAlpha = 190,
    AnimationSpeed = 10,
    ScanlineAlpha = 0,
    SoundEnabled = true,
    LogoMaterial = "pp_brand/logo.png"
}

PP.HUD.Config.Layout = {
    SafeZone = 22,
    MinScale = 0.82,
    MaxScale = 1.08
}

PP.HUD.Config.StaffNoClipOverlay = {
    Enabled = true,

    NameDistance = 4200,
    VitalsDistance = 1700,
    MarkerSize = 13
}

PP.HUD.Config.PauseMenu = {
    DiscordURL = "https://discord.gg/hC2bS8VWtB",
    WorkshopURL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3415691369"
}

PP.HUD.Config.IdentityPanel = {

    HideWhenHoldingToolgun = true,
    ToolgunClasses = {
        gmod_tool = true
    }
}

PP.HUD.Config.Resources = {

    DefaultMaxHealth = 100,
    DefaultMaxArmor = 100,

    SurplusBarReferenceMultiplier = 1
}

PP.HUD.Config.WeaponSelector = {

    VisibleRadius = 4,
    OpenDuration = 2.8,
    ItemWidth = 246,
    ItemHeight = 50,
    VerticalSpacing = 56,
    ArcDepth = 6,
    FarFade = 0.58,
    ScrollSoundVolume = 0.06,

    InvertScroll = true
}

PP.HUD.Config.Compass = {
    Width = 560,
    Height = 72,
    EdgeFadeDegrees = 38,
    VisibleDegrees = 92,

    MapNorthYaw = 0,

    TickStep = 15,
    MajorStep = 45,
    TickTopY = 44,
    TickHeightMinor = 9,
    TickHeightMajor = 15,
    CardinalY = 29,
    DegreeY = 56,
    HeadingY = 0,
    ArrowY = 18,

    BackgroundTopY = 18,
    CardinalActiveTolerance = 5,

    Directions = {
        [0] = "N", [45] = "NE", [90] = "E", [135] = "SE",
        [180] = "S", [225] = "SO", [270] = "O", [315] = "NO"
    }
}

PP.HUD.Config.VoiceRange = {

    DefaultMode = "talk",
    Modes = {
        whisper = { Label = "Chuchoter", RadiusMeters = 2 },
        talk = { Label = "Parler", RadiusMeters = 10 },
        yell = { Label = "Crier", RadiusMeters = 15 },
        shout = { Label = "Hurler", RadiusMeters = 30 }
    }
}

PP.HUD.Config.OverheadNames = {
    EnabledDistance = 2200,
    HideLocalPlayer = true,

    HeadOffset = 7,
    TextWidth = 760,
    AFKYOffset = -38,
    NameYOffset = 0,
    BranchYOffset = 36,
    DescriptionYOffset = 66,
    DescriptionTextWidth = 760,
    DescriptionMaxLines = 3,
    DescriptionLineHeight = 23,
    InvisibleAlphaThreshold = 20,
    TypingYOffset = 66,
    TypingDotSpeed = 2.6
}

PP.HUD.Config.CustomModules = {
    Master = true,

    Health = true,
    Armor = true,
    Ammo = true,
    SecondaryAmmo = true,
    WeaponSelector = true,
    Crosshair = true,
    TargetID = false,
    Compass = true,
    OverheadNames = true,
    DamageIndicator = true,
    PickupHistory = true,

    IdentityPanel = true,
    PassiveIncomeTimer = true,
    VoiceSelfStatus = true,
    VoiceStatus = true,

    Notifications = true,
    ProgressNotifications = true,
    DeathNotices = false,
    ChatBox = false,
    Scoreboard = false
}

PP.HUD.Config.SandboxHudElements = {

    CHudHealth = false,
    CHudBattery = false,
    CHudAmmo = false,
    CHudSecondaryAmmo = false,
    CHudWeaponSelection = false,
    CHudCrosshair = false,
    CHudSuitPower = false,
    CHudDamageIndicator = false,
    CHudHistoryResource = false,
    CHudDeathNotice = false,
    CHudVoiceSelfStatus = false,
    CHudVoiceStatus = false,
    CHUDQuickInfo = false,
    CHudChat = true,
    CHudHintDisplay = false,

    CHudCloseCaption = true,
    CHudGeiger = true,
    CHudMenu = true,
    CHudMessage = true,
    CHudPoisonDamageIndicator = false,
    CHudSquadStatus = false,
    CHudTrain = true,
    CHudVehicle = false,
    CHudWeapon = true,
    CHudZoom = true,
    NetGraph = true,
    CFPSPanel = true,

    CHudGMod = true,

    CHudCredits = true,
    CTargetID = false,
    CHudLocator = true,
    CHudFlashlight = true,
    CHudFilmDemo = true,
    CHudHDRDemo = true,
    CHudHintKeyDisplay = true,
    CHudVote = true,
    CHudControlPointIcons = true,
    CHudCapturePanel = true,
    CHudBonusProgress = true,
    CReplayReminderPanel = true,
    CHudVguiScreenCursor = true,
    CHudCommentary = true,
    CAchievementNotificationPanel = true,
    CHudPosture = true,
    CTeamPlayHud = true,
    CMapOverview = true,
    CHudAnimationInfo = true,
    CHUDAutoAim = true,
    CPDumpPanel = true,
    CHudGameMessage = true
}

PP.HUD.Config.SandboxLuaElements = {

    TargetID = false,
    DeathNotices = false,
    Notifications = false,
    PickupHistory = false,
    ChatBox = true,
    Scoreboard = true
}

PP.HUD.Config.CoreIntegration = {
    Enabled = true,
    PollInterval = 5
}

PP.HUD.Config.PickupHistory = {

    BiometricsClearance = 48
}

PP.HUD.Config.Notifications = {

    SoundVolume = 0.04,
    AlertSoundVolume = 0.065
}

PP.HUD.Config.VoiceStatus = {

    Width = 292,
    RowHeight = 38,
    MaxRows = 8,
    BottomOffset = 130
}

PP.HUD.Config.NotificationTypes = {
    [0] = { label = "INFO", color = "Cyan" },
    [1] = { label = "ALERTE", color = "Amber" },
    [2] = { label = "ERREUR", color = "Red" },
    [3] = { label = "SUCCÈS", color = "Green" },
    [4] = { label = "SYSTÈME", color = "White" }
}

PP.HUD.Config.DefaultIdentity = {
    branch = "Recrue FIM",
    grade = "Recrue",
    specialization = "Opérateur",
    callsign = "Non assigné",
    matricule = "FIM RCT 00000 \"Nom de code\"",
    requisition_points = 0,
    vip = false,
    last_pr_tick = 0
}

PP.HUD.Config.Scoreboard = {
    Title = "TABLEAU DES OPÉRATEURS",
    ShowSteamID = true,
    ShowPing = true,
    ShowTeam = true,
    Width = 920,
    Height = 620
}

PP.HUD.Config.ChatBox = {
    Width = 520,
    Height = 250,

    BottomClearance = 240,
    MaxMessages = 120,
    FadeDelay = 9,
    PrefixGlobal = "GÉNÉRAL",
    PrefixTeam = "COMMS",
    PrefixSystem = "SYSTÈME"
}

PP.HUD.Config.Hud = PP.HUD.Config.CustomModules
PP.HUD.Config.HiddenHudElements = {}
for element, enabled in pairs(PP.HUD.Config.SandboxHudElements) do
    PP.HUD.Config.HiddenHudElements[element] = not enabled
end

return true

