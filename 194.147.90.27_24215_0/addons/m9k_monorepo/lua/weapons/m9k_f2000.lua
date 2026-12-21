-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_f2000.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_f2000")
end

SWEP.DrawCrosshair=true


SWEP.PrintName="F2000"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=27


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_tct_f2000.mdl")
SWEP.WorldModel=Model("models/weapons/w_fn_f2000.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=850
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=23


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="Weapon_F2000.Single"


SWEP.Secondary.ScopeZoom=4
SWEP.Secondary.UseACOG=true

SWEP.ScopeScale=0.5
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(3.499,0,1.08)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-7.705,-2.623,1.475)
SWEP.RunSightsAng=Vector(-11.476,-55.083,-2.296)
end

list.Add("NPCUsableWeapons",{class="m9k_f2000",title=SWEP.PrintName,category="M9K"})
