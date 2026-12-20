-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_jflamer.lua
PrecacheParticleSystem( "asw_flamethrower" )

AddCSLuaFile()

ENT.PrintName       = "#xdeshe.sent_jflamer"
ENT.Category        = "#xdeshe.Category"
ENT.Author          = "LemonCola3424 (Fixed & Optimized)"
ENT.Spawnable       = true
ENT.AdminOnly 		= true
ENT.Editable        = true
ENT.Base            = "base_gmodentity"
ENT.RenderGroup     = RENDERGROUP_BOTH

ENT.XDE_PartDat     = {
    { "models/props_wasteland/gear01.mdl", Vector( 0.5, -2.5, 19.5 ), Angle( 0, 0, 90 ), Vector( 0.9, 0.9, 0.9 ), nil },
    { "models/props_c17/oildrum001.mdl", Vector( 0.5, -2.5, 24 +3 ), Angle( 0, 0, 0 ), Vector( 0.25, 0.25, 0.12 ), "models/props_pipes/pipesystem01a_skin2", 1 },
    { "models/hunter/plates/plate.mdl", Vector( -22, -2.5, 28.5 ), Angle( 0, 180, 0 ), Vector( 0.5, 0.5, 0.5 ), "models/props_pipes/pipesystem01a_skin2", 2 },

    { "models/static/ceiling_light.mdl", Vector( 0.5, -2.5, 28.6 +3 ), Angle( 180, 180, 0 ), Vector( 0.6, 0.6, 0.6 ), nil, 2, Color( 216, 0, 0 ) },
    { "models/props_c17/pulleywheels_small01.mdl", Vector( 0.5, -2.5 -6, 24 +3 ), Angle( 0, 90, 0 ), Vector( 0.4, 0.6, 0.6 ), "models/props_pipes/GutterMetal01a", 2 },
    { "models/props_c17/pulleywheels_small01.mdl", Vector( 0.5, -2.5 +6, 24 +3 ), Angle( 0, 90, 0 ), Vector( 0.4, 0.6, 0.6 ), "models/props_pipes/GutterMetal01a", 2 },
    { "models/props_c17/oildrum001.mdl", Vector( 0.5 +10, -2.5, 25 +3 ), Angle( 180, -90, 90 ), Vector( 0.275, 0.275, 0.4 ), "models/props_pipes/pipesystem01a_skin2", 2 },

    { "models/props_wasteland/light_spotlight01_lamp.mdl", Vector( 0.5 +11.5, -2.5, 23.4 +3 ), Angle( 0, 180, 0 ), Vector( 0.25, 0.45, 0.45 ), "models/props_pipes/GutterMetal01a", 2 },
    { "models/props_c17/TrapPropeller_Lever.mdl", Vector( 0.5 +11.5, -2.5 -4, 25 +3 ), Angle( -90, 180, 0 ), Vector( 1, 1, 1 ), nil, 2 },
    { "models/props_c17/TrapPropeller_Lever.mdl", Vector( 0.5 +11.5, -2.5 +4, 25 +3 ), Angle( 90, 0, 0 ), Vector( 1, 1, 1 ), nil, 2 },

    { "models/props_junk/propane_tank001a.mdl", Vector( 0.5 -5, -2.5, 25 +3 ), Angle( 0, -90, 90 ), Vector( 0.8, 0.8, 1 ), "models/props_pipes/GutterMetal01a", 2 },
    { "models/props_c17/GasPipes006a.mdl", Vector( 0.5 -14.2, -2.5, 27.5 +3 ), Angle( -90, -90, 90 ), Vector( 0.3, 0.3, 0.3 ), "models/props_pipes/GutterMetal01a", 2 },
    { "models/props_vehicles/apc_tire001.mdl", Vector( 0.5 -7, -2.5, 25 +3 ), Angle( 0, 180, 90 ), Vector( 0.14, 0.14, 0.14 ), "models/props_pipes/pipeset_metal", 2 },
    { "models/props_vehicles/apc_tire001.mdl", Vector( 0.5 -14, -2.5, 25 +3 ), Angle( 0, 180, 90 ), Vector( 0.14, 0.14, 0.14 ), "models/props_pipes/pipeset_metal", 2 },
    { "models/props_c17/TrapPropeller_Lever.mdl", Vector( 0.5 -14, -2.5, 28.5 +3 ), Angle( 0, 90, 90 ), Vector( 0.8, 0.5, 1.4 ), "models/props_pipes/GutterMetal01a", 2 },
}
ENT.XDE_PartEnt     = {}

