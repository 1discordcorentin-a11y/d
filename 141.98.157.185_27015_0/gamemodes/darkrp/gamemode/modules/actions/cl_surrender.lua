-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/actions/cl_surrender.lua
hook.Add("PlayerSwitchWeapon", "Surrender", function(ply, old, new)
	if LocalPlayer() == ply && ply:GetNetVar("surrendered") && new:GetClass() != "keys" then return true end
end)
