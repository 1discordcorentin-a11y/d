-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_spas12.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_spas12")
end


SWEP.PrintName="SPAS 12"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=27


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_spas12_shot.mdl")
SWEP.WorldModel=Model("models/weapons/w_spas_12.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=8
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=350
SWEP.Primary.NumShots=10
SWEP.Primary.Damage=10


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.03


SWEP.Primary.KickUp=1.5
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.7


SWEP.Primary.Sound="spas_12_shoty.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.4

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,2)

SWEP.SightsPos=Vector(1,0,0.5)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(-3.116,-3.935,0.492)
SWEP.RunSightsAng=Vector(-19.894,-47.624,10.902)
end

list.Add("NPCUsableWeapons",{class="m9k_spas12",title=SWEP.PrintName,category="M9K"})
