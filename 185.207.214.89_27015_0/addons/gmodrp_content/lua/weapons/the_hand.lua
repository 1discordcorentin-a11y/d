-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/the_hand.lua
SWEP.PrintName		= "TheHand"
SWEP.Author		= "Noob"
SWEP.Category		= "JoJo Stand Power!"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo		= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo		= "none"

SWEP.Slot			= 1
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= true

SWEP.ViewModelFOV		= 54
SWEP.ViewModel			= "models/weapons/c_arms.mdl"
SWEP.WorldModel			= ""
SWEP.UseHands   		= true

SWEP.HitDistance = 95
SWEP.Damage = 20

local SwingSound = Sound( "WeaponFrag.Throw" )
local HitSound = Sound( "Flesh.ImpactHard" )

function SWEP:Initialize()
    self:SetHoldType( "fist" )
    self.talk = 0
    --timer.Simple(0.05, function() if IsValid(self.Owner) then self.Owner:EmitSound("weapons/hand_kill_you.wav") end end)
    timer.Simple(0.05, function() if IsValid(self.Owner) then self.Owner:SetNWBool('TheHand',true) end end)
end

function SWEP:SetupDataTables()

    self:NetworkVar( "Float", 0, "NextMeleeAttack" )
    self:NetworkVar( "Float", 1, "NextIdle" )
    self:NetworkVar( "Int", 2, "Combo" )

end

function SWEP:Deploy()

    local speed = GetConVarNumber( "sv_defaultdeployspeed" )

    local vm = self.Owner:GetViewModel()
    vm:SendViewModelMatchingSequence( vm:LookupSequence( "fists_draw" ) )
    vm:SetPlaybackRate( speed )

    self:SetNextPrimaryFire( CurTime() + vm:SequenceDuration() / speed )
    self:SetNextSecondaryFire( CurTime() + vm:SequenceDuration() / speed )

    if ( SERVER ) then
        self:SetCombo( 0 )

        if self.Owner:Armor() < 10 then
            self.Owner:SetArmor(10)
        end
    end

    return true

end

function SWEP:Think()
    local vm = self.Owner:GetViewModel()
    local curtime = CurTime()
    local idletime = self:GetNextIdle()

    if ( idletime > 0 && CurTime() > idletime ) then

        vm:SendViewModelMatchingSequence( vm:LookupSequence( "fists_idle_0" .. math.random( 1, 2 ) ) )

        self:UpdateNextIdle()

    end

    local meleetime = self:GetNextMeleeAttack()

    if ( meleetime > 0 && CurTime() > meleetime ) then

        self:DealDamage()

        self:SetNextMeleeAttack( 0 )

    end

    if ( SERVER && CurTime() > self:GetNextPrimaryFire() + 0.1 ) then

        self:SetCombo( 0 )

    end

    if self.Owner.righthandpos == 1 then
        self.Owner.righthandpos = 0;
        vm:SendViewModelMatchingSequence( vm:LookupSequence( "fists_right" ) )
    end


end

function SWEP:Holster( wep )
    return true
end

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    owner:GetViewModel():SetPlaybackRate( 2 )

    if (SERVER) then
        timer.Simple(0, function() self:LeftPunch() end)
        timer.Simple(0.1, function() self:RightPunch() end)
    end

    self:SetNextPrimaryFire(CurTime() + 0.2)
end

function SWEP:SecondaryAttack()
    local owner = self:GetOwner()
    if (SERVER) then
        timer.Simple(0.1, function() self:AssaultPunch() end)
    end
    self:SetNextSecondaryFire(CurTime() + 5)
    self.Owner:SetVelocity(self.Owner:GetForward() * 100 + Vector(1,1,1))
end

function SWEP:Reload()
    if self.talk == 0 then
    self.talk = 1;
    self:EmitSound("weapons/hand_clever.wav")
    timer.Simple(15, function() self.talk = 0; end)
    end
end

