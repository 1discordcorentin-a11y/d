-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr_boost/shared.lua
--Static Vars
ENT.Type = "anim"
ENT.PrintName = "printR Booster"
ENT.Author = "roast"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.MinMoney = 1000000
ENT.MaxMoney = 10000000

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "StoredMoney")
end

function ENT:GetBoostPercent()
    local money = self:GetStoredMoney()
    if money >= self.MaxMoney then
        return CLIENT and 10 or 0.1
    elseif money >= 7500000 then
        return CLIENT and 7 or 0.075
    elseif money >= 5000000 then
        return CLIENT and 5 or 0.05
    elseif money >= 2500000 then
        return CLIENT and 2.5 or 0.025
    elseif money >= self.MinMoney then
        return CLIENT and 1 or 0.01
    end
    return 0
end
