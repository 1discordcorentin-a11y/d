-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_suicide_bomb.lua
AddCSLuaFile()

SWEP.m_WeaponDeploySpeed=10

 do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_suicide_bomb")
end

SWEP.BounceWeaponIcon=false
SWEP.DrawWeaponInfoBox=false

SWEP.PrintName="Timed C4"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=27

SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70
SWEP.ViewModel=Model("models/weapons/v_sb.mdl")
SWEP.WorldModel=Model("models/weapons/w_sb.mdl")

SWEP.Primary.Ammo="C4Explosive"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=1

SWEP.Secondary.Ammo=""
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=0

function SWEP:Initialize()
self:SetHoldType("slam")
end

function SWEP:SetupDataTables()
self:NetworkVar("Float","Delay")
self:NetworkVar("Float","FinishPlant")
end

function SWEP:Deploy()
self:SetHoldType("slam")
self:SendWeaponAnim(ACT_VM_DRAW)
self:SetNextPrimaryFire(CurTime()+self:SequenceDuration())
self:SetNextSecondaryFire(CurTime())

return true
end

function SWEP:Holster()
self:SetFinishPlant(0)

return true
end

function SWEP:PrimaryAttack()
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

self:SetFinishPlant(CurTime()+self:SequenceDuration())
self:SetNextPrimaryFire(math.huge)
self:SetNextSecondaryFire(math.huge)
end

function SWEP:SecondaryAttack()
self:SetNextSecondaryFire(CurTime()+0.1)
self:EmitSound("C4.PlantSound")

local delay=self:GetDelay()

if delay<15 then
 delay=delay+5
 elseif delay<60 then
 delay=delay*2
 else
 delay=0
 end

 self:SetDelay(delay)










end

function SWEP:Reload()
end

function SWEP:PlantC4()
self:TakePrimaryAmmo(1)

local ply=self:GetOwner()

ply:SetAnimation(PLAYER_ATTACK1)

self:SendWeaponAnim(ACT_VM_DRAW)
self:SetNextPrimaryFire(CurTime()+self:SequenceDuration())
self:SetNextSecondaryFire(CurTime())









































end

function SWEP:Suicide()
if!IsFirstTimePredicted()then return end

 local ply=self:GetOwner()
local pos=ply:GetPos()

local effect=EffectData()
effect:SetOrigin(pos)

util.Effect("ThumperDust",effect)
util.Effect("Explosion",effect)

effect:SetNormal(Vector(0,0,1))
effect:SetEntity(owner)
effect:SetScale(1.3)
effect:SetRadius(67)
effect:SetMagnitude(18)
util.Effect("m9k_gdcw_cinematicboom",effect)

self:TakePrimaryAmmo(1)








self:EmitSound("C4.Explode",70)
end

function SWEP:Think()
local time=self:GetFinishPlant()
local ct=CurTime()

if time>0&&time<=ct then
 self:SetFinishPlant(0)

if self:GetDelay()==0 then
 self:Suicide()
else
 self:PlantC4()
end
 end
end

function SWEP:OnReloaded()
self:SetWeaponHoldType(self:GetHoldType())
end
