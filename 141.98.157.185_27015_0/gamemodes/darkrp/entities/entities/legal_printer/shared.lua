-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/legal_printer/shared.lua
ENT.Type = "anim"
ENT.Base = "printr"
ENT.PrintName = "Legal Government Printer"
ENT.Author = "Cloud"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsPrinter = true
ENT.IsLegalPrinter = true
ENT.NoRemove = true
ENT.LongRemove = true
ENT.NoPluginPurchases = true
ENT.UnownedLabel = "Government"
ENT.SeizeReward = false
ENT.PrinterMaxHealth = 200

function ENT:GetRate()
	return Cloud.Robbery.Vault.PrintIntervalSeconds
end

function ENT:GetMoneyCount()
	return Cloud.Robbery.Vault.IncomePerPrint
end

function ENT:GetFillFraction()
	return math.Clamp(self:GetStoredMoney() / Cloud.Robbery.Vault.StoredCapPerPrinter, 0, 1)
end

function ENT:GetSeizeReward()
	return false
end

function ENT:StoredMoneyBonus()
	return 0, 0
end

function ENT:GetHourBonus()
	return 0, 0
end

function ENT:CanCarry(ply)
	return !self.VaultPrinter && !ply:isCP()
end

