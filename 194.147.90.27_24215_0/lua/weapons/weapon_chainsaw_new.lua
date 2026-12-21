-- oink.industries
-- lua source: lua/weapons/weapon_chainsaw_new.lua
SWEP.ViewModelFOV=53
SWEP.ViewModel="models/weapons/v_chainsaw.mdl"
SWEP.WorldModel="models/weapons/w_chainsaw.mdl"
SWEP.Slot=0
SWEP.HoldType="physgun"
SWEP.Spawnable=true
SWEP.AdminSpawnable=false
SWEP.DrawCrosshair=false
SWEP.DrawAmmo=false
SWEP.PrintName="Бензопила"
SWEP.Category="Предметы из магазина"
SWEP.Base="weapon_base"
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=true
SWEP.Secondary.Ammo="none"

local emitter

function SWEP:Initialize()
self:SetHoldType(self.HoldType)
self:SetDeploySpeed(0.5)
self.RSaw_Idle=CreateSound(self,"weapons/melee/chainsaw_idle.wav")
self.RSaw_Attack=CreateSound(self,"weapons/melee/chainsaw_attack.wav")

do
 emitter=ParticleEmitter(self:GetPos())
end
end

function SWEP:Deploy()
self:EmitSound("weapons/melee/chainsaw_start_01.wav",42.5)
self:GetOwner():SetAnimation(PLAYER_RELOAD)

timer.Create("rsaw_idlesound_start".. self:EntIndex(),3,1,function()
if!IsValid(self)then return end
 self.RSaw_Idle:Play()
self.RSaw_Idle:ChangeVolume(0.55,0.01)
end)

return true
end

local next_effect=0.1

function SWEP:Think()
local owner=self:GetOwner()

do
 if CurTime()>next_effect then
 emitter:SetPos(self:GetPos())

local boneindex=owner:LookupBone("ValveBiped.Bip01_R_Hand")
local particle=emitter:Add(string.format("particle/smokesprites_%04d",math.random(1,16)),owner:GetBonePosition(boneindex))

particle:SetDieTime(1)
particle:SetStartAlpha(10)
particle:SetEndAlpha(0)
particle:SetStartSize(0)
particle:SetEndSize(math.Rand(20,30))
particle:SetRoll(math.Rand(360,480))
particle:SetRollDelta(math.Rand(-1,1))
particle:SetColor(180,180,180)
particle:SetVelocity(VectorRand()*10+vector_up*40)
particle:SetGravity(Vector(math.Rand(-100,100),math.Rand(-100,100),math.Rand(150,200)))
particle:SetAirResistance(100)
particle:SetCollide(true)

next_effect=next_effect+0.05
 end
 end

 if IsValid(owner)then
 if owner:KeyPressed(IN_ATTACK)then
 self.RSaw_Idle:Stop()

local RSaw_Attack=self.RSaw_Attack
 RSaw_Attack:Play()
RSaw_Attack:ChangeVolume(0.55,0.01)
elseif owner:KeyReleased(IN_ATTACK)then
 local RSaw_Idle=self.RSaw_Idle
 RSaw_Idle:Play()
RSaw_Idle:ChangeVolume(0.55,0.01)

self.RSaw_Attack:Stop()
end
 end
end

local vector_mins=Vector(-10,-10,-8)
local vector_maxs=Vector(10,10,8)

local bullet_ents={
func_breakable=true,
func_breakable_surf=true
}

function SWEP:PrimaryAttack()
local owner=self:GetOwner()

owner:LagCompensation(true)

local owner_shootpos=owner:GetShootPos()
local owner_aimvector=owner:GetAimVector()
local owner_shootpos2=owner_shootpos+owner_aimvector*75

 local trace=util.TraceLine({
start=owner_shootpos,
endpos=owner_shootpos2,
filter=owner
})

if!IsValid(trace.Entity)then
 trace=util.TraceHull({
start=owner_shootpos,
endpos=owner_shootpos2,
filter=owner,
mins=vector_mins,
maxs=vector_maxs
})
end

 owner:LagCompensation(false)

self:SendWeaponAnim(ACT_VM_HITCENTER)
owner:SetAnimation(PLAYER_ATTACK1)

local ent=trace.Entity

 if ent:IsValid()then










 if ent:IsPlayer()||ent:IsNPC()then
 self.RSaw_Attack:ChangePitch(50,0.75)

local blood=EffectData()
blood:SetOrigin(trace.HitPos)
blood:SetMagnitude(math.random(1,3))
blood:SetEntity(ent)

util.Effect("bloodstream",blood)
end
 else
 self.RSaw_Attack:ChangePitch(100,0.75)
end

 if trace.HitWorld then
 self:SendWeaponAnim(ACT_VM_MISSCENTER)

local effectdata=EffectData()
effectdata:SetOrigin(trace.HitPos)
effectdata:SetNormal(trace.HitNormal)
effectdata:SetMagnitude(1)
effectdata:SetScale(2)
effectdata:SetRadius(1)

util.Effect("Sparks",effectdata)
sound.Play("npc/manhack/grind".. math.random(1,5).. ".wav",trace.HitPos,75,150)
end

 self:SetNextPrimaryFire(CurTime()+0.05)
end

function SWEP:SecondaryAttack()

end

function SWEP:Holster()
self:OnRemove()





return true
end

function SWEP:OnRemove()
timer.Remove("rsaw_idlesound_start".. self:EntIndex())
self.RSaw_Idle:Stop()
self.RSaw_Attack:Stop()
end
