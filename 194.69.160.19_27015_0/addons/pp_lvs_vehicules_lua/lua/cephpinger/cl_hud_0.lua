-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/cl_hud.lua
local P = CEPHPINGER
local NOROT = Angle( 0, 0, 0 )

local MatGlow = Material( "sprites/light_glow02_add" )
local MatCore = Material( "effects/blueflare1" )
local MatPlasma = Material( "cephpinger/plasma/plasma_core" )
local MatPlasmaBlue = Material( "cephpinger/plasma/plasma_core_blue" )


local GunRel = {}

do
	for Right, Name in pairs( { [ false ] = "L_Gun02", [ true ] = "R_Gun02" } ) do
		local b = P.BoneId[ Name ]
		local Muzzle = Right and P.MuzzleR or P.MuzzleL

		GunRel[ Right ] = { bone = b, pos = WorldToLocal( Muzzle, NOROT, P.Bones[ b ].pos, P.Bones[ b ].ang ) }
	end
end

function ENT:PG_BoneMuzzle( Right )
	local G = GunRel[ Right == true ]
	local M = self:GetBoneMatrix( G.bone )

	if not M then return self:PG_Muzzle( Right ) end

	local BAng = M:GetAngles()

	return LocalToWorld( G.pos, NOROT, M:GetTranslation(), BAng ), BAng:Forward()
end

local PING_BONE = P.BoneId.Ping_Mechanism
local PingRel = WorldToLocal( P.PingCenter, NOROT, P.Bones[ PING_BONE ].pos, P.Bones[ PING_BONE ].ang )

function ENT:PG_BonePingCenter()
	local M = self:GetBoneMatrix( PING_BONE )

	if not M then return self:PG_PingCenter() end

	return LocalToWorld( PingRel, NOROT, M:GetTranslation(), M:GetAngles() )
end

function ENT:PG_Recoil( T )
	local t = CurTime() - T

	if t < 0 or t > 0.6 then return 0 end
	if t < 0.03 then return t / 0.03 end

	return math.exp( -( t - 0.03 ) * 10 )
end

local MatFireGlare = Material( "cephpinger/plasma/muzzle_glare" )
local MatFireStreak = Material( "cephpinger/plasma/muzzle_streak" )

function ENT:PG_FireGlareK( Last )
	local Now = CurTime()

	if Now - self:GetHeavyT() < 0.6 then return 0 end

	Last = Last or math.max( self:GetShotL(), self:GetShotR() )

	if Last <= 0 then return 0 end

	local t = Now - Last

	if t < 0 or t > 0.45 then return 0 end
	if t < 0.03 then return t / 0.03 end

	return ( 1 - ( t - 0.03 ) / 0.42 ) ^ 1.3
end

function ENT:PG_DrawFireGlare()
	local k = self:PG_FireGlareK()

	if k <= 0.01 then return end

	local ply = LocalPlayer()
	local Pod = IsValid( ply ) and ply:GetVehicle()

	if IsValid( Pod ) and self:GetDriver() == ply and not Pod:GetThirdPersonMode() then
		k = k * 0.3
	end

	local Dim = k / math.max( self:PG_FireGlareK(), 0.001 )
	local _, HAng = self:PG_HeadFrame( self._pgHeadYaw, self._pgHeadPitch )
	local Normal = -EyeVector()
	local Light

	for _, Right in ipairs( { false, true } ) do
		local g = self:PG_FireGlareK( Right and self:GetShotR() or self:GetShotL() ) * Dim

		if g > 0.01 then
			local Pos, Dir = self:PG_BoneMuzzle( Right )
			local At = Pos + Dir * 6
			local Flick = 0.92 + math.sin( RealTime() * 37 + ( Right and 2 or 0 ) ) * 0.05 + math.sin( RealTime() * 61 ) * 0.03
			local W = 110 * Flick * ( 0.75 + 0.25 * g )

			render.SetMaterial( MatFireGlare )
			render.DrawQuadEasy( At, Normal, W, W * 1.2, Color( 255, 255, 255, 255 * g ), 0 )
			render.DrawQuadEasy( At, Normal, W * 0.55, W * 0.65, Color( 255, 255, 255, 200 * g ), 90 )

			render.SetMaterial( MatFireStreak )
			render.DrawQuadEasy( At, Normal, W * 2.6, W * 0.28, Color( 255, 255, 255, 200 * g ^ 1.5 ), 0 )

			Light = Light and ( Light + At ) * 0.5 or At
		end
	end

	if not Light then return end

	local dl = DynamicLight( self:EntIndex() + 8400 )

	if dl then
		dl.pos = Light + HAng:Forward() * 60
		dl.r, dl.g, dl.b = 70, 130, 255
		dl.brightness = 1.5 + 6 * k
		dl.decay = 4000
		dl.size = 450 + 500 * k
		dl.dietime = CurTime() + 0.1
	end
