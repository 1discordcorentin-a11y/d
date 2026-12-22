-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ceph_pinger/shared.lua
ENT.Base = "lvs_walker_atte_hoverscript"
ENT.Type = "anim"

ENT.PrintName = "Pinger ceph"
ENT.Author = "Der1k"
ENT.Information = "Marcheur ceph à trois pattes"
ENT.Category = "[LVS] Légion"
ENT.VehicleCategory = "Légion"
ENT.PPLVSVehicle = true

ENT.Spawnable = true
ENT.AdminSpawnable = false

ENT.MDL = "models/crysis2/pinger.mdl"

ENT.AITEAM = 3

ENT.MaxHealth = 7700
ENT.DSArmorIgnoreForce = 900
ENT.PPInfantryFacing = {front = 0.84, rear = 1.32}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.095
ENT.MaxShield = 2310
ENT.ShieldRechargeDelay = 9
ENT.ShieldRechargeRate = 4
ENT.PhysMass = 4000

include( "cephpinger/sh_settings.lua" )
include( "cephpinger/sh_rig.lua" )
include( "cephpinger/sh_legs.lua" )
include( "cephpinger/sh_weapons.lua" )
include( "cephpinger/sh_surface.lua" )

local P = CEPHPINGER

ENT.StandHeight = P.REST_HEIGHT
ENT.SitHeight = P.REST_HEIGHT - 70

ENT.WalkSpeed = 330
ENT.SprintSpeed = 640
ENT.BackSpeed = 230
ENT.StrafeSpeed = 280
ENT.Accel = 900
ENT.TurnRate = 170
ENT.TurnZone = 45
ENT.TurnZoneMove = 15
ENT.TurnAccel = 420

ENT.HeightSpring = 9
ENT.AlignSpring = 7
ENT.MaxTilt = 32
ENT.LeanForward = 7
ENT.LeanSide = 9
ENT.BodyBob = 5

ENT.DodgeSpeed = 950
ENT.DodgeTime = 0.32
ENT.DodgeCooldown = 1.5
ENT.DodgeTap = 0.28

ENT.HeadYawLimit = 55
ENT.HeadPitchMin = -40
ENT.HeadPitchMax = 30
ENT.HeadTurnRate = 160

ENT.SeatDriver = { pos = Vector( 10, 0, 10 ), ang = Angle( 0, -90, 0 ) }
ENT.ViewDriver = Vector( 62, 0, 26 )

function ENT:OnSetupDataTables()
	self:AddDT( "Float", "HeadYaw" )
	self:AddDT( "Float", "HeadPitch" )
	self:AddDT( "Bool", "Sprinting" )
	self:AddDT( "Float", "DodgeT" )
	self:AddDT( "Float", "ShotL" )
	self:AddDT( "Float", "ShotR" )
	self:AddDT( "Float", "ChargeT" )
	self:AddDT( "Float", "PingT" )
	self:AddDT( "Float", "PingFired" )
	self:AddDT( "Float", "RoarT" )
	self:AddDT( "Float", "HeavyT" )
end

local SPEEDS = { WalkSpeed = 330, SprintSpeed = 640, BackSpeed = 230, StrafeSpeed = 280 }

function ENT:PG_ApplySettings()
	if not P.Get then return end

	self.MaxHealth = math.floor(P.Get("health"))
	self.MaxShield = math.floor(self.MaxHealth * 0.3)

	local Mul = P.Get( "speed_mul" )

	for Key, Base in pairs( SPEEDS ) do self[ Key ] = Base * Mul end
end

function ENT:SetupDataTables()
	self:PG_ApplySettings()
	self:CreateBaseDT()
end

function ENT:PG_InitPhysics()
	if not self:PhysicsInitMultiConvex( P.Hulls ) then return false end

	self:SetSolid( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:EnableCustomCollisions( true )
	self:SetCollisionBounds( P.HullMins, P.HullMaxs )

	return true
end

function ENT:PG_Dead()
	if self.IsDestroyed then return self:IsDestroyed() end

	return self:GetHP() <= 0
end

function ENT:PG_HeadFrame( Yaw, Pitch )
	return LocalToWorld( P.HeadPivot, Angle( Pitch or self:GetHeadPitch(), Yaw or self:GetHeadYaw(), 0 ), self:GetPos(), self:GetAngles() )
end

function ENT:PG_Muzzle( Right )
	local Pos, Ang = self:PG_HeadFrame()
	local Rel = Right and P.MuzzleR or P.MuzzleL

	return LocalToWorld( Rel - P.HeadPivot, Angle( 0, 0, 0 ), Pos, Ang ), Ang:Forward()
end

