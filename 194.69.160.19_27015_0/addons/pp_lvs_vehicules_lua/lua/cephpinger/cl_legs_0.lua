-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/cl_legs.lua
local P = CEPHPINGER
local NOROT = Angle( 0, 0, 0 )

local STEP = {}
local SERVO = { "cephpinger/servo_up_01.wav", "cephpinger/servo_up_02.wav", "cephpinger/servo_down_01.wav", "cephpinger/servo_down_02.wav" }

-- Certaines versions du pack ne fournissent que les servos du Pinger.
-- Choisir une seule famille de pas, au montage et non à chaque contact.
local function refreshSteps()
	table.Empty(STEP)
	for i = 1, 4 do
		local path = "cephpinger/step_0" .. i .. ".wav"
		if file.Exists("sound/" .. path, "GAME") then STEP[#STEP + 1] = path end
	end
	if #STEP > 0 then return end
	for i = 1, 5 do
		local path = "crysis3/scorcher/step_0" .. i .. ".wav"
		if file.Exists("sound/" .. path, "GAME") then STEP[#STEP + 1] = "^" .. path end
	end
	if #STEP > 0 then return end
	for i = 1, 8 do STEP[i] = "npc/dog/dog_footstep_run" .. i .. ".wav" end
end

refreshSteps()
hook.Add("GameContentChanged", "PP.LVS.PingerSteps", refreshSteps)

local SPINE_PIVOT = P.Bones[ P.BoneId.Spine1 ].pos
local BACK_PIVOT = P.Bones[ P.BoneId.Back_Bone ].pos
local SPINE_SHARE = 0.35

local SpineRel, BackRel = {}, {}

do
	local Id = P.BoneId.Spine1

	SpineRel[ Id ] = { WorldToLocal( P.Bones[ Id ].pos, P.Bones[ Id ].ang, SPINE_PIVOT, NOROT ) }

	for _, Name in ipairs( { "Back_Bone", "Motor_Bone", "Ping_Mechanism" } ) do
		local b = P.BoneId[ Name ]

		BackRel[ b ] = { WorldToLocal( P.Bones[ b ].pos, P.Bones[ b ].ang, BACK_PIVOT, NOROT ) }
	end
end

local GUN_L = P.BoneId.L_Gun02
local GUN_R = P.BoneId.R_Gun02
local MOTOR = P.BoneId.Motor_Bone
local PING = P.BoneId.Ping_Mechanism

local function Ease( t )
	return t * t * ( 3 - 2 * t )
end

local function InReach( Leg, J0, Spot, Up )
	local Ankle = Spot + Up * Leg.height
	local Max = Leg.Reach * 0.92

	if Ankle:Distance( J0 ) <= Max then return Spot end

	local Under = J0 - Up * ( J0 - Spot ):Dot( Up )
	local Out = Spot - Under
	local Height = ( J0 - Ankle ):Dot( Up )
	local Flat = math.sqrt( math.max( Max * Max - Height * Height, 1 ) )

	return Under + Out:GetNormalized() * math.min( Out:Length(), Flat )
end

local function FootPos( F )
	if not F.t then return F.pos, F.n, 0 end

	local t = math.Clamp( F.t, 0, 1 )
	local e = Ease( t )
	local N = LerpVector( e, F.fromn or F.n, F.ton ):GetNormalized()

	return LerpVector( e, F.from, F.to ) + N * math.sin( t * math.pi ) * F.lift, N, math.sin( t * math.pi )
end

function ENT:PG_Airborne( Pos, Up )
	local tr = util.TraceLine( {
		start = Pos,
		endpos = Pos - Up * ( self.StandHeight + ( self._pgAir and 40 or 90 ) ),
		filter = self:PG_TraceFilter(),
		mask = MASK_SOLID,
	} )

	return not tr.Hit
end

local WALL_MINS, WALL_MAXS = Vector( -7, -7, -7 ), Vector( 7, 7, 7 )

function ENT:PG_WallSafe( Leg, J0, Up, Ground, N, Hit )
	local Ankle = Ground + N * Leg.height
	local tr = util.TraceHull( {
		start = J0,
		endpos = Ankle,
		mins = WALL_MINS,
		maxs = WALL_MAXS,
		filter = self:PG_TraceFilter(),
		mask = MASK_SOLID,
	} )

	if not tr.Hit or tr.StartSolid or tr.HitNormal:Dot( Up ) > 0.6 then return Ground, N, Hit end

	local Back = tr.HitPos + tr.HitNormal * 12

	return self:PG_Probe( Back - Up * ( Back - Ground ):Dot( Up ), Up )
end

local SURFACE = {
	[ MAT_METAL ] = { "player/footsteps/metal", 4 },
	[ MAT_GRATE ] = { "player/footsteps/metal", 4 },
	[ MAT_VENT ] = { "player/footsteps/metal", 4 },
	[ MAT_DIRT ] = { "player/footsteps/dirt", 4, print = true },
	[ MAT_GRASS ] = { "player/footsteps/grass", 4, print = true },
	[ MAT_FOLIAGE ] = { "player/footsteps/grass", 4, print = true },
	[ MAT_SAND ] = { "player/footsteps/sand", 4, print = true },
	[ MAT_SNOW ] = { "player/footsteps/sand", 4, print = true },
	[ MAT_SLOSH ] = { "player/footsteps/mud", 4, print = true },
	[ MAT_WOOD ] = { "player/footsteps/wood", 4 },
	[ MAT_TILE ] = { "player/footsteps/tile", 4 },
	[ MAT_CONCRETE ] = { "player/footsteps/concrete", 4 },
	[ MAT_GLASS ] = { "physics/glass/glass_sheet_step", 4 },
}

function ENT:PG_FootSurface( Pos, N )
	local Water = util.TraceLine( { start = Pos + N * 60, endpos = Pos - N * 4, mask = MASK_WATER } )

	if Water.Hit and not Water.StartSolid then return "water", Water.HitPos end

	local tr = util.TraceLine( { start = Pos + N * 12, endpos = Pos - N * 16, filter = self:PG_TraceFilter(), mask = MASK_SOLID } )

	return tr.Hit and tr.MatType or MAT_CONCRETE, tr.HitPos, tr.HitWorld
end

function ENT:PG_Footstep( F, Leg, Speed )
	local Pos = F.pos
	local N = F.n or Vector( 0, 0, 1 )
	local Scale = math.Clamp( 0.5 + Speed / 500, 0.5, 1.6 )

	local path = STEP[math.random(#STEP)]
	local pitch = math.random(92, 104)
	local volume = math.Clamp(.55 + Speed / 900, .55, 1)
	if not PPLVSAudio.CabinPlay or not PPLVSAudio.CabinPlay(self, path, pitch, volume) then
		PPLVSAudio.Play(path, Pos + N * 16, 94, pitch, volume)
	end

	local Mat, At, World = self:PG_FootSurface( Pos, N )

	if Mat == "water" then
		PPLVSAudio.Play( "player/footsteps/wade"..math.random( 1, 8 )..".wav", At, 78, math.random( 60, 75 ), 0.9 )
		PPLVSAudio.Play( "player/footsteps/slosh"..math.random( 1, 4 )..".wav", At, 74, math.random( 55, 65 ), 0.7 )

		local fx = EffectData()
		fx:SetOrigin( At )
		fx:SetScale( 7 * Scale + 3 )
		fx:SetFlags( 0 )
		util.Effect( "watersplash", fx )
	else
		local Def = SURFACE[ Mat ]

		if Def then
			PPLVSAudio.Play( Def[ 1 ]..math.random( 1, Def[ 2 ] )..".wav", Pos, 76, math.random( 55, 70 ), 0.8 )
		end

		local fx = EffectData()
		fx:SetOrigin( Pos )
		fx:SetNormal( N )
		fx:SetScale( Scale )
		fx:SetFlags( Mat )
		util.Effect( "cephpinger_step", fx )

		if Def and Def.print and World and Speed > 40 and ( not P.cvPrints or P.cvPrints:GetBool() ) and ( not F.lastPrint or F.lastPrint:DistToSqr( Pos ) > 45 * 45 ) then
			F.lastPrint = Pos
			util.Decal( "CephPrint", Pos + N * 10, Pos - N * 20, self:PG_TraceFilter() )
		end
	end

	local B = self._pgBody

	if B then
		local Hit = 0.6 + math.min( Speed / 640, 1 ) * 0.8

		B.vz = B.vz - 45 * Hit
		B.vp = B.vp + ( Leg.F.x > 0 and 22 or -26 ) * Hit
		B.vr = B.vr - Leg.side * 24 * Hit
	end

	local ply = LocalPlayer()

	if not IsValid( ply ) or ( P.cvShake and not P.cvShake:GetBool() ) then return end

	local Dist = ply:EyePos():Distance( Pos )

	if Dist < 1100 then
		local f = ( 1 - Dist / 1100 ) ^ 2

		util.ScreenShake( ply:EyePos(), 3 * f, 14, 0.25, 50 )
	end
end

function ENT:PG_GaitThink()
	local FT = math.min( FrameTime(), 0.05 )
	local Up = self:GetUp()
	local Pos = self:GetPos()
	local Feet = self._pgFeet

	local Reset = not Feet or Pos:DistToSqr( self._pgLastPos or Vector( 0, 0, 0 ) ) > 400 * 400

	if Reset or not self._pgVel then
		self._pgVel = Vector( 0, 0, 0 )
	elseif FT > 0 then
		self._pgVel = LerpVector( math.min( FT * 10, 1 ), self._pgVel, ( Pos - self._pgLastPos ) / FT )
	end

	self._pgLastPos = Pos

	local Vel = self._pgVel - Up * self._pgVel:Dot( Up )

	local Yaw = self:GetAngles().y
	local YawRate = self._pgLastYaw and math.NormalizeAngle( Yaw - self._pgLastYaw ) / math.max( FT, 0.001 ) or 0

	self._pgLastYaw = Yaw
	self._pgYawRate = Lerp( math.min( FT * 8, 1 ), self._pgYawRate or 0, YawRate )

	if Reset then
		Feet = {}
		self._pgFeet = Feet
	end

	if not Reset and self:PG_Airborne( Pos, Up ) then
		self._pgAir = true
		self._pgMoving = false

		for i, Leg in ipairs( P.Legs ) do
			local F = Feet[ i ]

			if F then
				if not F.lpos then F.lpos = self:WorldToLocal( ( FootPos( F ) ) ) end

				local Dangle = Leg.F + ( Leg.J0 - Leg.F ) * 0.25 + Vector( 0, 0, 20 )

				F.lpos = LerpVector( math.min( FT * 5, 1 ), F.lpos, Dangle )
				F.t = nil
				F.pos = self:LocalToWorld( F.lpos )
				F.n = Up
				F.hit = false
			end
		end

		return
	end

	local Landed = self._pgAir

	self._pgAir = false

	local Omega = Up * math.rad( self._pgYawRate )
	local HomePos, HomeVel = {}, {}
	local Fastest = 0

	for i, Leg in ipairs( P.Legs ) do
		HomePos[ i ] = self:LocalToWorld( Leg.F )
		HomeVel[ i ] = Vel + Omega:Cross( HomePos[ i ] - Pos )
		Fastest = math.max( Fastest, HomeVel[ i ]:Length() )
	end

	local WantRun = Reset and 0 or math.Clamp( Vel:Length() / self.SprintSpeed, 0, 1 )

	self._pgRun = math.Approach( self._pgRun or 0, WantRun, FT * 1.5 )

	local Run = self._pgRun
	local Stride = 60 + 110 * Run

	for i, Leg in ipairs( P.Legs ) do
		local Shift = math.Clamp( Leg.J0.x - Leg.F.x, -45, 45 ) * Run

		HomePos[ i ] = self:LocalToWorld( Vector( Leg.F.x + Shift, Leg.F.y, Leg.F.z ) )
	end
	local Moving = Fastest > ( self._pgMoving and 8 or 18 )

	self._pgMoving = Moving

	local Cycle = math.Clamp( 2 * Stride / math.max( Fastest, 1 ), 0.3, 1.1 )
	local Duty = Lerp( Run, 0.36, 0.52 )
	local StepTime = Cycle * Duty
	local Lift = math.Clamp( 16 + Fastest * 0.06, 16, 55 )
	local Planted = Cycle - StepTime

	local Old = self._pgCycle or 0
	local New = Old

	if Moving then
		New = ( Old + FT / Cycle ) % 1
		self._pgCycle = New
	end

	local function Crossed( Phase )
		if not Moving then return false end

		if Old <= New then return Old < Phase and New >= Phase end

		return Old < Phase or New >= Phase
	end

	local function Target( i, Remaining )
		local Leg = P.Legs[ i ]
		local Spot = HomePos[ i ] + HomeVel[ i ] * ( Remaining + Planted * 0.5 )
		local J0 = self:LocalToWorld( Leg.J0 )

		return self:PG_WallSafe( Leg, J0, Up, self:PG_Probe( InReach( Leg, J0, Spot, Up ), Up ) )
	end

	local function StartStep( F, i, Dur, Offset )
		local To, N, Hit

		if Offset then
			local Leg = P.Legs[ i ]

			To, N, Hit = self:PG_WallSafe( Leg, self:LocalToWorld( Leg.J0 ), Up, self:PG_Probe( HomePos[ i ] + Offset, Up ) )
		else
			To, N, Hit = Target( i, Dur )
		end

		F.fixed = Offset ~= nil
		F.from, F.to, F.ton, F.tohit = F.pos, To, N, Hit
		F.fromn = F.n
		F.t = 0
		F.dur = Dur
		F.lift = Lift

		if Fastest < 260 and math.random() < 0.5 then
			PPLVSAudio.Play( SERVO[ math.random( #SERVO ) ], self:LocalToWorld( P.Legs[ i ].J0 ), 62, math.random( 95, 110 ), 0.25 )
		end
	end

	for i, Leg in ipairs( P.Legs ) do
		local F = Feet[ i ]

		if Reset or not F then
			local Pnt, N, Hit = self:PG_WallSafe( Leg, self:LocalToWorld( Leg.J0 ), Up, self:PG_Probe( HomePos[ i ], Up ) )

			Feet[ i ] = { pos = Pnt, n = N, hit = Hit }
		elseif F.lpos then
			F.lpos = nil

			if Landed then StartStep( F, i, 0.16 + ( i - 1 ) * 0.04 ) end
		elseif F.t then
			F.t = F.t + FT / F.dur

			if F.t < 0.7 and not F.fixed then
				local To, N, Hit = Target( i, math.max( 1 - F.t, 0 ) * F.dur )
				local k = math.min( FT * 6, 1 )

				F.to = LerpVector( k, F.to, To )
				F.ton = LerpVector( k, F.ton, N ):GetNormalized()
				F.tohit = Hit
			end

			if F.t >= 1 then
				F.t = nil
				F.pos = F.to
				F.n = F.ton
				F.hit = F.tohit

				if F.hit then self:PG_Footstep( F, Leg, Fastest ) end
			end
		else
			if not F.home or RealTime() >= ( F.nextProbe or 0 ) then
				F.nextProbe = RealTime() + 0.1
				F.home = self:PG_Probe( HomePos[ i ], Up )
			end

			local Drift = F.pos:Distance( F.home )
			local Ankle = F.pos + F.n * Leg.height
			local Over = Ankle:Distance( self:LocalToWorld( Leg.J0 ) ) > Leg.Reach * 0.97
			local Behind = Moving and Drift > Stride * 1.3

			if Crossed( Leg.phase ) or Over or Behind or ( Moving and not F.hit ) then
				StartStep( F, i, StepTime )
			elseif not Moving and Drift > 12 and ( self._pgIdleLeg or 1 ) == i and CurTime() >= ( F.holdUntil or 0 ) then
				StartStep( F, i, 0.28 )
			end
		end
	end

	if not Moving then
		local Busy = false

		for _, F in pairs( Feet ) do
			if F.t then Busy = true end
		end

		if not Busy then
			self._pgIdleLeg = ( self._pgIdleLeg or 1 ) % #P.Legs + 1

			local T = CurTime()

			self._pgShuffleT = self._pgShuffleT or T + math.Rand( 3, 7 )

			if T >= self._pgShuffleT and self:GetEngineActive() and not self:PG_Dead() then
				self._pgShuffleT = T + math.Rand( 4, 9 )

				local i = math.random( #P.Legs )
				local F = Feet[ i ]

				if F and F.hit then
					local a = math.Rand( 0, math.pi * 2 )

					StartStep( F, i, 0.4, Vector( math.cos( a ), math.sin( a ), 0 ) * math.Rand( 10, 22 ) )
					F.holdUntil = T + math.Rand( 3, 7 )
				end
			end
		end
	else
		self._pgShuffleT = nil
	end
end


local function SetBone( ent, Id, Pos, Ang )
	local M = Matrix()

	M:SetTranslation( Pos )
	M:SetAngles( Ang )

	ent:SetBoneMatrix( Id, M )
end

function ENT:PG_SmoothHead()
	local FT = FrameTime()
	local k = math.min( FT * 12, 1 )

	self._pgHeadYaw = self._pgHeadYaw and self._pgHeadYaw + math.NormalizeAngle( self:GetHeadYaw() - self._pgHeadYaw ) * k or self:GetHeadYaw()
	self._pgHeadPitch = self._pgHeadPitch and Lerp( k, self._pgHeadPitch, self:GetHeadPitch() ) or self:GetHeadPitch()
end

local function Spring( B, Key, VKey, Target, K, C, FT )
	B[ VKey ] = B[ VKey ] + ( ( Target - B[ Key ] ) * K - B[ VKey ] * C ) * FT
	B[ Key ] = B[ Key ] + B[ VKey ] * FT
end

function ENT:PG_BodyThink()
	local FT = math.min( FrameTime(), 0.05 )

	if FT <= 0 then return end

	local B = self._pgBody

	if not B then
		B = { p = 0, r = 0, y = 0, z = 0, vp = 0, vr = 0, vy = 0, vz = 0, ax = 0, ay = 0 }
		self._pgBody = B
	end

	local Ang = self:GetAngles()
	local Vel = self._pgVel or Vector( 0, 0, 0 )
	local VX, VY = Vel:Dot( Ang:Forward() ), Vel:Dot( Ang:Right() ) * -1

	local k = math.min( FT * 6, 1 )

	B.ax = Lerp( k, B.ax, ( VX - ( B.lx or VX ) ) / FT )
	B.ay = Lerp( k, B.ay, ( VY - ( B.ly or VY ) ) / FT )
	B.lx, B.ly = VX, VY

	local Run = self._pgRun or 0
	local Cycle = ( self._pgCycle or 0 ) * math.pi * 2
	local Active = self:GetEngineActive() and not self:PG_Dead()
	local T = CurTime()
	local YawRate = self._pgYawRate or 0
	local Air = self._pgAir and 1 or 0

	local Breathe = Active and math.sin( T * 1.7 ) or 0

	local TP = math.Clamp( -B.ax * 0.011, -12, 12 ) + math.sin( Cycle * 3 ) * 2.2 * Run + Breathe * 0.9 - Air * 6
	local TR = math.Clamp( B.ay * 0.011, -12, 12 ) + math.sin( Cycle ) * 4 * Run + math.Clamp( YawRate * 0.05, -9, 9 )
	local TY = math.Clamp( ( self._pgHeadYaw or 0 ) * 0.2, -11, 11 ) - math.Clamp( YawRate * 0.04, -8, 8 )
	local TZ = -math.abs( math.sin( Cycle * 1.5 ) ) * ( 2 + 7 * Run ) + Breathe * 1.4 + Air * 4

	if not Active then
		TP = TP + 4
		TZ = TZ - 6
	end

	local Ping = self:PG_PingCharge()

	TZ = TZ - 12 * Ping
	TP = TP + 4 * Ping

	local Roar = self:PG_RoarK()

	TP = TP - 9 * Roar
	TZ = TZ + 4 * Roar

	if Roar > 0.3 and math.random() < FT * 20 then
		B.vp = B.vp + math.Rand( -30, 30 ) * Roar
		B.vr = B.vr + math.Rand( -35, 35 ) * Roar
		B.vz = B.vz + math.Rand( -40, 40 ) * Roar
	end

	self._pgMaskOpen = Lerp( math.min( FT * 7, 1 ), self._pgMaskOpen or 0, Roar )

	local Idle = Active and Run < 0.05 and Ping <= 0 and Roar <= 0

	self._pgScanNext = self._pgScanNext or T + math.Rand( 8, 20 )

	if not self._pgScanT and Idle and T >= self._pgScanNext then
		self._pgScanT = T
		self._pgScanNext = T + math.Rand( 15, 35 )

		PPLVSAudio.Play( SERVO[ math.random( 1, 2 ) ], self:PG_BonePingCenter(), 70, math.random( 85, 95 ), 0.5 )
	end

	local Lift, Glow = 0, 0

	if self._pgScanT then
		local s = T - self._pgScanT

		if s > 3.4 or not Active then
			self._pgScanT = nil

			PPLVSAudio.Play( SERVO[ math.random( 3, 4 ) ], self:PG_BonePingCenter(), 70, math.random( 85, 95 ), 0.5 )
		else
			Lift = math.Clamp( s / 0.5, 0, 1 ) * math.Clamp( ( 3.4 - s ) / 0.5, 0, 1 )
			Glow = math.max( 0, 1 - math.abs( s - 1.7 ) / 0.5 )
		end
	end

	B.scanGlow = Glow

	local Fired = self:GetPingFired()

	if Fired ~= ( B.fired or Fired ) and Fired > 0 then
		B.vz = B.vz + 260
		B.vp = B.vp - 60
	end

	B.fired = Fired

	if self:PG_Dead() and math.random() < FT * 12 then
		B.vp = B.vp + math.Rand( -90, 90 )
		B.vr = B.vr + math.Rand( -110, 110 )
		B.vy = B.vy + math.Rand( -60, 60 )
		B.vz = B.vz + math.Rand( -120, 60 )
	end

	Spring( B, "p", "vp", TP, 70, 7, FT )
	Spring( B, "r", "vr", TR, 70, 7, FT )
	Spring( B, "y", "vy", TY, 40, 9, FT )
	Spring( B, "z", "vz", TZ, 90, 8, FT )

	B.p = math.Clamp( B.p, -18, 18 )
	B.r = math.Clamp( B.r, -18, 18 )
	B.z = math.Clamp( B.z, -16, 12 )

	B.motor = Active and Angle( math.Rand( -0.35, 0.35 ), math.Rand( -0.35, 0.35 ), math.Rand( -0.35, 0.35 ) ) or Angle( 0, 0, 0 )
	B.ping = ( Active and ( math.sin( T * 1.7 - 0.6 ) * 1.6 ) or 0 ) + 7 * Ping ^ 2 + math.Rand( -1, 1 ) * Ping + 4 * Roar + 6 * Lift
end

function ENT:PG_BuildBones()
	local Pos, Ang = self:GetPos(), self:GetAngles()
	local Up = Ang:Up()
	local B = self._pgBody

	local SAng = B and Angle( B.p * SPINE_SHARE, B.y * SPINE_SHARE, B.r * SPINE_SHARE ) or Angle( 0, 0, 0 )
	local CAng = B and Angle( B.p * ( 1 - SPINE_SHARE ), B.y * ( 1 - SPINE_SHARE ), B.r * ( 1 - SPINE_SHARE ) ) or Angle( 0, 0, 0 )
	local SPos = SPINE_PIVOT + Vector( 0, 0, B and B.z or 0 )

	for Id, Bone in pairs( P.Bones ) do
		if not P.LegBones[ Id ] and not P.HeadBones[ Id ] and not SpineRel[ Id ] and not BackRel[ Id ] then
			SetBone( self, Id, LocalToWorld( Bone.pos, Bone.ang, Pos, Ang ) )
		end
	end

	for Id, R in pairs( SpineRel ) do
		local SP, SA = LocalToWorld( R[ 1 ], R[ 2 ], SPos, SAng )

		SetBone( self, Id, LocalToWorld( SP, SA, Pos, Ang ) )
	end

	local BPivot = LocalToWorld( BACK_PIVOT - SPINE_PIVOT, NOROT, SPos, SAng )
	local _, BAng = LocalToWorld( Vector( 0, 0, 0 ), CAng, BPivot, SAng )

	for Id, R in pairs( BackRel ) do
		local LPos, LAng = R[ 1 ], R[ 2 ]

		if Id == PING and B then
			LPos = LPos + Vector( 0, 0, B.ping )
		end

		local BP, BA = LocalToWorld( LPos, LAng, BPivot, BAng )

		if Id == MOTOR and B then
			_, BA = LocalToWorld( Vector( 0, 0, 0 ), B.motor, BP, BA )
		end

		SetBone( self, Id, LocalToWorld( BP, BA, Pos, Ang ) )
	end

	local HPivot = LocalToWorld( P.HeadPivot - SPINE_PIVOT, NOROT, SPos, SAng )
	local _, HLocal = LocalToWorld( Vector( 0, 0, 0 ), Angle( self._pgHeadPitch or 0, self._pgHeadYaw or 0, 0 ), HPivot, SAng )
	local HPos, HAng = LocalToWorld( HPivot, HLocal, Pos, Ang )

	local Kick = { [ GUN_L ] = self:PG_Recoil( self:GetShotL() ), [ GUN_R ] = self:PG_Recoil( self:GetShotR() ) }

	local Open = self._pgMaskOpen or 0

	for Id, R in pairs( P.HeadRel ) do
		local RPos, RAng = R[ 1 ], R[ 2 ]

		if P.MaskBones[ Id ] then
			RPos, RAng = P.MaskPose( Id, Open )
		elseif Kick[ Id ] and Kick[ Id ] > 0 then
			RPos = RPos - Vector( 9 * Kick[ Id ], 0, 0 )
		end

		SetBone( self, Id, LocalToWorld( RPos, RAng, HPos, HAng ) )
	end

	local Feet = self._pgFeet

	for i, Leg in ipairs( P.Legs ) do
		local J0 = LocalToWorld( Leg.J0, NOROT, Pos, Ang )
		local Ground, N, Swing

		if Feet and Feet[ i ] then
			Ground, N, Swing = FootPos( Feet[ i ] )
		else
			Ground, N, Swing = LocalToWorld( Leg.F, NOROT, Pos, Ang ), Up, 0
		end

		N = LerpVector( Swing * 0.6, N, Up ):GetNormalized()

		P.LegPose( Leg, Pos, Ang, Ground, N, Swing, function( b, BPos, BAng )
			SetBone( self, b, BPos, BAng )
		end )
	end
end

