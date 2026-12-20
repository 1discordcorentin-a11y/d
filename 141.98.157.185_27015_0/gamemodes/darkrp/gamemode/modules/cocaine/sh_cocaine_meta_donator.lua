-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/cocaine/sh_cocaine_meta_donator.lua
local metaply = FindMetaTable( "Player" )

function metaply:TCF_GetDonatorBonus()
	local bonus = 1
	
	if not TCF.Config.EnableDonatorBonus then
		return 1
	end
	
	for k, v in pairs( TCF.Config.DonatorBonuses ) do
		if serverguard then
			if v.Usergroup == serverguard.player:GetRank( self ) then
				return v.Bonus
			end
		else
			if v.Usergroup == self:GetUserGroup() then
				return v.Bonus
			end
		end
	end
	
	return bonus
end