ENT.XDE_NextUse     = 0
ENT.XDE_Firing      = 0
ENT.XDE_NextFire    = 0
ENT.XDE_SmokeSnd    = nil
ENT.XDE_Target      = nil
ENT.XDE_NextTarget  = 0

function ENT:SetupDataTables()
    self:NetworkVar( "Entity", 0, "XDE_OW" )
    self:NetworkVar( "Entity", 1, "XDE_US" )
    self:NetworkVar( "Float", 0, "XDE_Pit" )
    self:NetworkVar( "Float", 1, "XDE_Yaw" )
    self:NetworkVar( "Float", 2, "XDE_Heat" )
    self:NetworkVar( "Float", 3, "XDE_Alarm" )
    self:NetworkVar( "Bool", 0, "Destroyed" )
    self:NetworkVar( "Bool", 1, "Firing" )

    self:NetworkVar( "Bool", 3, "XDE_LC", { KeyName = "xdelc", Edit = { type = "Bool", category = "#xdeshe.Configs", order = 0, title = "#xdeshe.Lock" } } )
    self:NetworkVar( "Bool", 4, "XDE_TN" )
    self:NetworkVar( "Int", 0, "XDE_Type" )
    self:NetworkVar( "Bool", 2, "XDE_InfHeat" )
    self:NetworkVar( "Bool", 5, "XDE_TP" )
    self:NetworkVar( "Bool", 6, "XDE_DTO" )
    self:NetworkVar( "Bool", 7, "XDE_DTN" )

    self:NetworkVarNotify( "XDE_Alarm", function( self, name, old, new )
        if old == new then return end
        if SERVER then
            self:EmitSound( "d1_canals.Floodgate_Klaxon" )
        end
    end )

    if CLIENT then return end

    self:NetworkVarNotify( "XDE_LC", function( self, name, old, new )
        if old == new then return end
        self:EmitSound( new and "DoorHandles.Locked1" or "DoorHandles.Unlocked1" )
    end )

    self:NetworkVarNotify( "XDE_Heat", function( self, name, old, new )
        if old == new then return end
        local het = math.Clamp( ( new -10 )/10, 0, 1 )
        if het <= 0 or self:GetDestroyed() then
            if self.XDE_SmokeSnd then
                self.XDE_SmokeSnd:Stop()
                self.XDE_SmokeSnd = nil
            end
            return
        end

        if !self.XDE_SmokeSnd then
            self.XDE_SmokeSnd = CreateSound( self, Sound( "ambient/gas/steam2.wav" ) )
            self.XDE_SmokeSnd:Play()
            self.XDE_SmokeSnd:ChangeVolume( 0, 0 )
            self.XDE_SmokeSnd:ChangePitch( 100, 0 )
        end

        self.XDE_SmokeSnd:ChangeVolume( 0.5*het, 0.25 )
        self.XDE_SmokeSnd:ChangePitch( 100 -20*het, 0.25 )
    end )

    self:NetworkVarNotify( "Destroyed", function( self, name, old, new )
        if old == new or !new then return end
        if self.XDE_SmokeSnd then
            self.XDE_SmokeSnd:Stop()
            self.XDE_SmokeSnd = nil
        end
        self.XDE_Firing = 0
        self:SetFiring( false )
        if IsValid( self:GetXDE_US() ) then
            self:GetXDE_US():SetNWEntity( "XDE_Turret", Entity( 0 ) )
        end
        self:SetXDE_US( Entity( 0 ) )
    end )
end

