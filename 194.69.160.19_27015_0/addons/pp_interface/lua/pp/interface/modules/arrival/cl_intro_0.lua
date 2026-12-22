-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/arrival/cl_intro.lua
local I = PPCharacterIntro
include("pp/interface/modules/arrival/cl_audio.lua")
local enabled = CreateClientConVar("mw_intro_enable", "1", true, false)
local sounds = CreateClientConVar("pp_intro_sounds", "1", true, false)
local hang = CreateClientConVar("pp_intro_hangtime", tostring(I.Config.HangTime), true, false)
local pending, active, lastTick
local update, drawIntro
if not (PP and PP.UI and PP.UI.Loaded) then include("pp/interface/modules/panels/bootstrap.lua") end

local function cancel()
    I.StopIntroSounds()
    pending, active = nil, nil
    hook.Remove("Think", "PPCharacterIntro.Update")
    hook.Remove("HUDPaint", "PPCharacterIntro.Draw")
end

local function localCharacterID()
    local ply = LocalPlayer()
    if not IsValid(ply) then return 0 end
    if PPChar and PPChar.ReadPlayerState then return PPChar.ReadPlayerState(ply, "PPChar_CharacterID", 0) end
    if Aden_DC and Aden_DC.getCharacterID then
        local id = tonumber(Aden_DC:getCharacterID(ply))
        if id and id > 0 then return id end
    end
    return ply:GetNWInt("PPChar_CharacterID", 0)
end

local function visible()
    local menu = Aden_DC and Aden_DC.ClientSideMenu
    if menu and (menu.isExit or IsValid(menu.frame) or IsValid(menu.playerRagdoll)) then return false end
    if not PP or not PP.HUD or not PP.HUD.IsGameplayHUDVisible then return false end
    return PP.HUD.IsGameplayHUDVisible(LocalPlayer())
end

local function mapName()
    local raw = game.GetMap()
    local configured = I.CleanText(I.Config.MapNames[raw])
    if configured ~= "" then return configured end

    if sql.TableExists("mw_intro_maps") then
        local rows = sql.Query("SELECT nice_name FROM mw_intro_maps WHERE map_name = " .. sql.SQLStr(raw))
        if istable(rows) and rows[1] and I.CleanText(rows[1].nice_name) ~= "" then return I.CleanText(rows[1].nice_name) end
    end
    if raw:find("trainstation", 1, true) or raw:find("c17", 1, true) then return "Cité 17" end
    if raw:find("citadel", 1, true) then return "Citadelle" end
    if raw:find("canals", 1, true) then return "Canaux" end
    if raw:find("town", 1, true) then return "Ravenholm" end
    return raw
end

local function currentLayout()
    local chatRect

    if chat.GetChatBoxPos and chat.GetChatBoxSize then
        local x, y = chat.GetChatBoxPos()
        local w, h = chat.GetChatBoxSize()
        if tonumber(x) and tonumber(y) and tonumber(w) and tonumber(h) then
            chatRect = {x=x, y=y, w=w, h=h}
        end
    end
    if PP.HUD.IsCustomEnabled and PP.HUD.IsCustomEnabled("ChatBox") then
        local cfg = PP.HUD.Config.ChatBox or {}
        chatRect = {x=PP.HUD.Config.Layout.SafeZone or 22,
            y=ScrH()-(cfg.BottomClearance or 240)-(cfg.Height or 250), w=cfg.Width or 520, h=cfg.Height or 250}
    end
    local layout = PP.UI.HUD.IntroLayout(chatRect)
    if not layout then return end

    local world = vgui.GetWorldPanel()
    for _, panel in ipairs(IsValid(world) and world:GetChildren() or {}) do
        if panel.PPReporterName ~= nil and panel:IsVisible() then
            local x, y = panel:LocalToScreen(0, 0)
            if x < layout.x + layout.w and x + panel:GetWide() > layout.x
                and y < layout.y + layout.h and y + panel:GetTall() > layout.y then return end
        end
    end
    return layout
end

local function preparePages(state, layout)
    local key = layout.w .. ":" .. layout.capacity .. ":" .. PP.UI.Font("caption")
    if state.layoutKey == key then return end
    state.pages = PP.UI.IntroPages(state.lines, layout)
    state.layoutKey, state.page, state.elapsed = key, 1, 0
end

local function queue(id, identity, actor)
    if not I.Config.Enabled or not enabled:GetBool() or id <= 0 then return end
    local ply=LocalPlayer()
    if not actor or not IsValid(ply) or actor.user_id~=ply:UserID() or actor.steam_id~=ply:SteamID64() or I.ActorObsolete(actor,I.Critical().Actor(ply)) then return end
    cancel()
    lastTick = RealTime()
    pending = {id=id,identity=identity,actor=actor,expires=lastTick+I.Config.RankWaitTimeout+I.Config.ReadyDelay}
    hook.Add("Think", "PPCharacterIntro.Update", update)
    hook.Add("HUDPaint", "PPCharacterIntro.Draw", drawIntro)
end

hook.Add("PP_Critical_ActorChanged","PPCharacterIntro.ActorChanged",function(ply,actor)
    local state=active or pending
    if ply==LocalPlayer() and state and (active and not I.ActorCurrent(ply,state.actor) or I.ActorObsolete(state.actor,actor)) then cancel() end
end)

hook.Add("PPChar_CharacterMenuOpened", "PPCharacterIntro.CancelOld", cancel)
hook.Add("PreCleanupMap", "PPCharacterIntro.CancelOld", cancel)
hook.Add("ShutDown", "PPCharacterIntro.CancelOld", cancel)
hook.Remove("PPChar_SelectionAnimationFinished", "PPCharacterIntro.AnimationFinished")
cancel()

