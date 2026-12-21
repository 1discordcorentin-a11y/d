-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m92beretta.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m92beretta")
end


SWEP.PrintName="M92 Beretta"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=26


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_pistberettam92.mdl")
SWEP.WorldModel=Model("models/weapons/w_beretta_m92.mdl")

SWEP.HoldType="pistol"


SWEP.Primary.Ammo="pistol"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=15
SWEP.Primary.DefaultClip=45

SWEP.Primary.RPM=500
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=14


SWEP.Primary.SpreadHip=0.027
SWEP.Primary.SpreadIronSights=0.019


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_m92b.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,1,0.5)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(3.444,-8.823,-8.27)
SWEP.RunSightsAng=Vector(60.695,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_m92beretta",title=SWEP.PrintName,category="M9K"})
