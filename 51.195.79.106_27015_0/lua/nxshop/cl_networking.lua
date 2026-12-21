-- oink.industries
-- lua source: lua/nxshop/cl_networking.lua
nxshop.debugnet = false

nxshop.balances = nxshop.balances or {}
nxshop.wallet = nxshop.wallet or 0
nxshop.donItems = nxshop.donItems or {}
nxshop.byClass = {}

local function orderCookie(prefix, class)
	return prefix .. util.CRC(game.GetIPAddress()) .. "_" .. LocalPlayer():AccountID() .. "_" .. class
end

function nxshop.packCookie(class)
	return orderCookie("nxshop_pack_", class)
end

local function getOrders(class)
	-- Keep existing car cookies: a purchase may have committed before disconnect.
	local key = orderCookie(class:match("^car_") and "nxshop_car_" or "nxshop_item_", class)
	local saved = cookie.GetString(key)
	return saved and assert(util.JSONToTable(saved), "Invalid NxShop order cookie") or {}, key
end

function nxshop.purchaseOperation(item, giftTo, color, create)
	if item.buyOverride then return end

	if item.moneyPack then
		local key = nxshop.packCookie(item.class)
		local operation = cookie.GetString(key)
		if operation or not create then return operation end
		operation = util.UUID()
		cookie.Set(key, operation)
		return operation
	end

	color = item.colorable and color or color_white
	local orders, key = getOrders(item.class)

	for operation, order in pairs(orders) do
		if order.giftTo == giftTo and order.r == color.r and order.g == color.g and order.b == color.b then
			return operation, orders
		end
	end

	if not create then return nil, orders end
	local operation = util.UUID()
	orders[operation] = {giftTo = giftTo, r = color.r, g = color.g, b = color.b}
	cookie.Set(key, util.TableToJSON(orders))
	return operation
end

net.Receive("NxShopPackSettled", function()
	local class, operation = net.ReadString(), net.ReadString()
	local packKey = nxshop.packCookie(class)
	if cookie.GetString(packKey) == operation then
		cookie.Delete(packKey)
		return
	end

	local orders, key = getOrders(class)
	if not orders[operation] then return end
	orders[operation] = nil
	if next(orders) then cookie.Set(key, util.TableToJSON(orders)) else cookie.Delete(key) end
end)

function nxshop.hasItem(class)
	return nxshop.byClass[class] ~= nil
end

local received = false
net.Receive("NxShopUpdate", function()
	if nxshop.debugnet then
		print("UPDATE")
	end

	nxshop.balances = net.ReadTable()
	nxshop.wallet = nxshop.balances[nxshop.regionCurrency(nxserv.region_shop)] or 0
	nxshop.donItems = net.ReadTable()
	local confirmPurchase = net.ReadBool()
	table.Empty(nxshop.byClass)

	for k, v in pairs(nxshop.donItems) do
		LocalPlayer()[v.name:upper()] = true
		_G[v.name:upper()] = true

		if not nxshop.byClass[v.name] then
			nxshop.byClass[v.name] = {}
		end

		table.insert(nxshop.byClass[v.name], v)
	end

	received = true

	hook.Run("NxShopUpdated")
	if confirmPurchase then
		if nxshop.debugnet then
			print("PURCHASE CONFIRM")
		end
		hook.Run("NxShopMagic", true)
	end
end)

net.Receive("NxShopMessage", function()
	local str = net.ReadString()

	if str ~= "" then
		nxshop.Query(str,
			"nxshop",
			"OK"
		)
	end

	if nxshop.debugnet then
		print("MSG")
	end

	hook.Run("NxShopMagic", net.ReadBool())
end)

if hook.GetTable().InitPostEntity.NxShopUpdate then
	net.Start("NxShopUpdate")
	net.SendToServer()
end

hook.Add("InitPostEntity", "NxShopUpdate", function()
	net.Start("NxShopUpdate")
	net.SendToServer()
end)

timer.Simple(30, function()
	if not received then
		print("Requesting NxShopUpdate again...")
		net.Start("NxShopUpdate")
		net.SendToServer()
	end
end)


net.Receive("ShopItemsRanking", function(len)
	ray.ReadList(function()
		local class = net.ReadString()

		if nxshop.Items[class] then
			nxshop.Items[class].rank = net.ReadUInt(16)
		end

		return true
	end)
end)

net.Receive("GiftReceived", function(len)
	local class = net.ReadString()
	local from = net.ReadString()
	local item = nxshop.Items[class]

	--wChat.MainTab:AddPlashque(nxshop.l.gift_incoming:format(from, item and item.title or class), nil, Color(255, 255, 16), Color(32, 120, 32))
	wChat.MainTab:InsertHTML([[
		<div>
			<svg style="vertical-align: middle;" width="48px" height="48px" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><path fill="#D32F2F" d="M38,42H10c-1.1,0-2-0.9-2-2V20h32v20C40,41.1,39.1,42,38,42z"></path><path fill="#F44336" d="M42,20H6v-6c0-1.1,0.9-2,2-2h32c1.1,0,2,0.9,2,2V20z"></path><path fill="#FF8F00" d="M22 20H26V42H22zM32 6L28 6 22 12 26 12z"></path><path fill="#FFC107" d="M20 6L16 6 22 12 22 20 26 20 26 12z"></path></svg>
			<span>]] .. htmlsafechars(nxshop.l.gift_incoming:format(from, item and item.title or class)) .. [[</span>
		</div>
	]])

	--ParticleEffect("bday_confetti", LocalPlayer():GetPos(), Angle(0, 0, 0), LocalPlayer())
	--LocalPlayer():EmitSound("misc/happy_birthday.wav", 100, 100)

	surface.PlaySound("nxserv/cs_stinger.wav")
	surface.PlaySound("nxserv/xp_milestone_01.wav")
	surface.PlaySound("nxserv/coin_pickup_01.wav")
end)

