-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_coltpython.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_coltpython")
end


SWEP.PrintName="Colt Python"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=57


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_pist_python.mdl")
SWEP.WorldModel=Model("models/weapons/w_colt_python.mdl")

SWEP.HoldType="revolver"


SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=115
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=29


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_ColtPython.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,1)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(2.124,-9.365,-3.987)
SWEP.RunSightsAng=Vector(48.262,-8.214,0)
end

list.Add("NPCUsableWeapons",{class="m9k_coltpython",title=SWEP.PrintName,category="M9K"})
