-- oink.industries
-- lua source: addons/pp_access/lua/pp/access/modules/doors/cl_hacking.lua
PPAccess = PPAccess or {}
PPAccess.HackClient = PPAccess.HackClient or {
    active = nil,
    alerts = {},
    trackers = {},
    notices = {},
}

local HC = (PPAccess.Config and PPAccess.Config.Hacking) or {}
if not PP or not PP.UI or not PP.UI.ExtensionsLoaded then include("pp/interface/modules/panels/bootstrap.lua") end
local H=PP.UI.HUD
local intrusionIcon = PP.UI.IconMaterial("fimnet_intrusion") and "fimnet_intrusion" or "alert"
local function reloadIntrusion()
	if intrusionIcon == "fimnet_intrusion" then return end
	timer.Simple(0, function()
		if PP.UI.IconMaterial("fimnet_intrusion") then intrusionIcon = "fimnet_intrusion" end
	end)
end
hook.Add("PP.Workshop.Mounted", "pp/hack/refresh", reloadIntrusion)
hook.Add("GameContentChanged", "pp/hack/refresh", reloadIntrusion)
local pendingStart
local alertKinds={counter_pending=true,counter_forced=true,jammed=true,hack_cooldown=true,hack_protected=true}
local blockedMove=bit.bor(IN_FORWARD,IN_BACK,IN_MOVELEFT,IN_MOVERIGHT,IN_SPEED,IN_WALK,IN_LEFT,IN_RIGHT)
local turnInput=bit.bor(IN_LEFT,IN_RIGHT)
local function matchesActor(actor)
    local critical = PP_Core and PP_Core.Critical
    local ply = LocalPlayer()
    return critical and critical.OwnActor and IsValid(ply) and actor
        and ply:UserID() == actor.user_id and ply:SteamID64() == actor.steam_id
        and critical.SameActor(actor, critical.OwnActor)
end

local cachedKeyToStep = {}
local nextBindRefresh = 0

local function addKey(map, code, step)
    if isnumber(code) and code > 0 then map[code] = step end
end

local function keyNameToCode(name)
    name = tostring(name or "")
    if name == "" then return nil end

    if input and input.GetKeyCode then
        local ok, code = pcall(input.GetKeyCode, name)
        if ok and isnumber(code) and code > 0 then return code end
        ok, code = pcall(input.GetKeyCode, string.upper(name))
        if ok and isnumber(code) and code > 0 then return code end
    end

    local normalized = string.upper(name)
    normalized = string.Replace(normalized, " ", "_")
    normalized = string.Replace(normalized, "-", "_")
    return _G["KEY_" .. normalized]
end

local function addBinding(map, command, step)
    if not input or not input.LookupBinding then return end
    local binding = input.LookupBinding(command)
    if not binding or binding == "" then return end

    for keyName in string.gmatch(tostring(binding), "[^%s]+") do
        addKey(map, keyNameToCode(keyName), step)
    end
end

local function rebuildKeyMap()
    local map = {}

    addBinding(map, "+forward", 1)
    addBinding(map, "+moveleft", 2)
    addBinding(map, "+back", 3)
    addBinding(map, "+moveright", 4)

    addKey(map, KEY_UP, 1)
    addKey(map, KEY_LEFT, 2)
    addKey(map, KEY_DOWN, 3)
    addKey(map, KEY_RIGHT, 4)

    cachedKeyToStep = map
    nextBindRefresh = CurTime() + 1.0
end

local function stepForButton(button)
    if CurTime() >= nextBindRefresh then rebuildKeyMap() end
    return cachedKeyToStep[button]
end

local function resetSequenceAfterError(active)
    if not active then return end
    active.round = active.round + 1
    active.sequence = active.rounds[active.round + 1]
    active.index = 1
    active.heldButtons = {}
    active.heldSteps = {}

    active.sequenceResetAt = CurTime()
    active.sequenceVersion = (active.sequenceVersion or 0) + 1
end

