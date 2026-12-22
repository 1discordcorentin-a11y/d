-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_plasma_tracer.lua
local MatCore = Material( "cephpinger/plasma/plasma_core" )
local MatTrail = Material( "cephpinger/plasma/plasma_trail" )
local MatCoreBlue = Material( "cephpinger/plasma/plasma_core_blue" )
local MatTrailBlue = Material( "cephpinger/plasma/plasma_trail_blue" )
local MatShell = Material( "cephpinger/emp/emp_shell" )

local WHITE = Color( 255, 255, 255, 255 )
local SHELL = { lat = 8, lon = 14, wobble = 0.12, fresnel = 0.05 }

function EFFECT:Init( data )
	local Pos = data:GetOrigin()

	self.ID = data:GetMaterialIndex()
	self.Emitter = ParticleEmitter( Pos, false )
	self.NextPart = 0
	self.Seed = math.Rand( 0, 100 )

	self:SetRenderBoundsWS( Pos, Pos + data:GetNormal() * 50000 )
end

function EFFECT:Think()
	local bullet = LVS:GetBullet( self.ID )

	if not bullet then
		if self.Emitter then self.Emitter:Finish() end

		return false
	end

	local Pos = bullet:GetPos()
	local Dir = bullet:GetDir()
	local Size = ( bullet.HullSize or 6 ) / 6
	local Heavy = Size > 1.5

	if self.Emitter and RealTime() >= self.NextPart then
		self.NextPart = RealTime() + ( Heavy and 0.01 or 0.025 )

		for i = 1, Heavy and 3 or 1 do
			local p = self.Emitter:Add( Heavy and "cephpinger/plasma/plasma_ember" or "cephpinger/plasma/plasma_ember_blue", Pos - Dir * math.Rand( 0, 20 ) * Size + VectorRand() * 3 * Size )

			if p then
				p:SetVelocity( VectorRand() * math.Rand( 20, 70 ) * Size - Dir * 40 )
				p:SetDieTime( math.Rand( 0.2, 0.5 ) * ( Heavy and 1.4 or 1 ) )
				p:SetStartAlpha( 255 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( math.Rand( 3, 6 ) * Size )
				p:SetEndSize( 0 )
				p:SetGravity( Vector( 0, 0, -120 ) )
				p:SetAirResistance( 50 )
			end
		end
	end

	local dl = DynamicLight( 9000 + self.ID )

	if dl then
		dl.pos = Pos

		if Heavy then
			dl.r, dl.g, dl.b = 255, 100, 35
		else
			dl.r, dl.g, dl.b = 50, 170, 255
		end
		dl.brightness = 2 * Size
		dl.decay = 2000
		dl.size = 150 * Size
		dl.dietime = CurTime() + 0.1
	end

	self:SetRenderBoundsWS( Pos - Vector( 300, 300, 300 ), Pos + Vector( 300, 300, 300 ) )

	return true
end

function EFFECT:Render()
	local bullet = LVS:GetBullet( self.ID )

	if not bullet then return end

	local Pos = bullet:GetPos()
	local Dir = bullet:GetDir()
	local Size = ( bullet.HullSize or 6 ) / 6
	local Len = ( 110 + 70 * Size ) * bullet:GetLength()
	local T = RealTime() + self.Seed
	local Flick = 0.88 + math.sin( T * 55 ) * 0.07 + math.sin( T * 23 ) * 0.05

	local Heavy = Size > 1.5

	render.SetMaterial( Heavy and MatTrail or MatTrailBlue )
	render.DrawBeam( Pos - Dir * Len, Pos + Dir * 4 * Size, 22 * Size * Flick, 0, 1, WHITE )
	render.DrawBeam( Pos - Dir * Len * 0.55, Pos, 11 * Size, 0, 1, WHITE )

	render.SetMaterial( Heavy and MatCore or MatCoreBlue )
	render.DrawSprite( Pos, 46 * Size * Flick, 46 * Size * Flick, WHITE )
	render.DrawSprite( Pos + Dir * 3, 24 * Size, 24 * Size, WHITE )

	if Size > 1.5 then
		render.SetMaterial( MatShell )
		CEPHPINGER.DrawSphere( Pos, 9 * Size * Flick, T * 2, Color( 255, 110, 40, 255 ), SHELL )
	end
end

