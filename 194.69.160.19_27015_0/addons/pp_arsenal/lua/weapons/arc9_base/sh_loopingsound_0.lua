-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_loopingsound.lua
SWEP.LoopingSound = nil
SWEP.LoopingSoundIndoor = nil

local soundmode = GetConVar("arc9_indoorsound")

function SWEP:StartLoop()
    if SERVER then return end
    if self.LoopingSound then return end
    local rangeGain = ARC9.GetShotRangeGain(self, self:GetPos())
    if rangeGain <= 0 then return end

    local sil = self:GetProcessedValue("Silencer", true)
    local s = self:GetProcessedValue("ShootSoundLooping", true)
    local ss = self:GetProcessedValue("ShootSoundLoopingSilenced", true)

    if !s then return end

    if sil and ss then
        self.LoopingSound = CreateSound(self, ss)
    else
        self.LoopingSound = CreateSound(self, s)
    end
    self.LoopingSound:SetSoundLevel(math.Clamp(self:GetProcessedValue("ShootVolume", true), 51, 149))
    self.LoopingSound:PlayEx((self:GetProcessedValue("ShootVolumeActual", true) or 1) * ARC9.GetShotVolume() * rangeGain,
        self:GetProcessedValue("ShootPitch", true))
    -- self.LoopingSound = self:StartLoopingSound(s)

    local si = self:GetProcessedValue("ShootSoundLoopingIndoor")
    local sis = self:GetProcessedValue("ShootSoundLoopingSilencedIndoor")

    if !si then return end

    if sil and sis then
        self.LoopingSoundIndoor = CreateSound(self, sis)
    else
        self.LoopingSoundIndoor = CreateSound(self, si)
    end
    self.LoopingSoundIndoor:SetSoundLevel(math.Clamp(self:GetProcessedValue("ShootVolume", true), 51, 149))
    self.LoopingSoundIndoor:PlayEx(0, self:GetProcessedValue("ShootPitch", true))

end

function SWEP:EndLoop()
    if !self.LoopingSound then return end

    local sil = self:GetProcessedValue("Silencer", true)

    self.LoopingSound:Stop()
    -- self:StopLoopingSound(self.LoopingSound)
    self.LoopingSound = nil

    if sil then
        if self.LoopingSoundIndoor then
            self.LoopingSoundIndoor:Stop()
            self.LoopingSoundIndoor = nil

            if self:GetIndoor() then
                local soundtab1 = {
                    name = "shootlooptailindoorsilenced",
                    sound = self:GetProcessedValue("ShootSoundTailIndoorSilenced", true) or self:GetProcessedValue("ShootSoundWindDownSilencedIndoor", true) or "",
                }
                self:PlayTranslatedSound(soundtab1)
            else
                local soundtab1 = {
                    name = "shootlooptailsilenced",
                    sound = self:GetProcessedValue("ShootSoundTailSilenced", true) or self:GetProcessedValue("ShootSoundWindDownSilenced", true) or "",
                }
                self:PlayTranslatedSound(soundtab1)
            end
        else
            local soundtab1 = {
                name = "shootlooptailsilenced",
                sound = self:GetProcessedValue("ShootSoundTailSilenced", true) or self:GetProcessedValue("ShootSoundWindDownSilenced", true) or "",
            }
            self:PlayTranslatedSound(soundtab1)
        end
    else
        if self.LoopingSoundIndoor then
            self.LoopingSoundIndoor:Stop()
            self.LoopingSoundIndoor = nil

            if self:GetIndoor() then
                local soundtab1 = {
                    name = "shootlooptailindoor",
                    sound = self:GetProcessedValue("ShootSoundTailIndoor", true) or self:GetProcessedValue("ShootSoundWindDownIndoor", true) or "",
                }
                self:PlayTranslatedSound(soundtab1)
            else
                local soundtab1 = {
                    name = "shootlooptail",
                    sound = self:GetProcessedValue("ShootSoundTail", true) or self:GetProcessedValue("ShootSoundWindDown", true) or "",
                }
                self:PlayTranslatedSound(soundtab1)
            end
        else
            local soundtab1 = {
                name = "shootlooptail",
                sound = self:GetProcessedValue("ShootSoundTail", true) or self:GetProcessedValue("ShootSoundWindDown", true) or "",
            }
            self:PlayTranslatedSound(soundtab1)
        end
    end
end

