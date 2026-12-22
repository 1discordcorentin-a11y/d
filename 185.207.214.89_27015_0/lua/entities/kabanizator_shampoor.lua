-- oink.industries
-- lua source: lua/entities/kabanizator_shampoor.lua
AddCSLuaFile()

game.AddParticles( "particles/fire_01.pcf" )
PrecacheParticleSystem( "burning_gib_01" )

ENT.PrintName = "Shampoor"
ENT.Spawnable = true 
ENT.Type = "anim"

ENT.PhysgunDisabled            = true
ENT.DisableDuplicator         = true
ENT.DoNotDuplicate             = true

local fireSound = Sound( "ambient/fire/fire_small1.wav" )
local shaslickLoopSound = Sound( "shaslik_loop.wav" )
local shashlikTime = 20
function ENT:Initialize()
    self:SetModel( "models/shampoor/shampoor.mdl" )
    self:SetModelScale( 65, 0.0001 )
    
    self:SetMaterial( "phoenix_storms/dome" )

    local mins, maxs = Vector( -0.5, -0.5, 0 ), Vector( 0.5, 0.5, 0.5 )
    self:PhysicsInitBox( mins, maxs )

    if SERVER then
        self:SetUseType( SIMPLE_USE )

        self:EmitSound( fireSound, 60, 100, 100, 1.0 )
        self:EmitSound( shaslickLoopSound, 70, 100, 100, 0.2 )

        local phys = self:GetPhysicsObject()
        if IsValid( phys ) then
            phys:AddGameFlag(FVPHYSICS_NO_IMPACT_DMG)
            phys:AddGameFlag(FVPHYSICS_NO_PLAYER_PICKUP)
        end

        timer.Simple( shashlikTime, function()
            if IsValid( self ) then self:Remove() end
        end)
    end
end

function ENT:Think()
    local ply = self:GetOwner()

    if !IsValid( ply ) or !ply:IsPlayer() then
        if SERVER then self:Remove() end
        return
    end

    if SERVER and !ply:Alive() then
        self:Remove()
        return
    end

    if !IsValid( ply.m_Kabanizator_Shampoor ) then
        ply.m_Kabanizator_Shampoor = self
    end

    if !self.OriginPos and !self.OriginAngles then
        self.OriginPos = self:GetPos()
        self.OriginAngles = self:GetAngles()

        timer.Simple( 0, function()
            ParticleEffectAttach( "burning_gib_01", 1, self, 0 )
        end)
    end

    self:SetPos( self.OriginPos )
    self:SetAngles( self.OriginAngles )
end

local eatCooldown = 300
function ENT:Use( activator, entity )
    local ply = self:GetOwner()
    if !IsValid( ply ) or !IsValid( activator ) or !activator:IsPlayer() then return end
    if ply == activator then return end

    local nextEat = activator.m_Kabanizator_NextEat or 0
    if nextEat > CurTime() then
        local left = math.ceil( nextEat - CurTime() )
        local nice = left >= 60 and ( math.floor( left / 60 ) .. " мин " .. ( left % 60 ) .. " сек" ) or ( left .. " сек" )
        activator:ChatPrint( "Есть шашлык можно раз в 5 минут, подождите ещё " .. nice )
        return
    end
    activator.m_Kabanizator_NextEat = CurTime() + eatCooldown

    local health, maxHealth = ply:Health(), ply:GetMaxHealth()
    local healthToReceive = math.Clamp( maxHealth * 0.20, 0, maxHealth * 0.20 )

    ply:TakeDamage( healthToReceive )

    activator:EmitSound( "npc/barnacle/barnacle_crunch" .. math.random( 2, 3 ) .. ".wav", 80, math.Rand( 90, 110 ), 1.0 )
    activator:SetHealth( math.Clamp( activator:Health() + healthToReceive, 0, math.huge ) )
end

function ENT:Draw()
    self:DrawModel()

    local owner = self:GetOwner()

    if !IsValid( owner ) then return end

    if !IsValid( self.PigModel ) then
        self.PigModel = ClientsideModel( "models/tsbb/animals/Pig.mdl" )
        self.PigModel:ManipulateBoneAngles( 5, Angle( 0, 0, -50 )  )
        self.PigModel:SetNoDraw( true )
    else
        local pig = self.PigModel
        pig:SetPos( self:GetPos() + Vector( 0, 0, 42 ) )
        pig:SetAngles( self:GetAngles() )

        pig:ManipulateBoneAngles( 0, Angle( pig:GetAngles().x, pig:GetAngles().y + CurTime() * 15, pig:GetAngles().z )  )

        local healthMultiplier = math.Clamp( owner:Health() / owner:GetMaxHealth(), 0.2, 1 )
        local normal = pig:GetForward() -- Everything "behind" this normal will be clipped
        local position = normal:Dot( ( pig:WorldSpaceCenter() + pig:GetForward() * ( 50 ) + pig:GetForward() * -100 * healthMultiplier ) ) -- self:GetPos() is the origin of the clipping plane

        render.EnableClipping( true )
            render.PushCustomClipPlane( normal, position )
            pig:DrawModel()
            render.PopCustomClipPlane()
        render.EnableClipping( false )
    end

    if !IsValid( self.FirePlace ) then
        self.FirePlace = ClientsideModel( "models/fireplace.mdl" )
    else
        local pig = self.FirePlace
        pig:SetPos( self:GetPos() + Vector( 0, 0, 0 ) )
        pig:SetAngles( self:GetAngles() ) 
    end
end

function ENT:OnRemove()
    if CLIENT then
        if IsValid( self.PigModel ) then
            self.PigModel:Remove()
            self.PigModel = nil
        end
        if IsValid( self.FirePlace ) then
            self.FirePlace:Remove()
            self.FirePlace = nil
        end
    else
        self:StopSound( fireSound )
        self:StopSound( shaslickLoopSound )

        local ply = self:GetOwner()
        if IsValid( ply ) and ply:IsPlayer() then
            ply.m_Kabanizator_Shampoor = nil
            ply:SetNoDraw( false )
            ply:SetLaggedMovementValue( 1 )
        end
    end
end

hook.Add( "CalcView", "Kabanizator.Shampoor.View", function( ply, origin, angles, fov )
    if !IsValid( ply.m_Kabanizator_Shampoor ) then return end
    
	local view = {
		origin = ply.m_Kabanizator_Shampoor:WorldSpaceCenter() - ( angles:Forward() * 100 ),
		angles = angles,
		fov = fov,
		drawviewer = true
	}

	return view
end)




