-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/gift_shop/sh_gift_shop.lua
GiftShop = GiftShop || {Cache={}}

local function GiveTokenItem(item_id)
	return function(ply)
		local item = Tokens.Items[item_id]
		ply:GiveItem(item, 0, function()
			if ply.ItemBoughtWithRPCash then ply.ItemBoughtWithRPCash[item_id] = true end
			Tokens.SendNewItem(ply, item_id)
			item:Activate(ply)
		end, true)
	end
end
GiftShop.GiveTokenItem = GiveTokenItem

local function GiveWep(swep)
	return function(ply)
		ply:Give(swep)
	end
end

GiftShop.Items = {
	['halloween'] = {
		['spider_2026'] = {name="Spider Accessory", desc="Permanent Halloween accessory.", price=3500, token='spider_2026', func=GiveTokenItem('spider_2026'), mdl="models/props_halloween/smlprop_spider.mdl"},
		['zombie'] = {name="Zombie Mask", desc="Permanent Halloween mask.", price=5500, token='zombie', func=GiveTokenItem('zombie'), mdl="models/sal/halloween/zombie.mdl"},
		['rope_bag_2025'] = {name="Rope Bag Mask", desc="Permanent token store mask.", price=7500, token='rope_bag_2025', func=GiveTokenItem('rope_bag_2025'), mdl="models/gtav_halloween_mask_pack/berd009/halloween_berd009_c.mdl"},
		['halloween_mask_2026'] = {name="Halloween Mask", desc="Permanent Halloween mask.", price=10500, token='halloween_mask_2026', func=GiveTokenItem('halloween_mask_2026'), mdl="models/gtav_halloween_mask_pack/berd003/halloween_berd003_c.mdl"},
		['exclusive_mask_2026'] = {name="Exclusive Halloween Mask", desc="Permanent mask exclusive to the Halloween Gift Shop.", price=20000, token='exclusive_mask_2026', func=GiveTokenItem('exclusive_mask_2026'), mdl="models/gtav_halloween_mask_pack/berd012/halloween_berd012_c.mdl"},
		['weapon_emp'] = {name="EMP Grenade", desc="Single EMP grenade.", price=750, weapon='weapon_emp', func=GiveWep('weapon_emp'), mdl="models/weapons/W_grenade.mdl"},
		['weapon_drill'] = {name="Bank Drill", desc="Single bank drill.", price=1000, weapon='weapon_drill', func=GiveWep('weapon_drill'), mdl="models/dannio/cloudgaming/minidrillentity.mdl"},
		['weapon_heavy_drill'] = {name="Heavy Vault Drill", desc="Single heavy vault drill.", price=1000, weapon='weapon_heavy_drill', func=GiveWep('weapon_heavy_drill'), mdl="models/dannio/cloudgaming/drillentity.mdl"},
		['vortex_2024'] = {name="Vortex Mask", desc="Permanent token store mask, only available during Halloween 2026.", price=5000, token='vortex_2024', func=GiveTokenItem('vortex_2024'), mdl="models/zerochain/props_pumpkinnight/zpn_mask02.mdl"},
		['brute_2025'] = {name="Brute Mask", desc="Permanent token store mask, only available during Halloween 2026.", price=5000, token='brute_2025', func=GiveTokenItem('brute_2025'), mdl="models/gtav_halloween_mask_pack/berd007/halloween_berd007_a.mdl"},
		['toxic_sick_2025'] = {name="Toxic Sick Mask", desc="New permanent token store mask. Not limited, can be sold.", price=10000, token='toxic_sick_2025', func=GiveTokenItem('toxic_sick_2025'), mdl="models/gtav_halloween_mask_pack/berd003/halloween_berd003_b.mdl"},
		['robotnik_bo1_hk'] = {name="Perma BO1 HK21", desc="Permanent token store weapon. Not limited, can be sold.", price=16000, token='robotnik_bo1_hk', func=GiveTokenItem('robotnik_bo1_hk'), mdl="models/weapons/w_bo1_kiparis.mdl"},
		['c4'] = {name="C4", desc="Single C4.", price=650, weapon='bb_css_c4', func=GiveWep('bb_css_c4'), mdl="models/weapons/w_c4.mdl"}
	},
	['christmas'] = {
		['present_hat'] = {name="Present Hat", desc="Permanent Christmas hat.", price=3000, token='present_hat', func=GiveTokenItem('present_hat'), mdl="models/items/cs_gift.mdl"},
		['christmas_crate'] = {name="Christmas Crate", desc="A random Christmas hat, mask or Candy Cane weapon skin. Duplicates give 1000 points back.", price=2000, func=function(ply) Christmas.OpenCrate(ply) end, mdl="models/items/cs_gift.mdl"},
		['santa_hat_2026'] = {name="Santa Hat", desc="Permanent Christmas hat.", price=3500, token='santa_hat_2026', func=GiveTokenItem('santa_hat_2026'), mdl="models/cg/christmas/santa_hat.mdl"},
		['elf_hat_2026'] = {name="Elf Hat", desc="Permanent Christmas hat.", price=3500, token='elf_hat_2026', func=GiveTokenItem('elf_hat_2026'), mdl="models/cg/christmas/elf_hat.mdl"},
		['antlers_2026'] = {name="Reindeer Antlers", desc="Permanent Christmas hat.", price=5000, token='antlers_2026', func=GiveTokenItem('antlers_2026'), mdl="models/cg/christmas/antlers.mdl"},
		['christmas_pudding_2026'] = {name="Christmas Pudding", desc="Permanent Christmas hat.", price=3500, token='christmas_pudding_2026', func=GiveTokenItem('christmas_pudding_2026'), mdl="models/cg/christmas/christmas_pudding.mdl"},
		['snowman_top_hat_2026'] = {name="Snowman Top Hat", desc="Permanent Christmas hat.", price=5000, token='snowman_top_hat_2026', func=GiveTokenItem('snowman_top_hat_2026'), mdl="models/cg/christmas/snowman_top_hat.mdl"},
		['bobble_hat_2026'] = {name="Christmas Jumper Bobble Hat", desc="Permanent Christmas hat.", price=3500, token='bobble_hat_2026', func=GiveTokenItem('bobble_hat_2026'), mdl="models/cg/christmas/jumper_bobble_hat.mdl"},
		['nutcracker_hat_2026'] = {name="Nutcracker Hat", desc="Permanent Christmas hat.", price=5000, token='nutcracker_hat_2026', func=GiveTokenItem('nutcracker_hat_2026'), mdl="models/cg/christmas/nutcracker_hat.mdl"},
		['gingerbread_hat_2026'] = {name="Gingerbread House Hat", desc="Permanent Christmas hat.", price=5000, token='gingerbread_hat_2026', func=GiveTokenItem('gingerbread_hat_2026'), mdl="models/cg/christmas/gingerbread_hat.mdl"},
		['advent_crown_2026'] = {name="Advent Candle Crown", desc="Permanent Christmas hat.", price=5000, token='advent_crown_2026', func=GiveTokenItem('advent_crown_2026'), mdl="models/cg/christmas/advent_crown.mdl"},
		['santa_beard_2026'] = {name="Santa Beard", desc="Permanent Christmas mask.", price=5000, token='santa_beard_2026', func=GiveTokenItem('santa_beard_2026'), mdl="models/cg/christmas/santa_beard.mdl"},
		['xmas_santa_mask_2026'] = {name="Santa Face Mask", desc="Permanent Christmas mask.", price=5000, token='xmas_santa_mask_2026', func=GiveTokenItem('xmas_santa_mask_2026'), mdl="models/gtav_xmas_mask_pack/berd003/berd003.mdl"},
		['xmas_tree_mask_2026'] = {name="Christmas Tree Mask", desc="Permanent Christmas mask.", price=5000, token='xmas_tree_mask_2026', func=GiveTokenItem('xmas_tree_mask_2026'), mdl="models/gtav_xmas_mask_pack/berd004/berd004.mdl"},
		['xmas_grandpa_mask_2026'] = {name="Grumpy Grandpa Mask", desc="Permanent Christmas mask.", price=5000, token='xmas_grandpa_mask_2026', func=GiveTokenItem('xmas_grandpa_mask_2026'), mdl="models/gtav_xmas_mask_pack/berd014/berd014.mdl"},
		['xmas_yeti_mask_2026'] = {name="Yeti Mask", desc="Permanent Christmas mask.", price=5000, token='xmas_yeti_mask_2026', func=GiveTokenItem('xmas_yeti_mask_2026'), mdl="models/gtav_xmas_mask_pack/berd011/berd011.mdl"},
		['xmas_mrs_claus_mask_2026'] = {name="Mrs. Claus Mask", desc="Permanent Christmas mask.", price=5000, token='xmas_mrs_claus_mask_2026', func=GiveTokenItem('xmas_mrs_claus_mask_2026'), mdl="models/gtav_xmas_mask_pack/berd013/berd013.mdl"},
		['xmas_mrs_claus_glasses_2026'] = {name="Mrs. Claus Glasses Mask", desc="Permanent Christmas mask.", price=5000, token='xmas_mrs_claus_glasses_2026', func=GiveTokenItem('xmas_mrs_claus_glasses_2026'), mdl="models/gtav_xmas_mask_pack/berd015/berd015.mdl"},
		['pyrozooka'] = {name="Pyrozooka", desc="Firework launcher. Lasts until you die.", price=2500, weapon='pyrozooka', func=GiveWep('pyrozooka'), mdl="models/zerochain/pyrozooka/w_pyrozooka.mdl"},
		['weapon_emp'] = {name="EMP Grenade", desc="Single EMP grenade.", price=750, weapon='weapon_emp', func=GiveWep('weapon_emp'), mdl="models/weapons/W_grenade.mdl"},
		['weapon_drill'] = {name="Bank Drill", desc="Single bank drill.", price=1000, weapon='weapon_drill', func=GiveWep('weapon_drill'), mdl="models/dannio/cloudgaming/minidrillentity.mdl"},
		['weapon_heavy_drill'] = {name="Heavy Vault Drill", desc="Single heavy vault drill.", price=1000, weapon='weapon_heavy_drill', func=GiveWep('weapon_heavy_drill'), mdl="models/dannio/cloudgaming/drillentity.mdl"},
		['c4'] = {name="C4", desc="Single C4.", price=650, weapon='bb_css_c4', func=GiveWep('bb_css_c4'), mdl="models/weapons/w_c4.mdl"}
	}
}
