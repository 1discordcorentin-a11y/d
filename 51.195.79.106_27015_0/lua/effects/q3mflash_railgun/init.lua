-- oink.industries
-- lua source: lua/effects/q3mflash_railgun/init.lua
include("effects/q3mflash_base/init.lua")

EFFECT.MatSprite = "f_railgun2"

function EFFECT:SetMuzzleflashColor(data)	
	local r = data:GetColor()
	local g = data:GetFlags()
	local b = data:GetHitBox()
	self:SetColor(Color(r, g, b, 255))
end
