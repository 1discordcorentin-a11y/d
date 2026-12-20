-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/marketplace/dupes/sh_cfg.lua
Marketplace.DUPE_ITEM = 3
Marketplace.ItemTypes[Marketplace.DUPE_ITEM] = "dupe_item"

Marketplace.Dupes = Marketplace.Dupes or {}
Marketplace.Dupes.MaxProps = 150
Marketplace.Dupes.MaxDataBytes = 45000
Marketplace.Dupes.MinNameLength = 3
Marketplace.Dupes.MaxNameLength = 32
Marketplace.Dupes.MaxCommentLength = 120
Marketplace.Dupes.MaxDescriptionLength = 200
Marketplace.Dupes.SellerShare = 0.8
Marketplace.Dupes.TrendingDays = 7
Marketplace.Dupes.PageSize = 20
Marketplace.Dupes.ReviewsShown = 20
Marketplace.Dupes.AllowedClasses = {
	["prop_physics"] = true
}
Marketplace.Dupes.Modes = {"Popular", "Trending", "New", "Purchases", "My Dupes"}
Marketplace.Dupes.AdminViews = {"Pending", "Listings", "Sellers", "Bans"}
Marketplace.Dupes.Statuses = {"Live", "Pending", "Denied", "Removed", "Unlisted"}
Marketplace.Dupes.MinReasonLength = 3
Marketplace.Dupes.MaxReasonLength = 120
Marketplace.Dupes.TakenDownShownDays = 7
Marketplace.Dupes.BanLengths = {
	{name = "No ban"},
	{name = "1 day", length = 86400},
	{name = "7 days", length = 604800},
	{name = "30 days", length = 2592000},
	{name = "Permanent", length = 0}
}

DarkRP.AddNotifyType("Marketplace", Color(235, 140, 0))

function Marketplace.Dupes.ValidPrice(price)
	return price >= Marketplace.MinPrice && price <= Marketplace.MaxPrice
end

function Marketplace.Dupes.ListingFee(price)
	return math.ceil(price * Marketplace.ListingFeePercent)
end

function Marketplace.Dupes.IsMode(mode)
	return table.HasValue(Marketplace.Dupes.Modes, mode)
end

function Marketplace.Dupes.ValidReason(reason)
	return #reason >= Marketplace.Dupes.MinReasonLength && #reason <= Marketplace.Dupes.MaxReasonLength
end

function Marketplace.Dupes.IsSteamID64(text)
	return string.match(text, "^7656119%d%d%d%d%d%d%d%d%d%d$") != nil
end

