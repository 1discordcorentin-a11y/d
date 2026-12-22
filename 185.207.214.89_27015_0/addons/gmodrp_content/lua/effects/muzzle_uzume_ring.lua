-- oink.industries
-- lua source: addons/gmodrp_content/lua/effects/muzzle_uzume_ring.lua
EFFECT.Mat = Material( "effects/select_ring" )

function EFFECT:Init( data )

    self.WeaponEnt 		= data:GetEntity()
    self.Attachment 		= data:GetAttachment()

    self.Position 		= self:GetTracerShootPos(data:GetOrigin(), self.WeaponEnt, self.Attachment)
    self.Forward 		= data:GetNormal()
    self.Angle 			= self.Forward:Angle()
    self.Right 			= self.Angle:Right()
    self.Up 			= self.Angle:Up()

    local size = 16
    self:SetCollisionBounds( Vector( -size,-size,-size ), Vector( size,size,size ) )

    self:SetPos(self.Position + self.Forward * 2)
    self:SetAngles( self.Forward:Angle() + Angle( 0.01, 0.01, 0.01 ) )

    self.Speed = 2
    self.Size = 16
    self.Alpha = 255
    self.GrowthRate = data:GetMagnitude()
end

function EFFECT:Think( )

    local speed = FrameTime() * self.Speed

    self.Alpha = self.Alpha - 250.0 * speed
    self.Size = self.Size + (255 - self.Alpha) * self.GrowthRate/200
    self:SetPos( self:GetPos() + self.Forward * speed * 128 )

    if (self.Alpha < 0 ) then return false end
    if (self.Size < 0) then return false end
    return true

end

function EFFECT:Render( )

    if (self.Alpha < 1 ) then return end

    render.SetMaterial( self.Mat )

    render.DrawQuadEasy( self:GetPos() + self.Forward * self.GrowthRate*10,
        self:GetAngles():Forward(),
        self.Size, self.Size,
        Color( math.Rand( 240, 255), math.Rand( 100, 220), math.Rand( 10, 100), self.Alpha )
    )

end

