-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_remington870.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_remington870")
end


SWEP.PrintName="Remington 870"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=26


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_rem870tactical.mdl")
SWEP.WorldModel=Model("models/weapons/w_remington_870_tact.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=8
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=70
SWEP.Primary.NumShots=9
SWEP.Primary.Damage=10


SWEP.Primary.SpreadHip=0.035
SWEP.Primary.SpreadIronSights=0.035


SWEP.Primary.KickUp=1.25
SWEP.Primary.KickDown=0.8
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="WepRem870.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.45

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,1,0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(6.534,-4.646,1.654)
SWEP.RunSightsAng=Vector(-19.567,68.622,0)
end

list.Add("NPCUsableWeapons",{class="m9k_remington870",title=SWEP.PrintName,category="M9K"})
