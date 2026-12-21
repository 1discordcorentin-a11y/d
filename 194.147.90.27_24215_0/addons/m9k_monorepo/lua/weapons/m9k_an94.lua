-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_an94.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_an94")
end


SWEP.PrintName="AN-94"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=25


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=55

SWEP.ViewModel=Model("models/weapons/v_rif_an_94.mdl")
SWEP.WorldModel=Model("models/weapons/w_rif_an_94.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=31


SWEP.Primary.SpreadHip=0.015
SWEP.Primary.SpreadIronSights=0.005


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.1
SWEP.Primary.KickHorizontal=0.3


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2,-2,2)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-5.277,-8.584,2.598)
SWEP.RunSightsAng=Vector(-12.954,-52.088,0)
end

function SWEP:ToggleFiremode()
local automatic=!self:GetAutomatic()
self.Primary.RPM=automatic&&600||300
 self:SetAutomatic(automatic)





self:SetNextAction(CurTime()+0.2)
self:EmitSound("Weapon_AR2.Empty")
end

local isBurstShot=false

function SWEP:TakeAmmo()
isBurstShot=!self:GetAutomatic()&&self:Clip1()>=2

 self:TakePrimaryAmmo(isBurstShot&&2||1)
end

function SWEP:FireEffects()
self:GetOwner():SetAnimation(PLAYER_ATTACK1)

self:EmitSound(isBurstShot&&"an94.Double"||"an94.Single")
self:SetWeaponAnim(ACT_VM_PRIMARYATTACK)
end

function SWEP:ModifyBullet(bullet)
if isBurstShot then
 local spread=self:GetAimCone()
local owner=self:GetOwner()

bullet.Num=2


 bullet.Dir=(owner:GetAimVector():Angle()+owner:GetViewPunchAngles()):Forward()
bullet.Spread=Vector(spread,spread)
end
end

list.Add("NPCUsableWeapons",{class="m9k_an94",title=SWEP.PrintName,category="M9K"})