update = function()
    I.UpdateIntroSounds()
    local now = RealTime()
    local dt = math.Clamp(now - lastTick, 0, 0.1)
    lastTick = now
    if PPReprint and PPReprint.IsDownedHUD and PPReprint.IsDownedHUD(LocalPlayer()) then cancel() return end
    if not enabled:GetBool() or not I.Config.Enabled then cancel() return end
    local state = active or pending
    if not state then cancel() return end
    if active and not I.ActorCurrent(LocalPlayer(),active.actor) then cancel() return end
    if pending and now>=pending.expires then
        chat.AddText(PP.UI.Color("secondary"),"[Introduction] Introduction annulée : sélection non synchronisée.")
        cancel() return
    end
    if not visible() then
        I.StopIntroSounds()
        if pending then pending.readyAt = nil end
        return
    end
    if pending and not I.ActorCurrent(LocalPlayer(),pending.actor) then return end
    local layout = currentLayout()
    if not layout then return end
    if pending then
        pending.readyAt = pending.readyAt or now + math.max(0, I.Config.ReadyDelay)
        if now < pending.readyAt then return end
        local info = pending.identity
        active = {id=pending.id, actor=pending.actor, lines=I.BuildLines(info, mapName(), os.date("%H:%M:%S")), elapsed=0}
        pending = nil
    end
    preparePages(active, layout)
    active.layout = layout

    if PPReprint and PPReprint.GetHUDBootContext and PPReprint.GetModuleBoot then
        local strength, elapsed, printing = PPReprint.GetHUDBootContext()
        local start = PPReprint.GetModuleBoot("PPCharacterIntro.Draw", elapsed)
        if strength > 0 and printing and elapsed < start then return end
    end
    active.elapsed = active.elapsed + dt
end

drawIntro = function()
    if not active or not active.pages or not visible() then return end
    local layout = currentLayout()
    if not layout then return end
    preparePages(active, layout)
    local page = active.pages[active.page]
    if not page then cancel() return end
    local done = true
    for index, row in ipairs(page) do
        local hold = math.Clamp(hang:GetFloat(), 1, 15) + math.max(0, tonumber(I.Config.BootExtraHold) or 5)
        local text, phase = PP.UI.IntroRowState(row, index, active.elapsed, hold, I.Config)
        if phase ~= "done" then done = false end
        if phase == "writing" and text ~= row.lastText then
            I.PlayIntroSound("write")
        elseif phase == "fading" and not row.fadeSound then
            row.fadeSound = true
            I.PlayIntroSound("fade")
        end
        row.lastText = text
        PP.UI.HUD.IntroRow(text,layout,index,phase,RealTime())
    end
    if done then
        I.StopIntroSounds()
        active.page, active.elapsed = active.page + 1, 0
        if not active.pages[active.page] then cancel() end
    end
end

local function preview()
    local id = localCharacterID()
    local info = PPChar and PPChar.GetPlayerCharacterInfo and PPChar.GetPlayerCharacterInfo(LocalPlayer())
    if id <= 0 or not info or tonumber(info.id) ~= id then
        chat.AddText(PP.UI.Color("secondary"), "[Introduction] Sélectionnez d'abord un personnage.")
        return
    end
    local actor=I.Critical() and I.CopyActor(I.Critical().Actor(LocalPlayer()))
    if actor and I.ActorCurrent(LocalPlayer(),actor) then queue(id,info,actor) end
end

local function suppressWorkshop()

    hook.Remove("InitPostEntity", "MW_Intro_AutoStart")
    hook.Remove("HUDPaint", "MW_Intro_Draw")
    hook.Remove("AddToolMenuCategories", "MW_Intro_Category")
    hook.Remove("PopulateToolMenu", "MW_Intro_Menu")

    PrepareIntroText = function() end
    concommand.Add("mw_intro", preview)
end
suppressWorkshop()
timer.Simple(0, suppressWorkshop)
hook.Add("InitPostEntity", "PPCharacterIntro.WorkshopCompatibility", suppressWorkshop)
hook.Add("OnReloaded", "PPCharacterIntro.WorkshopReload", function() timer.Simple(0, suppressWorkshop) end)

hook.Add("AddToolMenuCategories", "PPCharacterIntro.Category", function()
    spawnmenu.AddToolCategory("Options", "ProjetPatate", "Projet Patate")
end)
hook.Add("PopulateToolMenu", "PPCharacterIntro.Settings", function()
    spawnmenu.AddToolMenuOption("Options", "ProjetPatate", "MW_Intro_Settings", "Introduction de personnage", "", "", function(panel)
        panel:ClearControls()
        PP.UI.Style(panel)
        panel.Paint=function(_,w,h) PP.UI.Surface(0,0,w,h,"background") end
        local controls=PP.UI.IntroPreferences({
            enabled=enabled:GetBool(),sounds=sounds:GetBool(),hang=hang:GetFloat()
        },function(key,value)
            local names={enabled="mw_intro_enable",sounds="pp_intro_sounds",hang="pp_intro_hangtime"}
            RunConsoleCommand(names[key],isbool(value) and (value and "1" or "0") or tostring(value))
        end,preview)
        controls.Think=function(p)
            p:Refresh({enabled=enabled:GetBool(),sounds=sounds:GetBool(),hang=hang:GetFloat()})
        end
        panel:AddItem(controls)
    end)
end)

