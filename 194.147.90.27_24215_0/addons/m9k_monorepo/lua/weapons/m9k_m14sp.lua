-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m14sp.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m14sp")
end


SWEP.PrintName="M14"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=34


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_snip_m14sp.mdl")
SWEP.WorldModel=Model("models/weapons/w_snip_m14sp.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=20
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=750
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=32


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.001


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.6
SWEP.Primary.KickHorizontal=0.6


SWEP.Primary.Sound="Weapon_M14SP.Single"


SWEP.Secondary.IronFOV=45


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-0.5)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(2,-1,-0.5)
SWEP.RunSightsAng=Vector(-11.0116,47.5223,-15.3199)
end

list.Add("NPCUsableWeapons",{class="m9k_m14sp",title=SWEP.PrintName,category="M9K"})
