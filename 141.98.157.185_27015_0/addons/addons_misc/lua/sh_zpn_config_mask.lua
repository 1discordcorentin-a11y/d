-- oink.industries
-- lua source: addons/addons_misc/lua/sh_zpn_config_mask.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}
zpn.config = zpn.config or {}
zpn.config.Masks = {}
local function AddItem(data) return table.insert(zpn.config.Masks,data) end

AddItem({
    name = "Mask of Gael",

    desc = "Increases the amount of candy collected by 300%",
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

	// The model of the mask
	mdl = "models/zerochain/props_pumpkinnight/zpn_mask01.mdl",

	// How much more candy will the player collect while wearing this mask
	// 1 = 100% (NoChange)
	// 2 = 200% (Double)
	candy_mul = 3,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

	// How often can the mask protect the player against the ghost before it breaks?
	ghost_protect = 1,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

	// How much more damage will the wearer inflict on his enemies (Pumpkins,Ghosts,Boss,Minions)
	// 1 = 100% (NoChange)
	// 2 = 200% (Double)
	//attack_mul = 1,

	// How much damage will be reflected back when the wearer is attacked by enemies (Ghosts,Boss,Minions)
	// NOTE Only applys to the the script enemies
	// 1 = 100% (No Damage to the wearer and 100% of the damage goes back to the inflictor)
	// 0.5 = 50% (Half)
	// reflect_mul = 0.5,

	// If set then monsters will ignore the wearer of the mask but he also cant inflict damage to them anymore
	// monster_friend = true,

	// How many candy points does the mask costs in the shop?
	price = 300,
})

AddItem({
    name = "Mask of Shay",
    desc = "The wearer cant hurt monsters but neither will they.",
	mdl = "models/zerochain/props_pumpkinnight/zpn_mask02.mdl",
	candy_mul = 1.25,
	monster_friend = true,
	price = 300,
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

AddItem({
    name = "Mask of Ulik",
    desc = "Reflects 50% of the damage back to the monster.",
	mdl = "models/zerochain/props_pumpkinnight/zpn_mask03.mdl",
	candy_mul = 1.25,
	ghost_protect = 1,
	reflect_mul = 0.5,
	price = 300,
})

AddItem({
    name = "Mask of Ceallach",
    desc = "Increases damage inflicted to monsters by 200%",
	mdl = "models/zerochain/props_pumpkinnight/zpn_mask04.mdl",
	candy_mul = 1.25,
	ghost_protect = 1,
	attack_mul = 2,
	price = 300,
})

