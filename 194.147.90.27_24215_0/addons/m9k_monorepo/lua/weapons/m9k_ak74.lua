-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_ak74.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_ak74")
end


SWEP.PrintName="AK-74"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=23


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_tct_ak47.mdl")
SWEP.WorldModel=Model("models/weapons/w_tct_ak47.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=31


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="Tactic_AK47.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(0,0,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-2.3095,-3.0514,0)
SWEP.RunSightsAng=Vector(-19.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_ak74",title=SWEP.PrintName,category="M9K"})
