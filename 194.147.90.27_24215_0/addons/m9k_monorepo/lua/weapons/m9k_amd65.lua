-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_amd65.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_amd65")
end


SWEP.PrintName="AMD 65"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=24


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_amd_65.mdl")
SWEP.WorldModel=Model("models/weapons/w_amd_65.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=20
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=750
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=31


SWEP.Primary.SpreadHip=0.021
SWEP.Primary.SpreadIronSights=0.011


SWEP.Primary.KickUp=0.7
SWEP.Primary.KickDown=0.2
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="amd65.single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(-3,0,0)

SWEP.SightsPos=Vector(1,-2,1)
SWEP.SightsAng=Vector(-3,0,0)

SWEP.RunSightsPos=Vector(-5.198,-9.164,0)
SWEP.RunSightsAng=Vector(-8.825,-70,0)
end

list.Add("NPCUsableWeapons",{class="m9k_amd65",title=SWEP.PrintName,category="M9K"})
