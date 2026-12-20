-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_player.lua
D3A.Player = {}

function D3A.Player.PlayerNoClip(pl)
	return false
end
hook.Add("PlayerNoClip", "D3A.Player.PlayerNoClip", D3A.Player.PlayerNoClip)

local function IsOnDuty()
	return LocalPlayer():IsStaff() && (LocalPlayer():Team() == TEAM_ADMIN || LocalPlayer():Team() == TEAM_MOD || LocalPlayer():IsSeniorAdmin()) || LocalPlayer():CanOffDuty()
end

local physed

hook.Add("KeyPress", "CGA.TakeToSA", function(ply, key)
	local holding_physgun = IsValid(ply:GetActiveWeapon()) && ply:GetActiveWeapon():GetClass() == "weapon_physgun"
	if IsOnDuty() && key == IN_RELOAD && physed && holding_physgun then
		RunConsoleCommand("cga", "sa", physed:SteamID())
		physed = nil
	end
end)

hook.Add("PhysgunPickup", "CGA.PlayerInPhys", function(ply, ent)
	if IsOnDuty() && IsValid(ent) && ent:IsPlayer() && physed != ent then
		physed = ent
		ply:ChatPrint("Reload to take this player to admin area.")
	end
end)

hook.Add("PhysgunDrop", "CGA.RemovePlayerInPhys", function(ply, ent)
	if physed then
		physed = nil
	end
end)
