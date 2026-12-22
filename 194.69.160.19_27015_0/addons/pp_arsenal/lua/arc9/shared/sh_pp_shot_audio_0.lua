-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/shared/sh_pp_shot_audio.lua
-- Les sons de tir sont émis localement pour respecter le volume de chaque
-- auditeur. Le serveur groupe les couches d'un même tick dans un seul message.
local networkName = "ARC9_PP_ShotAudio"
local packedName, readyName = "ARC9_PP_ShotAudioV2", "ARC9_PP_ShotAudioReadyV2"
local aliasBits = 11
local singleplayer = game.SinglePlayer()

local rangeConVar = GetConVar("arc9_shot_range")

function ARC9.GetShotRange()
    return math.Clamp(rangeConVar:GetFloat(), 1, 1000) / ARC9.HUToM
end

local renderedListenerPosition
if CLIENT then
    -- Repli des moteurs sans MainEyePos. Ignorer les rendus des lunettes/RT.
    hook.Add("PreDrawTranslucentRenderables", "ARC9_PP_ShotListenerPosition", function(depth, skybox)
        if depth or skybox or render.GetRenderTarget() != nil then return end
        renderedListenerPosition = EyePos()
    end)
end

function ARC9.GetShotListenerPosition(listener)
    if not IsValid(listener) then return end
    if CLIENT and listener == LocalPlayer() then
        -- EyePos seul peut désigner une lunette render.RenderView hors rendu.
        if MainEyePos then return MainEyePos() end
        if renderedListenerPosition then return renderedListenerPosition end
    end
    local view = listener.GetViewEntity and listener:GetViewEntity()
    if IsValid(view) and view != listener then return view:EyePos() end
    local mode = listener.GetObserverMode and listener:GetObserverMode()
    if mode == 4 or mode == 5 then -- OBS_MODE_IN_EYE / OBS_MODE_CHASE ; pas ROAMING.
        local target = listener:GetObserverTarget()
        if IsValid(target) then return target:EyePos() end
    end
    return listener:EyePos()
end

function ARC9.GetShotRangeGain(weapon, origin, listener)
    listener = listener or (CLIENT and LocalPlayer())
    if not IsValid(listener) then return 0 end
    if IsValid(weapon) and weapon:GetOwner() == listener and listener:IsPlayer() then return 1 end
    local position = ARC9.GetShotListenerPosition(listener)
    origin = IsValid(weapon) and weapon:GetPos() or origin
    if not position or not origin then return 0 end
    local maximum = ARC9.GetShotRange()
    local distanceSquared = position:DistToSqr(origin)
    if distanceSquared >= maximum * maximum then return 0 end
    if distanceSquared <= maximum * maximum * 0.64 then return 1 end
    -- Ne pas remplacer l'atténuation Source : seulement adoucir la frontière.
    local t = (maximum - math.sqrt(distanceSquared)) / (maximum * 0.2)
    return t * t * (3 - 2 * t)
end

local packedPeers, aliasIndex, aliasCount
if SERVER then
    util.AddNetworkString(networkName)
    util.AddNetworkString(packedName)
    util.AddNetworkString(readyName)
    packedPeers, aliasIndex, aliasCount = setmetatable({}, {__mode = "k"}), {}, 0
    net.Receive(readyName, function(bits, ply)
        if bits == 0 and IsValid(ply) and ply:IsPlayer() and not packedPeers[ply] then packedPeers[ply] = {} end
    end)
    hook.Add("PlayerDisconnected", readyName, function(ply) packedPeers[ply] = nil end)
end

local volumeConVar
if CLIENT then
    volumeConVar = CreateClientConVar("arc9_shot_volume", "0.25", true, false,
        "Volume des tirs ARC9 : 0 = muet, 1 = volume d'origine.", 0, 1)
end

function ARC9.GetShotVolume()
    return CLIENT and math.Clamp(volumeConVar:GetFloat(), 0, 1) or 1
end

