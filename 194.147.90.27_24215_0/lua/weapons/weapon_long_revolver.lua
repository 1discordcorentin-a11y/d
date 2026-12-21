-- oink.industries
-- lua source: lua/weapons/weapon_long_revolver.lua
AddCSLuaFile()

SWEP.PrintName="Длинный револьвер"
SWEP.Instructions="ЛКМ: Выстрелить"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.Slot=1
SWEP.ViewModel="models/weapons/default/c_357.mdl"
SWEP.WorldModel="models/weapons/default/w_357.mdl"
SWEP.UseHands=true

SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=6

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=true
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:PrimaryAttack()
if!self:CanPrimaryAttack()then return end

 self:EmitSound("Weapon_357.Single")
self:ShootBullet(75,1,0.01)
self:ShootBullet(50,2,0.05)
self:SetNextPrimaryFire(CurTime()+1)
self:TakePrimaryAmmo(3)

local owner=self:GetOwner()
owner:ViewPunch(Angle(-5,0,0))
end

function SWEP:SecondaryAttack()

end
