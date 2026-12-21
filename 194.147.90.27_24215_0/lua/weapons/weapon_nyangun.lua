-- oink.industries
-- lua source: lua/weapons/weapon_nyangun.lua
AddCSLuaFile()
AddCSLuaFile("effects/rb655_nyan_tracer.lua")
AddCSLuaFile("effects/rb655_nyan_bounce.lua")

SWEP.PrintName="Нян-ган"
SWEP.Instructions="ЛКМ: Выстрелить\nПКМ: Выстрелить дробью\nR: Выстрелить бомбой"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModel="models/weapons/c_smg1.mdl"
SWEP.WorldModel="models/weapons/w_smg1.mdl"
SWEP.ViewModelFOV=54
SWEP.UseHands=true

SWEP.Slot=2
SWEP.SlotPos=5
SWEP.DrawAmmo=false

SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:Initialize()
self:SetHoldType("smg")
end

function SWEP:Deploy()
self:SendWeaponAnim(ACT_VM_DRAW)
self:SetNextPrimaryFire(CurTime()+0.83)
return true
end

function SWEP:PrimaryAttack()
local owner=self:GetOwner()

if owner:IsNPC()then
 self:EmitSound("weapons/nyan/nya".. math.random(1,2).. ".wav",100,math.random(60,80))
else
 if self.LoopSound then
 self.LoopSound:ChangeVolume(1,0.1)
else
 self.LoopSound=CreateSound(owner,"weapons/nyan/nyan_loop.wav")
self.LoopSound:Play()
end
 end

 if IsFirstTimePredicted()then
 owner:FireBullets({
Num=1,
Src=owner:GetShootPos(),
Dir=owner:GetAimVector(),
Spread=Vector(0.01,0.01,0),
Tracer=1,
Force=5,
Damage=16,
TracerName="rb655_nyan_tracer",
Inflictor=self
})

self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
owner:SetAnimation(PLAYER_ATTACK1)
end

 local next_fire=CurTime()+0.1
 self:SetNextPrimaryFire(next_fire)
self:SetNextSecondaryFire(next_fire)
end

function SWEP:SecondaryAttack()
local owner=self:GetOwner()

if IsFirstTimePredicted()then
 self:EmitSound("weapons/nyan/nya".. math.random(1,2).. ".wav",100,math.random(85,100))

owner:FireBullets({
Num=6,
Src=owner:GetShootPos(),
Dir=owner:GetAimVector(),
Spread=Vector(0.1,0.1,0),
Tracer=1,
Force=10,
Damage=8,
TracerName="rb655_nyan_tracer",
Inflictor=self
})

self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
owner:SetAnimation(PLAYER_ATTACK1)
end

 local next_fire=CurTime()+0.5
 self:SetNextPrimaryFire(next_fire)
self:SetNextSecondaryFire(next_fire)
end

function SWEP:Reload()
if self:GetNextPrimaryFire()>CurTime()then return end

 local owner=self:GetOwner()
if!owner:KeyPressed(IN_RELOAD)then return end





















 self:EmitSound("weapons/nyan/nya".. math.random(1,2).. ".wav",100,math.random(60,80))
self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
owner:SetAnimation(PLAYER_ATTACK1)

local next_fire=CurTime()+1
 self:SetNextPrimaryFire(next_fire)
self:SetNextSecondaryFire(next_fire)
end

function SWEP:KillSounds()
if self.LoopSound then
 self.LoopSound:Stop()
self.LoopSound=nil
 end
end

function SWEP:OnRemove()
self:KillSounds()
end

function SWEP:OnDrop()
self:KillSounds()
end

function SWEP:Holster()
self:KillSounds()
return true
end

function SWEP:Think()
local owner=self:GetOwner()

if(owner:IsPlayer()&&owner:KeyReleased(IN_ATTACK)||!owner:KeyDown(IN_ATTACK))&&self.LoopSound then
 self.LoopSound:ChangeVolume(0,0.1)
end
end

function SWEP:DoImpactEffect(trace)
local effect=EffectData()
effect:SetStart(trace.HitPos)
effect:SetOrigin(trace.HitNormal+VectorRand(-0.5,0.5))
util.Effect("rb655_nyan_bounce",effect)

return true
end

function SWEP:FireAnimationEvent()
return true
end
