-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/cl_fxlib.lua
CEPHPINGER = CEPHPINGER or {}

local P = CEPHPINGER

local sin, abs, sqrt, floor = math.sin, math.abs, math.sqrt, math.floor

local Cache = {}

local function Build( LAT, LON )
	local Key = LAT * 1000 + LON

	if Cache[ Key ] then return Cache[ Key ] end

	local S = { lat = LAT, lon = LON, dx = {}, dy = {}, dz = {}, nrm = {}, tx = {}, ty = {}, u = {}, v = {}, n = {}, count = ( LAT + 1 ) * ( LON + 1 ) }

	for i = 0, LAT do
		local th = i / LAT * math.pi
		local s = math.sin( th )

		for j = 0, LON do
			local k = i * ( LON + 1 ) + j + 1
			local ph = j / LON * math.pi * 2
			local x, y, z = s * math.cos( ph ), s * math.sin( ph ), math.cos( th )

			S.dx[ k ], S.dy[ k ], S.dz[ k ] = x, y, z
			S.nrm[ k ] = Vector( x, y, z )
			S.tx[ k ], S.ty[ k ] = -math.sin( ph ), math.cos( ph )
			S.u[ k ], S.v[ k ] = j / LON * 4, i / LAT * 2
			S.n[ k ] = math.Clamp( 0.5
				+ 0.22 * math.sin( x * 5.3 + z * 2.1 ) * math.sin( y * 4.7 - x * 1.3 )
				+ 0.16 * math.sin( z * 9.1 + y * 3.7 )
				+ 0.08 * math.sin( x * 17.3 - y * 11.1 + z * 5.9 ), 0, 1 )
		end
	end

	S.px, S.py, S.pz, S.a, S.m = {}, {}, {}, {}, {}

	Cache[ Key ] = S

	return S
end

local POS = Vector()
local Order = { 0, 1, 1, 0 }
local OrderJ = { 0, 0, 1, 1 }

function P.DrawSphere( C, R, T, Col, Opt )
	Opt = Opt or {}

	local S = Build( Opt.lat or 16, Opt.lon or 28 )
	local LAT, LON = S.lat, S.lon
	local Wobble = Opt.wobble or 0.035
	local Fresnel = Opt.fresnel
	local RimPow = Opt.rimpow or 2
	local Core = Opt.core
	local Lump = Opt.lump or 0
	local Dissolve = Opt.dissolve or 0
	local Seed = Opt.seed or 0
	local cx, cy, cz = C.x, C.y, C.z
	local E = EyePos()
	local ex, ey, ez = E.x, E.y, E.z
	local Alpha = Col.a
	local dx, dy, dz, nn = S.dx, S.dy, S.dz, S.n
	local px, py, pz, pa, pm = S.px, S.py, S.pz, S.a, S.m
	local T9, T7, T3 = T * 9, T * 7, T * 3

	for k = 1, S.count do
		local x, y, z = dx[ k ], dy[ k ], dz[ k ]
		local W = 1 + Wobble * sin( x * 7 + T9 ) * sin( y * 5 - T7 + z * 4 )

		if Lump > 0 then
			local n = ( nn[ k ] + Seed ) % 1

			W = W + Lump * ( ( 1 - abs( n * 2 - 1 ) ) * 2 - 1 ) + Lump * 0.35 * sin( T3 + nn[ k ] * 12 )
		end

		local r = R * W
		local X, Y, Z = cx + x * r, cy + y * r, cz + z * r
		local A = Alpha

		if Fresnel or Core then
			local vx, vy, vz = ex - X, ey - Y, ez - Z
			local l = sqrt( vx * vx + vy * vy + vz * vz )

			if l > 0 then
				local f = 1 - abs( ( x * vx + y * vy + z * vz ) / l )

				if Core then
					A = A * ( Core + ( 1 - Core ) * ( 1 - f ) ^ 1.5 )
				else
					A = A * ( Fresnel + ( 1 - Fresnel ) * f ^ RimPow )
				end
			end
		end

		local M = 1

		if Dissolve > 0 then
			local n = 1 - abs( ( nn[ k ] + Seed ) % 2 - 1 )

			M = ( n - Dissolve * 1.3 + 0.3 ) / 0.3
			M = M < 0 and 0 or ( M > 1 and 1 or M )
			M = M * M * ( 3 - 2 * M )
			A = A * M
		end

		px[ k ], py[ k ], pz[ k ], pa[ k ], pm[ k ] = X, Y, Z, A, M
	end

	local W1 = LON + 1
	local Quads = 0

	for i = 0, LAT - 1 do
		for j = 0, LON - 1 do
			local k = i * W1 + j + 1

			if Dissolve <= 0 or pm[ k ] > 0 or pm[ k + 1 ] > 0 or pm[ k + W1 ] > 0 or pm[ k + W1 + 1 ] > 0 then
				Quads = Quads + 1
			end
		end
	end

	if Quads == 0 then return end

	local cr, cg, cb = Col.r, Col.g, Col.b
	local nrm, tx, ty, uu, vv = S.nrm, S.tx, S.ty, S.u, S.v

	mesh.Begin( MATERIAL_QUADS, Quads )

	for i = 0, LAT - 1 do
		for j = 0, LON - 1 do
			local k0 = i * W1 + j + 1

			if Dissolve <= 0 or pm[ k0 ] > 0 or pm[ k0 + 1 ] > 0 or pm[ k0 + W1 ] > 0 or pm[ k0 + W1 + 1 ] > 0 then
				for q = 1, 4 do
					local k = k0 + Order[ q ] * W1 + OrderJ[ q ]

					POS:SetUnpacked( px[ k ], py[ k ], pz[ k ] )

					mesh.Position( POS )
					mesh.Normal( nrm[ k ] )
					mesh.TexCoord( 0, uu[ k ], vv[ k ] )
					mesh.UserData( tx[ k ], ty[ k ], 0, 1 )
					mesh.Color( cr, cg, cb, floor( pa[ k ] ) )
					mesh.AdvanceVertex()
				end
			end
		end
	end

	mesh.End()
end

P.PlasmaLight = Color( 255, 110, 40 )

