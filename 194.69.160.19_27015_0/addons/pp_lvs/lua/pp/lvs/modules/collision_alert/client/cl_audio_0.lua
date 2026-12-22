-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/collision_alert/client/cl_audio.lua
return function(context)
-- Alerte anticollision + extraits GPWS/TCAS FlightGear (pas de voix de synthese).
-- Aucun son n'est diffuse depuis le serveur : chaque occupant n'entend que ses propres alertes.

local MAX_DISTANCE = 3000
local MIN_SPEED = 500
local SOURCE_UNITS_PER_METER = 52.4934
local SCAN_INTERVAL = 0.05
local GROUND_SCAN_INTERVAL = 0.15
local GROUND_SCAN_DISTANCE = 3500
local SOUND_FILE = "pp_anti_collision/radar_ping.wav"

-- Ces reglages sont purement client et n'affectent pas les autres joueurs.
local voiceEnabled = CreateClientConVar("pp_collision_voice_enabled", "1", true, false, "Activer les alertes vocales anticollision.")
local voiceVolume = CreateClientConVar("pp_collision_voice_volume", "0.85", true, false, "Volume des alertes vocales (0 à 1).", 0, 1)
local chimesEnabled = CreateClientConVar("pp_collision_voice_chime_enabled", "1", true, false, "Activer les bips/chimes d'aviation avant les annonces.")

-- Les WAV de voix sont des enregistrements FlightGear recuperes par l installateur.
-- Aucun faux doublage n est livre dans cet addon.
-- Le signal WHOOP-WHOOP est recree electroniquement et accompagne le PULL UP.
local VOICES = {
    pull_up         = { file = "pull_up.wav",         duration = 2.5, priority = 100, repeatDelay = 3.4, tone = "whoop_whoop.wav", toneLead = 0.92 },
    too_low_terrain = { file = "too_low_terrain.wav", duration = 2.3, priority = 80,  repeatDelay = 4.2, tone = "alert_caution.wav", toneLead = 0.27 },
    terrain         = { file = "terrain.wav",         duration = 2.1, priority = 70,  repeatDelay = 4.0, tone = "alert_caution.wav", toneLead = 0.27 },
    sink_rate       = { file = "sink_rate.wav",       duration = 2.5, priority = 65,  repeatDelay = 4.0, tone = "alert_caution.wav", toneLead = 0.27 },
    traffic         = { file = "traffic.wav",         duration = 2.2, priority = 60,  repeatDelay = 4.0, tone = "alert_traffic.wav", toneLead = 0.35 },
    -- Pas de voix de synthese "OBSTACLE" : un avertissement instrumental uniquement.
    obstacle        = { file = nil,                   duration = 0.5, priority = 50, repeatDelay = 2.5, tone = "alert_caution.wav", toneLead = 0 },
    bank_angle      = { file = "bank_angle.wav",     duration = 2.2, priority = 20,  repeatDelay = 6.0, tone = "alert_caution.wav", toneLead = 0.27 }
}

local state = {
    active = false,
    distance = 0,
    obstacle = vector_origin,
    velocity = vector_origin,
    nextScan = 0,
    nextBeep = 0,
    nextGroundScan = 0,
    groundClearance = math.huge,
    voiceUntil = 0,
    nextVoice = 0,
    activePriority = 0,
    pendingVoice = nil,
    lastVoiceAt = {}
}

local audioPatches = {}
local activeVoicePatch
local activeTonePatch

-- CSoundPatch client de l entite monde = son 2D prive a ce client.
local function getPatch(path)
    local patch = audioPatches[path]
    if patch then return patch end

    patch = CreateSound(game.GetWorld(), path)
    if not patch then return nil end
    patch:SetSoundLevel(0)
    audioPatches[path] = patch
    return patch
end

local function getSoundLength(path, fallback)
    local length = SoundDuration(path)
    if length and length > 0 and length < 20 then return length end
    return fallback
end

local function stopVoice()
    if activeVoicePatch then activeVoicePatch:Stop() end
    if activeTonePatch then activeTonePatch:Stop() end
    activeVoicePatch = nil
    activeTonePatch = nil
    state.pendingVoice = nil
    state.voiceUntil = 0
    state.activePriority = 0
