-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/loader.lua
Tokens = Tokens or {}

Tokens.IncludeSV = (SERVER) and include or function() end
Tokens.IncludeCL = (SERVER) and AddCSLuaFile or include
Tokens.IncludeSH = function(path) 
	Tokens.IncludeSV(path) 
	Tokens.IncludeCL(path)
end

if CLIENT then
	local nerd = ScrH() <= 720

	local fontSizes = {
		["tokens_button"] = nerd and 19 or 26,
		["tokens_button2"] = nerd and 15 or 21,
		["tokensLarge"] = nerd and 45 or 60,
		["tokens_button3"] = nerd and 18 or 24
	}

	surface.CreateFont("tokens_button", {
		font = "Roboto", 
		size = fontSizes["tokens_button"],
		weight = 900
	})

	surface.CreateFont("tokens_button2", {
		font = "Roboto", 
		size = fontSizes["tokens_button2"],
		weight = 400
	})

	surface.CreateFont("tokensLarge", {
		font = "Bebas", 
		size = fontSizes["tokensLarge"],
		weight = 600
	})

	surface.CreateFont("tokens_button3", {
		font = "Roboto", 
		size = fontSizes["tokens_button3"],
		weight = 500
	})
end

Tokens.CFG = Tokens.CFG or {}

function Tokens.Print(msg)
	print("Roasts Tokens | " .. msg)
end

Tokens.CFG.Categories = Tokens.CFG.Categories or {}
function Tokens.CFG.AddCategory(name)
    table.insert(Tokens.CFG.Categories, name)
end

Tokens.CFG.AllItems = Tokens.CFG.AllItems or {}
function Tokens.CFG.AddItem(item)
    table.insert(Tokens.CFG.AllItems, item)
end

local function IsSellable(tbl)
    if tbl.canSell != nil then
        return tbl.canSell
    end
    return true
end

Tokens.HasItemCheck = Tokens.HasItemCheck || {}

function Tokens.CFG.CreateItem(tbl)
    local ITEM              = {}    
	ITEM.ID                 = tbl.id
	ITEM.Name               = tbl.name
	ITEM.Category           = tbl.category
	ITEM.Price              = tbl.price
	ITEM.Model              = tbl.model
    ITEM.RPCashPrice        = tbl.rp_cash_price or tbl.price * Tokens.CFG.TokenRPCash
    -- optional
	ITEM.BaseSwep 			= tbl.base_swep or false
	ITEM.Rated 		   		= tbl.rated or false
	ITEM.Rating 			= tbl.rating or false
	ITEM.Type 			 	= tbl.type or "Misc"
    ITEM.IsOnlyTokens         = tbl.onlyTokens or false
	ITEM.IsOnlyRPCash 		= tbl.only_rp_cash or false
    ITEM.Stackable          = tbl.stackable or false
    ITEM.Useable            = tbl.canUse or false
    ITEM.UseFunction        = tbl.canUse and tbl.useFunc
    ITEM.Hidden             = tbl.hidden or false
    ITEM.Save               = tbl.save or false
    ITEM.Slot               = tbl.slot or false
	ITEM.TimeActive         = tbl.timeActive or 0
	ITEM.Sellable           = IsSellable(tbl)
    ITEM.ActivateFunction   = tbl.func or function() end
    ITEM.OnSellFunction     = tbl.onSell or function() end
    ITEM.Hook               = tbl.hook or false
    ITEM.Scale              = tbl.scale or 1
	ITEM.BoneNumber         = tbl.boneNumber or false
    ITEM.NoSale             = tbl.noSale or false
	ITEM.Case				= tbl.isCase or false
    ITEM.Skin               = tbl.skin or false
    ITEM.Bodygroups         = tbl.bodygroups or false
    ITEM.Job                = tbl.job or false
    ITEM.CanBuyFunc         = tbl.canBuy or function(ply) return true end
	ITEM.IsWeaponSkin 		= tbl.IsWeaponSkin || false
	ITEM.IsSkinCase 		= tbl.skin_case || false
	ITEM.Description 		= tbl.description || false

	if tbl.has_item_check then
		Tokens.HasItemCheck[tbl.id] = tbl.has_item_check
	end
	if tbl.color then
		ITEM.color = tbl.color 
	end
	if tbl.material then
		ITEM.material = tbl.material
	end

    Tokens.Wrap(ITEM)

	if tbl.model then
		util.PrecacheModel(tbl.model)
	end

    return ITEM
