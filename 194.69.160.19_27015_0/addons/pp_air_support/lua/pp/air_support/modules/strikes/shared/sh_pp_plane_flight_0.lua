-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_pp_plane_flight.lua
local function load()
if SERVER then AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_plane_flight.lua") end
PPAirSupport = PPAirSupport or {}
if CLIENT and PPAirSupport.ClearClientPlaneFlights then PPAirSupport.ClearClientPlaneFlights() end

function PPAirSupport.ClampPlaneFlightDistance(target, direction, distance, fraction)
    local limit = 16128
    for _, axis in ipairs({"x","y"}) do
        local d, position = direction[axis], target[axis]
        if math.abs(d) < 0.00001 then continue end
        local before = d > 0 and position+limit or limit-position
        local after = d > 0 and limit-position or position+limit
        distance = math.min(distance,before/math.abs(d)/fraction,after/math.abs(d)/(1-fraction))
    end
    return math.max(0,distance)
end
-- Les paramètres du passage appartiennent à l'appui aérien. L'écran n'invente
-- ni un parcours centré sur le clic ni une distance indépendante des bords.
local A = PPAirSupport
function A.RunSchedule(data)
    local count = math.Clamp(math.floor(tonumber(data.BombCount) or 1), 1, 64)
    local delay = math.Clamp(tonumber(data.BombDelay) or 0.1, 0.05, 10)
    return count, delay
end

function A.PlaneRoute(data, target, direction)
    local fraction = math.Clamp(tonumber(AAS_CONFIG.DropPointFraction) or 0.75, 0.1, 0.9)
    local radius = math.Clamp(tonumber(AAS_CONFIG.PlaneFlightRadius) or 15000, 1000, 64000)
    local speed = math.Clamp(tonumber(AAS_CONFIG.PlaneSpeed) or 1000, 100, 10000)
    local distance = A.ClampPlaneFlightDistance(target, direction, radius * 2, fraction)
    local duration = math.max(0.1, distance / speed)
    local start = fraction
    if data.DropType == "OFFENSIVE" and data.OffensiveType == "BOMB" then
        local count, delay = A.RunSchedule(data)
        start = math.max(0, (duration * fraction - count * delay) / duration)
    end
    return fraction, speed, distance, duration, start
end

function A.BombRadii(data, extended)
    local radius = tonumber(data.BombRadius) or 400
    if extended then return radius, radius * 1.5, radius * 2 end
    return math.Clamp(radius, 1, 5000)
end

function A.OrbitalRadius(multiplier)
    return 4000 * math.Clamp(tonumber(multiplier) or 1, 0.1, 5)
end

local flights = {}

if SERVER then
    util.AddNetworkString("PPAirSupport.PlaneFlightV2")
    util.AddNetworkString("PPAirSupport.PlaneStop")
    util.AddNetworkString("PPAirSupport.PlaneReady")
    local function send(data, receiver)
        net.Start("PPAirSupport.PlaneFlightV2")
        net.WriteString(data.id)
        net.WriteString(data.model)
        net.WriteAngle(data.angles)
        net.WriteDouble(data.scale)
        net.WriteVector(data.startPos)
        net.WriteVector(data.endPos)
        net.WriteDouble(data.started)
        net.WriteDouble(data.duration)
        net.WriteDouble(data.fade)
        net.WriteString(data.sound)
        net.WriteDouble(data.volume)
        net.WriteDouble(data.audioDistance)
        if IsValid(receiver) then net.Send(receiver) else net.Broadcast() end
    end
    function PPAirSupport.PublishPlaneFlight(flight)
        local plane, id = flight.plane, flight.timerName
        local data = {
            id=id, model=plane:GetModel(), angles=plane:GetAngles(), scale=plane:GetModelScale(),
            startPos=flight.startPos, endPos=flight.endPos, started=flight.startTime, duration=flight.duration,
            fade=tonumber(AAS_CONFIG.PlaneFadeDuration) or 3,
            sound=tostring(AAS_CONFIG.PlaneSound or "thrusters/jet03.wav"),
            volume=math.Clamp(tonumber(AAS_CONFIG.PlaneVolume) or 0.25, 0, 1),
            audioDistance=math.Clamp(tonumber(AAS_CONFIG.PlaneAudioDistance) or 12000, 500, 64000)
        }
        flights[id] = data
        plane:SetNoDraw(true)
        plane:CallOnRemove("PPAirSupport.PlaneFlight", function()
            flights[id] = nil
            net.Start("PPAirSupport.PlaneStop")
            net.WriteString(id)
            net.Broadcast()
        end)
        send(data)
    end
    net.Receive("PPAirSupport.PlaneReady", function(_, ply)
        if (ply.PPPlaneNextSync or 0) > CurTime() then return end
        ply.PPPlaneNextSync = CurTime() + 5
        for _, data in pairs(flights) do send(data, ply) end
    end)
    return
