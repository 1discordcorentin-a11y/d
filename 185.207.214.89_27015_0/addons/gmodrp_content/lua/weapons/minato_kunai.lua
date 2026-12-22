-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/minato_kunai.lua

if CLIENT then
surface.CreateFont( "CSKillIcons",{font = "csd",size = 48,weight = 0})
killicon.AddFont( "weapon_knife", "CSKillIcons", "j", Color( 255, 80, 0, 255 ) )
end

SWEP.PrintName 				= "Flying Raijin Kunai"
SWEP.Category 				= "Naruto Shippuden"
SWEP.Author					= "Naki"
SWEP.Purpose				= "Flying Raijin Kunai"
SWEP.Instructions			= "Primary - Swing Attack \nSecondary - Stab Attack \nReload - Inspect \nSprint + Secondary - Throw kunai and teleport to it"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel 				= "models/naki/nsuns4/weapons/c_minato_kunai.mdl"
SWEP.WorldModel 			= "models/weapons/w_knife_t.mdl"
SWEP.UseHands 				= true

SWEP.Slot 					= 0
SWEP.SlotPos 				= 0
SWEP.DrawAmmo 				= false
SWEP.DrawCrosshair 			= true

SWEP.Weight 				= 0
SWEP.AutoSwitchTo 			= false
SWEP.AutoSwitchFrom 		= true
SWEP.HoldType 				= "fist"

SWEP.FiresUnderwater 		= true
SWEP.ViewModelFOV 			= 60
SWEP.ViewModelFlip 			= false

SWEP.Primary.Sound = Sound( "Weapon_Knife.Slash" )
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Primary.Damage = 50
SWEP.Primary.DamageAlt = 100
SWEP.Primary.Spread = 0.02
SWEP.Primary.SpreadMin = 0.02
SWEP.Primary.SpreadMove = 0.05
SWEP.Primary.SpreadAir = 0.1
SWEP.Primary.SpreadRecoveryTime = 0.3
SWEP.Primary.SpreadRecoveryTimer = CurTime()
SWEP.Primary.Delay = 0.47
SWEP.Primary.Force = 1

SWEP.Secondary.ClipSize = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Damage = 150
SWEP.Secondary.DamageAlt = 250
SWEP.Secondary.DelayHit = 0.85
SWEP.Secondary.DelayMiss = 0.6
SWEP.Secondary.Force = 2

SWEP.Swing = 0
SWEP.SwingTimer = CurTime()
SWEP.CanInspect = 1
SWEP.CanInspectTimer = CurTime()
SWEP.Melee = 0
SWEP.MeleeTimer = CurTime()
SWEP.Idle = 0
SWEP.IdleTimer = CurTime()