function ENT:RefreshData()
    self.XDE_NextUse = 0  
    self.XDE_Firing = 0
    self.XDE_NextFire = 0  
    self.XDE_SmokeSnd = nil
    self.XDE_Target = nil  
    self.XDE_NextTarget = 0
    self:SetXDE_Pit( 0 ) 
    self:SetXDE_Yaw( 0 )
    self:SetXDE_Heat( 0 ) 
    self:SetXDE_Alarm( 0 )
    self:SetXDE_US( nil ) 
    self:SetXDE_OW( nil )
    self:SetFiring( false )
end

function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end

function ENT:SpawnFunction( ply, tr, ClassName )
    if !tr.Hit then return end
    local ent = ents.Create( ClassName )
    ent:SetPos( tr.HitPos )
    ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
    ent:Spawn()
    ent:Activate()
    ent:SetXDE_OW( ply )
    xdeshe_HelperNote( ply, "sent_jflamer", { self.PrintName, "#xdeshe.Editable" } )

    return ent
end

function ENT:Initialize()
    if CLIENT then
        self:SetRenderBounds( Vector( -64, -64, -64 ), Vector( 64, 64, 64 ) )
        self:DrawShadow( false )
        return
    end
    self:SetModel( "models/props_c17/TrapPropeller_Engine.mdl" )
    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_VPHYSICS )
    self:SetSolid( SOLID_VPHYSICS )
    self:SetUseType( SIMPLE_USE )
    
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetMass( 500 )
        phys:AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
        phys:AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
        phys:Wake()
    end

    self:SetMaxHealth( 200 )
    self:SetHealth( self:GetMaxHealth() )

    self:SetXDE_Type( 5 )
    self:SetXDE_TN( false )
    self:RefreshData()
    
    if WireLib and WireLib.CreateInputs then
        self.Outputs = WireLib.CreateSpecialOutputs(self, {"Manned","Heat"}, {"NORMAL","NORMAL"})
    end
end

function ENT:CheckCanUse( ply )
    if !IsValid( ply ) or !ply:Alive() or ply:GetPos():DistToSqr( self:GetPos() ) > 16384 then return false end
    local ang = self:LocalToWorldAngles( Angle( 0, self:GetXDE_Yaw(), 0 ) )
    local p0 = self:GetPos() +ang:Forward()*48
    local p1 = p0 +Vector( 48, 48, -64 )
    local p2 = p0 +Vector( -48, -48, 64 )
    if !ply:WorldSpaceCenter():WithinAABox( p1, p2 ) or ply == self:GetXDE_US() then return false end
    return true
end

function ENT:Use( act )
    if self.XDE_NextUse > CurTime() then return end

    if IsValid( self:GetXDE_US() ) then
        if self:GetXDE_US() == act then
            act:SetNWEntity( "XDE_Turret", Entity( 0 ) )
            if IsValid( self.XDE_Weapon ) and self.XDE_Weapon.Owner == act then
                act:SelectWeapon( self.XDE_Weapon )  
                self.XDE_Weapon = nil
            end
            self:SetXDE_US( nil )
            act:CrosshairEnable()
            self:EmitSound( "xdeshe.TurretOff" )
            self.XDE_NextUse = CurTime() +0.2
            self.XDE_Firing = 0
        end
    elseif !IsValid( act:GetNWEntity( "XDE_Turret" ) ) then
        if !IsValid( self:GetXDE_OW() ) then self:SetXDE_OW( act ) end

        if act:KeyDown( IN_SPEED ) or self:GetDestroyed() then
            if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
                act:PickupObject( self )
                xdeshe_DoGesture( act, ACT_HL2MP_GESTURE_RANGE_ATTACK_PHYSGUN )
                self:SetPhysicsAttacker( act, 600 )
            end
        elseif self:CheckCanUse( act ) then
            if self:GetXDE_LC() then return end

            self:SetXDE_US( act )
            self.XDE_Weapon = act:GetActiveWeapon()
            act:SetActiveWeapon( nil )
            act:SetNWEntity( "XDE_Turret", self )
            act:CrosshairDisable()
            self:EmitSound( "Func_Tank.BeginUse" )
            self.XDE_NextUse = CurTime() +0.2
        end
    end
