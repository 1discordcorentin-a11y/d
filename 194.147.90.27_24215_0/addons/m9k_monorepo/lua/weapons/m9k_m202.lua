-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m202.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m202")
end


SWEP.PrintName="M202"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=32


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_M202.mdl")
SWEP.WorldModel=Model("models/weapons/w_m202.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="RPG_Round"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=4
SWEP.Primary.DefaultClip=4

SWEP.Primary.RPM=300


SWEP.Primary.KickUp=3
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="M202F.single"


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,0)
SWEP.SightsAng=Vector(0,1,0)

SWEP.RunSightsPos=Vector(7.3256,6.8881,-4.8875)
SWEP.RunSightsAng=Vector(-15.596,53.0059,-11.98)
end

function SWEP:SetWeaponAnim(act,time)
if act==ACT_VM_RELOAD then
 act=ACT_VM_DRAW
 end

 return BaseClass.SetWeaponAnim(self,act,time)
end

function SWEP:FireWeapon()













self:AddRecoil()
end

list.Add("NPCUsableWeapons",{class="m9k_m202",title=SWEP.PrintName,category="M9K"})