function SWEP:Initialize()
self:SetWeaponHoldType( self.HoldType )
self.Idle = 0
self.IdleTimer = CurTime() + 1
end
--[[
function SWEP:DrawWeaponSelection( x, y, wide, tall )
draw.SimpleText( "j", "CSSelectIcons", x + wide / 2, y + tall / 4, Color( 255, 220, 0, 255 ), TEXT_ALIGN_CENTER )
end
--]]
function SWEP:Deploy()
self:SetWeaponHoldType( self.HoldType )
if SERVER then
self.Owner:EmitSound( "Weapon_Knife.Deploy" )
end
self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
self:SetNextPrimaryFire( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
self:SetNextSecondaryFire( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
self.Swing = 0
self.SwingTimer = CurTime()
self.CanInspect = 1
self.CanInspectTimer = CurTime()
self.Melee = 0
self.MeleeTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
return true
end

function SWEP:Holster()
self.Swing = 0
self.SwingTimer = CurTime()
self.CanInspect = 1
self.CanInspectTimer = CurTime()
self.Melee = 0
self.MeleeTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime()
return true
end

function SWEP:PrimaryAttack()
self:EmitSound( self.Primary.Sound )
self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
self:ShootEffects()
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Primary.Delay )
self.SwingTimer = CurTime() + self.Primary.Delay * 2
self.Melee = 1
self.MeleeTimer = CurTime() + 0.1
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end

function SWEP:ThrowKunai()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local pos = owner:GetShootPos()
    if SERVER then
    local kunai = ents.Create("thrown_kunai")
    if !kunai:IsValid() then return false end
    kunai:SetAngles(owner:GetAimVector():Angle()+Angle(90,0,0))
    kunai:SetPos(pos)
    kunai:SetOwner(owner)
    kunai:Spawn()
    kunai.Owner = owner
    kunai:GetPhysicsObject():EnableGravity(false)
    kunai:Activate()
    kunai:GetPhysicsObject():SetVelocity(owner:GetAimVector() * 3500)
    end
end
function SWEP:SecondaryAttack()
local owner = self:GetOwner()
if not IsValid(owner) then return end
local range
if owner:IsSprinting() == true then
    range = 1500
else
    range = 55
end
local tr = util.TraceLine( {
start = owner:GetShootPos(),
endpos = owner:GetShootPos() + owner:GetAimVector() * range,
filter = owner,
mask = MASK_SHOT_HULL
} )
if !IsValid( tr.Entity ) then
tr = util.TraceHull( {
start = owner:GetShootPos(),
endpos = owner:GetShootPos() + owner:GetAimVector() * range,
filter = owner,
mins = Vector( -15, -15, 0 ),
maxs = Vector( 15, 15, 0 ),
mask = MASK_SHOT_HULL
} )
end
local flyingraijin = owner:IsSprinting()

if flyingraijin == true then

    timer.Simple(0.3,function()
        if not IsValid(self) or not IsValid(owner) or not owner:Alive() or self:GetOwner() ~= owner then return end
        local tr2 = util.TraceLine( {
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + owner:GetAimVector() * range,
        filter = owner,
        mask = MASK_SHOT_HULL
        } )
        local trdown = util.TraceHull( {
        start = tr2.HitPos,
        endpos = tr2.HitPos - owner:GetAimVector()*25 + Vector(0,0,-90),
        filter = owner,
        mins = Vector( -15, -15, 0 ),
        maxs = Vector( 15, 15, 0 ),
        mask = MASK_SHOT_HULL
        } )
        local savepos = trdown.HitPos + tr2.HitNormal*25
        self:ThrowKunai()
        timer.Simple(0.25,function()
            if not IsValid(self) or not IsValid(owner) or not owner:Alive() or self:GetOwner() ~= owner then return end
            local saveFOV = owner:GetFOV()
            self.NoFallUntil = CurTime() + 0.6
            owner:SetFOV(saveFOV+10,0.1,self)
            timer.Simple(0.09,function()
                if not IsValid(self) or not IsValid(owner) or self:GetOwner() ~= owner then return end
                owner:SetFOV(saveFOV,0.15,self)
            end)
            owner:SetPos(savepos)
            owner:EmitSound("naki/nsuns4/weapons/kunai/flying_raijin_minato_2.wav")
        end)
    end)
end
if SERVER then

if IsValid( tr.Entity ) then
local dmg = DamageInfo()
local attacker = owner
if !IsValid( attacker ) then
attacker = self
end
dmg:SetAttacker( attacker )
dmg:SetInflictor( self )
local angle = owner:GetAngles().y - tr.Entity:GetAngles().y
if angle < -180 then
angle = 360 + angle
end
if tr.Entity:IsNPC() || tr.Entity:IsPlayer() then
if angle <= 90 and angle >= -90 then
dmg:SetDamage( self.Secondary.DamageAlt )
else
dmg:SetDamage( self.Secondary.Damage )
end
else
dmg:SetDamage( self.Secondary.Damage )
end
dmg:SetDamageType( DMG_CLUB )
dmg:SetDamageForce( owner:GetForward() * self.Secondary.Force )
tr.Entity:TakeDamageInfo( dmg )
end
if flyingraijin == false then
if tr.Hit then
if tr.Entity:IsNPC() || tr.Entity:IsPlayer() then
owner:EmitSound( "Weapon_Knife.Stab" )
else
owner:EmitSound( "Weapon_Knife.HitWall" )
local trace = util.TraceLine( {
start = owner:GetShootPos(),
endpos = owner:GetShootPos() + owner:EyeAngles():Forward() * 55,
filter = owner
} )
util.Decal( "ManhackCut", trace.HitPos + trace.HitNormal, trace.HitPos - trace.HitNormal )
end
end
end
end
if flyingraijin == false then
    if !tr.Hit then
    self:EmitSound( self.Primary.Sound )
    self.Weapon:SendWeaponAnim( ACT_VM_MISSCENTER )
    self:SetNextPrimaryFire( CurTime() + self.Secondary.DelayMiss )
    self:SetNextSecondaryFire( CurTime() + self.Secondary.DelayMiss )
    end
    if tr.Hit then
    self.Weapon:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
    self:SetNextPrimaryFire( CurTime() + self.Secondary.DelayHit )
    self:SetNextSecondaryFire( CurTime() + self.Secondary.DelayHit )
    end
else
    self.Weapon:SendWeaponAnim( ACT_VM_UNDEPLOY )
    self:SetNextPrimaryFire( CurTime() + self.Secondary.DelayMiss )
    self:SetNextSecondaryFire( CurTime() + self.Secondary.DelayMiss )
end
self:ShootEffects()
self.Idle = 0
self.IdleTimer = CurTime() + owner:GetViewModel():SequenceDuration()
end

function SWEP:ShootEffects()
self.Owner:SetAnimation( PLAYER_ATTACK1 )
end

function SWEP:Reload()
    if self.CanInspect == 1 and self.CanInspectTimer <= CurTime() then
        self.Idle = 0
        self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
        self.CanInspect = 0
        self.CanInspectTimer = CurTime() + 1.25
        self.Weapon:SendWeaponAnim( ACT_VM_RELOAD )
    end
end

function SWEP:Think()
if self.Swing == 1 and self.SwingTimer <= CurTime() then
self.Swing = 0
end
if self.CanInspect == 0 and self.CanInspectTimer <= CurTime() then
self.CanInspect = 1
end
if self.Melee == 1 and self.MeleeTimer <= CurTime() then
local tr = util.TraceLine( {
start = self.Owner:GetShootPos(),
endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 35,
filter = self.Owner,
mask = MASK_SHOT_HULL
} )
if !IsValid( tr.Entity ) then
tr = util.TraceHull( {
start = self.Owner:GetShootPos(),
endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 35,
filter = self.Owner,
mins = Vector( -16, -16, 0 ),
maxs = Vector( 16, 16, 0 ),
mask = MASK_SHOT_HULL
} )
end
if SERVER then
if IsValid( tr.Entity ) then
local dmg = DamageInfo()
local attacker = self.Owner
if !IsValid( attacker ) then
attacker = self
end
dmg:SetAttacker( attacker )
dmg:SetInflictor( self )
if self.Swing <= 0 then
dmg:SetDamage( self.Primary.Damage )
end
if self.Swing == 1 then
dmg:SetDamage( self.Primary.DamageAlt )
end
dmg:SetDamageType( DMG_CLUB )
dmg:SetDamageForce( self.Owner:GetForward() * self.Primary.Force )
tr.Entity:TakeDamageInfo( dmg )
end
if tr.Hit then
if tr.Entity:IsNPC() || tr.Entity:IsPlayer() then
self.Owner:EmitSound( "Weapon_Knife.Hit" )
else
self.Owner:EmitSound( "Weapon_Knife.HitWall" )
local trace = util.TraceLine( {
start = self.Owner:GetShootPos(),
endpos = self.Owner:GetShootPos() + self.Owner:EyeAngles():Forward() * 35,
filter = self.Owner
} )
util.Decal( "ManhackCut", trace.HitPos + trace.HitNormal, trace.HitPos - trace.HitNormal )
end
end
end
if self.SwingTimer > CurTime() then
self.Swing = 1
end
self.Melee = 0
end
if self.Owner:IsOnGround() then
if self.Owner:GetVelocity():Length() <= 100 then
if self.Primary.SpreadRecoveryTimer <= CurTime() then
self.Primary.Spread = self.Primary.SpreadMin
end
if self.Primary.Spread > self.Primary.SpreadMin then
self.Primary.Spread = ( ( self.Primary.SpreadRecoveryTimer - CurTime() ) / self.Primary.SpreadRecoveryTime ) * self.Primary.Spread
end
end
if self.Owner:GetVelocity():Length() > 100 then
self.Primary.Spread = self.Primary.SpreadMove
self.Primary.SpreadRecoveryTimer = CurTime() + self.Primary.SpreadRecoveryTime
if self.Primary.Spread > self.Primary.SpreadMin then
self.Primary.Spread = ( ( self.Primary.SpreadRecoveryTimer - CurTime() ) / self.Primary.SpreadRecoveryTime ) * self.Primary.SpreadMove
end
end
end
if !self.Owner:IsOnGround() then
self.Primary.Spread = self.Primary.SpreadAir
self.Primary.SpreadRecoveryTimer = CurTime() + self.Primary.SpreadRecoveryTime
if self.Primary.Spread > self.Primary.SpreadMin then
self.Primary.Spread = ( ( self.Primary.SpreadRecoveryTimer - CurTime() ) / self.Primary.SpreadRecoveryTime ) * self.Primary.SpreadAir
end
end
if self.IdleTimer <= CurTime() then
if self.Idle == 0 then
self.Idle = 1
end
if SERVER and self.Idle == 1 then
self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
end
self.IdleTimer = CurTime() + ((IsValid(self.Owner) and IsValid(self.Owner:GetViewModel())) and self.Owner:GetViewModel():SequenceDuration() or 0)
end
end

hook.Add("GetFallDamage", "RealisticDamage", function(ply, speed)
    local weapon = ply:GetActiveWeapon()
    if IsValid(weapon) and weapon:GetClass() == "minato_kunai" and (weapon.NoFallUntil or 0) > CurTime() then
        return 0
    end
end)

