-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/repair/sh_weapon.lua
return function(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress)
function SWEP:SetupDataTables()
    self:NetworkVar("Entity", 0, "TargetEnt")
    self:NetworkVar("Float", 0, "Heat")
    self:NetworkVar("Float", 1, "NextUseTime")
    self:NetworkVar("Float", 2, "ExplosionTime")
    self:NetworkVar("Float", 3, "FlameTime")
    self:NetworkVar("Float", 4, "OverheatHold")
    self:NetworkVar("Bool", 0, "IsOverheated")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)

    if SERVER then
        self:SetTargetEnt(NULL)
        self:SetHeat(0)
        self:SetNextUseTime(0)
        self:SetExplosionTime(0)
        self:SetFlameTime(0)
        self:SetOverheatHold(0)
        self:SetIsOverheated(false)
    end

    self.TimeInOverheat = 0
end

function SWEP:FindTarget()
    local ply = self:GetOwner()
    if not IsValid(ply) or PPGM.EMP.Active(ply) then return NULL end

    local trace = ply:GetEyeTrace()
    if not trace.Hit then return NULL end
    if trace.HitPos:DistToSqr(ply:GetShootPos()) > (self.MaxRange * self.MaxRange) then return NULL end

    local ent = trace.Entity
    if not IsValid(ent) then return NULL end
    if PPLimbo and not PPLimbo.CanInteract(ply,ent) then return NULL end
    if ent:GetClass() == "pp_minievent_gas" or ent:GetClass() == "pp_radio_relay" then return ent end

    if ent:IsPlayer() and ent:Alive() then return ent end

    if IsGlideVehicle(ent) and ent:WaterLevel() < 3 then
        return ent
    end

    if IsLVSEntity(ent) then
        return ent
    end

    local base = GetBaseLVSEntity(ent)
    if IsValid(base) then return base end

    return NULL
end

function SWEP:Think()
    local owner = self:GetOwner()

    if not IsValid(owner) then
        self:StopSND()
        return
    end

    if SERVER then
        local now = CurTime()
        local target = self:FindTarget()

        self:SetTargetEnt(target)
        self:UpdateHeat(owner, target, now)
        self:UpdateCriticalOverheat(owner, now)

        local explosionTime = self:GetExplosionTime() or 0
        if explosionTime > 0 and now > explosionTime then
            self:TriggerCriticalFailure(owner)
            return
        end
    end

    if CLIENT and owner == LocalPlayer() then
        self:ManageSound()
    end
end

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) or PPGM.EMP.Active(owner) then return end

    local now = CurTime()
    if (self:GetNextUseTime() or 0) > now then
        if not self.nextDenySound or self.nextDenySound < now then
            self.nextDenySound = now + 1
            self:EmitSound("buttons/button9.wav", 52, 100, 0.22)
        end
        return
    end

    if self:GetExplosionTime() > 0 then return end

    if not CLIENT or IsFirstTimePredicted() then
        self:SetNextPrimaryFire(now + 0.2)
        self:SetFlameTime(now + 0.3)
    end

    if self:GetIsOverheated() and SERVER and not HasThermalMastery(owner)
		and not (PPStaffSafety and PPStaffSafety.HasStatusImmunity(owner)) then
        owner:Ignite(2, 0)
    end

    if not SERVER then return end

    local target = self:FindTarget()
    self:SetTargetEnt(target)
    if not IsValid(target) then return end

    local kind = GetTargetKind(target)

    if kind == "relay" then
		target:RepairRelay()
    elseif kind == TARGET_PLAYER then
        self:RepairPlayerArmor(target)
    elseif kind == TARGET_GLIDE then
        self:RepairGlideVehicle(target)
    elseif kind == TARGET_LVS then
        self:RepairLVSEntity(target)
    end
end

function SWEP:SecondaryAttack()
end

function SWEP:StopSND()
    if CLIENT then
        if self._snd then
            self._snd:Stop()
            self._snd = nil
        end

        if self.StopAlertSND then
            self:StopAlertSND()
        end
    end
end

function SWEP:Holster()
    if (self:GetExplosionTime() or 0) > CurTime() then
        return false
    end

    self:StopSND()

    if SERVER then
        if self:GetIsOverheated() then
            self:SetNextUseTime(math.max(self:GetNextUseTime() or 0, CurTime() + POST_OVERHEAT_LOCKOUT))
            self:SetIsOverheated(false)
            self:SetOverheatHold(0)
            self.TimeInOverheat = 0
        end
        self.HolsterTime = CurTime()
    end

    return true
end

function SWEP:Deploy()
    if SERVER and self.HolsterTime then
        local elapsedTime = CurTime() - self.HolsterTime

        if elapsedTime > 0 then
            local heatReduction = elapsedTime * (1 / COOLDOWN_TIME_FROM_MAX)
            self:SetHeat(math.max(0, self:GetHeat() - heatReduction))
        end

        self.HolsterTime = nil
    end

    return true
end

function SWEP:OnRemove()
    self:StopSND()
end

function SWEP:OnDrop()
    self:StopSND()
end

function SWEP:ShouldDropOnDie()
    return false
end

if SERVER then
    hook.Add("PlayerCanDropWeapon", "PP.MultiTool.BlockCriticalDrop", function(_, weapon)
        if not IsValid(weapon) or weapon:GetClass() ~= "weapon_unified_repair" then return end
        if (weapon:GetExplosionTime() or 0) > CurTime() then return false end
    end)
end


end

