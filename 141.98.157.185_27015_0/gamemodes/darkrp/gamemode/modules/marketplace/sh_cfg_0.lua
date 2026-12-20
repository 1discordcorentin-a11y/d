-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/marketplace/sh_cfg.lua
Marketplace = Marketplace or {
	INVENTORY_ITEM = 1,
	TOKEN_ITEM = 2,
	ItemTypes = {
		[1] = "inventory_item",
		[2] = "token_item"
	},
	MinPrice = 5000,
	MaxPrice = 1000000000,
	ListingFeePercent = 0.05,
	Cache = {}
}

Marketplace.Categories = {"Weapons", "Entities", "Skins", "Other"}

function Marketplace.GetCategory(listing)
	if listing.item_type == Marketplace.INVENTORY_ITEM then
		if listing.entity == "spawned_weapon" || listing.entity == "spawned_shipment" then return "Weapons" end
		return "Entities"
	end
	local token_item = Tokens.GetItem(listing.item_id)
	if !token_item then return "Other" end
	if token_item.IsWeaponSkin || token_item.HasWeaponSkin then return "Skins" end
	if token_item.Swep then return "Weapons" end
	return "Other"
end

local groupListingLimit = {
	["user"] = 5,
	["vip"] = 10,
	["ultimatevip"] = 15
}

function Marketplace.GetListingLimit(ply)
	if ply:IsStaff() then return 20 end
	return groupListingLimit[ply:GetUserGroup()] or 5
end

/*
	todo:
	- optimise networking
*/
