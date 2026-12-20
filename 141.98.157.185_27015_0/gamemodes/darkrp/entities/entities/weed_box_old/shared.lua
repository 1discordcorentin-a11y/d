-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_box_old/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Weed Box"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.OnlyForOwner = false
ENT.MaxHealth = 100
ENT.Freeze = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Float", 1, "Weed")
end 

function ENT:GetSeizeReward()
	return math.Round((self:GetWeed() * Prices.CPEffectedPrice("weed")) / 2)
end
