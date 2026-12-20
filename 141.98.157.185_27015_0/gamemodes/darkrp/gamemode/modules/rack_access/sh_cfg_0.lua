-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/rack_access/sh_cfg.lua
RackAccess = RackAccess or {}
RackAccess.MaxPlayers = 30

function RackAccess.Allowed(ent, ply)
	if not IsValid(ply) then return false end
	if ent.AccessPlayers and ent.AccessPlayers[ply:SteamID64()] then return true end
	local owner = ent:Getowning_ent()
	if not ent.AccessGang or not IsValid(owner) then return false end
	local gang = owner:GetGang()
	return gang ~= nil and gang ~= "" and ply:GetGang() == gang
end