end

function ENT:PostDrawTranslucent( flags )
	if self:PG_Dead() then return end

	local Charge = self:PG_Charge()
	local T = RealTime()

	self:PG_DrawFireGlare()

	for _, Right in ipairs( { false, true } ) do
		local Shot = 1 - math.Clamp( ( CurTime() - ( Right and self:GetShotR() or self:GetShotL() ) ) / 0.2, 0, 1 )
		local k = math.max( Shot * Shot * 0.8, Charge )

		if k > 0.01 then
			local Pos, Dir = self:PG_BoneMuzzle( Right )
			local Flick = 0.9 + math.sin( T * 45 + ( Right and 2 or 0 ) ) * 0.1
			local S = ( 16 + 44 * Charge ) * Flick
			local At = Pos + Dir * ( 1 + 4 * Charge )

			render.SetMaterial( Charge > 0 and MatPlasma or MatPlasmaBlue )
			render.DrawSprite( At, S * 2.4 * k, S * 2.4 * k, Color( 255, 255, 255, 200 * k ) )
			render.DrawSprite( At, S * k, S * k, Color( 255, 255, 255, 255 * k ) )
		end
	end

	local Scan = self._pgBody and self._pgBody.scanGlow or 0

	if Scan > 0.01 then
		local C = self:PG_BonePingCenter()

		render.SetMaterial( MatGlow )
		render.DrawSprite( C, 140 * Scan, 140 * Scan, Color( 255, 40, 15, 160 * Scan ) )
		render.SetMaterial( MatCore )
		render.DrawSprite( C, 40 * Scan, 40 * Scan, Color( 255, 200, 180, 200 * Scan ) )
	end

	local Ping = self:PG_PingCharge()

	if Ping > 0 then
		local C = self:PG_BonePingCenter()
		local Flick = 0.75 + math.random() * 0.25 * ( 0.4 + Ping )
		local S = ( 30 + 150 * Ping ^ 1.5 ) * Flick

		render.SetMaterial( MatGlow )
		render.DrawSprite( C, S * 2.2, S * 2.2, Color( 255, 40, 15, 200 * Ping ) )
		render.DrawSprite( C, S, S, Color( 255, 120, 80, 255 * Ping ) )

		render.SetMaterial( MatCore )
		render.DrawSprite( C, S * 0.35, S * 0.35, Color( 255, 220, 200, 255 * Ping ) )

		local dl = DynamicLight( self:EntIndex() + 8100 )

		if dl then
			dl.pos = C + self:GetUp() * 50
			dl.r, dl.g, dl.b = 255, 40, 20
			dl.brightness = 1 + 4 * Ping
			dl.decay = 1000
			dl.size = 150 + 450 * Ping
			dl.dietime = CurTime() + 0.1
		end
	end

	if Charge > 0 then
		local dl = DynamicLight( self:EntIndex() + 8000 )

		if dl then
			dl.pos = self:PG_BoneMuzzle( false ) + self:GetRight() * 15 + self:GetForward() * 40
			dl.r, dl.g, dl.b = 255, 110, 40
			dl.brightness = 1 + 3 * Charge
			dl.decay = 1000
			dl.size = 120 + 260 * Charge
			dl.dietime = CurTime() + 0.1
		end
	end
end

