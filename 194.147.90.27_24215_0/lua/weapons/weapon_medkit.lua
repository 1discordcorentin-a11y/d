-- oink.industries
-- lua source: lua/weapons/weapon_medkit.lua

AddCSLuaFile()

SWEP.PrintName="#weapon_medkit"
SWEP.Author="robotboy655, MaxOfS2D, code_gs"
SWEP.Purpose="Heal other people with primary attack, heal yourself with secondary attack."

SWEP.Slot=5
SWEP.SlotPos=3

SWEP.Spawnable=true

SWEP.ViewModel=Model("models/weapons/c_medkit.mdl")
SWEP.WorldModel=Model("models/weapons/w_medkit.mdl")
SWEP.ViewModelFOV=54
SWEP.UseHands=true

SWEP.Primary.ClipSize=100
SWEP.Primary.DefaultClip=SWEP.Primary.ClipSize
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo=""

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo=""

SWEP.HoldType="slam"

SWEP.HealSound=Sound("HealthKit.Touch")
SWEP.DenySound=Sound("WallHealth.Deny")

SWEP.HealCooldown=0.5
SWEP.DenyCooldown=1

SWEP.HealAmount=20
SWEP.HealRange=64

SWEP.AmmoRegenRate=1
SWEP.AmmoRegenAmount=2

function SWEP:Initialize()

self:SetHoldType(self.HoldType)



self:SetLastAmmoRegen(CurTime())

do
 self.AmmoDisplay={
Draw=true,
PrimaryClip=0
}
end

end

function SWEP:Deploy()



self:Regen(false)

return true

end

function SWEP:SetupDataTables()

self:NetworkVar("Float",0,"LastAmmoRegen")
self:NetworkVar("Float",1,"NextIdle")

end

function SWEP:PrimaryAttack()

local owner=self:GetOwner()
local dolagcomp=SERVER&&owner:IsPlayer()

if dolagcomp then
 owner:LagCompensation(true)
end

 local startpos=owner:GetShootPos()
local tr=util.TraceLine({
start=startpos,
endpos=startpos+owner:GetAimVector()*self.HealRange,
filter=owner
})

if dolagcomp then
 owner:LagCompensation(false)
end

 self:DoHeal(tr.Entity)

end

function SWEP:SecondaryAttack()

self:DoHeal(self:GetOwner())

end

function SWEP:Reload()
end

local DAMAGE_YES=2



function SWEP:CanHeal(ent)


if ent:IsPlayer()||ent:IsNPC()then
 local takedamage=ent:GetInternalVariable("m_takedamage")


return takedamage==nil||takedamage==DAMAGE_YES
 end

 return false

end

function SWEP:DoHeal(ent)

local amount=self.HealAmount

 if!self:CanHeal(ent)then self:HealFail(ent)return false end

 local health,maxhealth=ent:Health(),ent:GetMaxHealth()
if health>=maxhealth then self:HealFail(ent)return false end



 self:Regen(true)

local healamount=self.HealAmount


 if healamount>0 then
 healamount=math.min(maxhealth - health,healamount)
local ammo=self:Clip1()
if ammo<healamount then self:HealFail(ent)return false end


 self:SetClip1(ammo - healamount)
ent:SetHealth(health+healamount)
else
 healamount=0
 end

 self:HealSuccess(ent,healamount)

return true

end

function SWEP:HealSuccess(ent,healamount)


self:EmitSound(self.HealSound)
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

local owner=self:GetOwner()

if owner:IsValid()then
 owner:SetAnimation(PLAYER_ATTACK1)
end

 local curtime=CurTime()


self:SetLastAmmoRegen(curtime)


local endtime=curtime+self:SequenceDuration()
self:SetNextIdle(endtime)


endtime=endtime+self.HealCooldown
 self:SetNextPrimaryFire(endtime)
self:SetNextSecondaryFire(endtime)

end

function SWEP:HealFail(ent)


self:EmitSound(self.DenySound)


local endtime=CurTime()+self.DenyCooldown
 self:SetNextPrimaryFire(endtime)
self:SetNextSecondaryFire(endtime)

end

function SWEP:Think()



self:Regen(true)


self:Idle()

end

function SWEP:Regen(keepaligned)

local curtime=CurTime()
local lastregen=self:GetLastAmmoRegen()
local timepassed=curtime - lastregen
 local regenrate=self.AmmoRegenRate


 if timepassed<regenrate then return false end

 local ammo=self:Clip1()
local maxammo=self.Primary.ClipSize


 if ammo>=maxammo then return false end

 if regenrate>0 then
 self:SetClip1(math.min(ammo+math.floor(timepassed/ regenrate)*self.AmmoRegenAmount,maxammo))




self:SetLastAmmoRegen(keepaligned==true&&curtime+timepassed%regenrate||curtime)
else
 self:SetClip1(maxammo)
self:SetLastAmmoRegen(curtime)
end

 return true

end

function SWEP:Idle()


local curtime=CurTime()

if curtime<self:GetNextIdle()then return false end

 self:SendWeaponAnim(ACT_VM_IDLE)
self:SetNextIdle(curtime+self:SequenceDuration())

return true

end




function SWEP:CustomAmmoDisplay()

local display=self.AmmoDisplay
 display.PrimaryClip=self:Clip1()

return display

end
