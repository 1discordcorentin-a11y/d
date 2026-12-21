-- oink.industries
-- lua source: lua/effects/q3lightning_impact/init.lua
function EFFECT:Init(data)
	self.Time = 0
	self.Size = 0
	self.Angle = data:GetOrigin():Angle()
	
	self.F = self.Angle:Forward()
	self.R = self.Angle:Right()
	self.U = self.Angle:Up()
end

function EFFECT:Think()
	self.Time = self.Time + FrameTime()
	self.Size = 64 * self.Time + 64
	return self.Time < FrameTime()+.01
end

EFFECT.mat = Material("sprites/q3/electric")	

function EFFECT:Render()
	local pos = self.Entity:GetPos() + (EyePos()-self.Entity:GetPos()):GetNormal()
	local asd = math.random(-10,10)
	local rot = math.random(-90,90)

	render.SetMaterial(self.mat)
	render.DrawQuadEasy(pos, self.R + self.F * asd, self.Size, self.Size, Color(255,255,255,255), rot)
	render.DrawQuadEasy(pos, self.U + self.R * asd, self.Size, self.Size, Color(255,255,255,255), rot)
	render.DrawQuadEasy(pos, self.F + self.U * asd, self.Size, self.Size, Color(255,255,255,255), rot)
end

