-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_auga3.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_auga3")
end

SWEP.DrawCrosshair=true


SWEP.PrintName="Steyr AUG A3"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=26


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_auga3sa.mdl")
SWEP.WorldModel=Model("models/weapons/w_auga3.mdl")

SWEP.HoldType="smg"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=700
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=22


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.02


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="aug_a3.Single"


SWEP.Secondary.ScopeZoom=4
SWEP.Secondary.UseAimpoint=true

SWEP.ScopeScale=0.5
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2.275,-2.9708,0.5303)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.0328,0,0)
SWEP.RunSightsAng=Vector(-24.2146,-36.522,10)
end

list.Add("NPCUsableWeapons",{class="m9k_auga3",title=SWEP.PrintName,category="M9K"})
