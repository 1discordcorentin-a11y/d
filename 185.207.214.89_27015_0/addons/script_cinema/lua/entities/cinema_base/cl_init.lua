-- oink.industries
-- lua source: addons/script_cinema/lua/entities/cinema_base/cl_init.lua
include('shared.lua')

local cv_enable = CreateClientConVar('cinema_enable', '1', true, false)
local cv_volume = CreateClientConVar('cinema_volume', '0.5', true, false, 'Личная громкость кинотеатра (0-2)', 0, 2)

local config = CINEMA.config

local audioDist = config.audioDistance * config.audioDistance
local distMax = config.renderDistance * config.renderDistance

local audioVolume = config.audioVolume

local tvAudioDist = (config.tvAudioDistance or 600)
tvAudioDist = tvAudioDist * tvAudioDist

local zoneMin, zoneMax
if config.audioZoneMin and config.audioZoneMax then
    local a, b = config.audioZoneMin, config.audioZoneMax
    zoneMin = Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))
    zoneMax = Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
end

function ENT:StopMedia()
    if self.media then
        self.media:stop()
        self.media = nil
    end

    self.loaded = nil
    self.appliedPause = nil
    self.durationSent = nil
    self.nextVol = 0
end

function ENT:LoadMedia(id)
    self:StopMedia()

    local url = CINEMA.videoURL(id)
        .. '&cs=' .. math.floor(self:PlayPosition())
        .. '&ck=' .. math.floor(self:GetStartTime())

    local service = medialib.load('media').guessService(url)
    if not service then return end

    self.media = service:load(url)
    self.loaded = id

    local media = self.media
    media:on('playerLoaded', function()
        if self.media ~= media then return end

        self._syncStart = nil
    end)
end

function ENT:ReportDuration()
    if self.durationSent or self:GetVideoDuration() > 0 then return end

    local meta = self.media:lookupMetadata()
    if not meta then return end
    
    if not (meta.duration and meta.duration > 0) then return end

    self.durationSent = true

    net.Start('cinema.duration')
        net.WriteEntity(self)
        net.WriteFloat(meta.duration)
    net.SendToServer()
end

function ENT:Think()
    self:SetNextClientThink(CurTime() + 0.1)

    if not cv_enable:GetBool() then
        self:StopMedia()
        return true
    end

    local ply = LocalPlayer()
    if not IsValid(ply) then return true end

    local id = self:GetVideoID()
    local dist = self:GetPos():DistToSqr(ply:GetPos())

    local dur = self:GetVideoDuration()
    local finished = dur > 0 and self:PlayPosition() > dur

    if id == '' or dist >= distMax or finished then
        self:StopMedia()
        return true
    end

    if self.loaded ~= id then
        self:LoadMedia(id)
    end

    local media = self.media
    if not (media and media:isValid()) then return true end

    local paused = self:GetPaused()
    if paused ~= self.appliedPause then
        self.appliedPause = paused

        local funcName = paused and 'pause' or 'play'
        media[funcName](media)
    end

    local startTime = self:GetStartTime()
    if self._syncStart ~= startTime then
        self._syncStart = startTime

        if media.seek then
            pcall(function() media:seek(self:PlayPosition()) end)
        end

        self.appliedPause = nil
        self._noSyncUntil = CurTime() + 10
    elseif not paused and CurTime() > (self._noSyncUntil or 0) then
        media:sync(self:PlayPosition(), 12)
    end

    if CurTime() >= self.nextVol then
        self.nextVol = CurTime() + 0.25

        local vol = 0

        local isTV = self:GetClass() == 'cinema_prop'
        local maxDist = isTV and tvAudioDist or audioDist

        local audible
        if isTV then
            audible = dist < tvAudioDist
        elseif zoneMin then
            audible = ply:GetPos():WithinAABox(zoneMin, zoneMax)
        else
            audible = true
        end

        if audible then
            vol = math.max(0, 1 - math.sqrt(dist / maxDist)) * audioVolume * cv_volume:GetFloat()

            if config.audioOcclusion and vol > 0 then
                local dir = (ply:EyePos() - self:GetPos()):GetNormalized()

                local tr = util.TraceLine({
                    start = self:GetPos() + dir * 16,
                    endpos = ply:EyePos(),
                    filter = { self, ply },
                    mask = MASK_SOLID_BRUSHONLY,
                })

                if tr.Hit then
                    vol = vol * config.audioMuffle
                end
            end
        end

        media:setVolume(vol)
    end

    self:ReportDuration()

    return true
end

function ENT:OnRemove()
    self:StopMedia()
end

function ENT:Draw()
    self:DrawModel()

    local media = self.media
    if not IsValid(media) then return end

    local mins, maxs = self:GetRenderBounds()
    local z = maxs.z

    local topLeft = self:LocalToWorld(Vector(maxs.x, mins.y, z))
    local right = self:LocalToWorld(Vector(maxs.x, maxs.y, z)) - topLeft
    local down = self:LocalToWorld(Vector(mins.x, mins.y, z)) - topLeft

    local w, h = right:Length(), down:Length()

    local ang = right:AngleEx(-down)
    ang = ang + Angle(0, 0, -90)

    cam.Start3D2D(topLeft, ang, 1)
        media:draw(0, -h, w, h)
    cam.End3D2D()
end
