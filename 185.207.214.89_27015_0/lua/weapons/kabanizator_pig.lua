-- oink.industries
-- lua source: lua/weapons/kabanizator_pig.lua
AddCSLuaFile()

game.AddParticles( "particles/kabanizator_particles.pcf" )
//
SWEP.PrintName = "Свинья"
SWEP.Instructions = ""

SWEP.Spawnable = true 
SWEP.AdminOnly = false

SWEP.ViewModel = ""
SWEP.WorldModel = ""

--SWEP.Category = "Baron"

SWEP.Slot = 0
SWEP.SlotPos = 0

SWEP.Primary.Ammo = ""
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false

SWEP.Secondary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false

function SWEP:SetupDataTables()
    self:NetworkVar( "Bool", 0, "IsBusy" )
end

function SWEP:Initialize()
    self:SetHoldType( "kaban" )
end

local pigs = {
    "models/tsbb/animals/Pig.mdl",
}

function SWEP:Equip()
    local owner = self:GetOwner()
    local model = table.Random( pigs ) 
    
    owner:SetModel( model )

    timer.Simple( 0, function()
        ParticleEffect( "kabanizator_piggify", owner:WorldSpaceCenter(), angle_zero, owner )
    end)
    
    owner:EmitSound( "pig/svejykabancheg.mp3", 100, 100, 0.5 )
end

function SWEP:Deploy()
    local owner = self:GetOwner()

    return true
end

function SWEP:Holster()
    return false
end
//

function SWEP:OnRemove()
    local owner = self:GetOwner()
    
    if (IsValid(owner) and isplayer(owner)) then 
        owner:ResetHull()
    end
end

//
function SWEP:Think()
    local owner = self:GetOwner()

    if !self.ChangedHull then
        local mins, maxs = Vector( -16, -16, 0 ), Vector( 16, 16, 30 )
        owner:SetHull( mins, maxs )
        self.ChangedHull = true
    end

    if owner:IsSprinting() then
        self:SetHoldType( "kaban_run" )
    else
        self:SetHoldType( "kaban" )
    end
end
//

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if self:GetIsBusy() or self:IsShashlik() then return end
    self:SetIsBusy( true )

    owner:ViewPunch( Angle( -30, 0, 0 ) )

    timer.Simple( 0, function()
        owner:SetAnimation( PLAYER_ATTACK1 )
    end)

    timer.Simple( 0.0, function()
        if CLIENT then return end
        if !IsValid( self ) or !IsValid( owner ) then return end

        local aimVector = owner:GetAimVector()
        aimVector.z = 0

        local trace = util.TraceLine( {
            start = owner:EyePos() + Vector( 0, 0, -30 ),
            endpos = ( owner:EyePos() + Vector( 0, 0, -30 ) ) + aimVector * 100,
            filter = { self, owner },
        } )

        local entity = trace.Entity
        if IsValid( entity ) then
           local damage = DamageInfo()
           damage:SetDamage( 10 )
           damage:SetDamageType( bit.bor( DMG_SLASH, DMG_CLUB ) ) 
           damage:SetAttacker( owner )
           damage:SetInflictor( self )

           entity:TakeDamageInfo( damage )

            if SERVER then
                owner:EmitSound( "physics/flesh/flesh_impact_bullet" .. math.random( 1, 5 ) .. ".wav", 80, math.Rand( 95, 105 ), 1.0 )
            end
        end
    end)

    timer.Simple( 0.8, function()
        if !IsValid( self ) or !IsValid( owner ) then return end
        
        self:SetIsBusy( false )        
    end)
end

function SWEP:SecondaryAttack()
    local owner = self:GetOwner()
    if self:GetIsBusy() or self:IsShashlik() then return end
    self:SetIsBusy( true )

    owner:ViewPunch( Angle( -90, 0, 0 ) )

    timer.Simple( 3, function()
        if !IsValid( self ) or !IsValid( owner ) then return end
        
        self:SetIsBusy( false )  
    end)

    if SERVER then
        owner:EmitSound( "pig/scream0" .. math.random( 1, 2 ) .. ".mp3", 100, math.Rand( 95, 105 ), 1.0 )
    end
    timer.Simple( 0, function()
        owner:SetAnimation( PLAYER_RELOAD ) 
    end)
end

function SWEP:Reload() end

