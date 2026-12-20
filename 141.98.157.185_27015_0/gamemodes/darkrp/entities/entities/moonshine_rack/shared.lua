-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/moonshine_rack/shared.lua
ENT.Type = "anim"

ENT.PrintName = "Moonshine Rack"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/cg/moonshine_rack/moonshine_rack.mdl"
ENT.LongRemove = true

MoonshineRack = MoonshineRack or {}
MoonshineRack.Slots = 4
MoonshineRack.StartSlots = 2
MoonshineRack.StartCrate = 2
MoonshineRack.CrateStep = 2
MoonshineRack.UseRange = 150
MoonshineRack.Health = 600
MoonshineRack.BrewerModel = "models/cg/moonshine_brewer/moonshine_brewer.mdl"
MoonshineRack.Ingredients = {"Alcohol", "DankJuice"}
MoonshineRack.IngredientNames = {Alcohol = "Alcohol", DankJuice = "Dank Juice"}

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Bool", 0, "Locked")
	for slot = 1, MoonshineRack.Slots do
		self:NetworkVar("Bool", slot, "Brewer" .. slot)
		self:NetworkVar("Entity", slot, "SlotOwner" .. slot)
		self:NetworkVar("Bool", MoonshineRack.Slots + slot, "Alcohol" .. slot)
		self:NetworkVar("Bool", MoonshineRack.Slots * 2 + slot, "DankJuice" .. slot)
		self:NetworkVar("Int", slot - 1, "Jars" .. slot)
		self:NetworkVar("Float", slot - 1, "BrewStart" .. slot)
		self:NetworkVar("Float", MoonshineRack.Slots + slot - 1, "BrewEnd" .. slot)
	end
	self:NetworkVar("Int", MoonshineRack.Slots, "CrateJars")
	RackUpgrades.SetupDataTables(self, "moonshine_rack", MoonshineRack.Slots + 1)
end

function ENT:UnlockedSlots()
	return MoonshineRack.StartSlots + RackUpgrades.Level(self, "Slots")
end

function ENT:CrateLimit()
	return MoonshineRack.StartCrate + MoonshineRack.CrateStep * RackUpgrades.Level(self, "Crate")
end

function ENT:SlotValue(name, slot)
	return self["Get" .. name .. slot](self)
end

function MoonshineRack.MaxJars()
	return scripted_ents.GetStored("bottlemaker").t.MaxJars
end

function ENT:BrewingToCrate(slot)
	return self:SlotValue("BrewEnd", slot) > 0 and self:SlotValue("Jars", slot) >= MoonshineRack.MaxJars()
end

function ENT:CrateSpace()
	local space = self:CrateLimit() - self:GetCrateJars()
	for slot = 1, MoonshineRack.Slots do
		if self:BrewingToCrate(slot) then
			space = space - 1
		end
	end
	return space
end

function ENT:SlotState(slot)
	if not self:SlotValue("Brewer", slot) then return "empty" end
	if self:SlotValue("BrewEnd", slot) > 0 then return "brewing" end
	if self:SlotValue("Jars", slot) >= MoonshineRack.MaxJars() and self:CrateSpace() < 1 then return "full" end
	return "idle"
end

function ENT:NeedsIngredient(slot, name)
	local state = self:SlotState(slot)
	return (state == "idle" or state == "full") and not self:SlotValue(name, slot)
end

function ENT:TotalJars()
	local jars = self:GetCrateJars()
	for slot = 1, MoonshineRack.Slots do
		jars = jars + self:SlotValue("Jars", slot)
	end
	return jars
end

function ENT:MissingIngredients()
	local missing = 0
	for slot = 1, MoonshineRack.Slots do
		for _, name in ipairs(MoonshineRack.Ingredients) do
			if self:NeedsIngredient(slot, name) then
				missing = missing + 1
			end
		end
	end
	return missing
end

function ENT:IsOwner(ply)
	return IsValid(ply) and self:Getowning_ent() == ply
end

function ENT:CanAccess(ply)
	return self:IsOwner(ply) or (IsValid(ply) and (not self:GetLocked() or RackAccess.Allowed(self, ply)))
end

function MoonshineRack.CanBuyIngredients(ply)
	local index = Jobs.FindEntityIndex("bottlemaker")
	local row = index and DarkRPEntities[index]
	return row and row.allowed and table.HasValue(row.allowed, ply:Team()) or false
end

function MoonshineRack.IngredientPrice(rack, ply)
	local cost = scripted_ents.Get("bottlemaker").IngredientPrice
	local discount = hook.Run("DarkRP.PriceDiscount", ply, rack, "entity")
	if discount then
		cost = math.Round(cost - cost * discount)
	end
	return cost
end

local rackDescription = "Four-brewer glass moonshine rack. Push your brewers in, fill them all from one screen, and take every finished jar in one go."

Inventory.RegisterItem({
	Name = "Moonshine Rack",
	Description = rackDescription,
	Class = "moonshine_rack",
	Model = ENT.Model,
	Rarity = Loot.RARE,
	Stackable = false,
	Entity = "moonshine_rack",
	Tag = "moonshine_rack",
	CountClass = "moonshine_rack",
	BlockRemove = true,
	BlockCP = true,
	Base = "base_commodity",
	CanDrop = function(self, ply)
		if ply:isCP() then return false end
		if SERVER then
			return ply:GetCount("moonshine_rack") <= 0
		end
		for _, rack in ipairs(ents.FindByClass("moonshine_rack")) do
			if rack:Getowning_ent() == ply then
				return false
			end
		end
		return true
	end,
	ShouldSave = true
})

Crafting.RegisterRecipe("moonshine_rack", {
	["microchip"] = 2,
	["copper_ore"] = 30,
	["gold_ore"] = 2,
	["plastic"] = 10,
	["junk"] = 10,
}, "Moonshine Rack", rackDescription, "moonshine_rack", "moonshine_rack", ENT.Model, "Entities")

