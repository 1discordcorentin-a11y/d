-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cod_iw_c12_un/shared.lua
ENT.Base = "lvs_walker_atte_hoverscript"

ENT.PrintName = "Marcheur C12"
ENT.Author = "DarkLord20172002"
ENT.Information = "Drone bipède lourd"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPServiceServos = true
ENT.PPLVSLiveries = true


ENT.Spawnable		= true
ENT.AdminSpawnable	= false

ENT.MDL = "models/cod_iw/c12/c12.mdl"
ENT.GibModels = {
	"models/cod_iw/c12_gibs/robot_c12_gunhead.mdl",
	"models/cod_iw/c12_gibs/robot_c12_torso.mdl",
	"models/cod_iw/c12_gibs/robot_c12_prop_rail_l.mdl",
	"models/cod_iw/c12_gibs/robot_c12_prop_rail_l.mdl",
}

ENT.AITEAM = 2

ENT.MaxHealth = 8950
ENT.DSArmorIgnoreForce = 1150
ENT.PPInfantryFacing = {front = 0.76, rear = 1.41}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.085

ENT.ForceLinearMultiplier = 1

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.HoverHeight = 104
ENT.HoverTraceLength = 400
ENT.HoverHullRadius = 15

ENT.MaxLandingUpVelocity = 1500
ENT.MaxLandingSideVelocity = 2500

ENT.TurretTurnRate = 100

ENT.WARDEN_PICKUPABLE = true
ENT.WARDEN_DROP_IN_AIR = true
ENT.WARDEN_PICKUP_POS = Vector(0,0,0)
ENT.WARDEN_PICKUP_Angle = Angle(0,0,0)

ENT.CanMoveOn = {
	["func_door"] = true,
	["func_movelinear"] = true,
	["prop_physics"] = true,
}

ENT.lvsShowInSpawner = true

function ENT:OnSetupDataTables()
	self:AddDT( "Float", "Move" )
	self:AddDT( "Bool", "IsMoving" )
	self:AddDT( "Bool", "IsCarried" )
	self:AddDT( "Bool", "IsRagdoll" )
	self:AddDT( "Vector", "AIAimVector" )
	self:AddDT( "Float", "TurretPitch" )
	self:AddDT( "Float", "TurretYaw" )

	if SERVER then
		self:NetworkVarNotify( "IsCarried", self.OnIsCarried )
	end
end

function ENT:GetEyeTrace()
	local startpos = self:GetPos()

	local pod = self:GetDriverSeat()

	if IsValid( pod ) then
		startpos = pod:LocalToWorld( Vector(0,0,33) )
	end

	local trace = util.TraceLine( {
		start = startpos,
		endpos = (startpos + self:GetAimVector() * 50000),
		filter = self:GetCrosshairFilterEnts()
	} )

	return trace
end

function ENT:GetAimVector()
	if self:GetAI() then
		return self:GetAIAimVector()
	end

	local Driver = self:GetDriver()

	if IsValid( Driver ) then
		return Driver:GetAimVector()
	else
		return self:GetForward()
	end
end

function ENT:GetContraption()
	return {self}
end

