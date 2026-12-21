-- oink.industries
-- lua source: lua/weapons/weapon_roulette.lua
AddCSLuaFile()

SWEP.PrintName="Русская рулетка"
SWEP.Instructions="ЛКМ: Выстрелить\nПКМ: Прокрутить барабан\nR: Перезарядка\nE + R: Выбросить револьвер"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModel="models/weapons/c_357.mdl"
SWEP.WorldModel="models/weapons/w_357.mdl"
SWEP.UseHands=true

SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=32
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="357"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"

function SWEP:SetupDataTables()
self:NetworkVar("Int",0,"DeathBullet")




end

function SWEP:PrimaryAttack()
if!self:CanPrimaryAttack()then return end

 if self:Clip1()==self:GetDeathBullet()then











 else
 self:EmitSound("Weapon_Pistol.Empty")
end

 self:TakePrimaryAmmo(1)
end

function SWEP:Reload()
local owner=self:GetOwner()

if owner:KeyDown(IN_USE)then




 return
 end

 self:DefaultReload(ACT_VM_RELOAD)




end

function SWEP:SecondaryAttack()
if!self:CanPrimaryAttack()then return end
 self:EmitSound("weapons/357/357_spin1.wav")




end
