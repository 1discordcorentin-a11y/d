-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_emp_zap.lua
local MatArc = Material( "cephpinger/emp/emp_arc" )
local MatGlow = Material( "sprites/light_glow02_add" )

local SEG = 10

function EFFECT:Init( data )
	local A, B = data:GetOrigin(), data:GetStart()

	self.Ent = data:GetEntity()
	self.Red = data:GetFlags() == 1
	self.Col = self.Red and { 255, 90, 50 } or { 150, 210, 255 }
	self.Start = CurTime()
	self.Life = math.Rand( 0.1, 0.2 )
	self.Width = math.Rand( 4, 8 )
	self.NextJag = 0

	if IsValid( self.Ent ) then
		self.LA = self.Ent:WorldToLocal( A )
		self.LB = self.Ent:WorldToLocal( B )
	else
		self.LA, self.LB = A, B
	end

	self.Len = A:Distance( B )
	self:Jag()

	self:SetRenderBoundsWS( A, B, Vector( 40, 40, 40 ) )

	local em = ParticleEmitter( A, false )

	if not em then return end

	for _, P in ipairs( { A, B } ) do
		for i = 1, 5 do
			local s = em:Add( self.Red and "cephpinger/death/spark_red" or "effects/spark", P )

			if s then
				s:SetVelocity( VectorRand() * math.Rand( 80, 260 ) )
				s:SetDieTime( math.Rand( 0.15, 0.4 ) )
				s:SetStartAlpha( 255 )
				s:SetEndAlpha( 0 )
				s:SetStartSize( self.Red and 3 or 1.2 )
				s:SetEndSize( 0 )
				s:SetStartLength( 8 )
				s:SetEndLength( 0 )

				if self.Red then
					s:SetColor( 255, 255, 255 )
				else
					s:SetColor( self.Col[ 1 ], math.min( self.Col[ 2 ] + 30, 255 ), math.min( self.Col[ 3 ] + 20, 255 ) )
				end
				s:SetGravity( Vector( 0, 0, -400 ) )
			end
		end
	end

	em:Finish()
end

function EFFECT:Jag()
	local Amp = math.Clamp( self.Len * 0.12, 3, 16 )
	local Pts = {}

	for i = 0, SEG do
		local f = i / SEG
		local Edge = math.sin( f * math.pi )

		Pts[ i + 1 ] = { f = f, off = VectorRand() * Amp * Edge }
	end

	self.Pts = Pts
end

function EFFECT:Points()
	local A, B = self.LA, self.LB

	if IsValid( self.Ent ) then
		A, B = self.Ent:LocalToWorld( A ), self.Ent:LocalToWorld( B )
	end

	return A, B
end

function EFFECT:Think()
	if CurTime() >= self.NextJag then
		self.NextJag = CurTime() + 0.03
		self:Jag()
	end

	return CurTime() < self.Start + self.Life
end

function EFFECT:Render()
	local A, B = self:Points()
	local k = 1 - ( CurTime() - self.Start ) / self.Life
	local Col = Color( self.Col[ 1 ], self.Col[ 2 ], self.Col[ 3 ], 255 * k )
	local Hot = Color( 255, 235, 220, 255 * k )
	local V = self.Len / 64

	render.SetMaterial( MatArc )

	for pass = 1, 2 do
		render.StartBeam( #self.Pts )

		for _, P in ipairs( self.Pts ) do
			render.AddBeam( LerpVector( P.f, A, B ) + P.off, pass == 1 and self.Width * 2.2 or self.Width * 0.7, P.f * V, pass == 1 and Col or Hot )
		end

		render.EndBeam()
	end

	render.SetMaterial( MatGlow )
	render.DrawSprite( A, 26, 26, Col )
	render.DrawSprite( B, 26, 26, Col )
end

