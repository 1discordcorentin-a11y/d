-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m79gl.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m79gl")
end


SWEP.PrintName="M79 GL"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=29


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_m79_grenadelauncher.mdl")
SWEP.WorldModel=Model("models/weapons/w_m79_grenadelauncher.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="40mmGrenade"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=1
SWEP.Primary.DefaultClip=1

SWEP.Primary.RPM=45


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="40mmGrenade.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.5

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-2,2,1)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(3.279,-3.574,0)
SWEP.RunSightsAng=Vector(-1.721,49.917,0)
end

function SWEP:SetWeaponAnim(act,time)
if act==ACT_VM_IDLE then return end

 return BaseClass.SetWeaponAnim(self,act,time)
end

function SWEP:FireWeapon()













self:AddRecoil()
end

list.Add("NPCUsableWeapons",{class="m9k_m79gl",title=SWEP.PrintName,category="M9K"})
