-- oink.industries
-- lua source: addons/tfa_killing_floor_2_shared_parts/lua/effects/killerwatt_beam_tracer.lua
AddCSLuaFile()
AddCSLuaFile( "effects/fxbase.lua" )
include( "effects/fxbase.lua" )

function EFFECT:Think()

	util.ParticleTracerEx( 
		"kf2_killerwatt_oc_beam_base", 	--particle system
		self.StartPos, 	--startpos
		self.EndPos, 	--endpos
		true, 			--do whiz effect
		-1, 			--entity index
		-1  			--attachment
	)
	
	return false
	
end

