-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pet/shared.lua
if SERVER then
    AddCSLuaFile()
end

SWEP.Base = "weapon_base"
SWEP.Category = "Projet Patate"
SWEP.PrintName = "Chien"
SWEP.Author = "Snoopy / Projet Patate"
SWEP.Contact = ""
SWEP.Purpose = "Il aboie… mais il peut aussi mordre."
SWEP.Instructions = "Clic gauche : mordre. Clic droit : aboyer."

SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.AdminOnly = true
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = true
SWEP.Weight = 10
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.UseHands = true
SWEP.HoldType = "normal"

SWEP.FiresUnderwater = true
SWEP.Primary = {
    ClipSize = -1,
    DefaultClip = -1,
    Automatic = false,
    Ammo = "none",
    Damage = 25,
    Force = 20,
    Delay = 0.5
}
SWEP.Secondary = {
    ClipSize = -1,
    DefaultClip = -1,
    Automatic = false,
    Ammo = "none",
    Delay = 0.5
}

local BITE_SOUND = "weapons/weapon_pet/doggrowl_1.wav"
local BARK_SOUNDS = {
    "weapons/weapon_pet/dogbark_1.wav",
    "weapons/weapon_pet/dogbark_2.wav",
    "weapons/weapon_pet/dogbark_3.wav"
}

if CLIENT then
    SWEP.BounceWeaponIcon = false
    SWEP.DrawWeaponInfoBox = false
    killicon.AddAlias("weapon_pet", "weapon_crowbar")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)

    for _, soundPath in ipairs(BARK_SOUNDS) do
        util.PrecacheSound(soundPath)
    end
    util.PrecacheSound(BITE_SOUND)
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    return true
end

function SWEP:Holster()
    return true
end

function SWEP:DrawWorldModel()
    return false
end

function SWEP:PreDrawViewModel()
    return true
end

local function ViewPunchOwner(owner, strength)
    if not IsValid(owner) then return end
    strength = tonumber(strength) or 1
    owner:ViewPunch(Angle(math.Rand(-strength, -strength * 0.35), math.Rand(-strength * 0.35, strength * 0.35), 0))
end

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() then return end
    if owner:WaterLevel() >= 3 and not self.FiresUnderwater then return end

    local nextAttack = CurTime() + self.Primary.Delay
    self:SetNextPrimaryFire(nextAttack)
    self:SetNextSecondaryFire(nextAttack)

    if CLIENT then return end

    ViewPunchOwner(owner, 2.2)

    owner:LagCompensation(true)
    local startPos = owner:GetShootPos()
    local aim = owner:GetAimVector()
    local trace = util.TraceHull({
        start = startPos,
        endpos = startPos + aim * 100,
        filter = { owner, self },
        mins = Vector(-12, -12, -12),
        maxs = Vector(12, 12, 12),
        mask = MASK_SHOT_HULL
    })
    owner:LagCompensation(false)

	local hitEntity = trace.Entity
	local contact = trace.Hit and not trace.HitSky and IsValid(hitEntity) and not hitEntity:IsWorld()
	local separated = contact and PPLimbo and PPLimbo.IsSeparated(owner, hitEntity)
	-- La prise a sa propre piste de morsure synchronisée avec le bond.
	if contact and not separated and (hitEntity:IsPlayer() or hitEntity:IsNPC()) and CPC and CPC.TryPounce
		and CPC.TryPounce(owner, hitEntity, self) then return end
	owner:EmitSound(BITE_SOUND, 72, math.random(96, 104), 0.9, CHAN_AUTO)
	if not trace.Hit or trace.HitSky or separated then return end
	if contact then
        local damageInfo = DamageInfo()
        damageInfo:SetAttacker(owner)
        damageInfo:SetInflictor(self)
        damageInfo:SetDamage(self.Primary.Damage)
        damageInfo:SetDamageType(DMG_SLASH)
        damageInfo:SetDamageForce(aim * (300 * self.Primary.Force))
        damageInfo:SetDamagePosition(trace.HitPos)
        hitEntity:DispatchTraceAttack(damageInfo, trace, aim)
    else
        util.Decal("ManhackCut", trace.HitPos + trace.HitNormal, trace.HitPos - trace.HitNormal)
    end
end

function SWEP:SecondaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() then return end

    local nextAttack = CurTime() + self.Secondary.Delay
    self:SetNextPrimaryFire(nextAttack)
    self:SetNextSecondaryFire(nextAttack)

    if CLIENT then return end

    owner:EmitSound(BARK_SOUNDS[math.random(#BARK_SOUNDS)], 75, math.random(96, 106), 0.95, CHAN_AUTO)
    ViewPunchOwner(owner, 0.8)
end

function SWEP:Reload()
end

