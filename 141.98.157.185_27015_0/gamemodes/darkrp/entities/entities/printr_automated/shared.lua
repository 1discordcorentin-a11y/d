-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr_automated/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Printr Automated"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Purpose = ""
ENT.Instructions = "N/A"
ENT.Base = "printr"
ENT.Spawnable = true
ENT.Automated = true
ENT.CountClass = "printr"
ENT.LongRemove = true
ENT.IsPrinter = true

ENT.AutomatedPayoutFrac = 0.5
ENT.AutomatedPayoutInterval = 1200
ENT.AutoChargeFailChance = 0.18
ENT.SoundLevel = 58
ENT.SoundVolume = 1.28

local automatedDesc = "Auto sends half stored cash every 20 mins to whoever last used it. Loud up close, and may fail to auto charge on payout."

if DarkRP and DarkRP.AddNotifyType then
	DarkRP.AddNotifyType("Printer", Color(140, 200, 120))
end

hook.Add("DarkRPFinishedLoading", "printr_automated.NotifyType", function()
	if DarkRP and DarkRP.AddNotifyType then
		DarkRP.AddNotifyType("Printer", Color(140, 200, 120))
	end
end)

Inventory.RegisterItem({
	Name = "Automated Printer",
	Description = automatedDesc,
	Class = "printr_automated",
	Model = "models/cg/money_printer/money_printer.mdl",
	Rarity = Loot.UNCOMMON,
	Material = "phoenix_storms/metalset_1-2",
	Stackable = false,
	Entity = "printr_automated", 
	Tag = "printr",
	CountClass = "printr",
	BlockRemove = true,
	BlockCP = true,
	Base = "base_commodity",
	CanDrop = function(self, ply)
		if ply:isCP() then return false end
		if SERVER then
			return ply:GetCount("printr") + ply:GetCount("printr_automated") <= 0
		else
			for k, v in ipairs(ents.GetAll()) do
				if v.IsPrinter && v:Getowning_ent() == ply then
					return false
				end
			end
			return true
		end
	end,
	ShouldSave = true 
})

Crafting.RegisterRecipe("printr_automated", {
    ["microchip"] = 1,
    ["silver_ore"] = 10,
    ["mythril_ore"] = 1,
    ["junk"] = 10,
}, "Automated Printer", automatedDesc, "printr_automated", "printr_automated", "models/cg/money_printer/money_printer.mdl", "Entities")

