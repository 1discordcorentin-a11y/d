-- oink.industries
-- lua source: lua/nxshop/sh_currencies.lua
-- Wallet currency codes are lowercase and fit nxshop_wallet.currency (10 characters).
-- A region selects the balance shown in the header, not the price of an item.
nxshop.walletCurrencies = {
	rub = {symbol = "₽", region = "ru", fallbackWidth = {10, 11}, adminLabel = "Rubles"},
	eur = {symbol = "€", region = "eu", prefix = true, adminLabel = "Euros"},
	usd = {symbol = "$", region = "us", prefix = true},
}

nxshop.catalogCurrency = "rub" -- Currency of existing catalog prices without an explicit code.
local defaultWallet = "eur" -- Keep the historical wallet for unmapped regions.
local regions = {}

for code, definition in pairs(nxshop.walletCurrencies) do
	assert(code:match("^[a-z][a-z0-9]*$") and #code <= 10, "Invalid shop currency code: " .. code)
	if definition.region then
		assert(not regions[definition.region], "Duplicate shop currency region: " .. definition.region)
		regions[definition.region] = code
	end
end

assert(nxshop.walletCurrencies[defaultWallet] and nxshop.walletCurrencies[nxshop.catalogCurrency], "Unknown shop currency default")

function nxshop.regionCurrency(region)
	return regions[region] or defaultWallet
end

-- Both realms use the same regional quote (including when no manifest has arrived yet).
function nxshop.priceHandler(item)
	local manifest = nxshop.priceManifest
	local regional = manifest and manifest[nxserv.region_shop]
	local default = manifest and manifest["*"]
	local quote = (regional and regional[item.class])
		or (default and default[item.class])
		or (regional and regional[item.usePriceOf])
		or (default and default[item.usePriceOf])

	if quote then return quote[1], quote[2], quote[3], quote[4] end

	local price = item.getPrice and item.getPrice() or item.price
	return price or math.huge, item.cur or nxshop.catalogCurrency, item.price_no_discount
end

function nxshop.purchasePrice(item, pl, isGift)
	local price, currency, original, oldPriceUntil = nxshop.priceHandler(item)
	currency = currency or nxshop.catalogCurrency

	if not isGift and currency ~= "darkrp" and not item.moneyPack and item.class:sub(1, 9) ~= "moneypack" and pl:IsAdmin() and not pl:IsSuperAdmin() then
		price = 0
	end

	return price, currency, original, oldPriceUntil
end

