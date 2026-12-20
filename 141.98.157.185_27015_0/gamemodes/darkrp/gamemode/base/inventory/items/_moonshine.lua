-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_moonshine.lua
ITEM.Name = "Moonshine"
ITEM.Description = "A jar of moonshine. Sell it to a collector, or double click to drink it."
ITEM.Model = "models/cg/moonshine_rack/moonshine_jar.mdl"
ITEM.Stackable = true
ITEM.Entity = "moonshine_jar"
ITEM.Class = "moonshine"
ITEM.CanUse = true
ITEM.Tag = "drug"
ITEM.MaxStack = 10
ITEM.Base = "base_commodity"
ITEM.ShouldSave = false
ITEM.Rarity = Loot.UNCOMMON

function ITEM:Use(ply)
	ply:EmitSound("npc/barnacle/barnacle_gulp" .. math.random(1, 2) .. ".wav")
	net.Start("MoonshineJar.Drink")
	net.Send(ply)
	MoonshineJar.Drink(ply)
end

function ITEM:ParseEntAmount(ent)
	return ent:GetAmount()
end

function ITEM:SetEntAmount(ent, num)
	return ent:SetAmount(num)
end

