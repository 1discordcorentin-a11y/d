-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m4a1.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m4a1")
end


SWEP.PrintName="M4A1 Iron"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=33


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_m4a1_iron.mdl")
SWEP.WorldModel=Model("models/weapons/w_m4a1_iron.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=800
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Dmgfok_M4A1.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1.5)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(0.5,0,-0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.0328,0,0)
SWEP.RunSightsAng=Vector(-20.2146,-36.522,10)
end

list.Add("NPCUsableWeapons",{class="m9k_m4a1",title=SWEP.PrintName,category="M9K"})
