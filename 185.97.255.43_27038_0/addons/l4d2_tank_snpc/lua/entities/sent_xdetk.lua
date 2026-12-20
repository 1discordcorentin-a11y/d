-- oink.industries
-- lua source: addons/l4d2_tank_snpc/lua/entities/sent_xdetk.lua
AddCSLuaFile()

local rocks = {
    [ "models/props_debris/concrete_chunk01a.mdl" ] = {
        "models/props_debris/concrete_spawnchunk001a.mdl",
        "models/props_debris/concrete_spawnchunk001b.mdl",
        "models/props_debris/concrete_spawnchunk001c.mdl",
        "models/props_debris/concrete_spawnchunk001d.mdl",
        "models/props_debris/concrete_spawnchunk001e.mdl",
        "models/props_debris/concrete_spawnchunk001f.mdl"
    },
    [ "models/props_foliage/tree_trunk.mdl" ] = {
        "models/props_foliage/tree_trunk_chunk01.mdl",
        "models/props_foliage/tree_trunk_chunk02.mdl",
        "models/props_foliage/tree_trunk_chunk03.mdl",
        "models/props_foliage/tree_trunk_chunk04.mdl",
        "models/props_foliage/tree_trunk_chunk05.mdl",
        "models/props_foliage/tree_trunk_chunk06.mdl",
    }
}

ENT.PrintName 		= "Tank Rock"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= false
ENT.Base 			= "base_anim"
ENT.RenderGroup 	= RENDERGROUP_BOTH

ENT.Impacted        = false
ENT.KillDelay       = 0
ENT.Damage          = 1
if CLIENT then
    ENT.Emitter     = nil
    ENT.NextEmit    = 0
end

function ENT:OnDuplicated() self:Remove() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +tr.HitNormal*64 )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw -135, 0 ) )
	ent:Spawn()
	ent:Activate()
	return ent
end

function ENT:Initialize()
	if CLIENT then return end
    if self:GetModel() == "models/error.mdl" then
        self:SetModel( "models/props_debris/concrete_chunk01a.mdl" )
    end
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
    self:SetCollisionGroup( COLLISION_GROUP_WORLD )
	self:PhysWake()
    self:GetPhysicsObject():SetMass( 500 )
    self:SetTrigger( true )
    self:SetMaxHealth( 100 )
    self:SetHealth( self:GetMaxHealth() )
    self.Impacted = false
    self.KillDelay = CurTime() +10
end