//
local ActIndex = {
    [ "pistol" ]= ACT_HL2MP_IDLE_PISTOL,
    [ "smg" ]= ACT_HL2MP_IDLE_SMG1,
    [ "grenade" ]= ACT_HL2MP_IDLE_GRENADE,
    [ "ar2" ]= ACT_HL2MP_IDLE_AR2,
    [ "shotgun" ]= ACT_HL2MP_IDLE_SHOTGUN,
    [ "rpg" ]= ACT_HL2MP_IDLE_RPG,
    [ "physgun" ]= ACT_HL2MP_IDLE_PHYSGUN,
    [ "crossbow" ]= ACT_HL2MP_IDLE_CROSSBOW,
    [ "melee" ]= ACT_HL2MP_IDLE_MELEE,
    [ "slam" ]= ACT_HL2MP_IDLE_SLAM,
    [ "normal" ]= ACT_HL2MP_IDLE,
    [ "fist" ]= ACT_HL2MP_IDLE_FIST,
    [ "melee2" ]= ACT_HL2MP_IDLE_MELEE2,
    [ "passive" ]= ACT_HL2MP_IDLE_PASSIVE,
    [ "knife" ]= ACT_HL2MP_IDLE_KNIFE,
    [ "duel" ]= ACT_HL2MP_IDLE_DUEL,
    [ "camera" ]= ACT_HL2MP_IDLE_CAMERA,
    [ "gmodrp" ]= ACT_HL2MP_IDLE_MAGIC,
    [ "revolver" ]= ACT_HL2MP_IDLE_REVOLVER,
    [ "kaban" ] = ACT_HL2MP_IDLE_FIST,
    [ "kaban_run" ] = ACT_HL2MP_IDLE_FIST,
}
    
function SWEP:SetWeaponHoldType( t )
    t = string.lower( t )
    
    local index = ActIndex[ t ]
    
    if !index then
        t = "normal"
        index = ActIndex["normal"]
    end
    
    local owner = self:GetOwner()
    local selftbl = self:GetTable()
    
    if owner and owner:IsValid() then
        if ( t == "kaban" ) then
            selftbl.ActivityTranslate = {}
            selftbl.ActivityTranslate[ ACT_MP_STAND_IDLE ] = owner:GetSequenceActivity(owner:LookupSequence("pig_idle"))
            selftbl.ActivityTranslate[ ACT_MP_WALK ] = owner:GetSequenceActivity(owner:LookupSequence("walkN"))
            selftbl.ActivityTranslate[ ACT_MP_RUN ] = owner:GetSequenceActivity(owner:LookupSequence("walkN"))
            selftbl.ActivityTranslate[ ACT_MP_SPRINT ] = owner:GetSequenceActivity(owner:LookupSequence("sprint"))
            selftbl.ActivityTranslate[ ACT_MP_CROUCH_IDLE ] = owner:GetSequenceActivity(owner:LookupSequence("pig_idle"))
            selftbl.ActivityTranslate[ ACT_MP_CROUCHWALK ] = owner:GetSequenceActivity(owner:LookupSequence("walkN"))
            selftbl.ActivityTranslate[ ACT_MP_ATTACK_STAND_PRIMARYFIRE ] = owner:GetSequenceActivity(owner:LookupSequence("attack"))
            selftbl.ActivityTranslate[ ACT_MP_ATTACK_CROUCH_PRIMARYFIRE ] = owner:GetSequenceActivity(owner:LookupSequence("attack"))
            selftbl.ActivityTranslate[ ACT_MP_RELOAD_STAND ] = owner:GetSequenceActivity(owner:LookupSequence("scream"))
            selftbl.ActivityTranslate[ ACT_MP_RELOAD_CROUCH ] = owner:GetSequenceActivity(owner:LookupSequence("scream"))
            selftbl.ActivityTranslate[ ACT_MP_JUMP ] = owner:GetSequenceActivity(owner:LookupSequence("jump"))
            selftbl.ActivityTranslate[ ACT_RANGE_ATTACK1 ] = owner:GetSequenceActivity(owner:LookupSequence("attack"))
            selftbl.ActivityTranslate[ ACT_MP_SWIM ] = owner:GetSequenceActivity(owner:LookupSequence("walkN"))
        elseif ( t == "kaban_run" ) then
            selftbl.ActivityTranslate = {}
            selftbl.ActivityTranslate[ ACT_MP_STAND_IDLE ] = owner:GetSequenceActivity(owner:LookupSequence("pig_idle"))
            selftbl.ActivityTranslate[ ACT_MP_WALK ] = owner:GetSequenceActivity(owner:LookupSequence("walkN"))
            selftbl.ActivityTranslate[ ACT_MP_RUN ] = owner:GetSequenceActivity(owner:LookupSequence("sprint"))
            selftbl.ActivityTranslate[ ACT_MP_SPRINT ] = owner:GetSequenceActivity(owner:LookupSequence("sprint"))
            selftbl.ActivityTranslate[ ACT_MP_CROUCH_IDLE ] = owner:GetSequenceActivity(owner:LookupSequence("pig_idle"))
            selftbl.ActivityTranslate[ ACT_MP_CROUCHWALK ] = owner:GetSequenceActivity(owner:LookupSequence("walkN"))
            selftbl.ActivityTranslate[ ACT_MP_ATTACK_STAND_PRIMARYFIRE ] = owner:GetSequenceActivity(owner:LookupSequence("attack"))
            selftbl.ActivityTranslate[ ACT_MP_ATTACK_CROUCH_PRIMARYFIRE ] = owner:GetSequenceActivity(owner:LookupSequence("attack"))
            selftbl.ActivityTranslate[ ACT_MP_RELOAD_STAND ] = owner:GetSequenceActivity(owner:LookupSequence("scream"))
            selftbl.ActivityTranslate[ ACT_MP_RELOAD_CROUCH ] = owner:GetSequenceActivity(owner:LookupSequence("scream"))
            selftbl.ActivityTranslate[ ACT_MP_JUMP ] = owner:GetSequenceActivity(owner:LookupSequence("jump"))
            selftbl.ActivityTranslate[ ACT_RANGE_ATTACK1 ] = owner:GetSequenceActivity(owner:LookupSequence("attack"))
            selftbl.ActivityTranslate[ ACT_MP_SWIM ] = owner:GetSequenceActivity(owner:LookupSequence("walkN"))
        end
    end
    
    if t == "normal" then
        selftbl.ActivityTranslate[ ACT_MP_JUMP ] = ACT_HL2MP_JUMP_SLAM
    end
