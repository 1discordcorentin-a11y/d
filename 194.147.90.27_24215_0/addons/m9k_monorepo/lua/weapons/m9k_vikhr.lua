-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_vikhr.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_vikhr")
end


SWEP.PrintName="SR-3M Vikhr"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=40


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_dmg_vikhr.mdl")
SWEP.WorldModel=Model("models/weapons/w_dmg_vikhr.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=900
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=29


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.014


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Dmgfok_vikhr.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,-1)

SWEP.SightsPos=Vector(-1,0,-0.5)
SWEP.SightsAng=Vector(0,0,-1)

SWEP.RunSightsPos=Vector(2,-2,-1)
SWEP.RunSightsAng=Vector(-11.5931,48.4648,-19.7039)
end

list.Add("NPCUsableWeapons",{class="m9k_vikhr",title=SWEP.PrintName,category="M9K"})