end

function ENT:Think()
    if CLIENT then
        self:NextThink( CurTime() +0.1 )
        if self:GetDestroyed() or self:GetXDE_LC() then return true end
        if IsValid( self:GetXDE_US() ) then return end
        local ply = LocalPlayer()
        if !self:CheckCanUse( ply ) then return true end

        if !IsValid( self:GetXDE_US() ) then
            halo.Add( { self }, self:BeingLookedAtByLocalPlayer() and Color( 178, 178, 255 ) or Color( 76, 102, 255 ), 2, 1, 1 )
        else
            halo.Add( { self }, Color( 255, 76, 76 ), 1, 1, 1 )
        end
        return true
    else
        self:NextThink( CurTime() +0.01 )

        if self.XDE_Firing > CurTime() and !self:GetDestroyed() then
            if !self:GetFiring() then
                self:SetFiring( true )
                self.XDE_NextFire = CurTime() +0.1
            end
        elseif self:GetFiring() then
            self:SetFiring( false )
        end

        if self:GetDestroyed() then return true end

        if self:GetFiring() and self.XDE_NextFire <= CurTime() then
            self.XDE_NextFire = CurTime() +0.1
            local partP = self.XDE_PartDat[ 2 ]
            local pos = LocalToWorld( partP[ 2 ], partP[ 3 ], self:LocalToWorld( Vector( 0, 0, 1 ) ), self:GetAngles() )
            local ang = self:LocalToWorldAngles( Angle( self:GetXDE_Pit(), 180 +self:GetXDE_Yaw(), 0 ) )
            pos = pos +ang:Forward()*24

            local het = self:GetXDE_Heat()
            local user = self:GetXDE_US()
            local owner = self:GetXDE_OW()
            local attacker = IsValid( user ) and user or ( IsValid( owner ) and owner or self )

            if het > 10 then
                if math.random( 1, 8 ) == 1 then
                    local num = math.ceil( ( self:GetMaxHealth()/5 )*( ( het-10 )/10 ) )
                    local dmgSelf = DamageInfo()
                    dmgSelf:SetDamage( num )
                    dmgSelf:SetDamageType( bit.bor( DMG_BLAST, DMG_PREVENT_PHYSICS_FORCE ) )
                    dmgSelf:SetAttacker( attacker )
                    dmgSelf:SetInflictor( self )
                    dmgSelf:SetDamagePosition( self:GetPos() )
                    dmgSelf:SetDamageForce( Vector( 0, 0, 1 ) )
                    self:TakeDamageInfo( dmgSelf )
                    if het >= 20 and !self:IsOnFire() then
                        self:Ignite( math.random( 4, 8 ) )
                    end
                end
            end

            local dmg = DamageInfo()
            dmg:SetDamage( math.random( 15, 20 ) )
            dmg:SetDamageType( bit.bor( DMG_BLAST, DMG_SLOWBURN ) )
            dmg:SetAttacker( attacker )
            dmg:SetInflictor( self )
            dmg:SetDamagePosition( pos )

            self:SetXDE_Heat( math.min( 20, het +math.Rand( 0.15, 0.3 ) ) )

            for i=1, 1 do
                local fin = pos +ang:Forward()*256 +VectorRand():GetNormalized()*32
                local filt = { self, user }

                while #filt <= 8 do
                    local tr = util.TraceHull( {
                        start = pos,
                        endpos = fin,
                        filter = filt,
                        mins = Vector( -2, -2, -2 ),
                        maxs = Vector( 2, 2, 2 ),
                        mask = MASK_SHOT,
                    } )

                    if tr.HitWorld then
                        util.BlastDamageInfo( dmg, tr.HitPos, 64 )
                        break
                    elseif IsValid( tr.Entity ) then
                        local tar = tr.Entity
                        if tar:GetModel() and util.IsValidModel( tar:GetModel() ) then
                            if !tar:IsOnFire() then tar:Ignite( math.random( 4, 6 ) ) end
                            tar:DispatchTraceAttack( dmg, tr )
                            table.insert( filt, tar )
                            continue
                        else
                            util.BlastDamageInfo( dmg, tr.HitPos, 64 )
                            break
                        end
                    end

                    break
                end
            end

        elseif self.XDE_NextFire <= CurTime() then
            self:SetXDE_Heat( math.max( 0, self:GetXDE_Heat() -0.1 ) )
        end
        
        if WireLib then
            WireLib.TriggerOutput(self, "Heat", self:GetXDE_Heat()*10)
        end

        local act = self:GetXDE_US()

        if IsValid( act ) then
            if act:GetNWEntity( "XDE_Turret" ) != self or !act:Alive() or act:GetPos():DistToSqr( self:GetPos() ) > 16384 or IsValid( act:GetActiveWeapon() ) then
                act:SetNWEntity( "XDE_Turret", Entity( 0 ) )
                self:SetXDE_US( nil )
                self.XDE_NextUse = CurTime() +0.2

                if IsValid( self.XDE_Weapon ) and self.XDE_Weapon.Owner == act and !IsValid( act:GetActiveWeapon() ) then
                    act:SelectWeapon( self.XDE_Weapon )
                    self.XDE_Weapon = nil
                end
                act:CrosshairEnable()
                self:EmitSound( "xdeshe.TurretOff" )
                return true
            end

            local _, angT = WorldToLocal( Vector( 0, 0, 0 ), act:GetAimVector():Angle(), Vector( 0, 0, 0 ), self:GetAngles() )
            local angL = Angle( math.Clamp( angT.pitch, -30, 30 ), 180 +angT.yaw, 0 )

            if act:KeyDown( IN_ATTACK ) then
                self.XDE_Firing = CurTime() +0.1
            elseif act:KeyDown( IN_ATTACK2 ) then
                act:SetNWEntity( "XDE_Turret", Entity( 0 ) )
            end

            local pit, yaw = self:GetXDE_Pit(), self:GetXDE_Yaw()
            if pit != angL.pitch or yaw != angL.yaw then
                local angP = LerpAngle( 0.075, Angle( pit, 0, 0 ), Angle( angL.pitch, 0, 0 ) )
                local angY = LerpAngle( 0.1, Angle( 0, yaw, 0 ), Angle( 0, angL.yaw, 0 ) )
                self:SetXDE_Pit( angP.pitch )
                self:SetXDE_Yaw( angY.yaw )
            end
            
            if WireLib then
                WireLib.TriggerOutput(self, "Manned", 1)
            end
        else
            self.XDE_Firing = 0
            if WireLib then
                WireLib.TriggerOutput(self, "Manned", 0)
            end
        end

        return true
    end
