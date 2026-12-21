-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_magpulpdr.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_magpulpdr")
end


SWEP.PrintName="Magpul PDR"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=45


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_pdr_smg.mdl")
SWEP.WorldModel=Model("models/weapons/w_magpul_pdr.mdl")

SWEP.HoldType="smg"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=575
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.02


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="MAG_PDR.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(3,0,1)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-2.437,-1.364,1.45)
SWEP.RunSightsAng=Vector(-15.263,-41.1,0)
end

list.Add("NPCUsableWeapons",{class="m9k_magpulpdr",title=SWEP.PrintName,category="M9K"})
