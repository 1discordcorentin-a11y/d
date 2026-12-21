-- oink.industries
-- lua source: lua/effects/q3rail_impact/init.lua
function EFFECT:Init(data)
	if !cvars.Bool("q3_dynlight") then return end
	local dynlight = DynamicLight(0)
		dynlight.Pos = data:GetOrigin()
		dynlight.Size = 32
		dynlight.Decay = 24
		dynlight.R = data:GetColor()
		dynlight.G = data:GetFlags()
		dynlight.B = data:GetHitBox()
		dynlight.Brightness = 6
		dynlight.DieTime = CurTime()+1.1
end

function EFFECT:Render()
end