local function choice(value, default)
    if istable(value) then
        if #value == 2 and type(value[1]) == "number" then
            return math.random(value[1], value[2])
        end
        return value[math.random(#value)] or default
    end
    return value == nil and default or value
end

local function prepare(soundtab)
    local sample = choice(soundtab.sound, "")
    if not isstring(sample) or sample == "" then return end
    local properties = sound.GetProperties(sample)
    local alias = properties and sample
    local level, pitch, volume, channel = soundtab.level or 75,
        choice(soundtab.pitch, 100), soundtab.volume or 1, soundtab.channel or CHAN_AUTO
    if properties then
        -- Les sonscripts écrasent les arguments EmitSound. Résoudre le sample
        -- permet de multiplier leur amplitude réelle sans écraser leur niveau.
        sample = choice(properties.sound, sample)
        level = choice(properties.soundlevel or properties.level, level)
        level = (tonumber(level) or 75) + (tonumber(soundtab.leveldelta) or 0)
        pitch = choice(properties.pitch, pitch)
        volume = volume * (tonumber(choice(properties.volume, 1)) or 1)
        channel = properties.channel or channel
    end
    if not isstring(sample) or sample == "" then return end
    -- Les alias sont courts et déjà partagés ; les chemins des samples ne
    -- sont pas répétés sur le réseau pour chaque couche de chaque tir.
    return {sound = SERVER and alias or sample, level = math.Clamp(tonumber(level) or 75, 0, 255),
        pitch = math.Clamp(tonumber(pitch) or 100, 0, 255),
        volume = math.Clamp(tonumber(volume) or 1, 0, 1), channel = channel,
        flags = soundtab.flags or 0, dsp = soundtab.dsp or 1}
end

local function emitLocal(weapon, origin, entry)
    local amplitude = entry.volume * ARC9.GetShotVolume() * ARC9.GetShotRangeGain(weapon, origin)
    if amplitude <= 0 then return end
    local properties = sound.GetProperties(entry.sound)
    local sample = properties and choice(properties.sound, entry.sound) or entry.sound
    if IsValid(weapon) then
        weapon:EmitSound(sample, entry.level, entry.pitch, amplitude,
            entry.channel, entry.flags, entry.dsp)
    else
        EmitSound(sample, origin, 0, entry.channel, amplitude,
            entry.level, entry.flags, entry.pitch, entry.dsp)
    end
end

local defaultRangeGain = ARC9.GetShotRangeGain

local function writeAlias(name, dictionaries, announced)
    local id = aliasIndex[name]
    if not id and aliasCount < 2 ^ aliasBits - 1 then
        aliasCount = aliasCount + 1
        id = aliasCount
        aliasIndex[name] = id
    end
    net.WriteUInt(id or 0, aliasBits)
    if not id then
        net.WriteString(name)
        return
    end
    local define = false
    if not announced[id] then
        for _, seen in ipairs(dictionaries) do
            if not seen[id] then define = true break end
        end
        if define then announced[id] = true end
    end
    net.WriteBool(define)
    if define then net.WriteString(name) end
end

local function sendAudio(weapon, batch, recipients, dictionaries)
    local announced = dictionaries and {}
    net.Start(dictionaries and packedName or networkName)
    net.WriteEntity(IsValid(weapon) and weapon or NULL)
    net.WriteVector(batch.origin)
    net.WriteBool(batch.loop)
    net.WriteUInt(#batch.sounds, 6)
    for _, entry in ipairs(batch.sounds) do
        if dictionaries then writeAlias(entry.sound, dictionaries, announced)
        else net.WriteString(entry.sound) end
        net.WriteUInt(entry.level, 8)
        net.WriteUInt(entry.pitch, 8)
        net.WriteFloat(entry.volume)
        net.WriteInt(entry.channel, 16)
        net.WriteUInt(entry.flags, 16)
        net.WriteUInt(entry.dsp, 8)
    end
    net.Send(recipients)
    if announced then
        for id in pairs(announced) do
            for _, seen in ipairs(dictionaries) do seen[id] = true end
        end
    end
end

local function flush(weapon, batch)
    if batch.sent then return end
    batch.sent = true
    if weapon.PPShotAudioBatch == batch then weapon.PPShotAudioBatch = nil end
    local recipients, packed, dictionaries = {}
    local shotOwner = IsValid(batch.owner) and batch.owner:IsPlayer() and batch.owner
    local rangeGain = ARC9.GetShotRangeGain
    local currentOwner, origin, maximumSquared
    if rangeGain == defaultRangeGain then
        local validWeapon = IsValid(weapon)
        currentOwner = validWeapon and weapon:GetOwner()
        origin = validWeapon and weapon:GetPos() or batch.origin
        local maximum = ARC9.GetShotRange()
        if maximum > 0 then maximumSquared = maximum * maximum end
    end
    for _, listener in ipairs(player.GetAll()) do
        local audible
        if listener == shotOwner then
            audible = singleplayer
        elseif not maximumSquared then
            audible = rangeGain(weapon, batch.origin, listener) > 0
        elseif IsValid(listener) then
            if listener == currentOwner and listener:IsPlayer() then
                audible = true
            else
                local position = ARC9.GetShotListenerPosition(listener)
                audible = position and origin and position:DistToSqr(origin) < maximumSquared
            end
        end
        if audible then
            local seen = packedPeers[listener]
            if seen then
                if not packed then packed, dictionaries = {}, {} end
                packed[#packed + 1], dictionaries[#dictionaries + 1] = listener, seen
            else
                recipients[#recipients + 1] = listener
            end
        end
    end
    if #recipients > 0 then sendAudio(weapon, batch, recipients) end
    if packed then sendAudio(weapon, batch, packed, dictionaries) end
end

function ARC9.HandleShotSound(weapon, soundtab)
    if not soundtab or not isstring(soundtab.name) then return false end
    local shooting = string.sub(soundtab.name, 1, 5) == "shoot"
    -- Certaines armes jouent le premier sample du tir via TriggerDownSound.
    if not shooting and soundtab.name != "triggerdown"
        and soundtab.name != "triggerup" then return false end
    local entry = prepare(soundtab)
    if not entry then return true end
    if CLIENT then
        emitLocal(weapon, weapon:GetPos(), entry)
        return true
    end
    local batch = weapon.PPShotAudioBatch
    if not batch then
        batch = {sounds = {}, owner = weapon:GetOwner(), origin = weapon:GetPos(), loop = false}
        weapon.PPShotAudioBatch = batch
        timer.Simple(0, function() flush(weapon, batch) end)
    end
    batch.sounds[#batch.sounds + 1] = entry
    if shooting and string.sub(soundtab.name, 1, 13) != "shootlooptail" then batch.loop = true end
    if #batch.sounds >= 32 then flush(weapon, batch) end
    return true
end

if CLIENT then
    local activeLoops = setmetatable({}, {__mode = "k"})
    ARC9.PPShotAudioAliasesV2 = ARC9.PPShotAudioAliasesV2 or {}
    local receivedAliases = ARC9.PPShotAudioAliasesV2
    local function readAlias()
        local id = net.ReadUInt(aliasBits)
        if id == 0 then return net.ReadString() end
        if net.ReadBool() then receivedAliases[id] = net.ReadString() end
        return receivedAliases[id]
    end

    local function receiveAudio(packed)
        local weapon, origin = net.ReadEntity(), net.ReadVector()
        local firing = net.ReadBool()
        local count = net.ReadUInt(6)
        for _ = 1, count do
            local name
            if packed then name = readAlias() else name = net.ReadString() end
            local entry = {sound = name, level = net.ReadUInt(8),
                pitch = net.ReadUInt(8), volume = net.ReadFloat(),
                channel = net.ReadInt(16), flags = net.ReadUInt(16), dsp = net.ReadUInt(8)}
            if name then emitLocal(weapon, origin, entry) end
        end
        if firing and IsValid(weapon) and weapon.ARC9 and weapon.StartLoop
            and ARC9.GetShotRangeGain(weapon, origin) > 0 then
            local rpm = weapon:GetProcessedValue("RPM", true) or 600
            weapon.PPShotLoopUntil = CurTime() + math.max(0.1, 60 / math.max(rpm, 1)) + 0.05
            weapon:StartLoop()
            if weapon.LoopingSound then activeLoops[weapon] = true end
        end
    end
    net.Receive(networkName, function() receiveAudio(false) end)
    net.Receive(packedName, function() receiveAudio(true) end)
    local function announceReady()
        if (util.NetworkStringToID(readyName) or 0) <= 0 then return end
        net.Start(readyName)
        net.SendToServer()
    end
    hook.Add("InitPostEntity", readyName, announceReady)
    if IsValid(LocalPlayer()) then timer.Simple(0, announceReady) end
    hook.Add("Think", "ARC9_PP_RemoteShotLoops", function()
        for weapon in pairs(activeLoops) do
            if not IsValid(weapon) then
                activeLoops[weapon] = nil
            elseif not weapon.LoopingSound then
                activeLoops[weapon] = nil
            else
                weapon:ThinkLoopingSound()
                if not weapon.LoopingSound then activeLoops[weapon] = nil end
            end
        end
    end)
end