end

function ENT:FireGun()
    if CLIENT then return end
end

function ENT:PhysicsCollide( dat, phy )
    if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
        self:EmitSound( dat.Speed >= 300 and "MetalVehicle.ImpactHard" or "MetalVehicle.ImpactSoft" )
    end
    if dat.Speed >= 300 then self:TakeDamage( math.floor( dat.Speed/10 ) ) end
end

function ENT:OnTakeDamage( dmg )
    if dmg:GetDamage() < 1 then return end
    self:TakePhysicsDamage( dmg )

    if self:GetDestroyed() then return end
    if self:Health() > 0 then
        local mi, ma = self:OBBMins(), self:OBBMaxs()
        for i=1, math.random( 2, 4 ) do
            timer.Simple( i == 1 and 0 or math.Rand( 0.05, 0.1 )*i, function()
                if !IsValid( self ) then return end
                local pp, _ = LocalToWorld( Vector( math.random( mi.x, ma.x ), math.random( mi.y, ma.y ), math.random( mi.z, ma.z/2 ) ), Angle( 0, 0, 0 ), self:WorldSpaceCenter(), self:GetAngles() )
                xdeshe_BroadEffect( "ElectricSpark", { Origin = pp, Normal = VectorRand(), Scale = 1, Magnitude = 1, Radius = 1 } )
            end )
        end

        if !dmg:IsDamageType( DMG_BURN ) and !dmg:IsDamageType( DMG_SLOWBURN ) then
            self:StopSound( "SolidMetal.Strain" )
            self:EmitSound( "SolidMetal.Strain" )
        end
    end

    self:SetHealth( math.max( 1, self:Health() -dmg:GetDamage() ) )
    if self:Health() <= 1 then
        self:SetHealth( 0 )
        self:SetDestroyed( true )
        self:EmitSound( "MetalVehicle.ImpactHard" )
        local mi, ma = self:OBBMins(), self:OBBMaxs()
        for i=1, 32 do
            timer.Simple( i == 1 and 0 or math.Rand( 0.025, 0.05 )*i, function()
                if !IsValid( self ) then return end
                local pp, _ = LocalToWorld( Vector( math.random( mi.x, ma.x )/2, math.random( mi.y, ma.y )/2, math.random( -ma.z/2, ma.z/2 ) ), Angle( 0, 0, 0 ), self:WorldSpaceCenter(), self:GetAngles() )
                xdeshe_BroadEffect( "ElectricSpark", { Origin = pp, Normal = VectorRand(), Scale = 1, Magnitude = 2, Radius = 1 } )
            end )
        end

        timer.Simple( 0, function()
            if !IsValid( self ) then return end
            local pos = self:WorldSpaceCenter()
            sound.Play( "Explo.ww2bomb", pos )
            self:Ignite( math.random( 6, 12 ) )

            local force = ents.Create( "env_physexplosion" )
            force:SetPos( self:WorldSpaceCenter() )
            force:SetKeyValue( "SpawnFlags", 1 +2 )
            force:SetKeyValue( "magnitude", 100 )
            force:SetKeyValue( "radius", 256 )
            force:Spawn()
            force:Fire( "Explode" )
            SafeRemoveEntityDelayed( force, 0.1 )

            xdeshe_BroadEffect( "HelicopterMegaBomb", { Origin = pos } )

            local dmg = DamageInfo()
            dmg:SetDamage( 100 )
            dmg:SetAttacker( IsValid( self:GetXDE_OW() ) and self:GetXDE_OW() or self )
            dmg:SetInflictor( self )
            dmg:SetDamageType( bit.bor( DMG_BLAST, DMG_AIRBOAT ) )
            util.BlastDamageInfo( dmg, self:WorldSpaceCenter(), 256 )
            util.ScreenShake( self:WorldSpaceCenter(), 5, 5, 1, 256 )

            for i=1, math.random( 6, 12 ) do
                local pp, _ = LocalToWorld( Vector( math.random( mi.x, ma.x )/2, math.random( mi.y, ma.y )/2, math.random( -ma.z/2, ma.z/2 ) ), Angle( 0, 0, 0 ), self:WorldSpaceCenter(), self:GetAngles() )

                local deb = ents.Create( game.SinglePlayer() and "prop_physics" or "prop_physics_multiplayer" )
                deb:SetPos( pp )
                deb:SetModel( "models/gibs/metal_gib"..math.random( 1, 5 )..".mdl" )
                deb:SetAngles( VectorRand():GetNormalized():Angle() )
                deb:Spawn()
                if IsValid( deb:GetPhysicsObject() ) then
                    deb:GetPhysicsObject():SetMass( 100 )
                end
                deb:SetMaterial( "models/props_pipes/GutterMetal01a" )
                deb:SetCollisionGroup( COLLISION_GROUP_DEBRIS )
                self:DeleteOnRemove( deb )
                SafeRemoveEntityDelayed( deb, math.Rand( 6, 10 ) )
            end
        end )
    end
