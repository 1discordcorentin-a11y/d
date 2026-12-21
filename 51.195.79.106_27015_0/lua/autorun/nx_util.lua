-- oink.industries
-- lua source: lua/autorun/nx_util.lua
local premiumKeys = {
	darkrp = "DARKRP_PREMIUM",
	terrortown = "TERRORTOWN_PREMIUM",
}
server.premiumKey = ""
hook.AddRun("PostGamemodeLoaded", "PlayerIsPremium", function()
	for gm, key in pairs(premiumKeys) do
		if server.gm[gm] then
			server.premiumKey = key
		end
	end
end)
if SERVER then
	function meta.Player:IsPremium(admin_pass)
		return admin_pass and (self:IsSuperAdmin() and 2 or self:IsAdmin() and 1 or 0) >= admin_pass or self[server.premiumKey] or false
	end
end
if CLIENT then
	function meta.Player:IsPremium(admin_pass)
		return admin_pass and (self:IsSuperAdmin() and 2 or self:IsAdmin() and 1 or 0) >= admin_pass or self:GetNWBool(server.premiumKey)
	end
end

