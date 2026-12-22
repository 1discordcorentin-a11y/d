-- oink.industries
-- lua source: addons/pp_events/lua/entities/mw_infil/cl_init.lua
include("shared.lua")

-- Les pistes de la cinématique sont en partie stéréo. Les conserver en
-- stéréo et spatialiser le niveau et la balance sur la position de la cabine.
local function mix(value)
    return PPLVSAudio and PPLVSAudio.Volume(value) or value
end

local function closeTrack(track)
    if IsValid(track.channel) then track.channel:Stop() end
    track.channel, track.closed = nil, true
end

local function prepare(self, cue, loop)
    local track = {at = cue.t, loop = loop, gain = cue.gain or 1}
    self.PPTracks[#self.PPTracks + 1] = track
    local path = "sound/" .. cue.s
    if not file.Exists(path, "GAME") then track.closed = true return end
    sound.PlayFile(path, "noblock noplay", function(channel)
        if not IsValid(channel) then track.closed = true return end
        if not IsValid(self) or track.closed then channel:Stop() return end
        track.length = channel:GetLength()
        if not track.length or track.length <= 0 then channel:Stop() track.closed = true return end
        channel:SetVolume(0)
        if loop then channel:EnableLooping(true) end
        track.channel = channel
    end)
end

local function mixFlight(self, elapsed, now)
    if now < (self.PPAudioAt or 0) then return end
    self.PPAudioAt = now + .045
    if not self.PPTracks then
        self.PPTracks, self.PPCue = {}, 1
        local loop = "lvs/vehicles/helicopter/loop_near.wav"
        if not file.Exists("sound/"..loop,"GAME") then loop = "npc/attack_helicopter/aheli_rotor_loop1.wav" end
        prepare(self, {s=loop,t=-60,gain=.7}, true)
        self.PPBody = self:LookupBone("body_animate_jnt")
    end
    local cue = self.SoundTable[self.PPCue]
    while cue and cue.t <= elapsed + .45 do
        self.PPCue = self.PPCue + 1
        if elapsed - cue.t < cue.duration then prepare(self, cue, false) end
        cue = self.SoundTable[self.PPCue]
    end
    local bone = self.PPBody and self:GetBoneMatrix(self.PPBody)
    local source = bone and bone:GetTranslation() or self:LocalToWorld(Vector(0,0,530))
    local delta = source - EyePos()
    local distance = delta:Length()
    local pan = math.Clamp(delta:Dot(EyeAngles():Right()) / math.max(distance, 1), -.86, .86)
    local cfg = PPMiniEvents and PPMiniEvents.Config and PPMiniEvents.Config.ReconDrone
    local level = math.Clamp(tonumber(cfg and cfg.HelicopterVolume) or .65, 0, 1)
    local gain = mix(level) * math.Clamp((5800-distance)/1450,0,1) / (1 + (distance / 1330)^2)
    gain = gain * math.Clamp((self.PPFlightDuration - elapsed) / 2.4,0,1)
    for _, track in ipairs(self.PPTracks) do
        local c, age = track.channel, elapsed - track.at
        if not IsValid(c) or age < 0 then continue end
        if not track.loop and age >= track.length then closeTrack(track) continue end
        if not track.started then
            c:SetTime(age % track.length)
            c:Play()
            track.started = true
        end
        local volume = track.gain * gain
        if track.loop then volume = volume * (1 - .63 * math.Clamp(elapsed, 0, 1)) end
        c:SetVolume(math.Clamp(volume, 0, 1))
        c:SetPan(pan)
    end
end

local function approach(self, elapsed)
    if elapsed >= 0 then
        if self.PPFlyingIn then
            self.PPFlyingIn = nil
            self:SetRenderOrigin(nil)
        end
        return
    end
    local duration = self:GetPPFlyInDuration()
    if duration <= 0 then return end
    -- La cellule et ses sons utilisent la même position. Repartir de
    -- l'origine réseau fixe évite de cumuler les décalages entre images.
    local remaining = math.Clamp(-elapsed / duration, 0, 1)
    local pos = self:GetNetworkOrigin() + self:GetPPFlyInOffset() * remaining
    pos.z = pos.z + self:GetPPFlyInLift() * (4 * remaining * (1 - remaining))
    self.PPFlyingIn = true
    self:SetRenderOrigin(pos)
end

function ENT:UpdateFlight()
    local frame = FrameNumber()
    if frame == self.PPFrame then return self.PPReady end
    self.PPFrame = frame
    self.PPReady = false
    if not self.PPFlightSequence or self:GetSequence() ~= self.PPFlightSequence then
        if self:GetModel() ~= self.Model and file.Exists(self.Model, "GAME") then self:SetModel(self.Model) end
        if not self:PrepareFlightAnimation() then return end
    end
    local elapsed = self:PPFlightTime()
    if not elapsed then return end
    approach(self, elapsed)
    self.PPReady = true
    if elapsed < 0 or self.PPRotating then
        local speed = math.min(0, elapsed)
        self.PPRotating = elapsed < 0
        self.PPMainRotor = self.PPMainRotor or self:LookupBone("main_rotor_jnt")
        self.PPTailRotor = self.PPTailRotor or self:LookupBone("tail_rotor_jnt")
        if self.PPMainRotor then self:ManipulateBoneAngles(self.PPMainRotor,Angle(0,speed*960%360,0),false) end
        if self.PPTailRotor then self:ManipulateBoneAngles(self.PPTailRotor,Angle(speed*1380%360,0,0),false) end
    end
    self:SetCycle(math.Clamp(elapsed / self.PPFlightDuration, 0, .99999))
    if elapsed >= 14 and not self.PPClosed then self:SetBodygroup(3,1) self.PPClosed = true end
    self.PPFade = math.Clamp((self.PPFlightDuration - elapsed)/5,0,1)
    mixFlight(self, elapsed, CurTime())
    return true
end

function ENT:DrawTranslucent(flags)
    if not self:UpdateFlight() or self.PPFade <= 0 then return end
    local blend = render.GetBlend()
    render.SetBlend(blend * self.PPFade)
    self:DrawModel(flags)
    render.SetBlend(blend)
end

function ENT:OnRemove()
    for _, track in ipairs(self.PPTracks or {}) do closeTrack(track) end
end

