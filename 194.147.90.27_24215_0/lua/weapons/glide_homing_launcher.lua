-- oink.industries
-- lua source: lua/weapons/glide_homing_launcher.lua
local lockRequiredConvar=CreateConVar("glide_homing_launcher_lock_required","0",FCVAR_ARCHIVE+FCVAR_REPLICATED,"Should homing launcher require a lock to fire?")

SWEP.PrintName="#glide.swep.homing_launcher"
SWEP.Instructions="#glide.swep.homing_launcher.desc"
SWEP.Author="StyledStrike"
SWEP.Category="Glide"

SWEP.Slot=4
SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.UseHands=true
SWEP.ViewModelFOV=50
SWEP.BobScale=0.5
SWEP.SwayScale=1.0

SWEP.ViewModel="models/glide/weapons/c_homing_launcher.mdl"
SWEP.WorldModel="models/glide/weapons/w_homing_launcher.mdl"

do
 SWEP.BounceWeaponIcon=false
 SWEP.WepSelectIcon=surface.GetTextureID("glide/vgui/glide_homing_launcher_icon")
SWEP.IconOverride="glide/vgui/glide_homing_launcher.png"
end

SWEP.DeployTime=0.1
SWEP.ReloadTime=2.3
SWEP.FireTime=0.5
SWEP.ClipTime=1
SWEP.HoldType="rpg"

SWEP.Primary.ClipSize=1
SWEP.Primary.DefaultClip=20
SWEP.Primary.Automatic=true
SWEP.Primary.Ammo="RPG_Round"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"

SWEP.LockOnThreshold=0.95
SWEP.LockOnMaxDistance=20000

local CurTime=CurTime

function SWEP:SetupDataTables()
self:NetworkVar("Float","NextReload")
self:NetworkVar("Bool","Reloading")
self:NetworkVar("Int","LockState")
self:NetworkVar("Entity","LockTarget")
end

function SWEP:Initialize()
self:SetHoldType(self.HoldType)
self:SetDeploySpeed(0.8)

if CLIENT&&self:IsCarriedByLocalPlayer()then
 self.showHint=true
 end
end

function SWEP:Deploy()
self:SetHoldType(self.HoldType)
self:SetDeploySpeed(0.8)
self:SetReloading(false)

self:SendWeaponAnim(self:Clip1()>0&&ACT_VM_DRAW||ACT_VM_PICKUP)
self:SetNextPrimaryFire(CurTime()+self.DeployTime)
self:SetNextSecondaryFire(CurTime()+self.DeployTime)







do
 self:StopAllSounds()
end

 return true
end

function SWEP:Holster()
self:SetReloading(false)
self:SetLockTarget(NULL)
self:SetLockState(0)

do
 self:StopAllSounds()
end

 return true
end

function SWEP:GetUserAmmoCount()
local user=self:GetOwner()

if user.GetAmmoCount then
 return user:GetAmmoCount(self:GetPrimaryAmmoType())
end

 return 1
end




function SWEP:Reload()
if self:GetUserAmmoCount()==0 then





 return
 end

 if
!self:GetReloading()&&
CurTime()>self:GetNextReload()&&
self:Clip1()<self.Primary.ClipSize&&
self:GetUserAmmoCount()>0
 then
 self:SetReloading(true)
self:SendWeaponAnim(ACT_VM_RELOAD)
self:GetOwner():SetAnimation(PLAYER_RELOAD)

self:SetNextReload(CurTime()+self.ClipTime)
self:SetNextPrimaryFire(CurTime()+self.ReloadTime)
self:SetNextSecondaryFire(CurTime()+self.ReloadTime)
end
end

function SWEP:CanAttack()
if self:GetReloading()then
 return false
 end

 if self:Clip1()<1 then
 return false
 end

 if self:GetNextPrimaryFire()>CurTime()then
 return false
 end

 return true
end

function SWEP:PrimaryAttack()
if!self:CanAttack()then return end

 if lockRequiredConvar:GetBool()&&!(IsValid(self:GetLockTarget())&&self:GetLockState()==3)then return end

 local fireDelay=CurTime()+self.FireTime

 self:SetNextPrimaryFire(fireDelay)
self:SetNextSecondaryFire(fireDelay)
self:SetNextReload(fireDelay)

