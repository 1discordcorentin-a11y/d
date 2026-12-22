-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ceph_pinger/cl_init.lua
include( "shared.lua" )
include( "cephpinger/cl_legs.lua" )
include( "cephpinger/cl_hud.lua" )
include( "cephpinger/cl_crysishud.lua" )
include( "cephpinger/cl_damagefx.lua" )
include( "cephpinger/cl_vision.lua" )

ENT.ThirdPersonCentre = Vector( 0, 0, 70 )

function ENT:OnSpawn()
	if self:PG_InitPhysics() then
		local Phys = self:GetPhysicsObject()

		if IsValid( Phys ) then Phys:EnableMotion( false ) end
	end

	self:SetRenderBounds( Vector( -320, -320, -200 ), Vector( 320, 320, 180 ) )

	self:AddCallback( "BuildBonePositions", function( ent )
		ent:PG_BuildBones()
	end )
end

function ENT:GetCrosshairFilterEnts()
	return self:PG_TraceFilter()
end

local function WallTrace( Start, End )
	local Off = 4

	local tr = util.TraceHull( {
		start = Start,
		endpos = End,
		filter = function( e )
			local c = e:GetClass()

			return not c:StartWith( "prop_" ) and not e:IsVehicle() and not c:StartWith( "gmod_" ) and not c:StartWith( "lvs_" )
				and not e:IsPlayer() and not e.LVS
		end,
		mins = Vector( -Off, -Off, -Off ),
		maxs = Vector( Off, Off, Off ),
	} )

	return tr.HitPos
end

function ENT:LVSCalcView( ply, pos, angles, fov, pod )
	local Origin

	if IsValid( pod ) and pod:GetThirdPersonMode() then
		local Centre = self:LocalToWorld( self.ThirdPersonCentre )
		local Radius = 380 * ( 1 + ( pod:GetCameraDistance() or 0 ) * 0.5 )

		Origin = WallTrace( Centre, Centre - angles:Forward() * Radius + angles:Up() * Radius * ( 0.15 + ( pod:GetCameraHeight() or 0 ) ) )
	else
		local HPos, HAng = self:PG_HeadFrame( self._pgHeadYaw, self._pgHeadPitch )

		Origin = LocalToWorld( self.ViewDriver, Angle( 0, 0, 0 ), HPos, HAng )
	end

	return {
		origin = Origin,
		angles = angles,
		fov = fov,
		drawviewer = false,
	}
end

function ENT:PG_SoundThink()
	local On = self:GetEngineActive() and not self:PG_Dead()
	local Snd = self._pgIdle

	if not On then
		if Snd then
			Snd:FadeOut( 0.6 )
			self._pgIdle = nil
		end

		return
	end

	if not Snd then
		Snd = CreateSound( self, "cephpinger/idle_loop.wav" )
		Snd:SetSoundLevel( 78 )
		Snd:PlayEx( 0, 90 )
		self._pgIdle = Snd
	end

	local Run = self._pgRun or 0

	Snd:ChangeVolume( ( 0.55 + 0.35 * Run ) * ( PPLVSAudio and PPLVSAudio.Volume() or 1 ), 0.2 )
	Snd:ChangePitch( 92 + 22 * Run + ( self:GetSprinting() and 6 or 0 ), 0.2 )
end

function ENT:OnRemoved()
	if self._pgIdle then
		self._pgIdle:Stop()
		self._pgIdle = nil
	end

	self:PG_DamageStop()

	if self._pgDmgEm and self._pgDmgEm:IsValid() then
		self._pgDmgEm:Finish()
		self._pgDmgEm = nil
	end
end

function ENT:OnFrame()
	self:PG_SoundThink()
	self:PG_SmoothHead()
	self:PG_GaitThink()
	self:PG_BodyThink()
	self:PG_DamageFX()

	local Phys = self:GetPhysicsObject()

	if IsValid( Phys ) then
		Phys:SetPos( self:GetPos() )
		Phys:SetAngles( self:GetAngles() )
	end
end

