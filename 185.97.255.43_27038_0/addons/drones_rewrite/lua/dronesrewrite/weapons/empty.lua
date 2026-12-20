-- oink.industries
-- lua source: addons/drones_rewrite/lua/dronesrewrite/weapons/empty.lua
DRONES_REWRITE.Weapons["Empty"] = {
	Initialize = function(self, pos, ang)
		return DRONES_REWRITE.Weapons["Template"].InitializeNoDraw(self)
	end
}
