-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/meta_sh.lua

function PLAYER:IsNabor()
	if self:HasAccess('z') then
		return true
	else
		return false
	end
end

