-- oink.industries
-- lua source: addons/pp_access/lua/pp/access/modules/doors/sh_config.lua
PPAccess = PPAccess or {}
PPAccess.Config = PPAccess.Config or {}

local C = PPAccess.Config

C.Prefix = "[FIMNet Access]"
C.ConfigDir = "projet_patate_access"
C.Version = "26.1.1-access-filter"

C.AdminBypass = false
C.AdminGroups = {
    superadmin = true,
    admin = true,
}

C.RequireActiveCharacter = true
C.DenyEventCharactersByDefault = true
C.DefaultAccessLabel = "Personnel Fondation autorisé"
C.DefaultAccessCode = "PPCHAR"

C.AllowAllExcludedBranches = {
    ["liberateurs"] = true,
    ["groupe_interet"] = true,
    ["cmo"] = true,
    ["groupe_d_interet"] = true,
    ["groupe d'interet"] = true,
    ["groupe d'intérêt"] = true,
}

C.AllowAllExcludedSpecializationPrefixes = {
    "groupe_interet_",
    "cmo_",
    "groupe_d_interet_",
}

if not PPChar or not PPChar.Hierarchy then include("darkrp/gamemode/core/characters/shared/sh_hierarchy.lua") end
C.GradePower = table.Copy(PPChar.Hierarchy.Power)
C.GradeCatalogue = {}
for _, ranks in ipairs({PPChar.Hierarchy.FIM,PPChar.Hierarchy.EM}) do
    for _,rank in ipairs(ranks) do
        C.GradeCatalogue[#C.GradeCatalogue+1]={id=rank[3],name=rank[1],group=ranks==PPChar.Hierarchy.FIM and "FIM" or "État-major"}
    end
end

C.LockControlledDoorsOnLoad = true
C.DoorGuardInterval = 0.50
C.DoorAuthorizationWindow = 2.5
C.ButtonAuthorizationWindow = 8.0
C.CloseAfterManualOpen = false
C.LockAfterManualClose = false

C.UseDistance = 135
C.ScanDelay = 0.85
C.ScanCooldown = 1.10
C.ButtonCooldown = 1.00
C.DeniedCooldown = 2.75
C.AutoOpenCooldown = 5.00

C.AutoRebuildInterval = 0
C.DynamicRebuildDebounce = 1.50
C.AutoDetectorRadius = 155
C.ButtonFallbackLinkRadius = 460
C.TriggerFallbackLinkRadius = 520
C.GraphResolveDepth = 8

C.DirectUseBlockRequiresExplicitMapIO = false

C.ManualOverrideLinkRadius = 220

C.AllowUnknownMapIO = false

C.BlockDirectUseWhenMapControlled = true

C.SilentDirectUseWhenMapControlled = true

C.EnableWorldPulse = true

C.ButtonRequiresAccessToAllLinkedDoors = true

C.NoGroupLabelFallback = C.DefaultAccessLabel
C.TeamLabelFallback = C.DefaultAccessLabel
C.OwnerLabelFallback = C.DefaultAccessLabel

C.TitleTags = {
    noai = { "[NOAI]", "[NO-IA]", "[NO-FIMNET]" },
}

C.Sounds = {
    scan = "buttons/button14.wav",
    granted = "buttons/button3.wav",
    denied = "buttons/button10.wav",
    auto = "npc/turret_floor/ping.wav",
}

local fimnetSamples = {
    location = "pp_fimnet/location_v2.wav", scan = "pp_fimnet/scan.wav",
    breach = "pp_fimnet/breach_v2.wav", alert = "pp_fimnet/alert.wav", complete = "pp_fimnet/complete.wav"
}
local installedSamples={}
function PPAccess.FIMNetSound(cue, fallback)
    local path=fimnetSamples[cue]
    if not path then return fallback end
    if installedSamples[cue]==nil then installedSamples[cue]=file.Exists("sound/"..path,"GAME") end
    return installedSamples[cue] and path or fallback
end

C.Colors = {
    cyan = Color(0, 210, 230),
    amber = Color(255, 178, 66),
    red = Color(235, 75, 75),
    green = Color(62, 214, 123),
    bg = Color(8, 13, 18, 170),
    line = Color(0, 118, 132, 82),
    text = Color(221, 238, 242),
    muted = Color(146, 171, 178),
}

function PPAccess.IsDoorClass(class)
    return class == "prop_door_rotating"
        or class == "func_door"
        or class == "func_door_rotating"
        or class == "func_movelinear"
end

function PPAccess.IsButtonClass(class)
    return class == "func_button"
        or class == "func_rot_button"
        or class == "momentary_rot_button"
end

function PPAccess.IsTriggerClass(class)
    return class == "trigger_multiple"
        or class == "trigger_once"
        or class == "trigger_teleport"
        or class == "trigger_proximity"
end

function PPAccess.IsLogicRelayClass(class)
    return class == "logic_relay"
        or class == "logic_auto"
        or class == "logic_case"
        or class == "logic_timer"
        or class == "math_counter"
        or class == "filter_activator_team"
        or class == "filter_activator_name"
        or class == "filter_multi"
        or class == "filter_activator_class"
        or class == "filter_activator_model"
        or class == "logic_branch"
        or class == "logic_branch_listener"
        or class == "logic_compare"
        or class == "logic_multicompare"
        or class == "point_template"
end

function PPAccess.IsControllerClass(class)
    return PPAccess.IsButtonClass(class) or PPAccess.IsTriggerClass(class) or PPAccess.IsLogicRelayClass(class)
end

function PPAccess.StringHasAnyTag(text, tags)
    text = string.lower(tostring(text or ""))
    for _, tag in ipairs(tags or {}) do
        if string.find(text, string.lower(tostring(tag)), 1, true) then return true end
    end
    return false
end

function PPAccess.CleanDoorTitle(title)
    title = tostring(title or "")
    for _, list in pairs(C.TitleTags or {}) do
        for _, tag in ipairs(list or {}) do
            title = string.Replace(title, tag, "")
        end
    end
    title = string.Trim(title)
    return title ~= "" and title or nil
end

C.Hacking = C.Hacking or {}
C.Hacking.Enabled = true
C.Hacking.WeaponClass = "weapon_pp_access_hacker"
C.Hacking.UseDistance = 155
C.Hacking.HackDuration = 30

C.Hacking.SequenceMin = 5
C.Hacking.SequenceMax = 15
C.Hacking.HackSequenceLength = 10
C.Hacking.HackMaxErrors = 3
C.Hacking.CounterChance = 0.25
C.Hacking.CounterChanceCancel = 0.50
C.Hacking.CounterChanceFail = 1.00
C.Hacking.CounterChanceSuccess = 0.25
C.Hacking.MinigameSecondsPerInput = 2
C.Hacking.CounterWindow = 60
C.Hacking.CounterSequenceLength = 8
C.Hacking.CounterMaxErrors = 3
C.Hacking.AlertDuration = 30
C.Hacking.TrackerInterval = 1.0
C.Hacking.JammedBeepInterval = 3.5
C.Hacking.JammedBeepLevel = 80
C.Hacking.JammedBeepSound = "ambient/energy/zap1.wav"

C.Hacking.TrackerMaxDistance = 6000
C.Hacking.AlarmSound = "ambient/alarms/klaxon1.wav"
C.Hacking.CounterAlarmSound = "npc/roller/mine/rmine_taunt1.wav"
C.Hacking.SuccessSound = "buttons/button9.wav"
C.Hacking.FailSound = "buttons/button10.wav"
C.Hacking.JammedSound = "ambient/energy/zap1.wav"

C.Hacking.CustomDropClass = "pp_access_hacker_drop"
C.Hacking.RightClickDropHold = 2.0
C.Hacking.DropEntityHealth = 10
C.Hacking.DropFadeTime = 2.5
C.Hacking.DropUseDistance = 115
C.Hacking.DroppedWeaponHealth = 10
C.Hacking.CancelForcesCounter = true
C.Hacking.MemorySyncNoticeCooldown = 8
C.Hacking.FailedAccessCooldown = 60
C.Hacking.DropDebounce = 1.25
C.Hacking.DropDuplicateCleanupRadius = 128

