-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_usp.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_usp")
end


SWEP.PrintName="HK USP"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=34


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_pist_fokkususp.mdl")
SWEP.WorldModel=Model("models/weapons/w_pist_fokkususp.mdl")

SWEP.HoldType="pistol"


SWEP.Primary.Ammo="pistol"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=15
SWEP.Primary.DefaultClip=45

SWEP.Primary.RPM=750
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=16


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="Weapon_fokkususp.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,2,0)
SWEP.CustomIdleAng=Vector(-1,0,-1)

SWEP.SightsPos=Vector(-2.5,2,0.5)
SWEP.SightsAng=Vector(-1,0.2,-5)

SWEP.RunSightsPos=Vector(2.444,-7.823,-6.27)
SWEP.RunSightsAng=Vector(60.695,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_usp",title=SWEP.PrintName,category="M9K"})
