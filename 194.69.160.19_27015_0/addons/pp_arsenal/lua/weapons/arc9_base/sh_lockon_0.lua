-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_lockon.lua
-- i heard this lower fps to 5




function SWEP:CanLockOn(ent)
    local _, reject = self:RunHook("HookC_CannotLockOn", ent)
    if reject then return false end
    if !IsValid(ent) then return false end
    if ent:IsWorld() then return false end
    if ent == self:GetOwner() then return false end

    local canlock = false

    if (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) and self:GetProcessedValue("LocksLiving", true) then
        canlock = true
    end

    if !canlock then
        local lockair = self:GetProcessedValue("LocksAir", true)
        local lockground = self:GetProcessedValue("LocksGround", true)

        if lockair and lockground then
            canlock = true
        elseif lockair or lockground then
            local tr = util.TraceHull({
                start = ent:GetPos(),
                endpos = ent:GetPos() - Vector(0, 0, 256),
                filter = ent,
                mask = MASK_NPCWORLDSTATIC,
                mins = ent:OBBMins(),
                maxs = ent:OBBMaxs()
            })

            if lockair and (!tr.HitWorld or tr.HitSky) then
                canlock = true
            elseif lockground and tr.HitWorld and !tr.HitSky then
                canlock = true
            end
        end
    end

    if ent:Health() == 0 then canlock = false end

    if !canlock then
        local _, can = self:RunHook("HookC_CanLockOn", ent)

        if can then return true end
    end

    return canlock
end

function SWEP:GetLockOnScore(ent, pure)
    local score = 0

    local dot = self:GetOwner():GetAimVector():Dot((ent:GetPos() - self:GetShootPos()):GetNormalized())

    local angle = math.deg(math.acos(dot))
    if angle > self:GetProcessedValue("LockOnFOV", true) then return 0 end

    score = angle / 2
    if pure then return score end

    if ent:IsPlayer() then
        score = score + 100
    end

    if ent:IsNPC() then
        score = score + 25
    end

    if ent:Health() > 0 then
        score = score + (ent:Health() / 7.5)
    end

    score = score + (ent:BoundingRadius() / 10)

    local _, newscore = self:RunHook("HookS_GetLockOnScore", ent)

    score = newscore or score

    return score
end

function SWEP:LockOnTargetInFOV(ent)
    local dot = self:GetOwner():GetAimVector():Dot((ent:GetPos() - self:GetShootPos()):GetNormalized())

    local deg_dot = math.deg(math.acos(dot))

    if deg_dot > self:GetProcessedValue("LockOnFOV", true) then return false end

    return true
end

function SWEP:ThinkLockOn()
    if !self.LockOn then return end
    
    if PPGM.EMP.Active(self:GetOwner()) then
        if IsValid(self:GetLockOnTarget()) then self:SetLockOnTarget(NULL) end
        if self:GetLockedOn() then self:SetLockedOn(false) end
        return
    end
    if !self:GetProcessedValue("LockOn", true) then
        self:SetLockOnTarget(NULL)
        return
    end

    if IsValid(self:GetLockOnTarget()) then
        if self:GetLockOnScore(self:GetLockOnTarget(), true) == 0 then
            self:SetLockOnTarget(NULL)
        else
            if !self:GetLockedOn() and
            self:GetLockOnStartTime() + self:GetProcessedValue("LockOnTime", true) <= CurTime() then
                self:SetLockedOn(true)
                self:RunHook("Hook_LockOn", self:GetLockOnTarget())

                local soundtab = {
                    name = "lockedon",
                    sound = self:GetProcessedValue("LockedOnSound", true),
                }

                self:PlayTranslatedSound(soundtab)
            end
        end
    end

    local bestent = nil
    local bestscore = 0

    for _, ent in ents.Iterator() do
        if !IsValid(ent) or ent:IsWorld() then continue end

        local score = self:GetLockOnScore(ent)

        if score == 0 then continue end
        if !self:CanLockOn(ent) then continue end

        if score > bestscore then
            bestent = ent
            bestscore = score
        end
    end

    if !bestent then
        self:SetLockOnTarget(NULL)
        return
    end

    if bestent != self:GetLockOnTarget() then
        self:SetLockOnStartTime(CurTime())
        self:SetLockOnTarget(bestent)
        self:SetLockedOn(false)

        local soundtab = {
            name = "lockon",
            sound = self:GetProcessedValue("LockOnSound", true),
        }

        self:PlayTranslatedSound(soundtab)
    end
end


