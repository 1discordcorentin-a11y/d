-- oink.industries
-- lua source: addons/tfa_killing_floor_2_shared_parts/lua/effects/tracer_doomstick.lua
AddCSLuaFile()
AddCSLuaFile( "effects/fxbase.lua" )
include( "effects/fxbase.lua" )

function EFFECT:Think()
	
	util.ParticleTracerEx( 
		"heirloom_tracer", 	--particle system
		self.StartPos, 	--startpos
		self.EndPos, 	--endpos
		true, 			--do whiz effect
		-1, 			--entity index
		-1  			--attachment
	)

	ParticleEffect(
		"heirloom_impact_cheap",
		self.EndPos,
		Angle(0,0,0)
	)
	
	return false

end
