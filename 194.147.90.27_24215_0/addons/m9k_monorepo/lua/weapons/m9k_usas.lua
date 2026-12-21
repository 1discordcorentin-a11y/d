-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_usas.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_usas")
end


SWEP.PrintName="USAS"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=29


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_usas12_shot.mdl")
SWEP.WorldModel=Model("models/weapons/w_usas_12.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=20
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=260
SWEP.Primary.NumShots=10
SWEP.Primary.Damage=7


SWEP.Primary.SpreadHip=0.048
SWEP.Primary.SpreadIronSights=0.048


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.7


SWEP.Primary.Sound="Weapon_usas.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2,0,0)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(-1.0328,0,0)
SWEP.RunSightsAng=Vector(-15.2146,-36.522,10)
end


function SWEP:SetWeaponAnim(act,time)
if self:IsReloading()&&act==ACT_VM_IDLE then
 act=ACT_SHOTGUN_RELOAD_FINISH
 end

 if act==ACT_VM_RELOAD then
 BaseClass.SetWeaponAnim(self,ACT_SHOTGUN_RELOAD_START)
self:SetNextIdle(CurTime()+0.8)

return CurTime()+1.7
 end

 return BaseClass.SetWeaponAnim(self,act,time)
end

list.Add("NPCUsableWeapons",{class="m9k_usas",title=SWEP.PrintName,category="M9K"})
