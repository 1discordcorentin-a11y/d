-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_bitminer_power_generator/cl_init.lua
include( "shared.lua" )

function ENT:Initialize()
	if not CH_Bitminers.Config.PowerSources["Generator"].GeneratorSmokeEffect then
		return
	end

	-- Set vars if enabled
	self.EmitTime = CurTime()
	self.ExhaustPos = ParticleEmitter( self:GetPos() )
end

function ENT:DrawTranslucent()
	self:DrawModel()
end

function ENT:Think()
	-- Smoke effect when generator is on
	local cur_time = CurTime()
	
	if CH_Bitminers.Config.PowerSources["Generator"].GeneratorSmokeEffect and self:GetPowerOn() and self.EmitTime < cur_time then
		local smoke = self.ExhaustPos:Add( "particle/smokesprites_000".. math.random( 1, 9 ), self:GetAttachment( 1 ).Pos )
		smoke:SetVelocity( Vector( 0, -15, 20 ) )
		smoke:SetDieTime( 1.5 )
		smoke:SetStartAlpha( 70 )
		smoke:SetEndAlpha( 5 )
		smoke:SetStartSize( math.random( 1, 3 ) )
		smoke:SetEndSize( math.random( 5, 7 ) )
		smoke:SetRoll( math.Rand( 180, 480 ) )
		smoke:SetRollDelta( math.Rand( -3, 3 ) ) 
		smoke:SetColor( 20, 20, 20, 250 )
		smoke:SetGravity( Vector( 0, math.random( -35, 35 ), 15 ) )
		smoke:SetAirResistance( 200 )
		
		self.EmitTime = cur_time + 0.1
	end

	-- Fuel Amount
	local fuel = self:GetFuel()

	if fuel != self.LastFuel and fuel >= 0 then
		self.LastFuel = fuel

		self:SetPoseParameter( "arrow", fuel )
		self:InvalidateBoneCache()
	end
end

function ENT:OnRemove()
	if self.ExhaustPos then
		self.ExhaustPos:Finish()
	end
end
