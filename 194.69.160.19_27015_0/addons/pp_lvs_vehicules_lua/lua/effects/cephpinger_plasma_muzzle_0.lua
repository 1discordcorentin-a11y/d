-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_plasma_muzzle.lua
local MatGlare = Material( "cephpinger/plasma/muzzle_glare" )
local MatStreak = Material( "cephpinger/plasma/muzzle_streak" )

local MATS = {
	[ false ] = { flash = Material( "cephpinger/plasma/plasma_flash" ), jet = Material( "cephpinger/plasma/plasma_jet" ), core = Material( "cephpinger/plasma/plasma_core" ), ember = "cephpinger/plasma/plasma_ember", light = { 255, 110, 40 } },
	[ true ] = { flash = Material( "cephpinger/plasma/plasma_flash_blue" ), jet = Material( "cephpinger/plasma/plasma_jet_blue" ), core = Material( "cephpinger/plasma/plasma_core_blue" ), ember = "cephpinger/plasma/plasma_ember_blue", light = { 50, 170, 255 } },
}

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Dir = data:GetNormal()
	local S = math.Clamp( data:GetScale(), 0.5, 2 )
	local Ent = data:GetEntity()

	self.Ent = Ent
	self.Right = data:GetFlags() == 1
	self.S = S
	self.Blue = S <= 1.05
	self.M = MATS[ self.Blue ]
	self.Start = CurTime()
	self.Life = 0.06 + 0.05 * S
	self.Rot = math.Rand( 0, 360 )
	self.Len = math.Rand( 60, 90 ) * S

	if IsValid( Ent ) and Ent.PG_BoneMuzzle then
		Pos, Dir = Ent:PG_BoneMuzzle( self.Right )
	end

	self.Pos, self.Dir = Pos, Dir

	self:SetRenderBoundsWS( Pos - Vector( 200, 200, 200 ), Pos + Vector( 200, 200, 200 ) )

	local dl = DynamicLight( math.random( 30000, 39999 ) )

	if dl then
		dl.pos = Pos + Dir * 50
		dl.r, dl.g, dl.b = self.M.light[ 1 ], self.M.light[ 2 ], self.M.light[ 3 ]

		dl.brightness = 3 * S
		dl.decay = 3000
		dl.size = 280 * S
		dl.dietime = CurTime() + 0.15
	end

	self.Glare = 0
	self.Flash = self.Life
	self.Life = math.max( self.Life, self.Glare )

	local Base = IsValid( Ent ) and Ent:GetVelocity() or Vector( 0, 0, 0 )
	local em = ParticleEmitter( Pos, false )

	if not em then return end

	for i = 1, math.floor( 6 * S ) do
		local p = em:Add( self.M.ember, Pos + Dir * 4 )

		if p then
			p:SetVelocity( Base + ( Dir * 2.5 + VectorRand() ):GetNormalized() * math.Rand( 250, 700 ) )
			p:SetDieTime( math.Rand( 0.15, 0.4 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 2, 4 ) * S )
			p:SetEndSize( 0 )
			p:SetGravity( Vector( 0, 0, -300 ) )
			p:SetAirResistance( 100 )
		end
	end

	for i = 1, math.floor( 2 * S ) do
		local s = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos + Dir * 10 )

		if s then
			s:SetVelocity( Base + Dir * math.Rand( 60, 160 ) + VectorRand() * 20 )
			s:SetDieTime( math.Rand( 0.5, 0.9 ) )
			s:SetStartAlpha( 40 )
			s:SetEndAlpha( 0 )
			s:SetStartSize( 6 * S )
			s:SetEndSize( 30 * S )
			s:SetRoll( math.Rand( -3, 3 ) )
			s:SetColor( 70, 45, 35 )
			s:SetAirResistance( 120 )
		end
	end

	em:Finish()
end

function EFFECT:Think()
	return CurTime() < self.Start + self.Life
end

function EFFECT:Render()
	local Pos, Dir = self.Pos, self.Dir

	if IsValid( self.Ent ) and self.Ent.PG_BoneMuzzle then
		Pos, Dir = self.Ent:PG_BoneMuzzle( self.Right )
	end

	local t = CurTime() - self.Start

	if self.Glare > 0 and t < self.Glare then
		local g = 1 - t / self.Glare
		local Pop = math.Clamp( t / 0.03, 0, 1 )
		local Size = 150 * ( 0.75 + 0.25 * g ) * ( 0.6 + 0.4 * Pop )
		local At = Pos + Dir * 10

		render.SetMaterial( MatGlare )
		render.DrawQuadEasy( At, -EyeVector(), Size, Size, Color( 255, 255, 255, 255 * g ^ 1.2 ), self.Rot * 0.3 )

		render.SetMaterial( MatStreak )
		render.DrawQuadEasy( At, -EyeVector(), Size * 2.6, Size * 0.28, Color( 255, 255, 255, 220 * g ^ 1.8 ), 0 )
	end

	if t >= self.Flash then return end

	local f = t / self.Flash
	local k = 1 - f
	local S = self.S
	local Col = Color( 255, 255, 255, 255 * k )
	local Facing = math.abs( EyeVector():Dot( Dir ) )
	local Len = self.Len * ( 0.6 + 0.4 * f )

	render.SetMaterial( self.M.jet )
	render.DrawBeam( Pos - Dir * 2, Pos + Dir * Len, 24 * S * k + 6, 0, 1, Col )

	local Ang = Dir:Angle()

	for i = 0, 3 do
		local a = math.rad( self.Rot + i * 90 )
		local Side = Ang:Right() * math.cos( a ) + Ang:Up() * math.sin( a )
		local Petal = ( Dir + Side * 0.42 ):GetNormalized()

		render.DrawBeam( Pos, Pos + Petal * Len * 0.45, 14 * S * k + 3, 0, 1, Col )
	end

	render.SetMaterial( self.M.flash )
	render.DrawQuadEasy( Pos + Dir * 3, -EyeVector(), 44 * S * ( 0.3 + 0.7 * Facing ), 44 * S * ( 0.3 + 0.7 * Facing ), Col, self.Rot )
	render.DrawQuadEasy( Pos + Dir * 6, -Dir, 34 * S, 34 * S, Color( 255, 255, 255, 255 * k * Facing ), self.Rot + 45 )

	render.SetMaterial( self.M.core )
	render.DrawSprite( Pos + Dir * 2, 26 * S * k, 26 * S * k, Col )
end

