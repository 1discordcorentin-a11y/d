-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr1_scout/shared.lua

ENT.Base = "lvs_dlc_vtol_base"

ENT.PrintName = "Éclaireur ceph"
ENT.Author = "DarkLord20172002"
ENT.Information = "Éclaireur ceph"
ENT.Category = "[LVS] Légion"
ENT.VehicleCategory = "Légion"
ENT.PPLVSVehicle = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/scout/scout.mdl"

ENT.AITEAM = 2

ENT.MaxVelocity = 1800
ENT.MaxThrust = 1800

ENT.MaxPitch = 60

ENT.ThrustVtol = 70
ENT.ThrustRateVtol = 1

ENT.ThrottleRateUp = 0.9
ENT.ThrottleRateDown = 0.9

ENT.TurnRatePitch = 0.9
ENT.TurnRateYaw = 0.9
ENT.TurnRateRoll = 0.9

ENT.ForceLinearMultiplier = 1

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.DSArmorIgnoreForce = 180
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.23
ENT.BodyArmor = 17 * 100 - ENT.DSArmorIgnoreForce

ENT.MaxHealth = 3100
ENT.MaxShield = 1100
ENT.ShieldRechargeDelay = 4.5
ENT.ShieldRechargeRate = 3.2

ENT.AutomaticFrameAdvance = true

ENT.FlyByAdvance = 1
ENT.FlyBySound = "LVS.CEPH_SCOUT_FLYBY"
ENT.DeathSound = "LVS.CEPH_SCOUT_DEATH"

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "LightsEnabled" )
end

function ENT:TurretInRange()
	local ID = self:LookupAttachment( "moac_muzzle" )

	local Muzzle = self:GetAttachment( ID )

	if not Muzzle then return true end

	local Dir1 = Muzzle.Ang:Forward()
	local Dir2 = self:GetAimVector() 

	return self:AngleBetweenNormal( Dir1, Dir2 ) < 25
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = -1
	weapon.Delay = 0.09
	weapon.HeatRateUp = 0.24
	weapon.HeatRateDown = 0.4
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.Attack = function( ent )
		if not ent:TurretInRange() then
			if IsValid( ent.TurretSND ) then
				ent.TurretSND:Stop()
			end

			return true
		end
		local ID = ent:LookupAttachment( "moac_muzzle" )
		local Muzzle = ent:GetAttachment( ID )
		if not Muzzle then return end
		
		local Pos = Muzzle.Pos
		local Dir = (ent:GetEyeTrace().HitPos - Pos):GetNormalized()

		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= Dir
		bullet.Spread 	= Vector(0.01,0.01,0.01)
		bullet.TracerName = "lvs_tracer_gauss_small"
		bullet.EnableBallistics = false
		bullet.Force	= 4700
		bullet.Force1km	= 3050
		bullet.HullSize 	= 1
		bullet.Damage	= 49
		bullet.Velocity = 20000
		bullet.SplashDamage = 10
		bullet.SplashDamageRadius = 55
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle_gauss_small", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( ent.TurretSND ) then return end
		ent.TurretSND:Play()
	end
	weapon.FinishAttack = function( ent )
		if not ent:TurretInRange() then
			return true
		end
		ent.TurretSNDLast:PlayOnce()
					
		if not IsValid( ent.TurretSND ) then return end
		ent.TurretSND:Stop()
		
		if not IsValid( ent.TurretSND ) then return end
		if not ent.TurretSND:GetActive() then return end
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		--local SelectWeapon = ent:GetSelectedWeapon() ~= 1
		--if SelectWeapon then return end

		if not base:GetAI() and not IsValid( base:GetDriver() ) then return end

		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y
		EyeAngles:Normalize()
	
		local Yaw = math.Clamp( EyeAngles.y,-60,60)
		local Pitch = math.Clamp( EyeAngles.p,-10,65)
	
		base.sm_pp_yaw = self.sm_pp_yaw and math.ApproachAngle( self.sm_pp_yaw, Yaw, 160 * FrameTime() ) or 0
		base.sm_pp_pitch = self.sm_pp_pitch and math.ApproachAngle( self.sm_pp_pitch, Pitch, 160 * FrameTime() ) or 0
	
		base:SetPoseParameter("turret_yaw", self.sm_pp_yaw)
		base:SetPoseParameter("turret_pitch", self.sm_pp_pitch - 30)
	end
	weapon.HudPaint = function( ent, X, Y, ply )	
		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen()

		local Col =  ent:TurretInRange() and Color(255,255,255,255) or Color(255,0,0,255)

		ent:PaintCrosshairCenter( Pos2D, Col )
		ent:LVSPaintHitMarker( Pos2D )
	end
	self:AddWeapon( weapon )
	
	local light = {}
	light.Icon = Material("lvs/weapons/light.png")
	light.UseableByAI = false
	light.Ammo = -1
	light.Delay = 0
	light.HeatRateUp = 0
	light.HeatRateDown = 1
	light.StartAttack = function( ent )
		if not ent.SetLightsEnabled then return end

		if ent:GetAI() then return end

		ent:SetLightsEnabled( not ent:GetLightsEnabled() )
		ent:EmitSound( "items/flashlight1.wav", 75, 105 )
	end
	self:AddWeapon( light )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/horn.png")
	weapon.Ammo = -1
	weapon.Delay = 1
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent ) end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:PlayOnce()
	end
	weapon.OnSelect = function( ent )
	end
	weapon.OnDeselect = function( ent )
	end
	self:AddWeapon( weapon )
	self:AddGunnerTurret()
end

function ENT:AddGunnerTurret()
end

ENT.EngineSounds = {
	{
		sound = "crysis/scout/scout_idle_close_loop.wav",
		--sound_int = "crysis/vtol/us_amb_vtol_cockpit.wav",
		Pitch = 80,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 40,
		FadeIn = 0,
		FadeOut = 1,
		FadeSpeed = 1.5,
		UseDoppler = true,
	},
	{
		sound = "^crysis/scout/scout_idle_distant_loop.wav",
		--sound_int = "crysis/vtol/us_amb_vtol_back.wav",
		Pitch = 80,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 40,
		FadeIn = 0.35,
		FadeOut = 1,
		FadeSpeed = 1.5,
		UseDoppler = true,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 150,
	},
}

function ENT:GetAimVector()
    -- Исправление координат только для ИИ.
    if self:GetAI() then
        local aim = self:GetAIAimVector()

        if aim:LengthSqr() < 0.000001 then
            return self:GetForward()
        end

        return self:LocalToWorldAngles(aim:Angle()):Forward()
    end

    -- Для игрока сохраняем штатное поведение базы LVS:
    -- режим мыши, свободный обзор и поворот сиденья.
    local base = baseclass.Get("lvs_base_starfighter")

    return base.GetAimVector(self)
end