local function addNotice(data)
    data = data or {}
    data.start = CurTime()
    data.expire = tonumber(data.expire or 0) > 0 and data.expire or CurTime() + 5
    local notices=PPAccess.HackClient.notices
    if alertKinds[data.kind] then
        for i=#notices,1,-1 do
            if notices[i].kind==data.kind then table.remove(notices,i) end
        end
    end
    table.insert(notices,data)
end
local function localPlayerHasHackTool()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local cls = ((PPAccess.Config and PPAccess.Config.Hacking) or {}).WeaponClass or "weapon_pp_access_hacker"
    if lp.HasWeapon and lp:HasWeapon(cls) then return true end
    return false
end

local function clearHackToolNotices()
    PPAccess.HackClient.notices = {}
end

local function finishActive(success, reason)
    local active = PPAccess.HackClient.active
    if not active or active.sent then return end
    active.sent = true
    active.awaiting = true
end

local function cancelActiveHack()
    local active = PPAccess.HackClient.active
    if not active or active.sent or active.mode ~= "hack" then return end
    active.sent = true

    net.Start("pp_access_hack_cancel")
        net.WriteString(active.token or "")
    net.SendToServer()

    PPAccess.HackClient.active = nil
end

local function applySequenceTiming(active)
    if not active then return end
    local len = #(active.sequence or {})
    active.duration = math.max(2, len * 2)
    active.start = CurTime()
    active.expire = CurTime() + active.duration
end

local function processStepInput(active, step)
    if not active or active.sent or not step then return end
    if not matchesActor(active.actor) then PPAccess.HackClient.active = nil return end
    if step < 1 or step > 4 or step ~= math.floor(step) then return end
    net.Start("pp_access_hack_input")
    net.WriteString(active.token)
    net.WriteUInt(active.round, 8)
    net.WriteUInt(active.index, 8)
    net.WriteUInt(step, 3)
    net.SendToServer()

    local expected = active.sequence[active.index]
    if step == expected then
        active.index = active.index + 1
        surface.PlaySound("buttons/button15.wav")
        if active.index > #active.sequence then
            finishActive(true, "")
        end
    else
        active.errors = (active.errors or 0) + 1
        surface.PlaySound("buttons/button10.wav")
        if active.errors > (active.maxErrors or 3) then
            finishActive(false, "Séquence incorrecte")
        else
            resetSequenceAfterError(active)
            applySequenceTiming(active)
        end
    end
end

local function beginChallenge(data)
    if not istable(data) or data.protocol ~= 2 or not isstring(data.token) or #data.token < 1 or #data.token > 64
        or not istable(data.rounds) or not isnumber(data.maxErrors) or data.maxErrors < 0 or data.maxErrors > 16
        or data.maxErrors ~= math.floor(data.maxErrors) or #data.rounds ~= data.maxErrors + 1 then return end
    local critical = PP_Core and PP_Core.Critical
    if not critical or not critical.ValidActor(data.actor) then return end
    for _, sequence in ipairs(data.rounds) do
        if not istable(sequence) or #sequence < 1 or #sequence > 64 then return end
        for _, step in ipairs(sequence) do if not isnumber(step) or step < 1 or step > 4 or step ~= math.floor(step) then return end end
    end
    if not critical.OwnActor then pendingStart = data return end
    if not matchesActor(data.actor) then return end
    if not isnumber(data.expire) or CurTime() > data.expire + .25 then return end
    pendingStart = nil
    data.start = CurTime()
    data.duration = tonumber(data.duration or 30) or 30
    data.expire = tonumber(data.expire or 0) > 0 and data.expire or (CurTime() + data.duration)
    data.index = 1
    data.errors = 0
    data.round = 0
    data.actor = table.Copy(data.actor)
    data.sequenceMin = tonumber(data.sequenceMin or HC.SequenceMin or 5) or 5
    data.sequenceMax = tonumber(data.sequenceMax or HC.SequenceMax or 15) or 15
    data.sequence = data.rounds[1]
    data.maxErrors = tonumber(data.maxErrors or 3) or 3
    data.buttonDownState = {}
    data.heldButtons = {}
    data.heldSteps = {}
    data.viewAngles=LocalPlayer():EyeAngles()
    if data.mode == "counter" then
        for i = #PPAccess.HackClient.notices, 1, -1 do
            local n = PPAccess.HackClient.notices[i]
            if n and (n.kind == "counter_pending" or n.kind == "counter_forced") then
                table.remove(PPAccess.HackClient.notices, i)
            end
        end
    end
    PPAccess.HackClient.active = data
    surface.PlaySound(PPAccess.FIMNetSound("breach","buttons/lightswitch2.wav"))