end

local function resetVoiceState()
    stopVoice()
    state.nextVoice = 0
    state.nextGroundScan = 0
    state.groundClearance = math.huge
    state.lastVoiceAt = {}
end

local function resetAlert(clearVehicle)
    state.active = false
    state.distance = 0
    state.obstacle = vector_origin
	state.boundary, state.planeNormal, state.intensity = nil, nil, nil
	state.radiusLimit = nil

    if clearVehicle then
		state.seat, state.viewer, state.aircraft, state.sampleAt = nil, nil, nil, nil
        resetVoiceState()
        state.vehicle = nil
        state.velocity = vector_origin
    end
end

local function isAudioPresent(filename)
    return file.Exists("sound/pp_anti_collision/" .. filename, "GAME")
end

local function startVoiceFile(path)
    local patch = getPatch(path)
    if not patch then return end

    patch:Stop()
    patch:PlayEx(PPLVSAudio.Volume(math.Clamp(voiceVolume:GetFloat(), 0, 1)), 100)
    activeVoicePatch = patch
end

local function updatePendingVoice(now)
    local pending = state.pendingVoice
    if not pending or now < pending.at then return end
    state.pendingVoice = nil
    startVoiceFile(pending.path)
end

local function playVoice(cue, now, force)
    local config = VOICES[cue]
    if not config then return false end

    local last = state.lastVoiceAt[cue]
    if not force and last and now < last + config.repeatDelay then return false end
    if not force then
        if now < state.voiceUntil and config.priority <= state.activePriority then return false end
        if now < state.nextVoice and now >= state.voiceUntil then return false end
    end

    local hasVoice = config.file and isAudioPresent(config.file)
    local hasTone = chimesEnabled:GetBool() and isAudioPresent(config.tone)
    if not hasVoice and not hasTone then return false end

    -- Une annonce critique remplace immediatement les sons de moindre priorite.
    stopVoice()
    local lead = 0
    local length = 0

    if hasTone then
        local tonePath = "pp_anti_collision/" .. config.tone
        local tone = getPatch(tonePath)
        if tone then
            tone:Stop()
            tone:PlayEx(PPLVSAudio.Volume(math.Clamp(voiceVolume:GetFloat() * 0.85, 0, 1)), 100)
            activeTonePatch = tone
            length = getSoundLength(tonePath, config.toneLead + 0.1)
            lead = config.toneLead
        end
    end

    if hasVoice then
        local voicePath = "pp_anti_collision/" .. config.file
        if lead > 0 then
            state.pendingVoice = { path = voicePath, at = now + lead }
        else
            startVoiceFile(voicePath)
        end
        length = math.max(length, lead + getSoundLength(voicePath, config.duration))
    end

    state.activePriority = config.priority
    state.voiceUntil = now + math.max(length, 0.2)
    state.nextVoice = state.voiceUntil + 0.15
    state.lastVoiceAt[cue] = now
    return true
end


context.MAX_DISTANCE=MAX_DISTANCE
context.MIN_SPEED=MIN_SPEED
context.SOURCE_UNITS_PER_METER=SOURCE_UNITS_PER_METER
context.SCAN_INTERVAL=SCAN_INTERVAL
context.GROUND_SCAN_INTERVAL=GROUND_SCAN_INTERVAL
context.GROUND_SCAN_DISTANCE=GROUND_SCAN_DISTANCE
context.SOUND_FILE=SOUND_FILE
context.voiceEnabled=voiceEnabled
context.voiceVolume=voiceVolume
context.chimesEnabled=chimesEnabled
context.VOICES=VOICES
context.state=state
context.audioPatches=audioPatches
context.stopVoice=stopVoice
context.resetVoiceState=resetVoiceState
context.resetAlert=resetAlert
context.isAudioPresent=isAudioPresent
context.startVoiceFile=startVoiceFile
context.updatePendingVoice=updatePendingVoice
context.playVoice=playVoice
return true
end

