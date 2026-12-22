-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/spidertank_cookoff.lua
EFFECT.FireMat = Material( "effects/fire_cloud1" )
EFFECT.HeatMat = Material( "sprites/heatwave" )

local SMOKE = {}

for i = 1, 9 do SMOKE[ i ] = "particle/smokesprites_000"..i end

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Dir = data:GetNormal()
	local Ent = data:GetEntity()

	self.LifeTime = 0.35
	self.DieTime = CurTime() + self.LifeTime
	self.Magnitude = data:GetMagnitude()

	if not IsValid( Ent ) then return end

	self.Ent = Ent
	self.LPos = Ent:WorldToLocal( Pos )
	self.LDir = Ent:WorldToLocalAngles( Dir:Angle() )

	self:SetRenderBoundsWS( Pos - Vector( 300, 300, 300 ), Pos + Vector( 300, 300, 300 ) )

	local Em = ParticleEmitter( Pos, false )

	if not Em then return end

	local Mag = self.Magnitude
	local Vel = Ent:GetVelocity()

	for i = 1, 6 do
		local p = Em:Add( "sprites/rico1", Pos )

		if p then
			p:SetVelocity( Vel + ( Dir + VectorRand() * 0.35 ):GetNormalized() * math.Rand( 500, 1100 ) )
			p:SetDieTime( math.Rand( 0.15, 0.3 ) )
			p:SetStartAlpha( 220 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 3 )
			p:SetEndSize( 0 )
			p:SetColor( 255, 230, 180 )
		end
	end

	for i = 1, 8 do
		local p = Em:Add( "particles/flamelet"..math.random( 1, 5 ), Pos + Dir * math.Rand( 0, 10 ) )

		if p then
			p:SetVelocity( Vel + ( Dir + VectorRand() * 0.12 ):GetNormalized() * math.Rand( 700, 1100 ) * Mag )
			p:SetDieTime( math.Rand( 0.18, 0.3 ) * ( 0.5 + Mag * 0.5 ) )
			p:SetAirResistance( 300 )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 10, 16 ) * ( 0.6 + Mag * 0.4 ) )
			p:SetEndSize( math.Rand( 22, 34 ) * Mag )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetRollDelta( math.Rand( -3, 3 ) )
			p:SetColor( 255, 200, 50 )
			p:SetGravity( Vector( 0, 0, 200 ) )
		end
	end

	if math.random() < 0.3 then
		local p = Em:Add( SMOKE[ math.random( #SMOKE ) ], Pos + Dir * 80 * Mag )

		if p then
			p:SetVelocity( Vel * 0.5 + Dir * math.Rand( 120, 220 ) + Vector( 0, 0, 40 ) )
			p:SetDieTime( math.Rand( 1.2, 1.8 ) )
			p:SetAirResistance( 80 )
			p:SetStartAlpha( 90 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 15 )
			p:SetEndSize( math.Rand( 50, 80 ) )
			p:SetRoll( math.Rand( -180, 180 ) )
			p:SetRollDelta( math.Rand( -1, 1 ) )
			p:SetGravity( Vector( 0, 0, 60 ) )

			local c = math.random( 30, 50 )

			p:SetColor( c, c, c )
		end
	end

	Em:Finish()
end

function EFFECT:Think()
	if not IsValid( self.Ent ) or self.DieTime < CurTime() then return false end

	self:SetPos( self.Ent:LocalToWorld( self.LPos ) )

	return true
end

function EFFECT:Render()
	if not IsValid( self.Ent ) or not self.LPos then return end

	local Scale = ( ( self.DieTime - CurTime() ) / self.LifeTime ) * ( self.Magnitude or 0 )

	if Scale <= 0 then return end

	local Pos = self.Ent:LocalToWorld( self.LPos )
	local Dir = self.Ent:LocalToWorldAngles( self.LDir ):Forward()
	local Bend = ( Dir + Vector( 0, 0, 0.12 ) ):GetNormalized()
	local scroll = -CurTime() * 10

	render.SetMaterial( self.FireMat )
	render.StartBeam( 3 )
		render.AddBeam( Pos, 34 * Scale, scroll, Color( 100, 100, 100, 100 ) )
		render.AddBeam( Pos + Dir * 90 * Scale, 40 * Scale, scroll + 1, Color( 255, 200, 50, 160 ) )
		render.AddBeam( Pos + Bend * 220 * Scale, 30 * Scale, scroll + 3, Color( 255, 191, 0, 0 ) )
	render.EndBeam()

	render.UpdateRefractTexture()
	render.SetMaterial( self.HeatMat )
	render.StartBeam( 3 )
		render.AddBeam( Pos, 40 * Scale, scroll * 0.5, Color( 0, 0, 255, 200 ) )
		render.AddBeam( Pos + Dir * 60 * Scale, 40 * Scale, scroll * 0.5 + 2, color_white )
		render.AddBeam( Pos + Bend * 200 * Scale, 70 * Scale, scroll * 0.5 + 5, Color( 0, 0, 0, 0 ) )
	render.EndBeam()

	render.SetMaterial( self.FireMat )
	render.StartBeam( 3 )
		render.AddBeam( Pos, 18 * Scale, scroll * 1.3, Color( 100, 100, 100, 100 ) )
		render.AddBeam( Pos + Dir * 50 * Scale, 20 * Scale, scroll * 1.3 + 1, Color( 255, 220, 80, 170 ) )
		render.AddBeam( Pos + Bend * 200 * Scale, 16 * Scale, scroll * 1.3 + 3, Color( 255, 191, 0, 0 ) )
	render.EndBeam()
end