end

net.Receive("pp_access_hack_start", function()
    beginChallenge(net.ReadTable())
end)

net.Receive("pp_access_hack_state", function()
    local data = net.ReadTable()
    local active = PPAccess.HackClient.active
    if not istable(data) or data.protocol ~= 2 or not active or data.token ~= active.token or not matchesActor(active.actor) then return end
    if data.finished then
        active.sent = true
        PPAccess.HackClient.active = nil
        if data.reason~="Protocole annulé" and (active.mode=="counter" or not data.success) then
            surface.PlaySound(data.success and PPAccess.FIMNetSound("complete",HC.SuccessSound or "buttons/button9.wav")
                or (HC.FailSound or "buttons/button10.wav"))
        end
        return
    end
    if not isnumber(data.round) or data.round ~= math.floor(data.round) or data.round < 0 or data.round > active.maxErrors
        or not isnumber(data.index) or data.index ~= math.floor(data.index) or data.index < 1
        or not isnumber(data.errors) or data.errors < 0 or data.errors > active.maxErrors then return end
    local sequence = active.rounds[data.round + 1]
    if not sequence or data.index > #sequence + 1 or not isnumber(data.expire) or not isnumber(data.duration) then return end
    active.round, active.sequence, active.index, active.errors = data.round, sequence, data.index, data.errors
    active.expire, active.duration = data.expire, data.duration
    active.sent, active.awaiting = false, false
end)

hook.Add("PP_Critical_ActorChanged", "PPAccess_Hacking_Actor", function(ply)
    if ply ~= LocalPlayer() then return end
    local active = PPAccess.HackClient.active
    if active and not matchesActor(active.actor) then PPAccess.HackClient.active = nil end
    local pending = pendingStart
    pendingStart = nil
    if pending then beginChallenge(pending) end
end)

net.Receive("pp_access_hack_alert", function()
    local data = net.ReadTable() or {}
    data.start = CurTime()
    data.expire = tonumber(data.expire or 0) > 0 and data.expire or CurTime() + 60
    table.insert(PPAccess.HackClient.alerts, data)
    surface.PlaySound(PPAccess.FIMNetSound("alert",HC.AlarmSound or "ambient/alarms/klaxon1.wav"))
end)

