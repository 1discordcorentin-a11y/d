-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_colt1911.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_colt1911")
end


SWEP.PrintName="Colt 1911"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=43


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/f_dmgf_co1911.mdl")
SWEP.WorldModel=Model("models/weapons/s_dmgf_co1911.mdl")

SWEP.HoldType="pistol"


SWEP.Primary.Ammo="pistol"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=7
SWEP.Primary.DefaultClip=45

SWEP.Primary.RPM=700
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=17


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="Dmgfok_co1911.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,1,0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3.444,-7.823,-6.27)
SWEP.RunSightsAng=Vector(60.695,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_colt1911",title=SWEP.PrintName,category="M9K"})
