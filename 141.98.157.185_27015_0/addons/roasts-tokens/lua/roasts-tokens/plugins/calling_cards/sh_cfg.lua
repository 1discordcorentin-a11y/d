-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/calling_cards/sh_cfg.lua
local function RemoveCallingCard(int)
	return function(ply)
		ply:SetNetVar("card", nil)
	end
end

local function AddCallingCard(int)
	return function(ply)
		ply:SetNetVar(int)
	end
end

local function Create(tbl)
	tbl.int = CallingCards.Register(tbl.id, tbl.url)
	tbl.func = AddCallingCard(tbl.int)
	tbl.onSell = RemoveCallingCard()
	tbl.save = true
	tbl.category = "Cards"
	tbl.price = 80
	local ITEM = Tokens.CFG.CreateItem(tbl)
	ITEM.URL = tbl.url
	ITEM.Int = tbl.int
	ITEM.IsCallingCard = true

	return ITEM
end

local base_url = "http://cloud-gaming.co.uk/darkrp/calling_cards/"
Tokens.CallingCards.Items = {
	Create({
		id = "weed",
		name = "Weed",
		url = base_url .. "ui_playercard_163.png"
	}),
	Create({
		id = "Unicorn",
		name = "Unicorn",
		url = base_url .. "ui_playercard_432.png"
	}),
	Create({
		id = "domination",
		name = "Domination",
		url = base_url .. "ui_playercard_537.png"
	}),
	Create({
		id = "dragon",
		name = "Dragon",
		url = base_url .. "ui_playercard_602.png"
	}),
	Create({
		id = "night_city",
		name = "Night City",
		url = base_url .. "ui_playercard_640.png"
	}),
	Create({
		id = "ambush",
		name = "Ambush",
		url = base_url .. "ui_playercard_883.png"
	}),
	Create({
		id = "knife",
		name = "Knife",
		url = base_url .. "ui_playercard_886.png"
	}),
	Create({
		id = "snake",
		name = "Snake",
		url = base_url .. "ui_playercard_1064.png"
	}),
	Create({
		id = "afk",
		name = "AFK",
		url = base_url .. "ui_playercard_1516.png"
	}),
	Create({
		id = "Japan",
		name = "japan",
		url = base_url .. "ui_playercard_t9579.png"
	}),
	Create({
		id = "spell",
		name = "Spell",
		url = base_url .. "ui_playercard_t9583_v2.png"
	}),
	Create({
		id = "power",
		name = "Power",
		url = base_url .. "ui_playercard_t9585_v3.png"
	}),
	Create({
		id = "bombs",
		name = "Bombs",
		url = base_url .. "ui_playercard_t9593.png"
	}),
	Create({
		id = "crown",
		name = "Crown",
		url = base_url .. "ui_playercard_t9602_v2.png"
	}),
	Create({
		id = "field",
		name = "Field",
		url = base_url .. "ui_playercard_t9628.png"
	}),
	Create({
		id = "overrun",
		name = "Over Run",
		url = base_url .. "ui_playercard_t9762.png"
	}),
	Create({
		id = "999",
		name = "999",
		url = base_url .. "ui_playercard_t9806.png"
	}),
	Create({
		id = "space_dragon",
		name = "Space Dragon",
		url = base_url .. "ui_playercard_t9856.png"
	}),
	Create({
		id = "cowboy",
		name = "Cowboy",
		url = base_url .. "ui_playercard_t91394.png"
	}),
	Create({
		id = "beast",
		name = "Beast",
		url = base_url .. "ui_playercard_t91451.png"
	}),
	Create({
		id = "lolly",
		name = "Lolly",
		url = base_url .. "ui_playercard_t91479.png"
	}),
	Create({
		id = "duel_wield",
		name = "Duel Wield",
		url = base_url .. "ui_playercard_t91503.png"
	}),
}
