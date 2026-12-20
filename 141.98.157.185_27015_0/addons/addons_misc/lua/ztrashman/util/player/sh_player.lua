-- oink.industries
-- lua source: addons/addons_misc/lua/ztrashman/util/player/sh_player.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

ztm = ztm or {}
ztm.Player = ztm.Player or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

function ztm.Player.IsTrashman(ply)
	if ztm.config.Jobs == nil then return true end
	if table.Count(ztm.config.Jobs) <= 0 then return true end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

	if ztm.config.Jobs[zclib.Player.GetJob(ply)] then
		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

/*
	Returns the players trash sell multiplicator according to his rank
*/
function ztm.Player.GetTrashSellMultiplicator(ply)
	if not IsValid(ply) then return 1 end
	local rank = zclib.Player.GetRank(ply)
	if not rank then return 1 end

	if ztm.config.MoneyxRank[rank] then
		return ztm.config.MoneyxRank[rank]
	else
		if ztm.config.MoneyxRank["default"] then
			return ztm.config.MoneyxRank["default"]
		else
			return 1
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112

