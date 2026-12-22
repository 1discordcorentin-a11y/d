-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/sh_legs.lua
local P = CEPHPINGER
local NOROT = Angle( 0, 0, 0 )

local PHASE = { L = 0, R = 1 / 3, B = 2 / 3 }

function P.Basis( Dir, Side )
	local F = Dir:GetNormalized()
	local Sd = Side - F * F:Dot( Side )

	if Sd:LengthSqr() < 1e-6 then Sd = -F:Angle():Right() end

	Sd:Normalize()

	return F:AngleEx( F:Cross( Sd ) )
end

P.LegBones = {}
P.HeadBones = {}

for _, Leg in ipairs( P.Legs ) do
	local D = ( Leg.J2 - Leg.J0 ):GetNormalized()

	Leg.Side = D:Cross( Leg.Pole ):GetNormalized()
	Leg.phase = PHASE[ Leg.name ] or Leg.phase
	Leg.Reach = Leg.L1 + Leg.L2 - 1
	Leg.Out = Vector( Leg.F.x, Leg.F.y, 0 ):GetNormalized()
	Leg.Rel = {}
	Leg.FootBones = { Leg.foot }

	for _, b in ipairs( Leg.toes ) do Leg.FootBones[ #Leg.FootBones + 1 ] = b end

	local TF = P.Basis( Leg.J1 - Leg.J0, Leg.Side )
	local SF = P.Basis( Leg.J2 - Leg.J1, Leg.Side )

	local function Rel( b, Origin, Frame )
		local Pos, Ang = WorldToLocal( P.Bones[ b ].pos, P.Bones[ b ].ang, Origin, Frame )

		Leg.Rel[ b ] = { Pos, Ang }
		P.LegBones[ b ] = true
	end

	for _, b in ipairs( Leg.thigh ) do Rel( b, Leg.J0, TF ) end
	for _, b in ipairs( Leg.shin ) do Rel( b, Leg.J1, SF ) end
	for _, b in ipairs( Leg.FootBones ) do Rel( b, Leg.J2, NOROT ) end
end

do
	local Mins, Maxs = Vector( P.HullMins ), Vector( P.HullMaxs )

	for _, Leg in ipairs( P.Legs ) do
		local Pts = { Leg.J0, Leg.J1, Leg.J1 + ( Leg.J2 - Leg.J1 ) * 0.4 }

		for _, b in ipairs( Leg.thigh ) do Pts[ #Pts + 1 ] = P.Bones[ b ].pos end

		local Lo, Hi = Vector( Pts[ 1 ] ), Vector( Pts[ 1 ] )

		for _, Pt in ipairs( Pts ) do
			Lo = Vector( math.min( Lo.x, Pt.x ), math.min( Lo.y, Pt.y ), math.min( Lo.z, Pt.z ) )
			Hi = Vector( math.max( Hi.x, Pt.x ), math.max( Hi.y, Pt.y ), math.max( Hi.z, Pt.z ) )
		end

		Lo = Lo - Vector( 10, 10, 10 )
		Hi = Hi + Vector( 10, 10, 10 )
		Lo.z = math.max( Lo.z, -90 )

		local Box = {}

		for _, x in ipairs( { Lo.x, Hi.x } ) do
			for _, y in ipairs( { Lo.y, Hi.y } ) do
				for _, z in ipairs( { Lo.z, Hi.z } ) do Box[ #Box + 1 ] = Vector( x, y, z ) end
			end
		end

		P.Hulls[ #P.Hulls + 1 ] = Box

		Mins = Vector( math.min( Mins.x, Lo.x ), math.min( Mins.y, Lo.y ), math.min( Mins.z, Lo.z ) )
		Maxs = Vector( math.max( Maxs.x, Hi.x ), math.max( Maxs.y, Hi.y ), math.max( Maxs.z, Hi.z ) )
	end

	P.HullMins, P.HullMaxs = Mins, Maxs
end

P.HeadRel = {}

for _, Name in ipairs( { "Head", "L_Gun01", "L_Gun02", "R_Gun01", "R_Gun02" } ) do
	local b = P.BoneId[ Name ]

	if b then
		local Pos, Ang = WorldToLocal( P.Bones[ b ].pos, P.Bones[ b ].ang, P.HeadPivot, NOROT )

		P.HeadRel[ b ] = { Pos, Ang }
		P.HeadBones[ b ] = true
	end
end

P.MaskBones = {
	[ P.BoneId.L_Gun01 ] = { pos = Vector( -11.9646, 19.9697, 12.3386 ), ang = Angle( 0.0001, 126.3246, -0.0001 ), side = 1 },
	[ P.BoneId.R_Gun01 ] = { pos = Vector( -11.9646, 19.9697, -12.3385 ), ang = Angle( 4.8614, 126.3246, 179.9998 ), side = -1 },
}

do
	local Head = P.HeadRel[ P.BoneId.Head ]

	for b, X in pairs( P.MaskBones ) do
		local MPos, MAng = LocalToWorld( X.pos, X.ang, Head[ 1 ], Head[ 2 ] )

		P.HeadRel[ b ] = { MPos, MAng }
		X.hinge = Vector( 35.7, 15 * X.side, -18 )
	end
end

function P.MaskPose( b, Open )
	local X = P.MaskBones[ b ]
	local R = P.HeadRel[ b ]

	if not X or Open <= 0 then return R[ 1 ], R[ 2 ] end

	local Rot = Angle( 0, 9 * Open * X.side, 0 )
	local Rel = R[ 1 ] - X.hinge

	Rel:Rotate( Rot )

	local _, A = LocalToWorld( Vector( 0, 0, 0 ), R[ 2 ], Vector( 0, 0, 0 ), Rot )

	return X.hinge + Rel + Vector( -1.5, 14 * X.side, 0 ) * Open, A
end

function P.SolveLeg( Leg, J0, Target, Pole )
	local D = Target - J0
	local Dist = D:Length()
	local Dir = Dist > 0.01 and D / Dist or -Pole

	Dist = math.Clamp( Dist, math.abs( Leg.L1 - Leg.L2 ) + 2, Leg.Reach )

	local CosA = ( Leg.L1 * Leg.L1 + Dist * Dist - Leg.L2 * Leg.L2 ) / ( 2 * Leg.L1 * Dist )
	local A = math.acos( math.Clamp( CosA, -1, 1 ) )

	local Bend = Pole - Dir * Dir:Dot( Pole )

	if Bend:LengthSqr() < 1e-6 then Bend = Dir:Angle():Up() end

	Bend:Normalize()

	local Knee = J0 + ( Dir * math.cos( A ) + Bend * math.sin( A ) ) * Leg.L1
	local Ankle = J0 + Dir * Dist

	return Knee, Ankle, Dir:Cross( Bend ):GetNormalized()
end

function P.FootAngle( Fwd, N )
	local F = Fwd - N * Fwd:Dot( N )

	if F:LengthSqr() < 1e-4 then F = N:Angle():Up() end

	F:Normalize()

	return F:AngleEx( N )
end

function P.LegPose( Leg, Pos, Ang, Ground, N, Swing, Out )
	local J0 = LocalToWorld( Leg.J0, NOROT, Pos, Ang )
	local Pole = LocalToWorld( Leg.Pole, NOROT, Vector( 0, 0, 0 ), Ang )
	local Knee, Ankle, Side = P.SolveLeg( Leg, J0, Ground + N * Leg.height, Pole )

	local TF = P.Basis( Knee - J0, Side )
	local SF = P.Basis( Ankle - Knee, Side )
	local FA = P.FootAngle( Ang:Forward(), N )

	if Swing and Swing > 0 then
		FA:RotateAroundAxis( FA:Right(), -Swing * 18 )
	end

	for _, b in ipairs( Leg.thigh ) do
		local R = Leg.Rel[ b ]

		Out( b, LocalToWorld( R[ 1 ], R[ 2 ], J0, TF ) )
	end

	for _, b in ipairs( Leg.shin ) do
		local R = Leg.Rel[ b ]

		Out( b, LocalToWorld( R[ 1 ], R[ 2 ], Knee, SF ) )
	end

	for _, b in ipairs( Leg.FootBones ) do
		local R = Leg.Rel[ b ]

		Out( b, LocalToWorld( R[ 1 ], R[ 2 ], Ankle, FA ) )
	end
end

function ENT:PG_GroundPose()
	local Pos, Ang = self:GetPos(), self:GetAngles()
	local Up = Ang:Up()
	local Frames = {}

	for b, Bone in pairs( P.Bones ) do
		local BPos, BAng = LocalToWorld( Bone.pos, Bone.ang, Pos, Ang )

		Frames[ b ] = { BPos, BAng }
	end

	for _, Leg in ipairs( P.Legs ) do
		local Ground, N = self:PG_Probe( LocalToWorld( Leg.F, NOROT, Pos, Ang ), Up )

		P.LegPose( Leg, Pos, Ang, Ground, N, 0, function( b, BPos, BAng )
			Frames[ b ] = { BPos, BAng }
		end )
	end

	return Frames
end

function ENT:PG_TraceFilter()
	local Now = CurTime()

	if self._pgFilter and Now < ( self._pgFilterT or 0 ) then return self._pgFilter end

	local List = { self }

	for _, c in ipairs( self:GetChildren() ) do
		List[ #List + 1 ] = c

		for _, g in ipairs( c:GetChildren() ) do List[ #List + 1 ] = g end
	end

	self._pgFilter = List
	self._pgFilterT = Now + 1

	return List
end

function ENT:PG_Probe( Ground, Up )
	local tr = util.TraceLine( {
		start = Ground + Up * 130,
		endpos = Ground - Up * 170,
		filter = self:PG_TraceFilter(),
		mask = MASK_SOLID,
	} )

	if tr.Hit and not tr.StartSolid and not tr.HitSky then return tr.HitPos, tr.HitNormal, true end

	return Ground, Up, false
end

