-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/repair/sh_heat.lua
return function(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress)
function SWEP:UpdateHeat(owner, target, now)
    local heat = self:GetHeat()
    local nextUseTime = self:GetNextUseTime() or 0
    local explosionTime = self:GetExplosionTime() or 0
    local canUse = owner:KeyDown(IN_ATTACK) and nextUseTime < now and explosionTime <= 0

    if canUse and IsValid(target) then
        heat = math.min(1, heat + (1 / USE_TIME_TO_OVERHEAT) * FrameTime())
    else
        heat = math.max(0, heat - (1 / COOLDOWN_TIME_FROM_MAX) * FrameTime())
    end

    self:SetHeat(heat)

    if HasThermalMastery(owner) then
        self:SetIsOverheated(false)
        self:SetOverheatHold(0)
        self:SetExplosionTime(0)
        self.TimeInOverheat = 0
        return
    end

    if heat >= 1 and not self:GetIsOverheated() then
        self:SetIsOverheated(true)
        owner:EmitSound("buttons/button17.wav", 52, 100, 0.22)
    end
end

function SWEP:UpdateCriticalOverheat(owner, now)
    if HasThermalMastery(owner) then
        self.TimeInOverheat = 0
        self:SetOverheatHold(0)
        self:SetIsOverheated(false)
        self:SetExplosionTime(0)
        return
    end
    local nextUseTime = self:GetNextUseTime() or 0
    local isTryingToUse = owner:KeyDown(IN_ATTACK) and nextUseTime < now

    self.TimeInOverheat = self.TimeInOverheat or 0

    if not self:GetIsOverheated() and self:GetExplosionTime() == 0 then
        self.TimeInOverheat = 0
        self:SetOverheatHold(0)
        return
    end

    if isTryingToUse and self:GetIsOverheated() then
        self.TimeInOverheat = self.TimeInOverheat + FrameTime()
        self:SetOverheatHold(math.min(self.TimeInOverheat, CRITICAL_OVERHEAT_USE))

        if self.TimeInOverheat > CRITICAL_OVERHEAT_USE and self:GetExplosionTime() == 0 then
            self:SetExplosionTime(now + EXPLOSION_DELAY)
            owner:EmitSound("ambient/alarms/klaxon1.wav", 82, 105, 0.85, CHAN_AUTO)
        end

        return
    end

    if not isTryingToUse then
        self:SetNextUseTime(math.max(self:GetNextUseTime() or 0, now + POST_OVERHEAT_LOCKOUT))

        self.TimeInOverheat = 0
        self:SetOverheatHold(0)
        self:SetIsOverheated(false)

        if self:GetExplosionTime() > 0 then
            self:SetExplosionTime(0)
        end
    end
end

function SWEP:TriggerCriticalFailure(owner)
    if not IsValid(owner) then return end

    local origin = owner:GetShootPos()

    local effect = EffectData()
    effect:SetOrigin(origin)
    effect:SetScale(2)
    util.Effect("HelicopterMegaBomb", effect, true, true)

    util.BlastDamage(self, owner, owner:GetPos(), 150, EXPLOSION_DAMAGE)

    sound.Play("ambient/explosions/explode_4.wav", origin, 100, 100, 1)
    sound.Play("ambient/explosions/explode_8.wav", origin, 92, 96, 0.95)

    owner:StripWeapon(self:GetClass())
end


end

