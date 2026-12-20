-- oink.industries
-- lua source: addons/the_cocaine_factory/lua/ch_cocaine/shared/cocaine_meta_donator.lua
local metaply = FindMetaTable( "Player" )

function metaply:TCF_GetDonatorBonus()
	return TCF.Config.DonatorBonuses[ self:GetUserGroup() ] or 1
end
