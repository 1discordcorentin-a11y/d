-- oink.industries
-- lua source: lua/effects/q3muzzlelight_lightning/init.lua
function EFFECT:Init(data)
	if !cvars.Bool("q3_dynlight") then return end
	local dynlight = DynamicLight(self:EntIndex())
		dynlight.Pos = data:GetOrigin()
		dynlight.Size = 128
		dynlight.Decay = 2000
		dynlight.R = 255
		dynlight.G = 240
		dynlight.B = 255
		dynlight.Brightness = 5
		dynlight.DieTime = CurTime()+.04
end

function EFFECT:Think()	
	return false
end

function EFFECT:Render()
end
