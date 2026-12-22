-- oink.industries
-- lua source: lua/effects/doom3_rocket_exp1/init.lua
EFFECT.mat = Material("sprites/doom3/barrelexpbase1")

function EFFECT:Init()
	self.Time = 0	
	self.Size = 0
end

function EFFECT:Think()
	self.Time = self.Time + FrameTime()
	self.Size = 256 * self.Time^.5
	
	if self.Time >= 1 then return false end
	
	return true
end

function EFFECT:Render()
	local Pos = self:GetPos() + (EyePos()-self:GetPos()):GetNormal()
	local color = Color(255,255,255,255 * -self.Time)

	render.SetMaterial(self.mat)
	render.DrawSprite(Pos, self.Size, self.Size, color)
end