net.Receive("pp_access_hack_tracker", function()
    local data = net.ReadTable() or {}
    data.expire = tonumber(data.expire or 0) > 0 and data.expire or CurTime() + 2
    data.start = CurTime()
    local id = tostring(data.steamid64 or data.hacker or #PPAccess.HackClient.trackers + 1)
    if data.clear then PPAccess.HackClient.trackers[id] = nil return end
    PPAccess.HackClient.trackers[id] = data
end)

net.Receive("pp_access_hack_notice", function()
    local data = net.ReadTable() or {}
    if data.clearKind then
        for i = #PPAccess.HackClient.notices, 1, -1 do
            if PPAccess.HackClient.notices[i] and PPAccess.HackClient.notices[i].kind == data.clearKind then
                table.remove(PPAccess.HackClient.notices, i)
            end
        end
        return
    end

    if data.allowWithoutTool ~= true and not localPlayerHasHackTool() then return end

    addNotice(data)
    if data.kind == "jammed" then surface.PlaySound(HC.JammedSound or "ambient/energy/zap1.wav") end
    if data.kind == "counter_pending" or data.kind == "counter_forced" then
        surface.PlaySound(PPAccess.FIMNetSound("alert",HC.CounterAlarmSound or "npc/roller/mine/rmine_taunt1.wav"))
    end
end)

hook.Remove("PlayerButtonUp","PPAccess_Hacking_PlayerButtonUp")
hook.Remove("PlayerButtonDown","PPAccess_Hacking_PlayerButtonDown")

local function isPhysicalButtonDown(button)
    if input and input.IsButtonDown then
        local ok, down = pcall(input.IsButtonDown, button)
        if ok then return down == true end
    end
    if input and input.IsKeyDown then
        local ok, down = pcall(input.IsKeyDown, button)
        if ok then return down == true end
    end
    return false
end

local function rightMouseDown()
    if input and input.IsMouseDown then
        local ok, down = pcall(input.IsMouseDown, MOUSE_RIGHT)
        if ok then return down == true end
    end
    return isPhysicalButtonDown(MOUSE_RIGHT)
end

hook.Add("Think", "PPAccess_Hacking_InputPolling", function()
    local active = PPAccess.HackClient.active
    if not active then return end

	if not matchesActor(active.actor) or CurTime() > active.expire + 1 then
		PPAccess.HackClient.active = nil
		return
	end
	if CurTime() >= active.expire then finishActive(false, "Temps dépassé") return end
    if CurTime() >= nextBindRefresh then rebuildKeyMap() end

    active.buttonDownState = active.buttonDownState or {}
    local newSteps = {}

    for button, step in pairs(cachedKeyToStep or {}) do
        local down = isPhysicalButtonDown(button)
        local wasDown = active.buttonDownState[button] == true
        if down and not wasDown then
            newSteps[#newSteps + 1] = step
        end
        active.buttonDownState[button] = down
    end

    if #newSteps > 0 then
        processStepInput(active, newSteps[1])
        if active.sent then return end
    end

    local rightDown = rightMouseDown()
    local wasRight = active.buttonDownState.__mouse_right == true
    if rightDown and not wasRight and active.mode == "hack" then
        cancelActiveHack()
        return
    end
    active.buttonDownState.__mouse_right = rightDown
end)

hook.Add("CreateMove", "PPAccess_Hacking_BlockMovementDuringMinigame", function(cmd)
    local active = PPAccess.HackClient.active
    if not active then return end

    local buttons = cmd:GetButtons()
    local arrowDown=bit.band(buttons,turnInput)~=0 or isPhysicalButtonDown(KEY_LEFT) or isPhysicalButtonDown(KEY_RIGHT)
        or isPhysicalButtonDown(KEY_UP) or isPhysicalButtonDown(KEY_DOWN)
    if arrowDown then
        if active.viewAngles then cmd:SetViewAngles(active.viewAngles) end
    else
        active.viewAngles=cmd:GetViewAngles()
    end
    cmd:SetForwardMove(0)
    cmd:SetSideMove(0)
    cmd:SetUpMove(0)
    cmd:SetButtons(bit.band(buttons,bit.bnot(blockedMove)))

    local rightDown=bit.band(buttons,IN_ATTACK2)~=0
    if rightDown and not active.__cmRightWasDown and active.mode=="hack" then cancelActiveHack() end
    active.__cmRightWasDown=rightDown
end)

hook.Add("PostDrawTranslucentRenderables", "pp/access/challenge", function(depth, sky, sky3D)
	if depth or sky3D or (sky and sky3D == nil) or render.GetRenderTarget() or gui.IsGameUIVisible() then return end
	local active = PPAccess.HackClient.active
	if not active or not matchesActor(active.actor) then return end
	if not active.board then
		local position = active.point or EyePos() + EyeAngles():Forward() * 38
		active.board = PP.UI.WorldChallenge(active.anchor, position, function(board)
			H.SequenceChallenge(board, active)
		end)
	end
	if active.mode == "counter" then
		active.board.point = EyePos() + EyeAngles():Forward() * 38
	end
	active.board:Draw()
end)

local function drawMarker(pos,label,sub,icon)
    if not isvector(pos) then return end
    H.WorldMarker(pos:ToScreen(),label,sub,"danger",icon)
end

local function drawAlerts(after)
    local now = CurTime()
    local headline
    for i = #PPAccess.HackClient.alerts, 1, -1 do
        local alert = PPAccess.HackClient.alerts[i]
        if not alert or (alert.expire or 0) <= now then
            table.remove(PPAccess.HackClient.alerts, i)
        else
            local remain = math.ceil((alert.expire or now) - now)
            drawMarker(alert.pos, "Tentative de piratage", tostring(remain) .. " s", intrusionIcon)
            if not headline then headline=alert end
        end
    end

    if headline then
        local remain=math.max(0,headline.expire-now)
        local duration=math.max(.1,tonumber(headline.duration) or headline.expire-headline.start)
        H.FIMNetBanner("door_alert","INTRUSION DÉTECTÉE",headline.label,"danger","alert",after,
            math.Clamp(remain/.25,0,1),math.ceil(remain).." s",H.FIMNetProgress(remain,duration))
    end

    local lp = LocalPlayer()
    local cfg = (PPAccess and PPAccess.Config and PPAccess.Config.Hacking) or {}
    for id, tr in pairs(PPAccess.HackClient.trackers or {}) do
        if not tr or (tr.expire or 0) <= now then
            PPAccess.HackClient.trackers[id] = nil
        else
            local maxDist = tonumber(tr.maxDistance or cfg.TrackerMaxDistance or 0) or 0
            local pos = tr.pos
            if maxDist > 0 and isvector(pos) and IsValid(lp) and lp:WorldSpaceCenter():DistToSqr(pos) > (maxDist * maxDist) then

            else
                drawMarker(pos,"Hacker localisé",tostring(tr.hacker or "Inconnu"),"fimnet_beacon")
            end
        end
    end
end

local function drawNotices(after)
    if not PPAccess.HackClient.active and not localPlayerHasHackTool() then
        if #PPAccess.HackClient.notices>0 then clearHackToolNotices() end
        return
    end
    local list=PPAccess.HackClient.notices
    local now=CurTime()
    for i=#list,1,-1 do if not list[i] or (list[i].expire or 0)<=now then table.remove(list,i) end end
    local notices={}
    local counter,refusal
    for _,notice in ipairs(list) do
        if notice.kind=="hack_cooldown" or notice.kind=="hack_protected" then
            refusal=notice
        elseif alertKinds[notice.kind] then
            counter=notice
        else
            local remain=math.max(0,notice.expire-now)
            local duration=tonumber(notice.duration) or notice.expire-notice.start
            notices[#notices+1]={title=tostring(notice.title or "FIMNet"),text=notice.text or "",
                remaining=notice.countdown and remain or nil,progress=H.FIMNetProgress(remain,duration),
                opacity=math.Clamp(remain/.25,0,1)}
        end
    end
    H.NoticeStack(notices)
    local function drawNotice(id,alert,anchor)
        if not alert then return anchor end
        local remain=math.max(0,alert.expire-now)
        local duration=math.max(.1,tonumber(alert.duration) or alert.expire-alert.start)
        return H.FIMNetBanner(id,alert.title or "ALERTE FIMNET",alert.text,
            "danger","alert",anchor,math.Clamp(remain/.25,0,1),alert.countdown and math.ceil(remain).." s" or nil,
            H.FIMNetProgress(remain,duration))
    end
    return drawNotice("hack_refusal",refusal,drawNotice("counter_alert",counter,after))
end

hook.Add("HUDPaint", "PPAccess_Hacking_HUDPaint", function()
    local hud,ply=PP.HUD,LocalPlayer()
	if hud and hud.IsGameplayHUDVisible and not hud.IsGameplayHUDVisible(ply) then return end
	local after = PPAccess.DrawScanNotice()
	after = drawNotices(after) or after
	drawAlerts(after)
end)

