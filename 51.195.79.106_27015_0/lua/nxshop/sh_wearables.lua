-- oink.industries
-- lua source: lua/nxshop/sh_wearables.lua
nxshop.WearSlots = {}
nxshop.WearSlotsForRender = {}
nxshop.WearSlotsOrdered = {}
nxshop.WearSlotsByCatOrdered = {}

local function addWearSlot(name, noRender, cat)
	nxshop.WearSlots[name] = true
	if not noRender then
		nxshop.WearSlotsForRender[name] = true
	end
	table.insert(nxshop.WearSlotsOrdered, name)

	if not nxshop.WearSlotsByCatOrdered[cat] then
		nxshop.WearSlotsByCatOrdered[cat] = {}
	end
	table.insert(nxshop.WearSlotsByCatOrdered[cat], name)
end

hook.Add("PostGamemodeLoaded", "NxShopWearSlots", function()
	if DarkRP and DarkRP.citizenModels and not DarkRP.Config.classicPlayerModels then
		addWearSlot("face2", true, "clothing")
		addWearSlot("eyes", true, "clothing")
		addWearSlot("torso", true, "clothing")
		addWearSlot("legs", true, "clothing")
		addWearSlot("fullbody", true, "clothing")
	end

	if KARMA then
		addWearSlot("crowbar", true, "weapons")
		addWearSlot("magnetostick", true, "weapons")
	end
end)

addWearSlot("hat", false, "clothing")
addWearSlot("glasses", false, "clothing")
addWearSlot("face", false, "clothing")
addWearSlot("mouth", false, "clothing")
addWearSlot("neck", false, "clothing")
addWearSlot("back", false, "clothing")
addWearSlot("tail", false, "clothing")
