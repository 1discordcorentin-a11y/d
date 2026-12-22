-- oink.industries
-- lua source: addons/gmodrp_content/lua/effects/muzzle_eff/init.lua
function EFFECT:Init(data)

    self.WeaponEnt = data:GetEntity()
    self.Attachment = data:GetAttachment()

    self.Position = self:GetTracerShootPos(data:GetOrigin(), self.WeaponEnt, self.Attachment)
    self.Forward = data:GetNormal()
    self.Angle = self.Forward:Angle()
    self.Right = self.Angle:Right()


    local emitter = ParticleEmitter(self.Position)

        local particle = emitter:Add( "particle/particle_smokegrenade", self.Position - self.Forward * 4)

                particle:SetAirResistance( 40 )
                particle:SetGravity( Vector(0, 00, math.Rand(-10, 10) ) )

                particle:SetDieTime( math.Rand( 1,0.5 ) )

                particle:SetStartAlpha( math.Rand( 80, 120 ) )
                particle:SetEndAlpha( 0 )

                particle:SetStartSize( math.Rand( 3, 7 ) )
                particle:SetEndSize( math.Rand( 20, 50 ) )

                particle:SetRoll( math.Rand( -25, 25 ) )
                particle:SetRollDelta( math.Rand( -0.05, 0.05 ) )

                particle:SetColor( 145, 145, 145 )

        for i = 1,4 do
for j = 1,2 do
            local particle = emitter:Add( "effects/muzzleflash"..math.random( 1, 4 ), self.Position )

                particle:SetAirResistance( 900 )
                particle:SetGravity( Vector(0, 0, math.Rand(100, 200) ) )

                particle:SetDieTime( 0.05 )

                particle:SetStartAlpha(  math.Rand( 255,255 ) )
                particle:SetEndAlpha( 0 )

                particle:SetStartSize( math.Rand( 1, 70 ) )
                        particle:SetEndSize( 1 )

                particle:SetRoll( math.Rand( 180, 480 ) )
                        particle:SetRollDelta( math.Rand( -1, 1 ) )

                particle:SetColor( 255, 255, 255, 255 )
        end
end


    emitter:Finish()
end

function EFFECT:Think()

    return false
end


function EFFECT:Render()
end

