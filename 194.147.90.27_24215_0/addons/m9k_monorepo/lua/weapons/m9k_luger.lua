-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_luger.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_luger")
end


SWEP.PrintName="P08 Luger"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=24


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_p08_luger.mdl")
SWEP.WorldModel=Model("models/weapons/w_luger_p08.mdl")

SWEP.HoldType="pistol"


SWEP.Primary.Ammo="pistol"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=8
SWEP.Primary.DefaultClip=45

SWEP.Primary.RPM=825
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=23


SWEP.Primary.SpreadHip=0.021
SWEP.Primary.SpreadIronSights=0.011


SWEP.Primary.KickUp=0.35
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.2


SWEP.Primary.Sound="weapon_luger.single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-0.5)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,0,1.5)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(1,-10,-7)
SWEP.RunSightsAng=Vector(50,-35,0)
end

list.Add("NPCUsableWeapons",{class="m9k_luger",title=SWEP.PrintName,category="M9K"})
