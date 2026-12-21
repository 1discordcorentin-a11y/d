-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_milkormgl.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_ex41")
end


SWEP.PrintName="Milkor Mk1"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=30


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_milkor_mgl1.mdl")
SWEP.WorldModel=Model("models/weapons/w_milkor_mgl1.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="40mmGrenade"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=6

SWEP.Primary.RPM=250


SWEP.Primary.KickUp=1.5
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="40mmGrenade.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.5

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(0,0,1.2)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.444,-3.77,-0.329)
SWEP.RunSightsAng=Vector(-5.738,-37.869,0)
end

function SWEP:FireWeapon()













self:AddRecoil()
end

list.Add("NPCUsableWeapons",{class="m9k_milkormgl",title=SWEP.PrintName,category="M9K"})
