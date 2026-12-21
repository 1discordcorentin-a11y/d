-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_smgp90.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_smgp90")
end


SWEP.PrintName="FN P90"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=51


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_p90_smg.mdl")
SWEP.WorldModel=Model("models/weapons/w_fn_p90.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=50
SWEP.Primary.DefaultClip=100

SWEP.Primary.RPM=900
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=18


SWEP.Primary.SpreadHip=0.032
SWEP.Primary.SpreadIronSights=0.02


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="P90_weapon.single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,0,1.2)
SWEP.SightsAng=Vector(1,0,0)

SWEP.RunSightsPos=Vector(-1.3095,-2,1)
SWEP.RunSightsAng=Vector(-15.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_smgp90",title=SWEP.PrintName,category="M9K"})
