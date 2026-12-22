-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/voicezones/cl_init.lua
net.Receive("aradio:NetworkAreaSync", function()
    local c = net.ReadUInt(10)
    aradio.NetworkAreas = {}

    for i= 1, c do
        local origin = net.ReadVector()
        local ang = net.ReadAngle()
        local size = net.ReadUInt(16)
        local isNetwork = net.ReadBool()

        table.insert(aradio.NetworkAreas, {
            origin = origin,
            ang = ang,
            size = size,
            isNetwork = isNetwork,
            min = Vector(-size, -size, -size),
        })
    end

    aradio.NetworkAreasBackup = table.Copy(aradio.NetworkAreas)
end)

net.Receive("aradio:NetworkChange", function()
    aradio.noSignal = not net.ReadBool()
    if isfunction(aradio.PPReconcileNetworkAudio) then
        aradio.PPReconcileNetworkAudio()
    end
end)

local audio = aradio._PPNetworkAudio or {}
aradio._PPNetworkAudio = audio
local timerName = "aradio:LoopNoSignalSound"
local soundPath = "akulla/radio/nosignal.mp3"

local function diagnose(code)
    audio.diagnostic = code
    audio.diagnosticCount = math.min((audio.diagnosticCount or 0) + 1, 32)
end

local durationOK, sDuration = pcall(SoundDuration, soundPath)
if not durationOK then diagnose("duration") end
if not durationOK or type(sDuration) ~= "number" or not (sDuration > 0 and sDuration < math.huge) then
    sDuration = nil
end

local function stopPatch(patch)
    local ok = pcall(function() patch:Stop() end)
    if not ok then diagnose("stop") end
end

local function release(token)
    if token == nil or audio.token ~= token then return end
    local patch = audio.patch
    audio.weapon = nil
    audio.patch = nil
    audio.token = nil
    if patch and aradio.noSignalSound == patch then aradio.noSignalSound = nil end
    if audio.timerToken == token then
        audio.timerToken = nil
        local ok = pcall(timer.Remove, timerName)
        if not ok then diagnose("timer-remove") end
    end
    if patch then stopPatch(patch) end
end

local function effect(token, code, callback)
    if audio.token ~= token then return false end
    local ok = pcall(callback)
    if not ok then
        diagnose(code)
        release(token)
        return false
    end
    return audio.token == token
end

local function activeRadio()
    local player = LocalPlayer()
    if not IsValid(player) then return end
    if PPGM.RadioPolicy:IsRadioPlayer(player) then return player end
end

local function reconcile(weapon, leaving, pulseToken, scope)
    if pulseToken ~= nil and audio.token ~= pulseToken then return end
    if leaving then
        if weapon ~= nil and audio.weapon == weapon then release(audio.token) end
        return
    end
    if not aradio.noSignal or not sDuration then
        release(audio.token)
        return
    end
    local current = activeRadio()
    if audio.token and (not current or audio.weapon ~= current or audio.patch and aradio.noSignalSound ~= audio.patch) then
        release(audio.token)
        if not aradio.noSignal or not sDuration then return end
        current = activeRadio()
    end
    if not current or weapon ~= nil and weapon ~= current then return end
    if pulseToken ~= nil then
        if audio.token ~= pulseToken or not audio.patch then return end
        local patch = audio.patch
        if not effect(pulseToken, "pulse-stop", function() patch:Stop() end) then return end
        effect(pulseToken, "pulse-play", function() patch:PlayEx(0.05, 100) end)
        return
    end
    if audio.token then return end
    if aradio.noSignalSound ~= nil then
        diagnose("foreign-mirror")
        return
    end
    local token = {}
    audio.token = token
    audio.weapon = current
    scope.token = token
    local ok, patch = pcall(CreateSound, current, soundPath)
    if audio.token ~= token then
        if ok and patch and patch ~= audio.patch and patch ~= aradio.noSignalSound then stopPatch(patch) end
        return
    end
    if not ok or not patch then
        diagnose("create")
        release(token)
        return
    end
    audio.patch = patch
    if aradio.noSignalSound ~= nil then
        diagnose("foreign-mirror")
        release(token)
        return
    end
    aradio.noSignalSound = patch
    if not effect(token, "play", function() patch:PlayEx(0.05, 100) end) then return end
    if not effect(token, "level", function() patch:SetSoundLevel(0) end) then return end
    audio.timerToken = token
    effect(token, "timer-create", function()
        timer.Create(timerName, sDuration, 0, function()
            local currentReconcile = aradio.PPReconcileNetworkAudio
            if isfunction(currentReconcile) then currentReconcile(nil, false, token) end
        end)
    end)
end

function aradio.PPReconcileNetworkAudio(weapon, leaving, pulseToken)
    if pulseToken ~= nil and audio.token ~= pulseToken then return end
    local scope = {token = audio.token}
    local ok = pcall(reconcile, weapon, leaving, pulseToken, scope)
    if not ok then
        diagnose("reconcile")
        release(scope.token)
    end
end

hook.Add("InitPostEntity", "aradio:ReconcileNetworkAudio", function()
    aradio.PPReconcileNetworkAudio()
end)

aradio.PPReconcileNetworkAudio()

