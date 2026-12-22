-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_bipod.lua
local function isBipodSupport(tr)
    return tr.Hit and not tr.HitSky and not tr.StartSolid and not tr.AllSolid
        and tr.HitNormal and tr.HitNormal.z >= 0.7 or false
end

function SWEP:ThinkBipod()
    local bip = self:GetBipod()
    local owner = self:GetOwner()

    if bip then
        if owner:KeyDown(IN_BACK) or self:MustExitBipod() then
            self:ExitBipod()
        end
    else
        if owner:KeyPressed(IN_ATTACK2) and self:CanBipod() then
            self:EnterBipod()
        end
    end
end

function SWEP:MustExitBipod()
    if !self:GetProcessedValue("Bipod", true) then return true end
    if self:GetSprintAmount() > 0 then return true end
    if self:GetUBGL() then return true end

    if self:GetOwner():GetVelocity():LengthSqr() > 100 then return true end
    if not self:HasBipodSupport(self:GetBipodAng()) then return true end

    return false
end

function SWEP:CanBipod(ang)
    if !self:GetProcessedValue("Bipod", true) then return end
    if self:GetSprintAmount() > 0 then return end
    if self:GetReloading() and !self:GetBipod() then return end
    if self:GetUBGL() then return end
    if self:GetAnimLockTime() > CurTime() then return end

    if self:GetEnterBipodTime() + 1 > CurTime() then return end

    local owner = self:GetOwner()

    if owner:KeyDown(IN_FORWARD) or owner:KeyDown(IN_BACK) or owner:KeyDown(IN_MOVELEFT) or owner:KeyDown(IN_MOVERIGHT) then return end

    return self:HasBipodSupport(ang)
end

function SWEP:HasBipodSupport(ang)
    local owner = self:GetOwner()
    local pos = owner:EyePos()
    ang = ang or owner:EyeAngles()
    local support = pos + Angle(0, ang.y, 0):Forward() * 24
    local tr = util.TraceLine({
        start = pos,
        endpos = support,
        filter = owner,
        mask = MASK_PLAYERSOLID
    })

    if tr.Hit or tr.StartSolid or tr.AllSolid or tr.HitSky then return false end

    local tr2 = util.TraceHull({
        start = support,
        endpos = support - Vector(0, 0, 32),
        filter = owner,
        maxs = Vector(2, 2, 2),
        mins = Vector(-2, -2, -2),
        mask = MASK_PLAYERSOLID
    })

    return isBipodSupport(tr2)
end

function SWEP:EnterBipod()
    if self:GetBipod() or not self:CanBipod() then return end

    self:SetBipod(true)
    local soundtab1 = {
        name = "enterbipod",
        sound = self:RandomChoice(self:GetProcessedValue("EnterBipodSound", true))
    }
    self:PlayTranslatedSound(soundtab1)
    self:PlayAnimation(self.SightIsAlsoBipodAnims and "enter_sights" or "enter_bipod", 1, true)
    self:SetEnterBipodTime(CurTime())

    local owner = self:GetOwner()

    self:SetBipodAng(owner:EyeAngles())
    self:SetBipodPos(owner:EyePos() + (owner:EyeAngles():Forward() * 4) - Vector(0, 0, 2))

    self:ExitSights()

    owner.ARC9_HadNoDMGForceEFlag = owner:IsEFlagSet( EFL_NO_DAMAGE_FORCES )
    owner:AddEFlags( EFL_NO_DAMAGE_FORCES )
end

function SWEP:ExitBipod(force)
    if !self:GetBipod() then return end

    self:SetBipod(false)
    local soundtab1 = {
        name = "exitbipod",
        sound = self:RandomChoice(self:GetProcessedValue("ExitBipodSound", true))
    }
    self:PlayTranslatedSound(soundtab1)
    self:SetEnterBipodTime(CurTime())

    self:PlayAnimation(self.SightIsAlsoBipodAnims and "exit_sights" or "exit_bipod", 1, true)

    self:CancelReload()

    self:ExitSights()

    local owner = self:GetOwner()

    if !owner.ARC9_HadNoDMGForceEFlag then owner:RemoveEFlags( EFL_NO_DAMAGE_FORCES ) end
    owner.ARC9_HadNoDMGForceEFlag = nil
end

SWEP.BipodTime = 0.5

function SWEP:GetBipodAmount()
    local bipodamount = 0

    if self:GetBipod() then
        local d = math.Clamp(CurTime() - self:GetEnterBipodTime(), 0, self:GetValue("BipodTime"))
        bipodamount = d / self:GetValue("BipodTime")
    end

    return bipodamount
end
