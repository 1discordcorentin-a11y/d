-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m249lmg.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m249lmg")
end


SWEP.PrintName="M249 LMG"
SWEP.Author="TankNut"

SWEP.Category="M9K Machine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=35


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_machinegun249.mdl")
SWEP.WorldModel=Model("models/weapons/w_m249_machine_gun.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=150
SWEP.Primary.DefaultClip=300

SWEP.Primary.RPM=855
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=27


SWEP.Primary.SpreadHip=0.035
SWEP.Primary.SpreadIronSights=0.024


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_249M.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,1)
SWEP.SightsAng=Vector(1)

SWEP.RunSightsPos=Vector(3.081,-4.755,-1.476)
SWEP.RunSightsAng=Vector(0,41.884,0)
end

list.Add("NPCUsableWeapons",{class="m9k_m249lmg",title=SWEP.PrintName,category="M9K"})
