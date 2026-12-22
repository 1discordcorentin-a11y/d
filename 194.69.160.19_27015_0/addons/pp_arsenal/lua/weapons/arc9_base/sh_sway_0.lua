-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_sway.lua
SWEP.SetBreathDSP = false

local sfxconvar = GetConVar("arc9_breath_sfx")
local infbreathconvar = GetConVar("arc9_breath_infinite")
local togglconvar = GetConVar("arc9_togglebreath")
local ppconvar = GetConVar("arc9_breath_pp")
local swayconvar = GetConVar("arc9_mod_sway")

local standardValue, standardHold = SWEP.GetProcessedValue
local function atRest(self)
    local dt = self.dt
    if not dt or dt.Breath ~= 100 or dt.OutOfBreath or dt.SightAmount >= .05 or self.IsHoldingBreath ~= false
        or self.HoldingBreath ~= standardHold or self.GetProcessedValue ~= standardValue
        or (not self.BreathOutPlayed and sfxconvar:GetBool()) then return false end
    local values = self.PV_CacheLong
    local duration = values and values.RestoreBreathTime
    return isnumber(duration) and duration >= .001 and not self.DynamicConditions.RestoreBreathTime
end
function SWEP:ThinkHoldBreath()
    if !swayconvar:GetBool() then return end
    if SERVER and atRest(self) then return end
    if !self:GetOwner():IsPlayer() then return end
    local holdbreathtime = self:GetValue("HoldBreathTime")
    if holdbreathtime <= 0 then return end

    local sfx = sfxconvar:GetBool()
    local infinitebreath = infbreathconvar:GetBool()


    if self:HoldingBreath() then
        if infinitebreath then
            self:SetBreath(100)
            self:SetOutOfBreath(false)
        else
            self:SetBreath(self:GetBreath() - (FrameTime() * 100 / holdbreathtime))
        end

        if self:GetBreath() < 0 then
            self:SetOutOfBreath(true)
            self:SetBreath(0)
            self.IsHoldingBreath = false

            if sfx then
                local soundtab = {
                    name = "breathrunout",
                    sound = self:RandomChoice(self:GetProcessedValue("BreathRunOutSound", true)),
                    channel = ARC9.CHAN_BREATH
                }

                self.BreathOutPlayed = true
                self.BreathInPlayed = nil
                if CLIENT then self:PlayTranslatedSound(soundtab) end

                -- if self.SetBreathDSP then
                --     self:GetOwner():SetDSP(0)
                --     self.SetBreathDSP = false
                -- end
            end
        else
            if sfx and !self.BreathInPlayed then
            -- if sfx and !self.SetBreathDSP then
                -- self:GetOwner():SetDSP(30)
                -- self.SetBreathDSP = true

                self.BreathInPlayed = true
                self.BreathOutPlayed = nil

                local soundtab = {
                    name = "breathin",
                    sound = self:RandomChoice(self:GetProcessedValue("BreathInSound", true)),
                    channel = ARC9.CHAN_BREATH
                }

                if CLIENT then self:PlayTranslatedSound(soundtab) end
            end
        end
    else
        if sfx and !self.BreathOutPlayed and !self:GetOutOfBreath() then
        -- if sfx and self.SetBreathDSP then
            -- self:GetOwner():SetDSP(0)
            -- self.SetBreathDSP = false
            local soundtab = {
                name = "breathout",
                sound = self:RandomChoice(self:GetProcessedValue("BreathOutSound", true)),
                channel = ARC9.CHAN_BREATH
            }

            self.BreathOutPlayed = true
            self.BreathInPlayed = nil

            if CLIENT then self:PlayTranslatedSound(soundtab) end
        end

        local breath = self:GetBreath()
        local restored = breath + (FrameTime() * 100 / self:GetProcessedValue("RestoreBreathTime", true))
        if breath == 100 and restored >= 100 and restored < math.huge and not self:GetOutOfBreath() then return end
        self:SetBreath(restored)
        if self:GetBreath() >= 100 then
            self:SetBreath(100)
            self:SetOutOfBreath(false)
        end
    end

end

function SWEP:CanHoldBreath()
    return infbreathconvar:GetBool() or (self:GetBreath() > 0 and !self:GetOutOfBreath())
end

local lastpressed = false
SWEP.IsHoldingBreath = false

function SWEP:HoldingBreath()
    if !swayconvar:GetBool() then return end
    if self:GetSightAmount() < 0.05 then self.IsHoldingBreath = false return end

    local ownerkeydownspeed = self:GetOwner():KeyDown(IN_SPEED)

    if togglconvar:GetBool() then
        if ownerkeydownspeed and !lastpressed then
            self.IsHoldingBreath = !self.IsHoldingBreath
        end
    else
        self.IsHoldingBreath = ownerkeydownspeed
    end

    lastpressed = ownerkeydownspeed

    return self:CanHoldBreath() and self.IsHoldingBreath and (self:GetSightAmount() >= 1) and self:GetValue("HoldBreathTime") > 0
end

standardHold = SWEP.HoldingBreath
local pp_amount = 0

function SWEP:HoldBreathPP()
    if !swayconvar:GetBool() then return end
    if self:GetValue("HoldBreathTime") <= 0 then return end
    if !ppconvar:GetBool() then return end
    local amt_d = math.min(1, (100 - self:GetBreath()) / 100)
    local holding = self:HoldingBreath()
    local out = self:GetOutOfBreath()

    local target = 0

    if holding then target = 0.5 end

    pp_amount = math.Approach(pp_amount, target, FrameTime() / 0.25)

    DrawSharpen((0.5 * pp_amount) + (1.2 * amt_d), 2 * pp_amount)

    local tint = Color(253, 255, 255)

    local tab = {
        [ "$pp_colour_addr" ] = (-1 + (tint.r / 255)) * pp_amount,
        [ "$pp_colour_addg" ] = (-1 + (tint.g / 255)) * pp_amount,
        [ "$pp_colour_addb" ] = (-1 + (tint.b / 255)) * pp_amount,
        [ "$pp_colour_brightness" ] = pp_amount * -0.05,
        [ "$pp_colour_contrast" ] = 1 + (0.2 * pp_amount),
        [ "$pp_colour_colour" ] = 1 - (amt_d * 0.25),
        [ "$pp_colour_mulr" ] = 0,
        [ "$pp_colour_mulg" ] = 0,
        [ "$pp_colour_mulb" ] = 0
    }
    DrawColorModify(tab)
end

function SWEP:GetFreeSwayAmount()
    if !swayconvar:GetBool() then return 0 end
    if !self:GetOwner():IsPlayer() then return 0 end
    local sway = self:GetProcessedValue("Sway")

    sway = math.Max(sway, 0)
    if sway == 0 then return 0 end

    if self:HoldingBreath() then return sway * 0.15 end

    if self:GetOutOfBreath() then
        sway = sway + ((1 - self:GetBreath() / 100) * 0.75)
    end

    return sway
end