if SERVER then
    function ENT:OnImpact( ent, dir )
        if self.Impacted then return end
        if IsValid( ent ) and ( ent == self:GetOwner() or ent:GetParent() == self:GetOwner() ) then return end
        self.Impacted = true
        if dir:Length() <= 0 then dir = Vector( 0, 0, 1 ) end
        self:EmitSound( "XDETK.Rock" )
        SafeRemoveEntityDelayed( self, 0.1 )
        util.ScreenShake( self:GetPos(), 16, 16, 0.5, 512 )

        local vel = -dir*math.random( 32, 256 ) +VectorRand():GetNormalized()*math.random( 64, 128 )
        timer.Simple( 0.05, function()
            if !IsValid( self ) then return end
            local tab = rocks[ self:GetModel() ]
            if istable( tab ) then
                for i=1, 4 do
                    local deb = ents.Create( "prop_physics" )
                    deb:SetModel( tab[ math.random( #tab ) ] )
                    deb:SetPos( self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.Rand( -4, 4 ) +Vector( 0, 0, 4 ) )
                    deb:SetAngles( self:GetAngles() +Angle( 0, math.random( 0, 360 ), 0 ) )
                    deb:SetCollisionGroup( COLLISION_GROUP_DEBRIS )
                    deb:Spawn()
                    deb:Activate()
                    deb:GetPhysicsObject():SetVelocity( vel )
                    SafeRemoveEntityDelayed( deb, math.Rand( 6, 9 ) )
                end
            end
            local phys = ents.Create( "env_physexplosion" )
            phys:SetPos( self:WorldSpaceCenter() )
            phys:SetOwner( self )
            phys:SetKeyValue( "spawnflags", 1 + 2 )
            phys:SetKeyValue( "magnitude", 100 )
            phys:SetKeyValue( "radius", 512 )
            phys:Spawn()
            phys:Activate()
            phys:Fire( "Explode" )
            SafeRemoveEntityDelayed( phys, 0.1 )
        end )

        if IsValid( ent ) then
            if ( ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() ) and ent:Health() > 0 then ent:EmitSound( "XDETK.BeHit" ) end
            local dmg = DamageInfo()
            dmg:SetDamageType( ent:IsNPC() and bit.bor( DMG_AIRBOAT, DMG_CLUB ) or bit.bor( DMG_AIRBOAT, DMG_CRUSH ) )
            dmg:SetDamage( math.random( 25, 50 )*self.Damage )
            dmg:SetAttacker( IsValid( self:GetOwner() ) and self:GetOwner() or self )
            dmg:SetInflictor( self )
            dmg:SetDamagePosition( self:WorldSpaceCenter() )
            dmg:SetDamageForce( dir*16384 )
            ent:TakeDamageInfo( dmg )
            if IsValid( ent:GetPhysicsObject() ) and !ent:IsPlayer() then
                ent:GetPhysicsObject():AddVelocity( dir*1024 )
            end
            local punt = ent:IsPlayer() and Vector( dir.x*512, dir.y*512, 256 ) or Vector( dir.x*512, dir.y*512, 64 )
            ent:SetVelocity( punt )
        end
    end

    function ENT:OnTakeDamage( dmg )
        if dmg:GetDamage() < 1 or self.Impacted then return end
        self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )
        if self:Health() <= 0 then
            self:OnImpact( nil, -dmg:GetDamageForce():GetNormalized() )
        end
    end

    function ENT:PhysicsCollide( dat, phy )
        local ent, vel = dat.HitEntity, self:GetPhysicsObject():GetVelocity():GetNormalized()
        self:OnImpact( ent, vel )
    end

    function ENT:StartTouch( ent )
        if !ent:IsPlayer() and !ent:IsNPC() and !ent:IsNextBot() and ent:Health() <= 0 and !IsValid( ent:GetPhysicsObject() ) then return end
        if IsValid( self:GetOwner() ) then
            if ent == self:GetOwner() then return end
            if ( self:GetOwner():IsPlayer() and ent == self:GetOwner():GetVehicle() ) then return end
            if ( self:GetOwner():IsNPC() and ( self:GetOwner():Disposition( ent ) == D_LI or self:GetOwner():Disposition( ent ) == D_NU ) ) then return end
        end
        local vel = self:GetPhysicsObject():GetVelocity():GetNormalized()
        self:OnImpact( ent, vel )
    end

    function ENT:Think()
        if self.Impacted then return true end
        self:NextThink( CurTime() +0.1 )
        if self.KillDelay <= CurTime() or self:WaterLevel() > 1 then
            local vel = self:GetPhysicsObject():GetVelocity():GetNormalized()
            self:OnImpact( nil, vel )
        end
        return true
    end

else
    function ENT:OnRemove()
        self.IsKilled = true
        if self.Emitter then
            for i=1, 24 do
                local pp = self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.Rand( -16, 16 )
                local particle = self.Emitter:Add( "particle/smokesprites_000"..math.random( 1, 9 ), pp )
                if particle then
                    particle:SetVelocity( VectorRand():GetNormalized()*math.random( 64, 128 ) )
                    particle:SetDieTime( math.Rand( 1.5, 3 ) )
                    particle:SetStartAlpha( 128 )
                    particle:SetEndAlpha( 0 )
                    local Siz = math.Rand( 12, 24 )
                    particle:SetStartSize( Siz )
                    particle:SetEndSize( Siz*6 )
                    particle:SetRoll( math.random( 0, 360 ) )
                    particle:SetRollDelta( math.Rand( -0.25, 0.25 ) )
                    particle:SetColor( 64, 64, 64 )
                    particle:SetGravity( Vector( 0, 0, -32 ) )
                    particle:SetAirResistance( 64 )
                    particle:SetCollide( true )
                    particle:SetBounce( 1 )
                end
            end
            for i=1, 24 do
                local pp = self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.Rand( -16, 16 )
                local particle = self.Emitter:Add( "effects/fleck_cement"..math.random( 1, 2 ), pp )
                if particle then
                    particle:SetVelocity( VectorRand():GetNormalized()*math.random( 128, 256 ) +Vector( 0, 0, math.random( 64, 128 ) ) )
                    particle:SetDieTime( math.Rand( 3, 4.5 ) )
                    particle:SetStartAlpha( 255 )
                    particle:SetEndAlpha( 0 )
                    local Siz = math.Rand( 4, 8 )
                    particle:SetStartSize( Siz )
                    particle:SetEndSize( 0 )
                    particle:SetRoll( math.random( 0, 360 ) )
                    particle:SetRollDelta( math.Rand( -0.25, 0.25 ) )
                    particle:SetColor( 64, 64, 64 )
                    particle:SetGravity( Vector( 0, 0, -256 ) )
                    particle:SetAirResistance( 32 )
                    particle:SetCollide( true )
                    particle:SetBounce( 0.5 )
                end
            end
            self.Emitter:Finish()
        end
    end

    function ENT:DrawTranslucent()
        if self.IsKilled then return end
        if !IsValid( self.Emitter ) or self.Emitter == nil then
            self.Emitter = ParticleEmitter( self:WorldSpaceCenter(), false )
        else
            self.Emitter:SetPos( self:WorldSpaceCenter() )
            if self.NextEmit <= CurTime() then
                self.NextEmit = CurTime() +0.01
                for i=1, 1 do
                    local pp = self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.Rand( -32, 32 )
                    local particle = self.Emitter:Add( "particle/smokesprites_000"..math.random( 1, 9 ), pp )
                    if particle then
                        particle:SetDieTime( math.Rand( 0.5, 1 ) )
                        particle:SetStartAlpha( 96 )
                        particle:SetEndAlpha( 0 )
                        local Siz = math.Rand( 12, 16 )
                        particle:SetStartSize( Siz )
                        particle:SetEndSize( Siz*3 )
                        particle:SetRoll( math.random( 0, 360 ) )
                        particle:SetRollDelta( math.Rand( -0.25, 0.25 ) )
                        particle:SetColor( 64, 64, 64 )
                        particle:SetGravity( VectorRand():GetNormalized() )
                        particle:SetAirResistance( 64 )
                        particle:SetCollide( true )
                    end
                end
                for i=1, 1 do
                    local pp = self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.Rand( -32, 32 )
                    local particle = self.Emitter:Add( "effects/fleck_cement"..math.random( 1, 2 ), pp )
                    if particle then
                        particle:SetVelocity( VectorRand():GetNormalized()*32 )
                        particle:SetDieTime( math.Rand( 1.5, 3 ) )
                        particle:SetStartAlpha( 255 )
                        particle:SetEndAlpha( 0 )
                        local Siz = math.Rand( 2, 4 )
                        particle:SetStartSize( Siz )
                        particle:SetEndSize( 0 )
                        particle:SetRoll( math.random( 0, 360 ) )
                        particle:SetRollDelta( math.Rand( -0.25, 0.25 ) )
                        particle:SetColor( 64, 64, 64 )
                        particle:SetGravity( Vector( 0, 0, -256 ) )
                        particle:SetAirResistance( 64 )
                        particle:SetCollide( true )
                        particle:SetBounce( 0.5 )
                    end
                end
            end
        end
    end

    function ENT:Draw()
        self:DrawModel()
    end
end
