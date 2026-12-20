-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_plant/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Weed Plant"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Purpose = "Smoke da reefa"
ENT.Instructions = "N/A"

local BASE_REWARD = 6000
ENT.SeizeReward = BASE_REWARD

ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Time = 85
ENT.HP = 200
ENT.DoNoDuplicate = true
ENT.ReadyForHarvest = false
ENT.IsWeedPot = true
ENT.SeedPrice = 6000
ENT.GrowPrice = 25000

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 0, "Stage")
    self:NetworkVar("Int", 1, "Seeds")
    self:NetworkVar("Float", 0, "GrowEndTime")
end

ENT.ScaleToHarvest = {
	[1] = 1,
	[1.25] = 2,
	[1.5] = 3
}

function ENT:GetSeizeReward()
	local scale_to_harvest = self.ScaleToHarvest[self:GetModelScale()]
	local stage_bonus = self:GetStage() > 0 && (3000 * scale_to_harvest) || 0
	if self:GetStage() == 8 then
		stage_bonus = stage_bonus + math.Round((Prices.CPEffectedPrice("weed") * scale_to_harvest) / 2)
	end
	return BASE_REWARD + (12500 * (scale_to_harvest - 1)) + stage_bonus
end
