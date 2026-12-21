-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_model627.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_model627")
end


SWEP.PrintName="S&W Model 627"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=29


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_swmodel_627.mdl")
SWEP.WorldModel=Model("models/weapons/w_sw_model_627.mdl")

SWEP.HoldType="revolver"


SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=120
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=20


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.001


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="model_627perf.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-0.5)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1.5,0,0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-2.419,-6.467,-6.693)
SWEP.RunSightsAng=Vector(56.766,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_model627",title=SWEP.PrintName,category="M9K"})
