-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/sh_advent.lua
Christmas = Christmas || {}
Christmas.Advent = Christmas.Advent || {}

local function Points(amount)
	local text = string.Comma(amount)
	return {name = text .. " Gift Shop points", short = text .. " pts", icon = "points", amount = amount, func = function(ply)
		GiftShop.AssignCurrency(ply, amount, "christmas")
	end}
end

local function Cash(amount)
	local text = "$" .. string.Comma(amount)
	return {name = text, short = text, icon = "cash", func = function(ply)
		ply:addMoney(amount)
	end}
end

local function TokenReward(amount)
	return {name = amount .. " tokens", short = amount .. " tokens", icon = "tokens", func = function(ply)
		Tokens.Give(ply, amount)
	end}
end

local function Weapon(name, short, class, model)
	return {name = name, short = short, icon = "model", model = model, func = function(ply)
		ply:Give(class)
	end}
end

local function Item(name, short, item_id, fallback, model)
	return {name = name, short = short, icon = "model", model = model, func = function(ply)
		if ply:HasItem(item_id) then
			GiftShop.AssignCurrency(ply, fallback, "christmas")
			return string.Comma(fallback) .. " Gift Shop points", "points"
		end

		GiftShop.GiveTokenItem(item_id)(ply)
	end}
end

Christmas.Advent.Rewards = {
	[1] = Points(250),
	[2] = Cash(25000),
	[3] = Points(250),
	[4] = Cash(50000),
	[5] = Points(500),
	[6] = Weapon("EMP Grenade", "EMP", "weapon_emp", "models/weapons/w_grenade.mdl"),
	[7] = TokenReward(2),
	[8] = Points(500),
	[9] = Cash(75000),
	[10] = Points(750),
	[11] = Cash(100000),
	[12] = Item("Present Hat", "Present Hat", "present_hat", 3000, "models/items/cs_gift.mdl"),
	[13] = Points(750),
	[14] = TokenReward(3),
	[15] = Cash(150000),
	[16] = Points(1000),
	[17] = Weapon("Bank Drill", "Drill", "weapon_drill", "models/dannio/cloudgaming/minidrillentity.mdl"),
	[18] = Points(1000),
	[19] = Cash(200000),
	[20] = Points(1500),
	[21] = TokenReward(4),
	[22] = Cash(250000),
	[23] = Points(2000),
	[24] = Points(2500),
	[25] = Item("Christmas Tree Hat", "Tree Hat", "tree_hat_2026", 3500, "models/cg/christmas/tree_hat.mdl"),
}

Christmas.Advent.Reward = {Points = Points, Tokens = TokenReward, Item = Item}

