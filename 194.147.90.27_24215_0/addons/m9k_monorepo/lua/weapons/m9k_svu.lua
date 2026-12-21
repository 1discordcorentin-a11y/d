-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_svu.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_svu")
end


SWEP.PrintName="Dragunov SVU"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=49


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_sniper_svu.mdl")
SWEP.WorldModel=Model("models/weapons/w_dragunov_svu.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=400
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=93


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.0001


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="Weapon_SVU.Single"


SWEP.Secondary.ScopeZoom=9
SWEP.Secondary.UseSVD=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-2)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-3.24,0,0.88)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3.143,-6,-1)
SWEP.RunSightsAng=Vector(-5,55,0)
end

list.Add("NPCUsableWeapons",{class="m9k_svu",title=SWEP.PrintName,category="M9K"})
