-- oink.industries
-- lua source: lua/effects/q3glboom/init.lua
local path = "sprites/glboom"
EFFECT.mat = Material(path)
local exists = file.Exists("materials/"..path..".vtf", "GAME")

function EFFECT:Init(data)
	self.Pos = data:GetOrigin()

	if cvars.Bool("q3_dynlight") then
		local dynlight = DynamicLight(0)
		dynlight.Pos = self.Pos
		dynlight.Size = 256
		dynlight.Decay = 600
		dynlight.R = 255
		dynlight.G = 150
		dynlight.B = 50
		dynlight.Brightness = 4
		dynlight.DieTime = CurTime()+.3
	end
	
	self.Time = 0
	self.Size = 0
end

function EFFECT:Think()
	self.Time = self.Time + FrameTime()
	self.Size = 154 * self.Time^.2
	
	return self.Time < .4
end

function EFFECT:Render()
	render.SetMaterial(self.mat)
	if exists then
		self.mat:SetInt("$frame", math.Clamp(math.floor(self.Time*8), 0, 2))
	end
	render.DrawSprite(self.Pos - EyeVector() * 16, self.Size, self.Size)
end
