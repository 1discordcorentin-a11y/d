-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_dbarrel.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_dbarrel")
end


SWEP.PrintName="Double Barrel Shotgun"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=21


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_doublebarrl.mdl")
SWEP.WorldModel=Model("models/weapons/w_double_barrel_shotgun.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=2
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=250
SWEP.Primary.NumShots=18
SWEP.Primary.Damage=10


SWEP.Primary.KickUp=10
SWEP.Primary.KickDown=5
SWEP.Primary.KickHorizontal=5


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.5

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(11.475,-7.705,-2.787)
SWEP.RunSightsAng=Vector(0.574,51.638,5.737)
end

function SWEP:ShouldAimState()
return false
end

local isDoubleShot=false

function SWEP:TakeAmmo()
self:TakePrimaryAmmo(isDoubleShot&&2||1)
end

function SWEP:GetAimCone()
return isDoubleShot&&0.06||0.03
end

function SWEP:FireEffects()
self:GetOwner():SetAnimation(PLAYER_ATTACK1)

self:EmitSound(isDoubleShot&&"dbarrel_dblast"||"Double_Barrel.Single")
self:SetWeaponAnim(ACT_VM_PRIMARYATTACK)
end

function SWEP:ModifyBullet(bullet)
if isDoubleShot then
 bullet.Num=31
 end
end

function SWEP:SecondaryAttack()
if self:GetNextPrimaryFire()>CurTime()then return end

 if self:Clip1()==2 then
 isDoubleShot=true
 end

 self:PrimaryAttack()

isDoubleShot=false
end

list.Add("NPCUsableWeapons",{class="m9k_dbarrel",title=SWEP.PrintName,category="M9K"})
