-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/defcon/cl_main.lua
local currentName = ""
local currentDescription = ""
local currentColor = Color(235, 244, 248)
local project=include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("critical")
project.RequirePhase("demand")
local C=PP_Core.Critical
C.DefineSchema(7,{{'level','UInt',0}})
local cachedRevision=nil
local authoritativeLevel
local transition=0
local pendingLevel,pendingRevision
local presentation={}
local lastAnnouncedRevision
local heardCharacter, heardSelection, heardRevision

local function playCode(level, revision)
	local actor = C.OwnActor
	if actor and actor.selection and actor.selection == heardSelection
		and actor.character_id == heardCharacter and revision == heardRevision then return end
	heardCharacter = actor and actor.character_id
	heardSelection = actor and actor.selection
	heardRevision = revision
	local entry = RDV.DEFCON.LIST[level]
	surface.PlaySound(tostring((entry and entry.Sound) or RDV.DEFCON.CFG.SOUND or "buttons/blip1.wav"))
end

-- Le démarrage ne publie aucune fausse annonce, même quand les données arrivent tard.
presentation.playBootCode = function()
	playCode(authoritativeLevel, cachedRevision)
end

local COL_CYAN = Color(0, 210, 230)
local COL_TEXT = Color(235, 244, 248)

local function getDisplayName(ply)
    if not IsValid(ply) then return "Système" end
    if ply.GetPPCharacterDisplayName then
        local ok, name = pcall(ply.GetPPCharacterDisplayName, ply)
        if ok and isstring(name) and string.Trim(name) ~= "" then return string.Trim(name) end
    end
    local name = string.Trim(ply:GetNWString("PPChar_DisplayName", ""))
    return name ~= "" and name or ply:Nick()
end

local function cacheDefcon(level,revision)
    level=tonumber(level)
    if not level or revision and cachedRevision and revision<cachedRevision then return false end
    local definition=RDV.DEFCON.LIST[level]
    if not definition then
        if revision and (not pendingRevision or revision>=pendingRevision) then pendingLevel,pendingRevision=level,revision end
        return false
    end
    if revision then
        if authoritativeLevel~=level then transition=transition+1 end
        cachedRevision,authoritativeLevel=revision,level
        if pendingRevision and revision>=pendingRevision then pendingLevel,pendingRevision=nil,nil end
    end
    RDV.DEFCON.CURRENT=level
    currentName=tostring(definition.Name or "Code inconnu")
    currentDescription=tostring(definition.Description or "")
    currentColor=IsColor(definition.Color) and definition.Color or COL_TEXT
    return true
end
C.RegisterClient(7,function(f,values)
    if not C.ValidateTyped(7,values) then return false end
    return cacheDefcon(values[1],f.revision)
end)

local demand = PP_Core.Demand
demand.Families.defcon_profile = true
local profile = demand.BindClient("defcon_profile", "RDV.DEFCON.ProfileDemand", "RDV.DEFCON.ProfileState", {
    sources = {"hud"},
    apply = function(value)
        local settings = PPAirSupport and PPAirSupport.TabletSettings
        if not settings or not settings.ValidateCodes(value.codes) then return end
        settings.ApplyCodes(value.codes)
        if PP and PP.UI and PP.UI.Themes then PP.UI.Themes.SyncLevels() end
        if PPAirSupport.RefreshTabletAlerts then PPAirSupport.RefreshTabletAlerts() end
        if pendingLevel then cacheDefcon(pendingLevel,pendingRevision)
        else cacheDefcon(RDV.DEFCON.GetDefcon(),cachedRevision) end
    end,
})

net.Receive("RDV.DEFCON.CHANGE", function()
    local level = net.ReadUInt(8)
    local actor = net.ReadEntity()
    local announce = net.ReadBool()
    local revision=net.ReadUInt(32)
    if not C.UInt(revision) or cachedRevision and revision<cachedRevision then return end
    local applied
    if C.OwnActor then applied=C.Apply({actor=C.OwnActor,component=7,revision=revision},{level})
    else applied=cacheDefcon(level,revision) end
    if not applied or not announce or revision==lastAnnouncedRevision then return end
    lastAnnouncedRevision=revision
    if not RDV.DEFCON.CanReceiveAlerts(LocalPlayer()) then return end

    local message
    if IsValid(actor) then
        message = RDV.DEFCON.GetLanguage("defconPlayerLevelChanged", {
            {Name = "{defcon}", Replacement = tostring(RDV.DEFCON.LIST[level].Name or '')},
            {Name = "{player}", Replacement = getDisplayName(actor)}
        })
    else
        message = RDV.DEFCON.GetLanguage("defconLevelChanged", {{Name = "{defcon}", Replacement = tostring(RDV.DEFCON.LIST[level].Name or '')}})
    end

    chat.AddText(COL_CYAN, "[État opérationnel] ", COL_TEXT, message)
	playCode(level, revision)
    hook.Run("RDV.DEFCON.PlayerChangedDefcon", level, actor)
end)

hook.Add("InitPostEntity", "RDV.DEFCON.RequestSync", function()
    if cachedRevision==nil then cacheDefcon(RDV.DEFCON.GetMaxDefcon()) end
    C.Request(64,'missing',{})
    profile:SetNeeded("hud", true)
end)

hook.Add("HUDPaint","RDV.DEFCON.HUD",function()
    local ply=LocalPlayer()
    if not RDV.DEFCON.CanReceiveAlerts(ply) then return end
    if PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply) then return end
    if PPChar and isfunction(PPChar.IsHUDOptionEnabled) and not PPChar.IsHUDOptionEnabled("defcon") then return end
    local actor=C.OwnActor
    if not actor or actor.character_id<=0 or not C.IsReady(1) or authoritativeLevel==nil then return end
    local hud=PP.UI and PP.UI.HUD
    if not hud or not hud.TacticalAlert then return end
	local boot = PPReprint and PPReprint.CharacterHUDBoot
	presentation.bootSerial = boot and boot.kind == "character" and boot.character == actor.character_id
		and boot.characterStart == boot.serial and boot.serial or nil
    presentation.name=currentName
    presentation.description=currentDescription
    presentation.color=PP.UI.Themes.Alert(authoritativeLevel, currentColor)
    if PP.HUD and PP.HUD.DrawWithBobbing then
        PP.HUD.DrawWithBobbing(hud.TacticalAlert,presentation,actor.character_id,transition)
    else
        hud.TacticalAlert(presentation,actor.character_id,transition)
    end
end)

