-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_sl8.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_sl8")
end


SWEP.PrintName="HK SL8"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=47


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_hk_sl8.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_sl8.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=300
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=60


SWEP.Primary.SpreadHip=0.015
SWEP.Primary.SpreadIronSights=0.001


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.9
SWEP.Primary.KickHorizontal=0.7


SWEP.Primary.Sound="Weapon_hksl8.Single"


SWEP.Secondary.ScopeZoom=9
SWEP.Secondary.UseACOG=true

SWEP.ScopeScale=0.9
SWEP.ReticleScale=0.7


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,2,0)

SWEP.SightsPos=Vector(3.079,-1.333,0.437)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-6.22,-5.277,0)
SWEP.RunSightsAng=Vector(-10.671,-64.598,0)
end

list.Add("NPCUsableWeapons",{class="m9k_sl8",title=SWEP.PrintName,category="M9K"})
