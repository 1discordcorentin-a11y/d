-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/cl_hud.lua
PPMiniEvents = PPMiniEvents or {}

local state = {
    phase = 0,
    finishAt = 0,
    name = "",
    eventId = "",
    detections = 0,
    localDetected = false
}

if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end

local function playConfiguredSound(path)
    path = tostring(path or "")
    if path ~= "" then surface.PlaySound(path) end
end

local droneFlight
local registeredDroneSounds = {}

local function stopDroneFlight()
    if droneFlight then
        if droneFlight.soundPatch then droneFlight.soundPatch:Stop() end
        if IsValid(droneFlight.visual) then droneFlight.visual:Remove() end
    end
    droneFlight = nil
end

hook.Add("ShutDown", "PPMiniEvents.ReleaseDrone", stopDroneFlight)
hook.Add("PreCleanupMap", "PPMiniEvents.ReleaseDrone", stopDroneFlight)

local function ensureDroneVisual(flight)
    if IsValid(flight.visual) then return flight.visual end

    local cfg = PPMiniEvents.Config.ReconDrone or {}
    local model = tostring(cfg.Model or "models/vehicles/aircraft/bo_veh_air_blackbird.mdl")
    if model == "" then return nil end
    util.PrecacheModel(model)

    local visual = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)
    if not IsValid(visual) then return nil end
    visual:SetNoDraw(false)
    visual:SetRenderMode(RENDERMODE_TRANSCOLOR)
    visual:SetModelScale(math.Clamp(tonumber(cfg.ModelScale) or 1, 0.05, 50), 0)
    visual:SetPos(flight.startPos)
    visual:SetAngles(flight.angle)
    visual:SetColor(Color(255, 255, 255, 0))
    visual:DrawShadow(false)

    visual:SetRenderBounds(Vector(-4096, -4096, -4096), Vector(4096, 4096, 4096))
    flight.visual = visual
    return visual
end

local function startDroneSound(flight, drone)
    if flight.soundPatch or not IsValid(drone) then return end
    local cfg = PPMiniEvents.Config.ReconDrone or {}
    local soundPath = tostring(PPMiniEvents.Config.Sounds.DroneLoop or "thrusters/jet03.wav")
    local soundLevel = math.Clamp(math.floor(tonumber(cfg.DroneSoundLevel) or 140), 0, 255)
    local attenuation = math.Clamp(tonumber(cfg.DroneSoundAttenuation) or 0.8, 0, 4)
    local soundName = "PPMiniEvents_DroneEngine_" .. util.CRC(soundPath .. ":" .. soundLevel .. ":" .. attenuation)

    if not registeredDroneSounds[soundName] then
        sound.Add({
            name = soundName,
            channel = CHAN_VEHICLE,
            volume = 1,
            level = soundLevel,
            attenuation = attenuation,
            sound = soundPath
        })
        registeredDroneSounds[soundName] = true
    end

    local patch = CreateSound(drone, soundName)
    if not patch then return end
    local fade = math.Clamp(tonumber(cfg.FadeDuration) or 2, 0.1, flight.duration * 0.25)
    patch:PlayEx(0, math.Clamp(tonumber(cfg.DroneSoundPitch) or 100, 50, 180))
    patch:ChangeVolume(math.Clamp(tonumber(cfg.DroneSoundVolume) or 0.32, 0, 1), fade)
    flight.soundPatch = patch
end

net.Receive("PPMiniEvents_DroneFlight", function()
    local active = net.ReadBool()
    if not active then stopDroneFlight() return end

    stopDroneFlight()
    local entIndex = net.ReadUInt(16)
    local startPos = net.ReadVector()
    local endPos = net.ReadVector()
    local serverStartAt = net.ReadFloat()
    local duration = math.max(0.1, net.ReadFloat())
    local angle = net.ReadAngle()

    local elapsedAtReceipt = CurTime() - serverStartAt
    droneFlight = {
        entIndex = entIndex,
        startPos = startPos,
        endPos = endPos,
        localStartAt = SysTime() - elapsedAtReceipt,
        duration = duration,
        angle = angle,
        fadedOut = false
    }
    ensureDroneVisual(droneFlight)
end)

hook.Add("Think", "PPMiniEvents_SmoothDroneFlight", function()
    local flight = droneFlight
    if not flight then return end

    local visual = ensureDroneVisual(flight)
    if not IsValid(visual) then return end
    local elapsed = SysTime() - flight.localStartAt
    if elapsed > flight.duration + 1 then stopDroneFlight() return end

    local progress = math.Clamp(elapsed / flight.duration, 0, 1)
    visual:SetPos(LerpVector(progress, flight.startPos, flight.endPos))
    visual:SetAngles(flight.angle)

    local cfg = PPMiniEvents.Config.ReconDrone or {}
    local fade = math.Clamp(tonumber(cfg.FadeDuration) or 2, 0.1, flight.duration * 0.25)
    local alpha = math.Clamp(elapsed / fade, 0, 1)
    alpha = math.min(alpha, math.Clamp((flight.duration - elapsed) / fade, 0, 1))
    visual:SetColor(Color(255, 255, 255, alpha * 255))

    if elapsed >= 0 then startDroneSound(flight, visual) end
    local remaining = flight.duration - elapsed
    if flight.soundPatch and not flight.fadedOut and remaining <= fade then
        flight.fadedOut = true
        flight.soundPatch:FadeOut(math.max(0.05, remaining))
    end
end)
local voiceActive = false
local function isVoiceScan()
    return state.phase == 2 and state.eventId == "recon_drone"
