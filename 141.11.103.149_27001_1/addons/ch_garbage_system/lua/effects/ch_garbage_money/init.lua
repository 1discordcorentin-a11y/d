-- oink.industries
-- lua source: addons/ch_garbage_system/lua/effects/ch_garbage_money/init.lua
--[[
THIS SCRIPT IS CREATED BY CRAP-HEAD
GMODSTORE PROFILE: https://www.gmodstore.com/users/crap-head
CRAP-HEAD STEAM ID || CRAP-HEAD ID 64
STEAM_0:0:14587461 || 76561199062276740
--]]

local mat_dollar = Material( "materials/craphead_scripts/ch_garbage_system/money.png", "noclamp smooth" )

function EFFECT:Init( data )
	local vOffset = data:GetOrigin()
	local NumParticles = 15
	local emitter = ParticleEmitter( vOffset, true )

	for i = 0, NumParticles do
		local Pos = Vector( math.Rand( -1, 1 ), math.Rand( -1, 1 ), math.Rand( -1, 1 ) )

		local particle = emitter:Add( mat_dollar, vOffset + Pos )
		if particle then
			particle:SetVelocity( Pos * 20 )

			particle:SetDieTime( 4 )

			particle:SetStartAlpha( 255 )
			particle:SetEndAlpha( 100 )

			local Size = math.Rand( 4, 6 )
			particle:SetStartSize( Size )
			particle:SetEndSize( 0 )

			particle:SetRoll( math.Rand( 0, 50 ) )
			particle:SetRollDelta( math.Rand( -2, 2 ) )

			particle:SetAirResistance( 100 )
			particle:SetGravity( Vector( 0, 0, 35 ) )

			particle:SetColor( 255, 255, 255 )

			particle:SetAngleVelocity( Angle( math.Rand( -160, 160 ), math.Rand( -160, 160 ), math.Rand( -160, 160 ) ) )
		end
	end

	emitter:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end
