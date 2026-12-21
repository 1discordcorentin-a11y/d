-- oink.industries
-- lua source: lua/weapons/weapon_pumpkinnade.lua
AddCSLuaFile()

SWEP.PrintName="Тыквенная бомба"
SWEP.Instructions="ЛКМ: Бросить тыкву"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModelFOV=54
SWEP.ViewModel="models/weapons/monstermash/c_pumpkin_nade.mdl"
SWEP.WorldModel="models/weapons/monstermash/w_pumpkin_nade.mdl"
SWEP.UseHands=true

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="none"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"

function SWEP:Initialize()
self:SetHoldType("grenade")
end

function SWEP:Deploy()
self:SendWeaponAnim(ACT_VM_DRAW)
return true
end

local ent={}
ent.Base="base_anim"







































do
 function ent:Draw(flags)
self:DrawModel(flags)
local light=DynamicLight(self:EntIndex())

if light then
 light.pos=self:GetPos()
light.r=240
 light.g=104
 light.b=0
 light.brightness=3
 light.decay=2048
 light.size=128
 light.dietime=CurTime()+0.25
 end
 end
end

scripted_ents.Register(ent,"sent_pumpkinnade")

function SWEP:PrimaryAttack()
self:SendWeaponAnim(ACT_VM_THROW)

local owner=self:GetOwner()
owner:SetAnimation(PLAYER_ATTACK1)

















self:SetNextPrimaryFire(CurTime()+2)

timer.Simple(1.5,function()
if self:IsValid()&&owner:IsValid()&&owner:GetActiveWeapon()==self then
 self:SendWeaponAnim(ACT_VM_DRAW)
end
 end)
end

function SWEP:SecondaryAttack()

end