end

local function sendVoiceState(active)
    net.Start("PPMiniEvents_VoiceState")
    net.WriteBool(active)
    net.SendToServer()
end

-- Le même état est renvoyé aux arrivants et après chaque foyer éteint.
-- Conserver la fin de la bannière lors des mises à jour du même incident.
local incident
local function updateIncident()
    local fire = state.eventId == "fire_outbreak"
    if state.phase ~= 2 or state.finishAt <= CurTime() or not (fire or state.eventId == "gas_leak") then
        incident = nil
        return
    end
    if not incident or incident.id ~= state.eventId or incident.finishAt ~= state.finishAt then
        incident = {
            id = state.eventId, fire = fire, finishAt = state.finishAt,
            untilTime = math.min(state.finishAt, CurTime() + 10),
            title = fire and "INCENDIE" or "BOMBE CHIMIQUE",
            icon = fire and "fire" or "chemical_seal",
        }
    end
    incident.detail = state.name:gsub("^Incendie %- ", ""):gsub("^Bombe chimique : ", "")
end

net.Receive("PPMiniEvents_State", function()
    local oldPhase = state.phase
    local wasVoiceScan = isVoiceScan()
    state.phase = net.ReadUInt(3)
    state.finishAt = net.ReadFloat()
    state.name = net.ReadString()
    state.eventId = net.ReadString()
    state.detections = net.ReadUInt(8)
	if state.eventId == "recon_drone" then
		local suffix = state.detections == 1 and " signature" or " signatures"
		local count = state.detections .. suffix
		state.scanDetail = "À l’extérieur, restez immobile et silencieux · " .. count
		state.markedDetail = "Votre position est marquée. Intervention imminente · " .. count
	end
    updateIncident()

    if not wasVoiceScan and isVoiceScan() and voiceActive then sendVoiceState(true) end

    if state.phase == 0 then
        state.localDetected = false
        stopDroneFlight()
    elseif state.phase == 1 and oldPhase ~= 1 then
        state.localDetected = false
        if state.eventId ~= "fire_outbreak" then
            local sounds = PPMiniEvents.Config.Sounds or {}
            playConfiguredSound(sounds.Warning)
        end
    end
end)

net.Receive("PPMiniEvents_Alarm", function()
    playConfiguredSound(net.ReadString())
end)

net.Receive("PPMiniEvents_LocalDetected", function()
    state.localDetected = true
    playConfiguredSound(PPMiniEvents.Config.Sounds.Detection)
end)

local function setVoiceState(active)
    if voiceActive == active then return end
    voiceActive = active
    if isVoiceScan() then sendVoiceState(active) end
end

hook.Add("PlayerStartVoice", "PPMiniEvents_LocalVoiceStart", function(ply)
    if ply == LocalPlayer() then setVoiceState(true) end
end)

hook.Add("PlayerEndVoice", "PPMiniEvents_LocalVoiceEnd", function(ply)
    if ply == LocalPlayer() then setVoiceState(false) end
end)

local function masterHUDEnabled()
    if PPChar and isfunction(PPChar.IsEntireHUDEnabled) then
        return PPChar.IsEntireHUDEnabled()
    end
    return true
end

local function drawRecon()
	local now = CurTime()
	local remaining = math.ceil(state.finishAt - now)
	if remaining <= 0 or gui.IsGameUIVisible() or gui.IsConsoleVisible() or render.GetRenderTarget() then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply) then return end
	if state.reconSeconds ~= remaining then
		state.reconSeconds = remaining
		state.reconTimer = string.format("%02d:%02d", math.floor(remaining / 60), remaining % 60)
	end
	local title, detail, tint
	if state.phase == 1 then
		title, detail, tint = "SURVOL ENNEMI IMMINENT", state.name, "amber"
	elseif state.localDetected then
		title, detail, tint = "SIGNATURE DÉTECTÉE", state.markedDetail, "danger"
	else
		title, detail, tint = state.name, state.scanDetail, "danger"
	end
	PP.UI.HUD.FIMNetBanner("recon_drone", title, detail, tint, "scan", nil, 1, state.reconTimer)
end

local function drawIncident()
    local now = CurTime()
    local ply = LocalPlayer()
    if not IsValid(ply) or gui.IsGameUIVisible() or gui.IsConsoleVisible() or render.GetRenderTarget() then return end
    if PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply) then return end
    if incident.fire and (state.detections == 0 or not PPMiniEvents.PlayerHasExtinguisher(ply)) then return end
    PP.UI.HUD.FIMNetBanner(incident.id, incident.title, incident.detail, "danger", incident.icon, nil,
        math.Clamp((incident.untilTime - now) / .32, 0, 1))
end

hook.Add("HUDPaint", "PPMiniEvents_HUD", function()
    if state.phase == 0 or state.phase >= 3 then return end
    if incident then
        if CurTime() < incident.untilTime and masterHUDEnabled() then drawIncident() end
        return
    end
    if state.eventId ~= "recon_drone" or not masterHUDEnabled() then return end
    drawRecon()
end)

