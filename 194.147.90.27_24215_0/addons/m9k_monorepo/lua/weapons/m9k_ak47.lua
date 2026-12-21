-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_ak47.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_ak47")
end


SWEP.PrintName="AK-47"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=22


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_dot_ak47.mdl")
SWEP.WorldModel=Model("models/weapons/w_ak47_m9k.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.023
SWEP.Primary.SpreadIronSights=0.013


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="47ak.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2,-4,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-1.841,-3.386,2)
SWEP.RunSightsAng=Vector(-20.441,-41.614,0)
end

list.Add("NPCUsableWeapons",{class="m9k_ak47",title=SWEP.PrintName,category="M9K"})
