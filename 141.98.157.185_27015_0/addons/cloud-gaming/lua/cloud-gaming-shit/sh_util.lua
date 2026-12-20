-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/sh_util.lua
function Cloud.TimeLeftString(seconds)
	seconds = math.Round(seconds)
	return seconds < 60 && (seconds .. " seconds") || math.Round(seconds / 60) .. " minutes"
end

function PLAYER:OutOfRP()
	return self:GetNetVar("inArena") || self:GetNetVar("inEvent")
end
