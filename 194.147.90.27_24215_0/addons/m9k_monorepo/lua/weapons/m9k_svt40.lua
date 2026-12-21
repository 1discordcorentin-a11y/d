-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_svt40.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_svt40")
end


SWEP.PrintName="SVT 40"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=48


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_snip_svt40.mdl")
SWEP.WorldModel=Model("models/weapons/w_svt_40.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=350
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=80


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.0001


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="Weapon_SVT40.single"


SWEP.Secondary.ScopeZoom=5
SWEP.Secondary.UseMilDot=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-2)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-3.462,-1.775,0.079)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3.388,-4.501,-1)
SWEP.RunSightsAng=Vector(-9.096,47.727,0)
end

list.Add("NPCUsableWeapons",{class="m9k_svt40",title=SWEP.PrintName,category="M9K"})