end

function ENT:OnRemove()
    if SERVER then
        if self.XDE_SmokeSnd then
            self.XDE_SmokeSnd:Stop()
            self.XDE_SmokeSnd = nil
        end
    else
        if IsValid( self.XDE_CLSound ) then
            self.XDE_CLSound:Stop()
            self.XDE_CLSound = nil
        end
        if IsValid( self.XDE_CLParticle ) then
            self.XDE_CLParticle:StopEmission( false, true )
            self.XDE_CLParticle = nil
        end
        for k, v in pairs( self.XDE_PartEnt ) do
            if IsValid( v ) then v:Remove() end
        end
    end
end

if SERVER then return end

ENT.XDE_CLPit = nil
ENT.XDE_CLYaw = nil
ENT.XDE_DoHUD = false
ENT.XDE_CLFiring = false
ENT.XDE_CLParticle = nil

function ENT:SetupParts()
    local finished = true
    local main = self
    for k, v in ipairs( self.XDE_PartDat ) do
        local ent = self.XDE_PartEnt[ k ]
        if !IsValid( ent ) then
            if finished then finished = false end
            local mdl = ClientsideModel( v[ 1 ] )
            if not IsValid( mdl ) then return false end
            self.XDE_PartEnt[ k ] = mdl

            local pos, ang = LocalToWorld( v[ 2 ], v[ 3 ], self:GetPos(), self:GetAngles() )
            mdl:ManipulateBoneScale( 0, v[ 4 ] )
            mdl:SetPos( pos )
            mdl:SetAngles( ang )
            if v[ 5 ] then mdl:SetMaterial( v[ 5 ] ) end

            local par = isnumber( v[ 6 ] ) and self.XDE_PartEnt[ v[ 6 ] ] or self
            par = IsValid( par ) and par or self
            mdl:SetParent( par )

            if v[ 7 ] then mdl:SetColor( v[ 7 ] ) end

            function mdl:RenderOverride()
                if !IsValid( self ) or !IsValid( main ) or main:GetDestroyed() then return end
                self:DrawModel()
            end
        end
    end
    return finished
