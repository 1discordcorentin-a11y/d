-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m29satan.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m29satan")
end


SWEP.PrintName="M29 Satan"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=25


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=60

SWEP.ViewModel=Model("models/weapons/v_pist_satan2.mdl")
SWEP.WorldModel=Model("models/weapons/w_m29_satan.mdl")

SWEP.HoldType="revolver"


SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=115
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=32


SWEP.Primary.SpreadHip=0.015
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="weapon_satan1.single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1.5,1,0)
SWEP.SightsAng=Vector(0,2,0)

SWEP.RunSightsPos=Vector(2.068,-9.632,-5.983)
SWEP.RunSightsAng=Vector(61.171,-5.269,0)
end

list.Add("NPCUsableWeapons",{class="m9k_m29satan",title=SWEP.PrintName,category="M9K"})