end

Tokens.IncludeSH("core/base_item/sh_item.lua")
Tokens.IncludeSH("lib.lua")
Tokens.IncludeSH("item_functions.lua")
Tokens.IncludeSH("servers/"..engine.ActiveGamemode().."/cfg.lua")
Tokens.IncludeSV("sql.lua")
Tokens.IncludeSH("servers/"..engine.ActiveGamemode().."/items.lua")

local function Load()
	Tokens.Load()
	for k, v in pairs(Tokens.CFG.Items) do
		Tokens.CFG.AddItem(v)
	end
end
Load()

if SERVER then
	Tokens.IncludeSV("logger.lua")
	Tokens.Print("using " .. Tokens.CFG.DataModule)
	Tokens.IncludeSV("core/sv_mysql.lua")
end

Tokens.IncludeSV("core/player/sv_data.lua")
Tokens.IncludeSV("core/player/sv_player.lua")
Tokens.IncludeCL("core/player/cl_player.lua")
Tokens.IncludeCL("core/cl_util.lua")
Tokens.IncludeCL("core/cl_ranks.lua")
Tokens.IncludeCL("core/cl_trading.lua")

Tokens.IncludeSV("core/sv_commands.lua")

Tokens.IncludeSV("core/sv_trading.lua")
Tokens.IncludeSH("core/sh_notifications.lua")
Tokens.IncludeSH("core/sh_net.lua")
Tokens.IncludeSV("core/sv_time.lua")
Tokens.IncludeSV("core/sv_items.lua")
Tokens.IncludeSV("core/sv_tokens.lua")
Tokens.IncludeSV("core/sv_rewards.lua")
Tokens.IncludeSV("core/sv_hooks.lua")
Tokens.IncludeSV("core/sv_ranks.lua")
Tokens.IncludeSV("core/sv_refund.lua")

local files, folders = file.Find("roasts-tokens/core/vgui/*", "LUA")
for k, v in ipairs(files) do
	Tokens.Print("Loaded vgui: " .. v)
	Tokens.IncludeCL("core/vgui/" .. v)
end
Tokens.IncludeCL("core/cl_menu.lua")

local files, folders = file.Find("roasts-tokens/plugins/*", "LUA")
for k, v in ipairs(folders) do
	if Tokens.CFG.DisabledPlugins[v] then continue end
	Tokens.Print("Loaded plugin: " .. v)
	Tokens.IncludeSH("plugins/" .. v .. "/sh_load.lua")
end

Tokens.SaleItems = {}
function Tokens.PickSaleItems(saleItemIndexs)
	local count = 0
	for _, item in SortedPairs(Tokens.CFG.AllItems) do
		if saleItemIndexs[count] && !item.NoSale && !item.Hidden then
			local sale_percent = saleItemIndexs[count]
			item.OnSale = true
			item.SalePercent = sale_percent 
			item.SalePrice = item.Price - math.Round(item.Price * (sale_percent * 0.01))
			table.insert(Tokens.SaleItems, item)
		end
		count = count + 1
	end
end

if SERVER then
	local saleItemIndexs = {}
	for i=0, math.random(8, 16) do
		local index = math.random(1, table.Count(Tokens.CFG.AllItems))
		local percent = math.Round(math.random(5, 30))
		local item = Tokens.CFG.AllItems[index]
		while saleItemIndexs[index] || item.NoSale || item.Hidden do
			index = math.random(1, table.Count(Tokens.CFG.AllItems))
			item = Tokens.CFG.AllItems[index]
		end
		saleItemIndexs[index] = percent
	end
	Tokens.SaleItemIndexs = saleItemIndexs
	Tokens.PickSaleItems(saleItemIndexs)
	for _, item in pairs(Tokens.CFG.AllItems) do
		Tokens.DefineItem(item)
	end
else
	function Tokens.GetItem(id)
		for k, v in pairs(Tokens.CFG.AllItems) do
			if v:GetID() == id then return v end
		end
	end
end

hook.Add("Initialize", "Tokens.Initialize", function() hook.Call("Tokens.Loaded", GAMEMODE) end)
