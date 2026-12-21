-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_famas.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_famas")
end


SWEP.PrintName="FAMAS"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=29


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_tct_famas.mdl")
SWEP.WorldModel=Model("models/weapons/w_tct_famas.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=950
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=29


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="Weapon_FAMTC.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0.5,0,-1.5)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,-0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-1,-2,-2)
SWEP.RunSightsAng=Vector(-15,30,-30)
end

list.Add("NPCUsableWeapons",{class="m9k_famas",title=SWEP.PrintName,category="M9K"})
