-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_jamming.lua

function SWEP:RollJam()
    if !self:GetProcessedValue("Malfunction", true) then return end
    if self:Clip1() == 0 and self.MalfunctionNeverLastShoot then return end

    local chance = 1 / math.max(4, self:GetProcessedValue("MalfunctionMeanShotsToFail"))

    if util.SharedRandom("arc9_jam", 0, 1000) / 1000 <= chance then
        if self:GetProcessedValue("MalfunctionJam", true) then
            self.PPHeatJam = nil
            self:SetJammed(true)
        end

		if self:GetProcessedValue("MalfunctionExitSights", true) then
			self:ExitSights()
		end
		
        self:PlayAnimation("jam", 1, true)
        local soundtab1 = {
            name = "jam",
            sound = self:RandomChoice(self:GetProcessedValue("MalfunctionSound", true)),
            channel = ARC9.CHAN_FIDDLE
        }
        self:PlayTranslatedSound(soundtab1)
        self:SetNextPrimaryFire(CurTime() + self:GetProcessedValue("MalfunctionWait", true))
        self:SetNeedsCycle(false)

        return true
    end
end

-- Les incidents mécaniques restent indépendants de la surchauffe.
local function thermalMastery(weapon)
    local skills = PP and PP.PassiveSkills
    if not skills or not skills.HasThermalMastery or not skills.HasThermalMastery(weapon:GetOwner()) then return false end
    if weapon:GetHeatAmount() > 0 then weapon:SetHeatAmount(0) end
    if weapon:GetHeatLockout() then weapon:SetHeatLockout(false) end
    if weapon.PPHeatJam then
        weapon.PPHeatJam = nil
        weapon:SetJammed(false)
    end
    return true
end

function SWEP:DoHeat()
    if !self:GetProcessedValue("Overheat", true) or thermalMastery(self) then return end

    self:SetHeatAmount(self:GetHeatAmount() + self:GetProcessedValue("HeatPerShot", true))

    if self:GetHeatAmount() >= self:GetProcessedValue("HeatCapacity") then
        self:SetHeatAmount(self:GetProcessedValue("HeatCapacity"))
        if self:GetProcessedValue("HeatLockout", true) then
            self:SetHeatLockout(true)
        end

        if self:HasAnimation(self:TranslateAnimation("fix")) then
            if not self:GetJammed() then self.PPHeatJam = true end
            self:SetJammed(true)
            self:SetNextPrimaryFire(CurTime() + self:GetProcessedValue("MalfunctionWait", true))
        end
    end
end

function SWEP:FixHeat()
    if self:StillWaiting() and !self.NoFireDuringSighting then return end
    if self.StartedFixingJam then return end
    -- self:ExitSights()

    -- self:PlayAnimation("fix", self:GetProcessedValue("OverheatTime"), true)
    -- self:SetJammed(false)

    -- if self:GetProcessedValue("HeatFix", true) then
    --     self:SetHeatAmount(0)
    -- end

    
    self.StartedFixingJam = true
    local t = self:PlayAnimation("fix", self:GetProcessedValue("OverheatTime", true), true)
    self:SetInSights(false)

    self:SetTimer(t * 0.8, function()
        self.PPHeatJam = nil
        self:SetJammed(false)

        if self:GetProcessedValue("HeatFix", true) then
            self:SetHeatAmount(0)
        end
        self.StartedFixingJam = nil
    end, "jamtimer")
end

function SWEP:ThinkHeat(dt)
    dt = dt or FrameTime()
    local heat = self:GetHeatAmount()

    if heat <= 0 and not self.PPHeatJam then return end
    -- Une arme déjà chaude peut changer de porteur pendant le verrouillage.
    if (self.PPHeatJam or self:GetHeatLockout()) and thermalMastery(self) then return end

    -- if !self:GetProcessedValue("Overheat", true) then return end

    if self:GetNextPrimaryFire() + self:GetProcessedValue("HeatDelayTime", true) < CurTime() then
        heat = heat - (dt * self:GetProcessedValue("HeatDissipation"))
        heat = math.Clamp(heat, 0, math.huge)

        if heat <= 0 and self:GetHeatLockout() then
            self:SetHeatLockout(false)
        end

        if self:GetJammed() and !self.StartedFixingJam then
            self:FixHeat()
        end

        self:SetHeatAmount(heat)
    end
end

function SWEP:UnJam()
    if self:StillWaiting() and !self.NoFireDuringSighting then return end
    if self.StartedFixingJam then return end
    -- self:SetJammed(false)

    -- self:PlayAnimation("fix", 1, true)

    self.StartedFixingJam = true
    local t = self:PlayAnimation("fix", 1, true)
    self:SetInSights(false)

    self:SetTimer(t * 0.8, function()
        self.PPHeatJam = nil
        self:SetJammed(false)
        self.StartedFixingJam = nil
    end, "jamtimer")
end
