-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_honeybadger.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_honeybadger")
end

SWEP.DrawCrosshair=true


SWEP.PrintName="AAC Honey Badger"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=43


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_aacbadger.mdl")
SWEP.WorldModel=Model("models/weapons/w_aac_honeybadger.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=791
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=24


SWEP.Primary.SpreadHip=0.023
SWEP.Primary.SpreadIronSights=0.014


SWEP.Primary.KickUp=0.5
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_HoneyB.single"


SWEP.Secondary.ScopeZoom=3.5
SWEP.Secondary.UseAimpoint=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-3.096,-3.695,0.815)
SWEP.SightsAng=Vector(0.039,0,0)

SWEP.RunSightsPos=Vector(4.094,-5.454,-2.618)
SWEP.RunSightsAng=Vector(-8.957,53.188,-9.195)
end

list.Add("NPCUsableWeapons",{class="m9k_honeybadger",title=SWEP.PrintName,category="M9K"})
