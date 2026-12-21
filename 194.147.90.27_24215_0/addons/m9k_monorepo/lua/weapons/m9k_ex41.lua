-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_ex41.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_ex41")
end


SWEP.PrintName="EX41"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=28


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_ex41.mdl")
SWEP.WorldModel=Model("models/weapons/w_ex41.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="40mmGrenade"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=3
SWEP.Primary.DefaultClip=6

SWEP.Primary.RPM=45


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="40mmGrenade.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.5

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-0.5,0,1)
SWEP.SightsAng=Vector(1,0,0)

SWEP.RunSightsPos=Vector(3.279,-5.574,0)
SWEP.RunSightsAng=Vector(-1.721,49.917,0)
end

function SWEP:SetWeaponAnim(act,time)
if act==ACT_VM_IDLE then return end

 return BaseClass.SetWeaponAnim(self,act,time)
end

function SWEP:FireWeapon()













self:AddRecoil()
end

list.Add("NPCUsableWeapons",{class="m9k_ex41",title=SWEP.PrintName,category="M9K"})
