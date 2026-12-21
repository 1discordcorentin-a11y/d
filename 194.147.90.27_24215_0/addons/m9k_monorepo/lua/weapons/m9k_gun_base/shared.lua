-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_gun_base/shared.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_base")







SWEP.Base="m9k_base"

SWEP.BounceWeaponIcon=false
SWEP.DrawWeaponInfoBox=false


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_tct_famas.mdl")
SWEP.WorldModel=Model("models/weapons/w_tct_famas.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=950
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=29


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.4

SWEP.KickUpMultiplier=2
SWEP.RecoilKickSpeed=40


SWEP.Primary.Sound=""
SWEP.Primary.SilencedSound=""


SWEP.Secondary.Ammo=""
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=0
SWEP.Secondary.DefaultClip=0


SWEP.Secondary.IronFOV=55
SWEP.Secondary.ScopeZoom=0

SWEP.IronSightTime=0.15
SWEP.ViewModelCorrection=0.5


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.AlwaysSilenced=false


SWEP.DeployTime=0
SWEP.ReloadTime=0

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(0,0,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(0,0,0)
SWEP.RunSightsAng=Vector(0,0,0)
end

SWEP.CSMuzzleFlashes=true

include("sh_attack.lua")
include("sh_bullet.lua")
include("sh_modes.lua")
include("sh_recoil.lua")
include("sh_reload.lua")
include("sh_running.lua")
include("sh_view.lua")





local cvar_DefaultClip=GetConVar("M9KDefaultClip")

function SWEP:Initialize()
BaseClass.Initialize(self)

self:SetHoldType(self.HoldType)
self:SetAutomatic(self.Primary.Automatic)

local clip=cvar_DefaultClip:GetInt()

if clip>=0 then
 self.Primary.DefaultClip=self.Primary.ClipSize*clip
 end

 do
 self.BaseViewModelFOV=self.ViewModelFOV
 end

 self.PendingBulletCallbacks={}
end

function SWEP:SetupDataTables()
self:NetworkVar("Float","FinishReload")
self:NetworkVar("Float","NextAction")
self:NetworkVar("Float","CheckAmmo")
self:NetworkVar("Float","NextIdle")

self:InterpolatedNetworkVar("RunState")
self:InterpolatedNetworkVar("AimState")

self:NetworkVar("Bool","Running")
self:NetworkVar("Bool","Automatic")
self:NetworkVar("Bool","Silencer")

self:NetworkVar("Angle","ActiveRecoil")
end

function SWEP:Deploy()
self:SetHoldType(self.HoldType)
self:SetActiveRecoil(angle_zero)

self:SetNextPrimaryFire(self:SetWeaponAnim(self:GetSilencer()&&ACT_VM_DRAW_SILENCED||ACT_VM_DRAW,self.DeployTime))

return true
end

function SWEP:Holster()
self:AbortReload()
self:SetRunState(0)
self:SetAimState(0)

return true
end

function SWEP:IsEmpty()
if self:GetMaxClip1()==-1 then
 return self:Ammo1()==0&&self.Primary.Ammo~=""
end

 return self:Clip1()<=0
end

function SWEP:CanPrimaryAttack()
if self:IsReloading()then return false end

 if self:IsEmpty()then
 self:EmitSound("Weapon_Pistol.Empty")
self:StartReload()
self.Primary.Automatic=false

 return false
 end

 if!self.CanShootWhileRunning&&self:GetRunning()then
 return false
 end

 return true
end

function SWEP:TakeAmmo()
self:TakePrimaryAmmo(1)
end

function SWEP:PrimaryAttack()
if!self:CanPrimaryAttack()then return end

 self.Primary.Automatic=self:GetAutomatic()

self:TakeAmmo()

self:FireEffects()
self:FireWeapon()

local delay=1/(self.Primary.RPM/ 60)

self:SetNextPrimaryFire(CurTime()+delay)
self:SetCheckAmmo(CurTime()+delay)
end

function SWEP:SecondaryAttack()
end

function SWEP:ShouldRunState()
if self.CanShootWhileRunning then return false end
 if self:IsReloading()then return false end

 return self:GetRunning()
end

function SWEP:ShouldAimState()
if!self.CanShootWhileRunning&&self:GetRunning()then
 return false
 end

 local ply=self:GetOwner()
return ply:KeyDown(IN_ATTACK2)&&!ply:KeyDown(IN_USE)
end

function SWEP:UpdateStates()
local running=self:ShouldRunState()
local aiming=self:ShouldAimState()

local rate=FrameTime()/ self.IronSightTime

 self:SetRunState(math.Approach(self:GetRunState(),running&&1||0,rate))
self:SetAimState(math.Approach(self:GetAimState(),aiming&&1||0,rate))
end

function SWEP:SetWeaponAnim(act,time)
self:SendWeaponAnim(act)

local duration=self:SequenceDuration()
local finish=CurTime()

if time&&time>0 then
 finish=finish+time

 local owner=self:GetOwner()

if owner:IsPlayer()then
 local vm=owner:GetViewModel()

vm:SetPlaybackRate(duration/ time)
end
 else
 finish=finish+duration
 end

 self:SetNextIdle(finish)

return finish
end


function SWEP:PredictionThink()
self:UpdateRunning()
self:UpdateModes()
self:UpdateRecoil()
self:UpdateReload()

if self:GetNextIdle()<=CurTime()then
 self:SetWeaponAnim(self:GetSilencer()&&ACT_VM_IDLE_SILENCED||ACT_VM_IDLE)
end
end

function SWEP:Think()

if GetPredictionPlayer():IsValid()then
 self:PredictionThink()
end

 self:UpdateStates()
end

function SWEP:OnReloaded()
BaseClass.OnReloaded(self)

do
 self.BaseViewModelFOV=self.ViewModelFOV
 end
end

local blockedSilencerEvents={
[5001]=true,
[21]=true,
[22]=true
}

function SWEP:FireAnimationEvent(pos,ang,event,options,ent)
if(self.AlwaysSilenced||self:GetSilencer())&&blockedSilencerEvents[event]then
 return true
 end

 do
 return BaseClass.FireAnimationEvent(self,pos,ang,event,options,ent)
end
end

 do
 function SWEP:CustomAmmoDisplay()
if self.Primary.Ammo==""&&self.Primary.ClipSize>-1 then
 return{
Draw=true,
PrimaryClip=self:Clip1()
}
end
 end
end
