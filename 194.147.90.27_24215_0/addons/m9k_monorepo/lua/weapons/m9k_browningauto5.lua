-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_browningauto5.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_browningauto5")
end


SWEP.PrintName="Browning Auto 5"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=32


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_brown_auto5.mdl")
SWEP.WorldModel=Model("models/weapons/w_browning_auto.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=250
SWEP.Primary.NumShots=9
SWEP.Primary.Damage=10


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.03


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.8
SWEP.Primary.KickHorizontal=0.6


SWEP.Primary.Sound="Weapon_a5.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.35

 do

 SWEP.CustomIdlePos=Vector(-1,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,0,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.116,-3.935,0.492)
SWEP.RunSightsAng=Vector(-19.894,-47.624,10.902)
end

list.Add("NPCUsableWeapons",{class="m9k_browningauto5",title=SWEP.PrintName,category="M9K"})
