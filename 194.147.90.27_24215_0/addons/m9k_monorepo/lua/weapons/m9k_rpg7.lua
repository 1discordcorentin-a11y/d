-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_rpg7.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_rpg7")
end


SWEP.PrintName="RPG-7"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=34


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_RL7.mdl")
SWEP.WorldModel=Model("models/weapons/w_rl7.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="RPG_Round"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=1
SWEP.Primary.DefaultClip=4

SWEP.Primary.RPM=60


SWEP.Primary.KickUp=3
SWEP.Primary.KickDown=3
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="RPGF.single"


SWEP.Secondary.IronFOV=40


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1.5,-3,0.5)
SWEP.SightsAng=Vector(0,0,-5)

SWEP.RunSightsPos=Vector(2.4946,-1.5644,1.699)
SWEP.RunSightsAng=Vector(-20.1104,35.1164,-12.959)
end

function SWEP:SetWeaponAnim(act,time)
if act==ACT_VM_IDLE then return end

 return BaseClass.SetWeaponAnim(self,act,time)
end

function SWEP:FireWeapon()













self:AddRecoil()
end

list.Add("NPCUsableWeapons",{class="m9k_rpg7",title=SWEP.PrintName,category="M9K"})
