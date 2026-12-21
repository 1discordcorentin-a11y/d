-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_shotty_base/shared.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_rem870tactical.mdl")
SWEP.WorldModel=Model("models/weapons/w_remington_870_tact.mdl")

SWEP.HoldType="shotgun"

SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=8
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=70
SWEP.Primary.NumShots=9
SWEP.Primary.Damage=10

SWEP.Primary.SpreadHip=0.035
SWEP.Primary.SpreadIronSights=0.035

SWEP.Primary.KickUp=1.25
SWEP.Primary.KickDown=0.8
SWEP.Primary.KickHorizontal=0.4

SWEP.KickUpMultiplier=2
SWEP.RecoilKickSpeed=40

SWEP.Primary.Sound="WepRem870.Single"

SWEP.Secondary.IronFOV=60
SWEP.Secondary.ScopeZoom=0

SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0

SWEP.IronSightTime=0.15
SWEP.ViewModelCorrection=0.5

 do
 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)
SWEP.SightsPos=Vector(-2.014,0.1,1.2)
SWEP.SightsAng=Vector(0.551,0.028,0)
SWEP.RunSightsPos=Vector(6.534,-4.646,1.654)
SWEP.RunSightsAng=Vector(-19.567,68.622,0)
end

function SWEP:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Bool","FirstReload")
self:NetworkVar("Bool","LastReload")
end

function SWEP:PrimaryAttack()
if self:IsReloading()&&!self:GetLastReload()&&self:Clip1()>0 then
 self:SetFinishReload(self:SetWeaponAnim(ACT_SHOTGUN_RELOAD_FINISH))
self:SetLastReload(true)

return
 end

 BaseClass.PrimaryAttack(self)
end

function SWEP:StartReload()
if!self:CanReload()then return end

 self:GetOwner():SetAnimation(PLAYER_RELOAD)

self:SetFinishReload(self:SetWeaponAnim(ACT_SHOTGUN_RELOAD_START))
self:SetFirstReload(true)
end

function SWEP:FinishReload()
self:SetFinishReload(0)

local last=self:GetLastReload()

if!self:GetFirstReload()&&!last then
 local amount=math.min(self:Ammo1(),1)

self:GetOwner():RemoveAmmo(amount,self:GetPrimaryAmmoType())
self:SetClip1(self:Clip1()+amount)
end

 self:SetFirstReload(false)
self:SetLastReload(false)

if!last then
 local should=(self:Clip1()<self:GetMaxClip1())&&self:Ammo1()>0
 local finish

 if should then
 finish=self:SetWeaponAnim(ACT_VM_RELOAD,self.ShellTime)
else
 finish=self:SetWeaponAnim(ACT_SHOTGUN_RELOAD_FINISH)
end

 self:SetFinishReload(finish)

if!should then
 self:SetLastReload(true)
end
 end
end

function SWEP:AbortReload()
self:SetFirstReload(false)
self:SetLastReload(false)

BaseClass.AbortReload(self)
end
