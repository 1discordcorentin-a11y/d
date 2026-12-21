-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_winchester73.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_winchester73")
end


SWEP.PrintName="73 Winchester Carbine"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=41


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_winchester1873.mdl")
SWEP.WorldModel=Model("models/weapons/w_winchester_1873.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="AirboatGun"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=8
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=66
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=85


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.001


SWEP.Primary.KickUp=0.2
SWEP.Primary.KickDown=0
SWEP.Primary.KickHorizontal=0.1


SWEP.Primary.Sound="Weapon_73.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.54

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(3,0,1)
SWEP.SightsAng=Vector(0,0,2)

SWEP.RunSightsPos=Vector(2.5,-10,-8)
SWEP.RunSightsAng=Vector(19.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_winchester73",title=SWEP.PrintName,category="M9K"})
