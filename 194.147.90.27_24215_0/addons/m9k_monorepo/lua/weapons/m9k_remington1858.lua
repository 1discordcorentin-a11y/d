-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_remington1858.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_remington1858")
end


SWEP.PrintName="Remington 1858"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=31


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_pist_re1858.mdl")
SWEP.WorldModel=Model("models/weapons/w_remington_1858.mdl")

SWEP.HoldType="revolver"


SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=150
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=34


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.012


SWEP.Primary.KickUp=0.9
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="Remington.single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(2,0,-2)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(4,0,0)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(-0.165,-15.329,-8)
SWEP.RunSightsAng=Vector(70,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_remington1858",title=SWEP.PrintName,category="M9K"})
