-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/bottlemaker/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Bottle Maker"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Purpose = "Make bottles"
ENT.Instructions = "N/A"
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.SeizeReward = 10000
ENT.Freeze = true

ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.MaxTime = Cloud.TestMode && 5 || 240
ENT.HP = 200
ENT.MoneyPerBottle = 10000
ENT.IngredientPrice = 1000
ENT.MaxJars = 8

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Bool", 1, "BottleOne")
    self:NetworkVar("Bool", 2, "BottleTwo")
    self:NetworkVar("Bool", 3, "Brewing")
	self:NetworkVar("Int", 0, "StoredMoney")
	self:NetworkVar("Int", 1, "Jars")
	self:NetworkVar("Float", 0, "BrewEnd")
	self:NetworkVar("Float", 1, "BrewStart")
end

function ENT:GetSeizeReward()
	return self.SeizeReward + math.Round(Prices.CPEffectedPrice("moonshine") * self:GetJars() / 2)
end
