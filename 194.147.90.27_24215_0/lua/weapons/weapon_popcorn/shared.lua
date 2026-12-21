-- oink.industries
-- lua source: lua/weapons/weapon_popcorn/shared.lua
SWEP.Spawnable=true
SWEP.ViewModel="models/teh_maestro/popcorn.mdl"
SWEP.WorldModel="models/teh_maestro/popcorn.mdl"

SWEP.Primary.Clipsize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="none"

SWEP.Secondary.Clipsize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"
SWEP.SlotPos=1

function SWEP:PrimaryAttack()










self:SetNextPrimaryFire(CurTime()+5)
end

function SWEP:SecondaryAttack()
























self:SetNextSecondaryFire(CurTime()+5)
end
