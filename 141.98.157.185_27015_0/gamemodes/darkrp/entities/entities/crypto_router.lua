-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/crypto_router.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Crypto Router"
ENT.Author = "roast"
ENT.Base = "base_destroyable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Model = "models/props_c17/consolebox03a.mdl"
ENT.DisplayText = "Router"

Inventory.RegisterItem({
	Name = "Crypto Router",
	Description = "Boosts crypto miners in the area by 15%.",
	Class = "crypto_router",
	Model = "models/props_c17/consolebox03a.mdl",
	Stackable = false,
	Rarity = Loot.UNCOMMON,
	Entity = "crypto_router", 
	BlockRemove = true,
	Tag = "crypto",
	Base = "base_commodity",
	ShouldSave = true 
})

