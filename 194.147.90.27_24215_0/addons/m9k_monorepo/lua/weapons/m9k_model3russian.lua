-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_model3russian.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_model3russian")
end


SWEP.PrintName="S&W Model 3 Russian"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=27


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=60

SWEP.ViewModel=Model("models/weapons/v_pist_model3.mdl")
SWEP.WorldModel=Model("models/weapons/w_model_3_rus.mdl")

SWEP.HoldType="revolver"


SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=115
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Model3.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(1,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2,0,-0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-0.165,-13.329,-8)
SWEP.RunSightsAng=Vector(70,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_model3russian",title=SWEP.PrintName,category="M9K"})
