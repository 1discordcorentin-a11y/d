-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/entities/pfx_base.lua
--          CAT -> PPE: [Fire, Smoke, Weather, Tech, Nature, Cosmic, Other]
--          ENT -> PFX:[~]
AddCSLuaFile()
ENT.Author       = "The man who can even beat E1M1 on Nightmare on Nokia 3310 Java port and this person really thinks that nothing is easier than to beat E1M1 on Nighmare on Nokia 3310 Java port but he just hasn't tried to run Crysis on the calculator yet."
ENT.Type         = "anim"
ENT.Base         = "base_anim"
ENT.PrintName    = "Base"
ENT.Category     = "Particle Effects"
ENT.Spawnable    = false
ENT.AdminOnly    = false
ENT.pfxname      = "[*]pfx_test"

ENT.RenderRadius = 192

function ENT:Initialize()
    self:SetNoDraw(true)
    self:SetSkin(1)
    self:DrawShadow(false)
    self:SetMoveType(MOVETYPE_VPHYSICS)

    local r = self.RenderRadius
    self:SetRenderBounds(Vector(-r, -r, -r), Vector(r, r, r))

    self.Offset = 0
end

function ENT:AttachParticle( )
    ParticleEffectAttach(self.pfxname, 1, self, 1)
end

local idle_acts = { ACT_HL2MP_IDLE, ACT_IDLE }

function ENT:ApplyIdlePose( )
    for _, act in ipairs( idle_acts ) do
        local seq = self:SelectWeightedSequence( act )
        if seq and seq >= 0 then
            self:ResetSequence( seq )
            self:SetCycle( 0 )
            self:SetPlaybackRate( 0 )

            return
        end
    end
end

local CurTime = CurTime
local IsValid = IsValid
local Vector = Vector
local Angle = Angle

local ENTITY = FindMetaTable( "Entity" )
local GetPos = ENTITY.GetPos
local SetPos = ENTITY.SetPos

local cos = math.cos
local sin = math.sin

local offset_up = vector_up * 40

function ENT:UpdateBoneParent(parent)
    if not self.BoneName or self.StaticOffset == nil or self.AnimOffset ~= nil then
        if self.followBoneParent then
            self:FollowBone(NULL)
            self:SetParent(parent)
            self.followBoneParent = nil
        end
        return false
    end

    local model = parent:GetModel()
    local bone = parent:LookupBone(self.BoneName)
    if bone == nil then
        if self.followBoneParent then
            self:FollowBone(NULL)
            self:SetParent(parent)
            self.followBoneParent = nil
        end
        return false
    end

    if self.followBoneParent ~= parent or self.followBoneModel ~= model
        or self.followBoneID ~= bone then
        self:SetMoveType(MOVETYPE_NONE)
        self:FollowBone(parent, bone)
        if CLIENT then self:SetPredictable(true) end
        self.followBoneParent = parent
        self.followBoneModel = model
        self.followBoneID = bone
    end
    self:SetLocalPos(self.StaticOffset)
    self:SetLocalAngles(angle_zero)
    return true
end

function ENT:Think( )
    local parent = self:GetParent( )
    if !IsValid( parent ) then
        if SERVER then
            self:Remove( )
        end
        return
    end
    if parent:IsPlayer() then
        if self.ShouldStop then
            if not self.wasStopped then
                self:StopParticles()
                self.wasStopped = true
            end
        else
            local invisible = parent:GetNoDraw()
            
            if self.wasStopped or self.invisibleOwner ~= invisible then
                self:StopParticles()
                
                if not invisible then
                    self:AttachParticle()
                end
                
                self.invisibleOwner = invisible
                self.wasStopped = false
            end
        end
    end

    if self.FollowModel and parent:IsPlayer( ) then
        local model = parent:GetModel( )
        if model and model ~= self:GetModel( ) then
            self:SetModel( model )
            self:SetNoDraw( true )
            self:ApplyIdlePose( )
            self:StopParticles( )
            self:AttachParticle( )
        end

        self:SetupBones( )
    end

    if self.Upright then
        local ang = parent:GetAngles( )
        if self.uprightPitch ~= ang.p or self.uprightRoll ~= ang.r then
            self.uprightPitch = ang.p
            self.uprightRoll = ang.r

            self:SetLocalAngles( parent:WorldToLocalAngles( Angle( 0, ang.y, 0 ) ) )
        end
    end

    if self:UpdateBoneParent(parent) then return end

    local pos = GetPos( parent ) + offset_up

    if self.BoneName and parent:LookupBone(self.BoneName) then
        local boneID = parent:LookupBone(self.BoneName)
        local matrix = parent:GetBoneMatrix(boneID)
        if matrix then
            pos = matrix:GetTranslation()
        end
    end

    if self.AnimOffset ~= nil then
        local curTime = CurTime( )
        local x = cos( curTime + self.AnimOffset ) * 30
        local y = sin( curTime + self.AnimOffset ) * 30

        SetPos( self, pos + Vector( x, y ) )
    elseif self.StaticOffset ~= nil then
        SetPos( self, pos + self.StaticOffset )
    end
end

function ENT:SetAnimOffset( offset )
    self.AnimOffset = math.rad( offset )
end

function ENT:SetStaticOffset( offset )
    self.StaticOffset = offset
end

function ENT:AttachToBone( boneName )
    self.BoneName = boneName
end