function SWEP:LeftPunch()
    local owner = self:GetOwner()
    local vm = owner:GetViewModel()

    vm:SendViewModelMatchingSequence(vm:LookupSequence( "fists_left" ))
    owner:GetViewModel():SetPlaybackRate(3)
    owner:SetAnimation( PLAYER_ATTACK1 )

    self:DealDamage()

    self.Owner:EmitSound(SwingSound)

end

function SWEP:RightPunch()
    local owner = self:GetOwner()
    local vm = owner:GetViewModel()

    vm:SendViewModelMatchingSequence(vm:LookupSequence("fists_right" ))
    owner:GetViewModel():SetPlaybackRate(3)
    owner:SetAnimation( PLAYER_ATTACK1 )

    self:DealDamage()
    self.Owner:EmitSound(SwingSound)

end

function SWEP:AssaultPunch()
    local owner = self:GetOwner()
    local vm = owner:GetViewModel()

    vm:SendViewModelMatchingSequence(vm:LookupSequence( "fists_uppercut" ))
    owner:GetViewModel():SetPlaybackRate(2)
    owner:SetAnimation( PLAYER_ATTACK1 )

    self:DealDamage()
    self:DealDamage()
    self:DealDamage()
    self:DealDamage()
    self:DealDamage()

    self.Owner:EmitSound("weapons/hand_ability.wav")
end

function SWEP:DealDamage()

    local anim = self:GetSequenceName(self.Owner:GetViewModel():GetSequence())

    self.Owner:LagCompensation( true )

    local tr = util.TraceLine( {
        start = self.Owner:GetShootPos(),
        endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDistance,
        filter = self.Owner,
        mask = MASK_SHOT_HULL
    } )

    if ( !IsValid( tr.Entity ) ) then
        tr = util.TraceHull( {
            start = self.Owner:GetShootPos(),
            endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDistance,
            filter = self.Owner,
            mins = Vector( -10, -10, -8 ),
            maxs = Vector( 10, 10, 8 ),
            mask = MASK_SHOT_HULL
        } )
    end

    -- We need the second part for single player because SWEP:Think is ran shared in SP
    if ( tr.Hit && !( game.SinglePlayer() && CLIENT ) ) then
        self:EmitSound( HitSound )
    end

    local hit = false

    if ( SERVER && IsValid( tr.Entity ) && ( tr.Entity:IsPlayer() || tr.Entity:Health() > 0 ) ) then
        local dmginfo = DamageInfo()

        local attacker = self.Owner
        if ( !IsValid( attacker ) ) then attacker = self end
        dmginfo:SetAttacker( attacker )

        dmginfo:SetInflictor( self )
        dmginfo:SetDamage(11)

        if ( anim == "fists_left" ) then
            dmginfo:SetDamageForce( self.Owner:GetRight() * 4912 + self.Owner:GetForward() * 9998 ) -- Yes we need those specific numbers
        elseif ( anim == "fists_right" ) then
            dmginfo:SetDamageForce( self.Owner:GetRight() * -4912 + self.Owner:GetForward() * 9989 )
        elseif ( anim == "fists_uppercut" ) then
            dmginfo:SetDamageForce( self.Owner:GetUp() * 5158 + self.Owner:GetForward() * 10012 )
            dmginfo:SetDamage( math.random( 12, 24 ) )
        end

        tr.Entity:TakeDamageInfo( dmginfo )
        hit = true

    end

    if ( SERVER && IsValid( tr.Entity ) ) then
        local phys = tr.Entity:GetPhysicsObject()
        if ( IsValid( phys ) ) then
            phys:ApplyForceOffset( self.Owner:GetAimVector() * 80 * phys:GetMass(), tr.HitPos )
        end
    end

    if ( SERVER ) then
        if ( hit && anim != "fists_uppercut" ) then
            self:SetCombo( self:GetCombo() + 1 )
        else
            self:SetCombo( 0 )
        end
    end

    self.Owner:LagCompensation( false )

end