self:TakePrimaryAmmo(1)
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
self:EmitSound("glide/weapons/homing_launcher/launch.wav",80,math.random(95,105),1,CHAN_WEAPON)

local user=self:GetOwner()

user:SetAnimation(PLAYER_ATTACK1)

if user.ViewPunch then
 user:ViewPunch(Angle(-4,util.SharedRandom("HomingLauncherRecoil",-2,2),0))
end


































end

function SWEP:SecondaryAttack()end

function SWEP:Think()
if self:GetReloading()then

 if CurTime()>self:GetNextReload()then
 self:SetReloading(false)
self:SetClip1(self.Primary.ClipSize)


self:GetOwner():SetAmmo(self:GetUserAmmoCount()- 1,self.Primary.Ammo)
end

 elseif self:Clip1()==0&&self:GetUserAmmoCount()>0&&CurTime()>self:GetNextReload()then

 self:Reload()
end





 if CLIENT&&self.showHint then
 self.showHint=false
 Glide.ShowTip("#glide.notify.tip.homing_launcher","materials/glide/icons/rocket.png")
end
end

 do
 sound.Add({
name="Glide.HomingLauncher.Insert",
channel=CHAN_STATIC,
volume=1.0,
level=60,
pitch={95,105},
sound="glide/weapons/homing_launcher/rocket_insert.wav"
})

sound.Add({
name="Glide.HomingLauncher.Draw",
channel=CHAN_STATIC,
volume=1.0,
level=60,
pitch={95,105},
sound={
"glide/weapons/homing_launcher/homing_draw_1.wav",
"glide/weapons/homing_launcher/homing_draw_2.wav"
}
})

sound.Add({
name="Glide.HomingLauncher.Move",
channel=CHAN_STATIC,
volume=1.0,
level=60,
pitch={95,105},
sound={
"glide/weapons/homing_launcher/homing_move_1.wav",
"glide/weapons/homing_launcher/homing_move_2.wav"
}
})

sound.Add({
name="Glide.HomingLauncher.Rotate",
channel=CHAN_STATIC,
volume=0.5,
level=60,
pitch={97,103},
sound="glide/weapons/homing_launcher/homing_rotate.wav"
})

local AREA_MAT=Material("glide/aim_area.png","smooth")
local AIM_ICON="glide/aim_square.png"

local LOCKON_STATE_COLORS={
[-1]=Color(220,220,220,100),
[0]=Color(255,255,255),
[1]=Color(255,255,255),
[2]=Color(100,255,100),
[3]=Color(255,0,0)
}

local LOCKON_STATE_SOUNDS={
[1]="glide/weapons/homing_launcher/homing_lock_1.wav",
[2]="glide/weapons/homing_launcher/homing_lock_2.wav",
[3]="glide/weapons/homing_launcher/homing_lock_3.wav"
}

function SWEP:OnRemove()
self:StopAllSounds()
end

 function SWEP:StopAllSounds()
if self.lockOnSound then
 self.lockOnSound:Stop()
self.lockOnSound=nil
 end
 end

 function SWEP:DoDrawCrosshair()
return true
 end

 local DrawWeaponCrosshair=Glide.DrawWeaponCrosshair

 function SWEP:DrawHUD()
if!self:IsWeaponVisible()then return end

 local user=LocalPlayer()
local screenH=ScrH()
local size=screenH*0.5

 local state=self:GetLockState()

if self.lastState~=state then
 self.lastState=state
 self:StopAllSounds()

if LOCKON_STATE_SOUNDS[state]then
 self.lockOnSound=CreateSound(self,LOCKON_STATE_SOUNDS[state])
self.lockOnSound:SetSoundLevel(90)
self.lockOnSound:PlayEx(1.0,100)
end
 end

 if user:KeyDown(IN_ATTACK2)then
 surface.SetMaterial(AREA_MAT)
surface.SetDrawColor(255,255,255,255)
surface.DrawTexturedRectRotated(ScrW()*0.5,ScrH()*0.5,size,size,0)
end

 local target=self:GetLockTarget()
local targetPos=IsValid(target)&&target:LocalToWorld(target:OBBCenter())||user:GetEyeTrace().HitPos

 local data=targetPos:ToScreen()
if data.visible then
 DrawWeaponCrosshair(data.x,data.y,AIM_ICON,0.07,LOCKON_STATE_COLORS[state])
end

 return true
 end
end

 do return end
