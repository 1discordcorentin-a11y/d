-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/sod/sod_sh.lua
function PLAYER:IsSOD()
	return (self:Team() == TEAM_ADMIN or self:Team() == TEAM_MOD)
end
