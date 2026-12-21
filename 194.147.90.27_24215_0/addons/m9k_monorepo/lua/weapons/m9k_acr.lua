-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_acr.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_acr")
end


SWEP.PrintName="ACR"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=21


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_rif_msda.mdl")
SWEP.WorldModel=Model("models/weapons/w_masada_acr.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=825
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="Masada.Single"
SWEP.Primary.SilencedSound="hk416weapon.SilencedSingle"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-2)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,0,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.0328,0,0.888)
SWEP.RunSightsAng=Vector(-24.2146,-36.522,10)
end

list.Add("NPCUsableWeapons",{class="m9k_acr",title=SWEP.PrintName,category="M9K"})
