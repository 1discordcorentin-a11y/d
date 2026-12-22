-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr_us_tank_gauss/sh_turret.lua
include("entities/lvs_tank_wheeldrive/modules/sh_turret.lua")
include("entities/lvs_tank_wheeldrive/modules/sh_turret_ballistics.lua")

ENT.TurretBallisticsProjectileVelocity = ENT.ProjectileVelocityArmorPiercing
ENT.TurretBallisticsMuzzleAttachment = "cann_muzzle"
ENT.TurretBallisticsViewAttachment = "view"

ENT.TurretRotationSound = "crysis/misc/turret_turn_loop.wav"

ENT.TurretAimRate = 35

ENT.TurretPitchPoseParameterName = "turret_pitch"
ENT.TurretPitchMin = -28
ENT.TurretPitchMax = 8
ENT.TurretPitchMul = -1
ENT.TurretPitchOffset = 0

ENT.TurretYawPoseParameterName = "turret_yaw"
ENT.TurretYawMul = 1
ENT.TurretYawOffset = 0

ENT.CannonUnloadSound = "lvs/vehicles/tiger/cannon_unload.wav"

ENT.TurretRateDestroyedMul = 0.5

-- Поддержка UnlockAimVector для самого танка.
function ENT:UnlockAimVector()
    self._AimVectorUnlocked = true
end

function ENT:LockAimVector()
    self._AimVectorUnlocked = nil
end

-- Направление наведения основной пушки водителя.
function ENT:GetAimVector()
    if not self._AimVectorUnlocked then
        return baseclass.Get("lvs_base_wheeldrive").GetAimVector(self)
    end

    if self:GetAI() then
        return self:GetAIAimVector()
    end

    local pod = self:GetDriverSeat()

    if not IsValid(pod) then
        return self:GetForward()
    end

    local driver = self:GetDriver()

    if not IsValid(driver) then
        return pod:GetForward()
    end

    if SERVER then
        return pod:WorldToLocalAngles(driver:EyeAngles()):Forward()
    end

    return driver:EyeAngles():Forward()
end

-- Согласование камеры водителя с направлением наведения.
if CLIENT then
    local OriginalCalcViewDirectInput = ENT.CalcViewDirectInput

    function ENT:CalcViewDirectInput(ply, pos, angles, fov, pod)
        if self._AimVectorUnlocked and ply == self:GetDriver() then
            return self:CalcViewMouseAim(
                ply, pos, ply:EyeAngles(), fov, pod
            )
        end

        return OriginalCalcViewDirectInput(
            self, ply, pos, angles, fov, pod
        )
    end
end

-- Включение перед штатным расчётом башни.
local OriginalAimTurret = ENT.AimTurret

function ENT:AimTurret()
    local ent = self:GetWeaponHandler(self.TurretPodIndex or 1)

    if IsValid(ent) then
        ent:UnlockAimVector()
    end

    return OriginalAimTurret(self)
end

