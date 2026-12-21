-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_pkm.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_pkm")
end


SWEP.PrintName="PKM"
SWEP.Author="TankNut"

SWEP.Category="M9K Machine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=38


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_mach_russ_pkm.mdl")
SWEP.WorldModel=Model("models/weapons/w_mach_russ_pkm.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=100
SWEP.Primary.DefaultClip=200

SWEP.Primary.RPM=750
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=33


SWEP.Primary.SpreadHip=0.035
SWEP.Primary.SpreadIronSights=0.02


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="pkm.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(-1,0.5,0)

SWEP.SightsPos=Vector(-1,0,0)
SWEP.SightsAng=Vector(-1,0,0)

SWEP.RunSightsPos=Vector(5.276,-3.859,0)
SWEP.RunSightsAng=Vector(-14.606,52.087,0)
end

list.Add("NPCUsableWeapons",{class="m9k_pkm",title=SWEP.PrintName,category="M9K"})
