-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_model500.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_model500")
end


SWEP.PrintName="S&W Model 500"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=28


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_swmodel_500.mdl")
SWEP.WorldModel=Model("models/weapons/w_sw_model_500.mdl")

SWEP.HoldType="revolver"


SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=5
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=100
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=40


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="Model_500.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,-0.5)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(3.444,-7.823,-6.27)
SWEP.RunSightsAng=Vector(60.695,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_model500",title=SWEP.PrintName,category="M9K"})
