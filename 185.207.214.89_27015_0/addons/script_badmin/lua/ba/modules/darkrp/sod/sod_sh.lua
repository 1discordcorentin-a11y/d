-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/darkrp/sod/sod_sh.lua
function PLAYER:IsSOD()
	return (self:Team() == TEAM_ADMIN)
end