end

//
function SWEP:IsShashlik()
    return IsValid( self:GetOwner().m_Kabanizator_Shampoor )
end
//
function SWEP:CalcView( ply, pos, angles, fov )
	return pos + Vector( 0, 0, -30 ), angles, fov
end
//

hook.Add( "OnPlayerChat", "Kabanizator.Pig.NoChat", function( ply, strText, bTeam, bDead ) 
    if ( IsValid(ply) and ply:HasWeapon( "kabanizator_pig" ) ) then return true end
end )

hook.Add( "StartChat", "Kabanizator.Pig.NoChatOpen", function( isTeamChat )
    if ( LocalPlayer():HasWeapon( "kabanizator_pig" ) ) then return true end
end )

hook.Add( "PlayerCanHearPlayersVoice", "Kabanizator.Pig.NoVoiceChat", function( listener, talker )
    if talker:HasWeapon( "kabanizator_pig" ) then return false end
end )

hook.Add( "PlayerDeath", "Kabanizator.Pig.DeathSound", function( ply )
    if ply:HasWeapon( "kabanizator_pig" ) then ply:EmitSound( "pig/death.mp3", 100, math.Rand( 95, 105 ), 1.0 ) end
end )

hook.Add( "GetFallDamage", "Kabanizator.Pig.FallDamage", function( ply, speed )
    if ply:HasWeapon( "kabanizator_pig" ) then 
        ply:EmitSound( "physics/flesh/flesh_bloody_break.wav", 100, 100, 1.0 ) 
        util.ScreenShake( ply:GetPos(), 5, 5, 1, 5000 )
    end
end )

hook.Add( "SetupMove", "Kabanizator.Pig.NoCrouching", function(ply, mvd, cmd)
    if !( ply:HasWeapon( "kabanizator_pig" ) ) then return end
	if mvd:KeyDown( IN_DUCK ) then
        local newbuttons = bit.band( mvd:GetButtons(), bit.bnot( IN_DUCK ) )
        mvd:SetButtons( newbuttons )
	end
end )

local footSteps = {
    "pig/Pig_step1.ogg",
    "pig/Pig_step2.ogg",
    "pig/Pig_step3.ogg",
    "pig/Pig_step4.ogg",
    "pig/Pig_step5.ogg",
}
hook.Add( "PlayerFootstep", "Kabanizator.Pig.Footstep", function( ply, pos, foot, sound, volume, rf )
    if !( ply:HasWeapon( "kabanizator_pig" ) ) then return end
	ply:EmitSound( table.Random( footSteps ), 60, 100, 0.3 ) 
    
	return true
end )

hook.Add( "PlayerStepSoundTime", "Kabanizator.Pig.FootstepSoundCD", function( ply, type, walking )
    if !( ply:HasWeapon( "kabanizator_pig" ) ) then return end

    local walkSpeed = 200 / ply:GetWalkSpeed()
    local time = 500 * walkSpeed
    if ply:IsSprinting() then
        local sprintSpeed = 500 / ply:GetRunSpeed()
        time = 300 * sprintSpeed
    end
    return time
end )