function SWEP:ThinkLoopingSound()
    if self.LoopingSound then
        -- if self:GetNextPrimaryFire() + (60 / self:GetProcessedValue("RPM")) <= CurTime() then
        local deadline = self.PPShotLoopUntil or (self:GetNextPrimaryFire() + 0.02 + (10 / self:GetProcessedValue("RPM")))
        if deadline <= CurTime() then
            self:EndLoop()
            self.PPShotLoopUntil = nil
        else
            local rangeGain = ARC9.GetShotRangeGain(self, self:GetPos())
            local amplitude = (self:GetProcessedValue("ShootVolumeActual", true) or 1) * ARC9.GetShotVolume() * rangeGain
            -- Hors portée : aucune rampe de 0,1 s ne doit laisser la boucle audible.
            local fade = amplitude <= 0 and 0 or 0.1
            if self.LoopingSoundIndoor then
                if self:GetIndoor() then
                    self.LoopingSoundIndoor:ChangeVolume(amplitude, fade)
                    self.LoopingSound:ChangeVolume(0, fade)
                else
                    self.LoopingSoundIndoor:ChangeVolume(0, fade)
                    self.LoopingSound:ChangeVolume(amplitude, fade)
                end
            else
                self.LoopingSound:ChangeVolume(amplitude, fade)
            end
        end
    end
end

SWEP.IndoorTick = 0
SWEP.IsIndoors = 0

local traces = {
    [0] = {
        {
            Distance = Vector(0, 0, 1024),
            Influence = 1,
        }, -- Up
    },
    [1] = {
        {
            Distance = Vector(0, 0, 1024),
            Influence = 1,
        }, -- Up
        {
            Distance = Vector(768, 768, 0),
            Influence = 0.5,
        }, -- Right
        {
            Distance = Vector(-768, 768, 0),
            Influence = 0.5,
        }, -- Left
    },
    [2] = {
        -- Up
        {
            Distance = Vector(0, 0, 1024),
            Influence = 1,
        },
        {
            Distance = Vector(512, 0, 768),
            Influence = 1,
        },
        {
            Distance = Vector(-512, 0, 768),
            Influence = 1,
        },
        {
            Distance = Vector(0, 512, 768),
            Influence = 1,
        },
        {
            Distance = Vector(0, -512, 768),
            Influence = 1,
        },
        -- Forward
        {
            Distance = Vector(0, 768, 128),
            Influence = 0.5,
        },
        -- Left/Right
        {
            Distance = Vector(768, 768, 256),
            Influence = 0.5,
        },
        {
            Distance = Vector(-768, 768, 256),
            Influence = 0.5,
        },
    }
}

local cachedelay = {
    [0] = 0.25,
    [1] = 0.1,
    [2] = 0.02,
}


local traceResultTable = {}

local traceTable = {
    start = 0,
    endpos = 0,
    mask = 16513,
    output = traceResultTable
}

function SWEP:GetIndoor()
    if !self.ShootSoundIndoor and !self.DistantShootSoundIndoor and !self.ShootSoundSilencedIndoor and !self.DistantShootSoundSilencedIndoor then return 0 end -- non realism guns!!!

    local mode = math.Clamp(soundmode:GetInt(), 0, 2)

    -- cache aggressively for automatic weapons
    if self.IndoorTick + cachedelay[mode] >= UnPredictedCurTime() then return self.IsIndoors end
    self.IndoorTick = UnPredictedCurTime()

    local vol = 0
    local wo = self:GetOwner()
    if !IsValid(wo) then return end
    local wop = wo:EyePos()
    local woa = Angle(0, wo:EyeAngles().y, 0)
    local t_influ = 0

    for _, tin in ipairs(traces[mode]) do
        traceTable.start = wop
        offset = Vector()
        offset = offset + (tin.Distance.x * woa:Right())
        offset = offset + (tin.Distance.y * woa:Forward())
        offset = offset + (tin.Distance.z * woa:Up())
        traceTable.endpos = wop + offset
        traceTable.filter = wo
        t_influ = t_influ + (tin.Influence or 1)
        local result = util.TraceLine(traceTable)
        -- if ARC9.Dev(2) then
        --     debugoverlay.Line(wop - (vector_up * 4), result.HitPos - (vector_up * 4), 5, Color((_ / 4) * 255, 0, (1 - (_ / 4)) * 255))
        --     debugoverlay.Text(result.HitPos - (vector_up * 4), math.Round((result.HitSky and 1 or result.Fraction) * 100) .. "%", 5)
        -- end
        vol = vol + (result.HitSky and 1 or result.Fraction) ^ 1.5 * tin.Influence
    end

    self.IsIndoors = 1 - vol / t_influ
    -- if ARC9.Dev(2) then
    --     print(self.IsIndoors)
    -- end

    return self.IsIndoors
end

