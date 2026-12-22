-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/deika_blundergat/shared.lua
SWEP.Spawnable            = true
SWEP.AdminSpawnable        = true
SWEP.UseHands			   = true

SWEP.Author            = "Deika"
SWEP.Contact        = ""
SWEP.Purpose        = ""
SWEP.Instructions    = ""
if CLIENT then

    SWEP.PrintName = "Blundergat"

    SWEP.Category  = "Other"

    SWEP.HoldType = "shotgun"
    SWEP.ViewModelFlip = false
    SWEP.ViewModel = "models/weapons/cstrike/c_pist_usp.mdl"
    SWEP.WorldModel = "models/weapons/w_pist_usp.mdl"
    SWEP.Slot = 3
    SWEP.ViewModelFOV = 70
    SWEP.ShowViewModel = true
    SWEP.ShowWorldModel = true
    SWEP.ViewModelBoneMods = {}
    SWEP.DrawAmmo            = true
    SWEP.DrawCrosshair        = true
    SWEP.CSMuzzleFlashes    = true
end
game.AddAmmoType( {
 name = "Blundergat",
 dmgtype = DMG_BULLET,
 tracer = TRACER_LINE,
 plydmg = 0,
 npcdmg = 0,
 force = 2000,
 minsplash = 10,
 maxsplash = 5
} )

SWEP.Base 				= "deika_base"
SWEP.ViewModel = "models/weapons/c_blundergat.mdl"
SWEP.WorldModel = "models/weapons/w_blundergat.mdl"

SWEP.Primary.Sound             = "wunderweapons/blundergat/fire.wav"
SWEP.Primary.Damage 		   = 700
SWEP.Primary.Force             = 1
SWEP.Primary.NumShots          = 28
SWEP.Primary.Delay    		   = 0.3
SWEP.Primary.Ammo              = "Blundergat"
SWEP.Primary.Spread 		   = .10

SWEP.Primary.ClipSize        =  3
SWEP.Primary.DefaultClip    = 500
SWEP.Primary.Automatic        = false

SWEP.Secondary.Sound        = Sound("")
SWEP.Secondary.Damage            = 0
SWEP.Secondary.Force             = 0
SWEP.Secondary.NumShots          = 0
SWEP.Secondary.Delay             = 0
SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.IronSightsPos = Vector(-3.08, -3.148, 0.839)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.LastPrimaryAttack = 0
SWEP.LastSecondaryAttack = 0
function SWEP:Precache()
    util.PrecacheSound("wunderweapons/blundergat/fire.wav")
    util.PrecacheSound("wunderweapons/blundergat/barreldown.wav")
    util.PrecacheSound("wunderweapons/blundergat/barrelup.wav")
    util.PrecacheSound("wunderweapons/blundergat/loadshell.wav")
end
function SWEP:PrimaryAttack()
    if ( !self:CanPrimaryAttack() ) then return end

    local trace = {}
        trace.start = self.Owner:GetShootPos()
        trace.endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 24^14
        trace.filter = self.Owner
    local tr = util.TraceLine(trace)

    local vAng = (tr.HitPos-self.Owner:GetShootPos()):GetNormal():Angle()

    self.Owner:ViewPunch(Angle( -0.3, -0.3, 0 ))

    local bullet = {}
        bullet.Num = self.Primary.NumShots
        bullet.Src = self.Owner:GetShootPos()
        bullet.Dir = self.Owner:GetAimVector()
        bullet.Spread = Vector( self.Primary.Spread , self.Primary.Spread, 0)
        bullet.Tracer = 1
        bullet.TracerName = "Tracer"
        bullet.Force = self.Primary.Force
        bullet.Damage = self.Primary.Damage
        bullet.AmmoType = (self.Primary.Ammo)
    local hit1, hit2 = tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal

    local effect = EffectData()
    effect:SetOrigin(tr.HitPos)
    effect:SetNormal(tr.HitNormal)
    effect:SetScale(30)
    self:ShootEffects()
    self.Owner:FireBullets( bullet )

    self.Weapon:EmitSound(Sound(self.Primary.Sound))
    self:TakePrimaryAmmo(1)
    self.Weapon:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
    self.Weapon:SetNextSecondaryFire( CurTime() + self.Primary.Delay )
    self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self.Owner:MuzzleFlash()
    self.Owner:SetAnimation(PLAYER_ATTACK1)

end

function SWEP:Reload()
    if self.Weapon:Clip1() <= 1 and self.Owner:GetAmmoCount(self.Primary.Ammo) > 0  then
        self.Weapon:DefaultReload( ACT_VM_RELOAD )
        self:SetIronsights(false, self.Owner)
        self.Weapon:SetNetworkedBool("Reloading", true)
        self.Owner:SetFOV( 0, 0.15 )
        timer.Simple( self.Owner:GetViewModel():SequenceDuration(), function() if self:IsValid() then self.Weapon:SetNetworkedBool("Reloading", false) end end)
    end
end


function SWEP:Initialize()
    if CLIENT then
        self:SetWeaponHoldType( self.HoldType )
    end
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
      return true
end

local soundData = {
    name                = "blundergat.barreldown" ,
    channel     = CHAN_WEAPON,
    volume              = 0.5,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound               = "wunderweapons/blundergat/barreldown.wav"
}
sound.Add(soundData)
local soundData = {
    name                = "blundergat.barrelup" ,
    channel     = CHAN_WEAPON,
    volume              = 0.5,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound               = "wunderweapons/blundergat/barrelup.wav"
}
sound.Add(soundData)
local soundData = {
    name                = "blundergat.loadshell" ,
    channel     = CHAN_WEAPON,
    volume              = 0.5,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound               = "wunderweapons/blundergat/loadshell.wav"
}
sound.Add(soundData)

