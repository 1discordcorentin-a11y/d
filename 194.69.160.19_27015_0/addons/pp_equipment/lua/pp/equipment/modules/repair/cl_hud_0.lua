-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/repair/cl_hud.lua
return function(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress)
if CLIENT then
    local hasLVSIcon = file.Exists("materials/weapons/lvsrepair.vmt", "GAME") or file.Exists("materials/weapons/lvsrepair.vtf", "GAME")
    SWEP.WepSelectIcon = surface.GetTextureID(hasLVSIcon and "weapons/lvsrepair" or "vgui/entities/weapon_stunstick")
    SWEP.DrawWeaponInfoBox = false

    function SWEP:DrawTargetHUD(target)
        if not IsValid(target) or GetTargetKind(target) == TARGET_NONE then
            self._displayedRepairTarget, self._targetProgress = nil, nil
            return
        end
        local progress, kind, hasMaximum = GetTargetProgress(target)
        local from = target == self._displayedRepairTarget and self._targetProgress or progress
        self._displayedRepairTarget = target
        self._targetProgress = Lerp(math.Clamp(FrameTime() * 12, 0, 1), from, progress)
        PP.UI.HUD.RepairTarget(GetTargetDisplayName(target), self._targetProgress, kind, hasMaximum, progress)
    end

    function SWEP:DrawHeatHUD()
        local now = CurTime()
        local rawHeat = math.Clamp(self:GetHeat() or 0, 0, 1)
        local overheated = self:GetIsOverheated() == true
        local explosionTime = self:GetExplosionTime() or 0
        local nextUseTime = self:GetNextUseTime() or 0
        local displayHeat = (overheated or rawHeat >= 0.995) and 1 or rawHeat
        self._heatProgress = Lerp(math.Clamp(FrameTime() * 10, 0, 1), self._heatProgress or displayHeat, displayHeat)
        if displayHeat >= 1 then self._heatProgress = 1 end

        local state, phase, remaining = "ready", 0, 0
        if nextUseTime > now then
            state = "lock"
            remaining = math.max(0, nextUseTime - now)
            phase = math.Clamp(remaining / POST_OVERHEAT_LOCKOUT, 0, 1)
        elseif explosionTime > now then
            state = "critical"
            remaining = math.max(0, explosionTime - now)
            phase = 1 - math.Clamp(remaining / EXPLOSION_DELAY, 0, 1)
        elseif overheated then
            local hold = math.Clamp(self:GetOverheatHold() or 0, 0, CRITICAL_OVERHEAT_USE)
            state = "overheated"
            remaining = math.max(0, CRITICAL_OVERHEAT_USE - hold)
            phase = math.Clamp(hold / CRITICAL_OVERHEAT_USE, 0, 1)
        end
        PP.UI.HUD.RepairHeat({state=state,phase=phase,remaining=remaining,heat=displayHeat,
            fraction=displayHeat>=1 and 1 or self._heatProgress})
    end

    function SWEP:DrawHUD()
        local owner = self:GetOwner()
        if not IsValid(owner) or owner ~= LocalPlayer() then return end
        local hud = PP.HUD
        if hud and hud.IsGameplayHUDVisible and not hud.IsGameplayHUDVisible(owner) then return end
        local vision = PP.UI.Vision
        if vision and vision.IsPrimaryView and not vision.IsPrimaryView(owner) then return end

        self:DrawTargetHUD(self:GetTargetEnt())
        self:DrawHeatHUD()
    end

    function SWEP:StopAlertSND()
        if self._criticalSnd then
            self._criticalSnd:Stop()
            self._criticalSnd = nil
        end
    end

    function SWEP:ManageWarningSound()
        local owner = self:GetOwner()
        if not IsValid(owner) or owner ~= LocalPlayer() then
            self:StopAlertSND()
            return
        end

        local now = CurTime()
        local explosionTime = self:GetExplosionTime() or 0

        if explosionTime > now then
            if not self._criticalSnd then
                self._criticalSnd = CreateSound(owner, "ambient/alarms/klaxon1.wav")
            end

            if self._criticalSnd then
                self._criticalSnd:PlayEx(0.72, 112)
            end

            if (self._nextCriticalBeep or 0) <= now then
                self._nextCriticalBeep = now + 0.18
                owner:EmitSound("buttons/button10.wav", 50, 160, 0.22, CHAN_AUTO)
            end

            return
        end

        self:StopAlertSND()

        if self:GetIsOverheated() and (self._nextOverheatBeep or 0) <= now then
            self._nextOverheatBeep = now + 0.42
            owner:EmitSound("buttons/blip1.wav", 50, 128, 0.22, CHAN_AUTO)
        end
    end

    function SWEP:ManageSound()
        if not CLIENT then return end

        local shouldPlay = self:GetFlameTime() > CurTime()

        if shouldPlay then
            if not self._snd then
                self._snd = CreateSound(self, REPAIR_LOOP_SOUND)
            end

            if self._snd then
                self._snd:PlayEx(1, 70)
            end
        elseif self._snd then
            self._snd:Stop()
            self._snd = nil
        end

        self:ManageWarningSound()
    end

    function SWEP:DrawEffects(weapon, ply)
        if not IsValid(weapon) or not IsValid(ply) then return end
        if self:GetFlameTime() < CurTime() then return end

        local attachmentID = weapon:LookupAttachment("muzzle")
        if not attachmentID or attachmentID <= 0 then return end

        local muzzle = weapon:GetAttachment(attachmentID)
        if not muzzle then return end

        local now = CurTime()

        if (self._NextFX1 or 0) <= now then
            self._NextFX1 = now + 0.02

            local effectdata = EffectData()
            effectdata:SetOrigin(muzzle.Pos)
            effectdata:SetAngles(muzzle.Ang)
            effectdata:SetScale(0.5)
            util.Effect("MuzzleEffect", effectdata, true, true)
        end

        if (self._NextFX2 or 0) <= now then
            self._NextFX2 = now + 0.06

            local trace = ply:GetEyeTrace()
            if not trace.Hit then return end
            if ply:GetShootPos():DistToSqr(trace.HitPos) > (self.MaxRange * self.MaxRange) then return end

            local effectdata = EffectData()
            effectdata:SetOrigin(trace.HitPos)
            effectdata:SetNormal(trace.HitNormal * 0.15)
            util.Effect("manhacksparks", effectdata, true, true)

            local dlight = DynamicLight(self:EntIndex())
            if dlight then
                dlight.pos = trace.HitPos
                dlight.r = 0
                dlight.g = 210
                dlight.b = 230
                dlight.brightness = 2
                dlight.decay = 500
                dlight.size = 128
                dlight.dietime = CurTime() + 0.1
            end
        end
    end

    function SWEP:PostDrawViewModel(vm, wep, ply)
        self:DrawEffects(vm, ply)
    end

    function SWEP:DrawWorldModel(flags)
        self:DrawModel(flags)

        local owner = self:GetOwner()
        if not IsValid(owner) then return end

        self:DrawEffects(self, owner)

        if owner ~= LocalPlayer() then
            self:ManageSound()
        end
    end
end

end

