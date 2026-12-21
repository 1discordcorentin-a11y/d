-- oink.industries
-- lua source: lua/weapons/weapon_fists.lua

AddCSLuaFile()

SWEP.PrintName="#weapon_fists"
SWEP.Author="Kilburn, robotboy655, MaxOfS2D & Tenrys"
SWEP.Purpose="Well we sure as hell didn't use guns! We would just wrestle Hunters to the ground with our bare hands! I used to kill ten, twenty a day, just using my fists."

SWEP.Slot=0
SWEP.SlotPos=4

SWEP.Spawnable=true

SWEP.ViewModel=Model("models/weapons/c_arms.mdl")
SWEP.WorldModel=""
SWEP.ViewModelFOV=54
SWEP.UseHands=true

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=true
SWEP.Primary.Ammo=""

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=true
SWEP.Secondary.Ammo=""

SWEP.DrawAmmo=false

SWEP.SwingSound=Sound("WeaponFrag.Throw")
SWEP.HitSound=Sound("Flesh.ImpactHard")

SWEP.HitDistance=48
SWEP.HitDelay=0.2
SWEP.HitForceScale=80
SWEP.SwingCooldown=0.9
SWEP.ComboCount=2
SWEP.ComboResetTime=0.1


SWEP.HitSize={
Min=Vector(-10,-10,-8),
Max=Vector(10,10,8)
}
SWEP.HitDamage={8,12}
SWEP.ComboDamage={12,24}

function SWEP:Initialize()

self:SetHoldType("fist")

end

function SWEP:SetupDataTables()

self:NetworkVar("Float",0,"NextMeleeAttack")
self:NetworkVar("Float",1,"NextIdle")
self:NetworkVar("Int",2,"Combo")

end

function SWEP:UpdateNextIdle()

local owner=self:GetOwner()
if!owner:IsPlayer()then return end

 local vm=owner:GetViewModel()
self:SetNextIdle(CurTime()+vm:SequenceDuration()/ vm:GetPlaybackRate())

end

function SWEP:PrimaryAttack(right)

local owner=self:GetOwner()

owner:SetAnimation(PLAYER_ATTACK1)

local anim="fists_left"
if right then anim="fists_right"end
 if self:GetCombo()>=self.ComboCount then
 anim="fists_uppercut"
end

 if owner:IsPlayer()then
 local vm=owner:GetViewModel()
vm:SendViewModelMatchingSequence(vm:LookupSequence(anim))
end

 self:EmitSound(self.SwingSound)

self:UpdateNextIdle()
self:SetNextMeleeAttack(CurTime()+self.HitDelay)

self:SetNextPrimaryFire(CurTime()+self.SwingCooldown)
self:SetNextSecondaryFire(CurTime()+self.SwingCooldown)

end

function SWEP:SecondaryAttack()

self:PrimaryAttack(true)

end

local phys_pushscale=GetConVar("phys_pushscale")

function SWEP:DealDamage()

local owner=self:GetOwner()

local anim=self:GetSequenceName(owner:GetViewModel():GetSequence())

owner:LagCompensation(true)

local tr=util.TraceLine({
start=owner:GetShootPos(),
endpos=owner:GetShootPos()+owner:GetAimVector()*self.HitDistance,
filter=owner,
mask=MASK_SHOT_HULL
})

if!IsValid(tr.Entity)then
 tr=util.TraceHull({
start=owner:GetShootPos(),
endpos=owner:GetShootPos()+owner:GetAimVector()*self.HitDistance,
filter=owner,
mins=self.HitSize.Min,
maxs=self.HitSize.Max,
mask=MASK_SHOT_HULL
})
end


 if tr.Hit&&!(game.SinglePlayer()&&CLIENT)then
 self:EmitSound(self.HitSound)
end

 local hit=false
 local scale=phys_pushscale:GetFloat()

































if IsValid(tr.Entity)then
 local phys=tr.Entity:GetPhysicsObject()
if IsValid(phys)then
 phys:ApplyForceOffset(owner:GetAimVector()*self.HitForceScale*phys:GetMass()*scale,tr.HitPos)
end
 end









 owner:LagCompensation(false)

end

function SWEP:OnDrop()

self:Remove()

end

local sv_deployspeed=GetConVar("sv_defaultdeployspeed")

function SWEP:Deploy()

local speed=sv_deployspeed:GetFloat()

local vm=self:GetOwner():GetViewModel()
vm:SendViewModelMatchingSequence(vm:LookupSequence("fists_draw"))
vm:SetPlaybackRate(speed)

self:SetNextPrimaryFire(CurTime()+vm:SequenceDuration()/ speed)
self:SetNextSecondaryFire(CurTime()+vm:SequenceDuration()/ speed)
self:UpdateNextIdle()





return true

end

function SWEP:Holster()

self:SetNextMeleeAttack(0)

return true

end

function SWEP:Think()

local vm=self:GetOwner():GetViewModel()
local curtime=CurTime()
local idletime=self:GetNextIdle()

if idletime>0&&curtime>idletime then

 vm:SendViewModelMatchingSequence(vm:LookupSequence("fists_idle_0".. math.random(1,2)))

self:UpdateNextIdle()

end

 local meleetime=self:GetNextMeleeAttack()

if meleetime>0&&curtime>meleetime then

 self:DealDamage()

self:SetNextMeleeAttack(0)

end







end