end

function ENT:GetPart( id )
    return self.XDE_PartEnt[ id ] or nil
end

function ENT:SetupHUD()
    local hcls, hname = "HUDPaint", "xdeshe_JunkFlamer_HUD"
    hook.Add( hcls, hname, function()
        local ply = LocalPlayer()
        if !IsValid( ply ) or !ply:Alive() then
            hook.Remove( hcls, hname ) return
        end

        local ent = ply:GetNWEntity( "XDE_Turret" )
        if !IsValid( ent ) then return end
        if !ent.GetPart or ent:GetXDE_US() != ply then
            hook.Remove( hcls, hname ) return
        end

        local partE = ent:GetPart( 3 )
        if IsValid( partE ) then
            local pos = util.TraceHull( {
                start = partE:GetPos(),
                endpos = partE:GetPos() +partE:GetForward()*192,
                filter = self,
                mins = Vector( -2, -2, -2 ),
                maxs = Vector( 2, 2, 2 ),
                mask = MASK_SHOT,
            } ).HitPos

            local col = ent:GetFiring() and Color( 255, 255, 0 ) or Color( 255, 255, 255 )
            local het = math.Clamp( ent:GetXDE_Heat()/10, 0, 1 )
            if het >= 1 then col = Color( 255, 0, 0 ) end

            cam.Start2D()
                local pos2 = pos:ToScreen()
                surface.SetMaterial( xdeshe_OnceMat( "sprites/hud/v_crosshair1" ) )
                surface.SetDrawColor( col )
                surface.DrawTexturedRectRotated( pos2.x, pos2.y, 32, 32, 0 )

                if het > 0 then
                    surface.SetDrawColor( Color( 32, 32, 32 ) )
                    surface.DrawRect( pos2.x -16, pos2.y +20, 32, 4 )
                    surface.SetDrawColor( col )
                    surface.DrawRect( pos2.x -16 +1, pos2.y +20 +1, 30*het, 2 )
                end
            cam.End2D()
        end
    end )
end

