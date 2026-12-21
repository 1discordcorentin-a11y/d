-- oink.industries
-- lua source: lua/effects/q3bfgboom/init.lua
local path = "sprites/bfgboom"
EFFECT.mat = Material(path)
local exists = file.Exists("materials/"..path..".vtf", "GAME")

function EFFECT:Init(data)
	self.Pos = data:GetOrigin()
	self.Time = 0
	self.Size = 0
end

function EFFECT:Think()
	self.Time = self.Time + FrameTime()
	self.Size = 200 * self.Time^.2

	return self.Time < .4
end

function EFFECT:Render()
	render.SetMaterial(self.mat)
	if exists then
		self.mat:SetInt("$frame", math.Clamp(math.floor(self.Time*8), 0, 2))
	end
	render.DrawSprite(self.Pos - EyeVector() * 16, self.Size, self.Size)
end
