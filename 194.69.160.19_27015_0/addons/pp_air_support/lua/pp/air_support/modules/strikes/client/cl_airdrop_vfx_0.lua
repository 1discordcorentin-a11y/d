-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_airdrop_vfx.lua
local function load()
if SERVER then return end
local registeredPlaneSounds = {}
local planeEmitters = {}
local function releasePlane(name)
    local data = planeEmitters[name]
    if data then
        if data.sound then data.sound:Stop() end
        if IsValid(data.model) then data.model:Remove() end
    end
    planeEmitters[name] = nil
    hook.Remove("Think", name)
end
local function releasePlanes()
    for name in pairs(planeEmitters) do releasePlane(name) end
end
hook.Add("ShutDown", "AAS.ReleasePlaneSounds", releasePlanes)
hook.Add("PreCleanupMap", "AAS.ReleasePlaneSounds", releasePlanes)
local laserMat = Material("effects/laser1")
local glowMat = Material("sprites/light_glow02_add")

net.Receive("AAS_PlayPlaneSound_Client", function()
    local startPos = net.ReadVector()
    local endPos = net.ReadVector()
    local duration = math.Clamp(net.ReadFloat(), 0.1, 300)
    local soundVolume = math.Clamp(net.ReadFloat(), 0, 1)
    local soundLevel = math.Clamp(net.ReadUInt(8), 0, 255)
    local soundAttenuation = math.Clamp(net.ReadFloat(), 0, 10)
    local startTime = CurTime()
    local soundPath = tostring(AAS_CONFIG.PlaneSound or "thrusters/jet03.wav")
    local customSoundName = "AAS_CustomPlaneSound_" .. util.CRC(soundPath .. ":" .. soundLevel .. ":" .. soundAttenuation)
    if not registeredPlaneSounds[customSoundName] then
        sound.Add({
            name = customSoundName,
            channel = CHAN_VEHICLE,
            volume = 1,
            level = soundLevel,
            attenuation = soundAttenuation,
            sound = soundPath
        })

        registeredPlaneSounds[customSoundName] = true
    end

    local soundEmitter = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl", RENDERGROUP_TRANSLUCENT)
    if not IsValid(soundEmitter) then return end
    soundEmitter:SetPos(startPos)
    soundEmitter:SetRenderMode(RENDERMODE_TRANSALPHA)
    soundEmitter:SetColor(Color(255, 255, 255, 0))
    soundEmitter:SetNoDraw(true)
    local soundPatch = CreateSound(soundEmitter, customSoundName)
    if not soundPatch then
        soundEmitter:Remove()
        return
    end

    soundPatch:PlayEx(0, 100)
    soundPatch:ChangeVolume(soundVolume, math.Clamp(tonumber(AAS_CONFIG.SoundFadeDuration or 3) or 3, 0, duration))
    local hasFadedOut = false
    local soundUpdaterName = "AAS_PlaneSoundUpdater_" .. soundEmitter:EntIndex()
    planeEmitters[soundUpdaterName] = {model=soundEmitter, sound=soundPatch}

    hook.Add("Think", soundUpdaterName, function()
        if not IsValid(soundEmitter) or not soundPatch then
            releasePlane(soundUpdaterName)
            return
        end

        local fraction = (CurTime() - startTime) / duration
        if fraction > 1 then
            releasePlane(soundUpdaterName)
            return
        end

        if not hasFadedOut and (duration - (CurTime() - startTime)) <= (AAS_CONFIG.SoundFadeDuration or 3) then
            hasFadedOut = true
            soundPatch:FadeOut(math.Clamp(tonumber(AAS_CONFIG.SoundFadeDuration or 3) or 3, 0, duration))
        end

        soundEmitter:SetPos(LerpVector(fraction, startPos, endPos))
    end)
end)

local activeEffects = {}
net.Receive("AAS_SpawnFX", function()
    local pos = net.ReadVector()
    local duration = math.Clamp(net.ReadFloat(), 0.1, 300)
    local skyHeight = net.ReadFloat()
    local color = net.ReadColor()
    table.insert(activeEffects, {
        pos = pos,
        endTime = CurTime() + duration,
        skyHeight = skyHeight,
        color = color
    })
end)

hook.Add("PostDrawTranslucentRenderables", "AAS_DrawLaser", function()
    if #activeEffects == 0 then return end
    for i = #activeEffects, 1, -1 do
        local effect = activeEffects[i]
        if CurTime() > effect.endTime then
            table.remove(activeEffects, i)
        else
            local timeLeft = effect.endTime - CurTime()

            local alpha = math.min(timeLeft * 2, 1) * 255
            local endPos = Vector(effect.pos.x, effect.pos.y, effect.skyHeight)
            local beamColor = effect.color or Color(100, 200, 255)
            local r, g, b = math.Clamp(beamColor.r, 0, 255), math.Clamp(beamColor.g, 0, 255), math.Clamp(beamColor.b, 0, 255)
            render.SetMaterial(laserMat)

            render.DrawBeam(effect.pos, endPos, 150, 0, 1, Color(r, g, b, alpha * 0.3))

            render.DrawBeam(effect.pos, endPos, 20, 0, 1, Color(math.min(r + 55, 255), math.min(g + 55, 255), math.min(b + 55, 255), alpha))

            render.SetMaterial(glowMat)
            render.DrawQuadEasy(effect.pos + Vector(0, 0, 10), Vector(0, 0, 1), 200, 200, Color(r, g, b, alpha), 0)
        end
    end
end)

end
load()
return true