end

local function release(id)
    local data = flights[id]
    if not data then return end
    if IsValid(data.channel) then data.channel:Stop() end
    if data.patch then data.patch:Stop() end
    if IsValid(data.visual) then data.visual:Remove() end
    flights[id] = nil
end
local function cleanup()
    for id in pairs(flights) do release(id) end
end
PPAirSupport.ClearClientPlaneFlights = cleanup
hook.Add("ShutDown", "PPAirSupport.PlaneFlight", cleanup)
hook.Add("PreCleanupMap", "PPAirSupport.PlaneFlight", cleanup)
net.Receive("PPAirSupport.PlaneStop", function() release(net.ReadString()) end)
net.Receive("PPAirSupport.PlaneFlightV2", function()
    local data = {
        id=net.ReadString(),
        model=net.ReadString(),
        angles=net.ReadAngle(),
        scale=net.ReadDouble(),
        startPos=net.ReadVector(),
        endPos=net.ReadVector(),
        started=net.ReadDouble(),
        duration=net.ReadDouble(),
        fade=net.ReadDouble(),
        sound=net.ReadString(),
        volume=net.ReadDouble(),
        audioDistance=net.ReadDouble(),
    }
    if data.id == "" or data.model == "" then return end
    release(data.id)
    data.duration = math.Clamp(tonumber(data.duration) or 0, 0.1, 1280)
    local age = math.max(0, CurTime() - (tonumber(data.started) or CurTime()))
    if age >= data.duration then return end

    data.localStart = SysTime() - age
    data.visual = ClientsideModel(data.model, RENDERGROUP_TRANSLUCENT)
    if not IsValid(data.visual) then return end
    data.visual:SetAngles(data.angles)
    data.visual:SetModelScale(data.scale)
    data.visual:SetRenderMode(RENDERMODE_TRANSALPHA)
    data.visual:SetPos(LerpVector(age / data.duration, data.startPos, data.endPos))
    flights[data.id] = data
    local function acceptAudio(channel, spatial, finalError)
        if flights[data.id] ~= data or not IsValid(data.visual) then
            if IsValid(channel) then channel:Stop() end
            return
        end
        if IsValid(channel) then
            data.channel = channel
            data.spatial = spatial
            if spatial then channel:SetPos(data.visual:GetPos()) end
            channel:SetVolume(0)
            if spatial then channel:Set3DFadeDistance(1500, data.audioDistance) end
            channel:EnableLooping(true)
            channel:Play()
        elseif spatial then

            sound.PlayFile("sound/" .. data.sound, "noplay noblock", function(ch, _, err)
                acceptAudio(ch, false, err)
            end)
        else
            ErrorNoHalt("[PP Airdrop] Son avion indisponible : " .. tostring(finalError) .. "\n")
        end
    end
    sound.PlayFile("sound/" .. data.sound, "3d mono noplay noblock", function(ch, _, err)
        acceptAudio(ch, true, err)
    end)
end)
hook.Add("PreRender", "PPAirSupport.PlaneFlight", function()
    for id, data in pairs(flights) do
        local age = SysTime() - data.localStart
        if not IsValid(data.visual) or age >= data.duration then release(id) continue end
        local pos = LerpVector(math.Clamp(age / data.duration, 0, 1), data.startPos, data.endPos)
        local fade = math.Clamp(math.min(age, data.duration-age) / math.max(0.1, data.fade), 0, 1)
        data.visual:SetPos(pos)
        data.visual:SetColor(Color(255,255,255,255*fade))
        local distanceFade = math.Clamp(1 - EyePos():Distance(pos) / data.audioDistance, 0, 1)
        local hearing = PPReprint and PPReprint.GetHearingGain and PPReprint.GetHearingGain() or 1
        if IsValid(data.channel) then
            if data.spatial then
                data.channel:SetPos(pos)
            else
                data.channel:SetPan(math.Clamp(EyeAngles():Right():Dot((pos-EyePos()):GetNormalized()), -1, 1))
            end
            data.channel:SetVolume(data.volume * fade * distanceFade * hearing)
        elseif data.patch then data.patch:ChangeVolume(data.volume * fade * distanceFade * hearing, 0) end
    end
end)
hook.Add("InitPostEntity", "PPAirSupport.PlaneFlight", function()
    net.Start("PPAirSupport.PlaneReady")
    net.SendToServer()
end)

end
load()
return true