function ENT:Draw()
    self:DrawModel()
    
    if self:GetDestroyed() then
        if IsValid( self.XDE_CLParticle ) then
            self.XDE_CLParticle:StopEmission( false, false )
            self.XDE_CLParticle = nil
        end
        if self.XDE_CLSound then
            self.XDE_CLSound:Stop()
            self.XDE_CLSound = nil
            self:EmitSound( "^weapons/flame_stop.wav", 75, math.random( 95, 100 ), 0.8, CHAN_WEAPON )
        end
        return
    end
    if !self:SetupParts() then return end

    if self:GetXDE_US() == LocalPlayer() and !self.XDE_DoHUD then
        self.XDE_DoHUD = true
        self:SetupHUD()
    elseif !IsValid( self:GetXDE_US() ) and self.XDE_DoHUD then
        self.XDE_DoHUD = false
    end

    local partL = self:GetPart( 4 )
    if IsValid( partL ) then
        if self:GetXDE_Alarm() > CurTime() then
            partL:SetSkin( 1 )

            local dlight = DynamicLight( partL:EntIndex() )
            if dlight then
                dlight.pos = partL:GetPos()
                dlight.r = 255
                dlight.g = 0
                dlight.b = 0
                dlight.brightness = 1
                dlight.decay = 1000
                dlight.size = 512
                dlight.dietime = CurTime() +1
            end
        else
            partL:SetSkin( 0 )
        end
    end

    if self.XDE_CLPit == nil then self.XDE_CLPit = self:GetXDE_Pit() end
    if self.XDE_CLYaw == nil then self.XDE_CLYaw = self:GetXDE_Yaw() end

    self.XDE_CLPit = Lerp( 1, self.XDE_CLPit, self:GetXDE_Pit() )
    self.XDE_CLYaw = Lerp( 1, self.XDE_CLYaw, self:GetXDE_Yaw() )

    local partY = self:GetPart( 1 )
    local partP = self:GetPart( 2 )
    local partE = self:GetPart( 3 )
    if !IsValid( partY ) or !IsValid( partP ) or !IsValid( partE ) then return end

    partY:SetAngles( self:LocalToWorldAngles( Angle( 0, self.XDE_CLYaw, 90 ) ) )
    partP:SetAngles( partY:LocalToWorldAngles( Angle( 0, self.XDE_CLPit, -90 ) ) )

    if self:GetFiring() != self.XDE_CLFiring then
        self.XDE_CLFiring = self:GetFiring()

        if self.XDE_CLFiring then
            if !IsValid( self.XDE_CLParticle ) then
                self.XDE_CLParticle = CreateParticleSystem( partE, "asw_flamethrower", PATTACH_ABSORIGIN_FOLLOW, 0, Vector() )
            end
            self.XDE_CLParticle:StartEmission( true )

            if !self.XDE_CLSound then
                self.XDE_CLSound = CreateSound( self, Sound( "weapons/flame_loop.wav" ) )
                self.XDE_CLSound:Play()
                self.XDE_CLSound:ChangePitch( 100, 0 )
            end

        else
            if IsValid( self.XDE_CLParticle ) then
                self.XDE_CLParticle:StopEmission( false, false )
                self.XDE_CLParticle = nil
            end
            if self.XDE_CLSound then
                self.XDE_CLSound:Stop()
                self.XDE_CLSound = nil
                self:EmitSound( "^weapons/flame_stop.wav", 75, math.random( 95, 100 ), 0.8, CHAN_WEAPON )
            end
        end
        
    end

    if self.XDE_CLSound and ( !self.XDE_CLPitch or self.XDE_CLPitch <= CurTime() ) then
        self.XDE_CLPitch = CurTime() +0.1
        local het = math.Clamp( ( self:GetXDE_Heat() )/20, 0, 1 )
        self.XDE_CLSound:ChangePitch( 100 +het*20, 0.1 )
    end

    if self.XDE_CLFiring then
        local pos = util.TraceHull( {
            start = partE:GetPos(),
            endpos = partE:GetPos() +partE:GetForward()*192,
            filter = self,
            mins = Vector( -8, -8, -8 ),
            maxs = Vector( 8, 8, 8 ),
            mask = MASK_SHOT,
        } ).HitPos

        local dlight = DynamicLight( self:EntIndex() )
        if dlight then
            dlight.pos = pos
            dlight.r = 255
            dlight.g = math.random( 162, 255 )
            dlight.b = 0
            dlight.brightness = 2
            dlight.decay = 1000
            dlight.size = 512
            dlight.dietime = CurTime() +1
        end
    end
end
