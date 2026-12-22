-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/repair/sh_repair.lua
return function(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress)
function SWEP:RepairPlayerArmor(target)
    if PPLimbo and not PPLimbo.CanInteract(self:GetOwner(),target) then return end
    local currentArmor = SafeNumber(SafeCall(target, "Armor", 0), 0)
    local maxArmor = GetPlayerMaxArmor(target)

    if maxArmor <= 0 or currentArmor >= maxArmor then return end

    local multiplier = Lerp(math.Clamp(self:GetHeat(), 0, 1), 1, REPAIR.MAX_HEAT_MULTIPLIER)
    SafeSet(target, "SetArmor", math.min(currentArmor + math.Rand(REPAIR.PLAYER_ARMOR_MIN, REPAIR.PLAYER_ARMOR_MAX) * multiplier, maxArmor))
end

function SWEP:RepairGlideVehicle(target)
    if PPLimbo and not PPLimbo.CanInteract(self:GetOwner(),target) then return end
    local multiplier = Lerp(math.Clamp(self:GetHeat(), 0, 1), 1, REPAIR.MAX_HEAT_MULTIPLIER)
    local chassisHealth = SafeNumber(SafeCall(target, "GetChassisHealth", 0), 0)
    local maxChassisHealth = GetGlideMaxChassis(target)
    local engineHealth = SafeNumber(SafeCall(target, "GetEngineHealth", 1), 1)

    if maxChassisHealth > 0 and chassisHealth < maxChassisHealth then
        SafeSet(target, "SetChassisHealth", math.min(chassisHealth + REPAIR.GLIDE_CHASSIS * multiplier, maxChassisHealth))
    end

    if engineHealth < 1 then
        SafeSet(target, "SetEngineHealth", math.min(engineHealth + REPAIR.GLIDE_ENGINE * multiplier, 1))
    end
end

function SWEP:RepairLVSEntity(target)
    if PPLimbo and not PPLimbo.CanInteract(self:GetOwner(),target) then return end
    local multiplier = Lerp(math.Clamp(self:GetHeat(), 0, 1), 1, REPAIR.MAX_HEAT_MULTIPLIER)
    local hp = SafeNumber(SafeCall(target, "GetHP", 0), 0)
    local maxHP = SafeNumber(SafeCall(target, "GetMaxHP", 0), 0)

    if maxHP > 0 and hp < maxHP then
        SafeSet(target, "SetHP", math.min(hp + REPAIR.LVS_HP * multiplier, maxHP))
    end

    if SafeCall(target, "GetDestroyed", false) == true then
        SafeSet(target, "SetDestroyed", false)
    end

    SafeCall(target, "OnArmorMaintenance", nil)
    SafeCall(target, "OnMaintenance", nil)
end


end

