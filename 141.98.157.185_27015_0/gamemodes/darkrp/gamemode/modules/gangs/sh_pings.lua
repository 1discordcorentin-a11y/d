-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_pings.lua
local STORE_ITEM = "gang_pings"
local PERMISSION = "o"

local function GangCanPing(ply, gang)
	if !gang || !Gangs.Cache.HasItem(gang, STORE_ITEM) then return false end
	if CLIENT then return tobool(Gangs.Permissions.HasPermission(PERMISSION)) end
	return tobool(Gangs.Permissions.HasPermission(ply, gang, PERMISSION))
end

if SERVER then
	hook.Add("Pings.CollectReceivers", "Gangs.Pings", function(ply, found)
		local gang = ply:GetGang()
		if !GangCanPing(ply, gang) then return end
		for _, member in ipairs(Gangs.OnlineMembers(gang)) do
			found[member] = true
		end
	end)
else
	hook.Add("Pings.CanPing", "Gangs.Pings", function(ply)
		if GangCanPing(ply, ply:GetGang()) then return true end
	end)
end

