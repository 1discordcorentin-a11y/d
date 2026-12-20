-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_permissions.lua
Gangs.Permissions = Gangs.Permissions or {}

Gangs.Permissions.Flags = {
    ["k"] = "kick",
    ["r"] = "create rank",
    ["m"] = "set motd",
    ["s"] = "set rank",
    ["i"] = "invite",
    ["d"] = "delete rank",
    ["p"] = "spend prestige token",
    ["n"] = "change gang name",
    ["c"] = "spend credits",
    ["b"] = "withdraw from gang bank",
    ["l"] = "manage alliances",
    ["e"] = "equip prestige items",
    ["g"] = "change sign material",
    ["w"] = "wager gang credits",
    ["a"] = "start arena elo matches",
    ["v"] = "start vip event as vip",
	['z'] = 'buy gang printer',
	['r'] = 'create recruitment listings',
	['j'] = 'gang job access',
	['u'] = 'view audit log',
	['t'] = 'withdraw from gang inventory',
	['o'] = 'use gang pings',
}

Gangs.StartingRank = "member"

Gangs.DefaultRanks = {
    ["owner"] = "*",
    [Gangs.StartingRank] = {["weight"] = 0}
}

function PLAYER:GetGangRank()
    return self:GetNetVar("gangRank") or Gangs.StartingRank
end

if Cloud.DevMode then
	function Gangs.Permissions.HasPermission(ply, gang, flag)
		if CLIENT then 
			flag = ply
			ply = LocalPlayer() 
			gang = ply:GetGang()
		end
		if ply:IsBot() then return true end
		local rank = ply:GetGangRank()
		local rankFlags = Gangs.Cache.GetRankFlags(gang, rank)
		return rankFlags and (rankFlags == "*" or rankFlags[flag])
	end
else
	function Gangs.Permissions.HasPermission(ply, gang, flag)
		if CLIENT then 
			flag = ply
			ply = LocalPlayer() 
			gang = ply:GetGang()
		end
		local rank = ply:GetGangRank()
		local rankFlags = Gangs.Cache.GetRankFlags(gang, rank)
		return rankFlags and (rankFlags == "*" or rankFlags[flag])
	end
end

function Gangs.Permissions.CanTarget(gang, ply, targetRank)
    if CLIENT then 
        targetRank = ply
        ply = LocalPlayer() 
        gang = ply:GetGang()
    end
    local rank = ply:GetGangRank()
    if targetRank == "owner" then return false end
    if rank == "owner" then return true end
    if targetRank == Gangs.StartingRank then return true end
    local weight = Gangs.Cache.GetRankWeight(gang, rank)
    local targetWeight = Gangs.Cache.GetRankWeight(gang, targetRank)
    return weight > targetWeight
end
