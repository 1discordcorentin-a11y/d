-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Money Printer Base"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsPrinter = true
ENT.LongRemove = true

/*
ENT.sparking = false
ENT.IsMoneyPrinter = true
ENT.model = "models/cg/money_printer/money_printer.mdl"
ENT.damage = 200
ENT.DisplayName = "Normal"
*/

DarkRP.PrinterPlugins = {
	["Master"] = 2600,
	["VIP"] = 1500,
	["Extra"] = 600,
	["Gang"] = 400,
}

-- StoredMoneyBonus / GetHourBonus (keep in sync with CreateMoneybag order: hour, then stored).
local PRINTER_BONUS_FRAC_PER_TIER = 0.015
local PRINTER_BONUS_TIER_CAP = 5
local PRINTER_STORED_MONEY_PER_TIER = 100000

if DarkRP and DarkRP.AddNotifyType then
	DarkRP.AddNotifyType("Printer", Color(140, 200, 120))
end

local BASE_MONEY_COUNT = 2600

ENT.MinTimer = 60
ENT.SeizeReward = 6000
ENT.MoneyCount = BASE_MONEY_COUNT

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "Power")
	self:NetworkVar("Int", 1, "StoredMoney")
	self:NetworkVar("Int", 2, "LastPrint")
	self:NetworkVar("Int", 3, "StartTime")
	self:NetworkVar("Bool", 0, "Master")
	self:NetworkVar("Bool", 1, "VIP")
	self:NetworkVar("Bool", 2, "Extra")
	self:NetworkVar("Bool", 3, "Gang")
	self:NetworkVar("Bool", 4, "CPU")
	self:NetworkVar("Bool", 5, "Carried")
	self:NetworkVar("Bool", 6, "Destructing")
	self:NetworkVar("Bool", 7, "GoldCPU")
end

function ENT:GetRate()
	-- Base print interval 10 minutes; CPU / rack reductions keep the same fraction of base as the old 5-minute tuning (40/300 and 5/300 per cooling level).
	local rate = 600
	if self:GetCPU() then rate = rate - 80 end
	if self:GetGoldCPU() then rate = rate - 80 end
	local printerRack = self:GetParent()
	if IsValid(printerRack) and printerRack:GetClass() == "printr_rack" then
		local coolingUpgradeLevel = printerRack:GetUpgradeCoolingLevel()
		rate = rate - (coolingUpgradeLevel * 10) -- max 50 seconds faster for any printers in an upgraded rack (same 25/300 of old base)
	end
	return rate
end

function ENT:StoredMoneyBonus()
	local hunnids = math.floor(self:GetStoredMoney() / PRINTER_STORED_MONEY_PER_TIER)
	return math.Clamp(hunnids, 0, PRINTER_BONUS_TIER_CAP) * PRINTER_BONUS_FRAC_PER_TIER, hunnids
end

function ENT:GetMinutesRunning()
	return math.Round((CurTime() - self:GetStartTime()) / 60)
end

function ENT:GetHourBonus()
	local hours = math.Clamp(math.floor(self:GetMinutesRunning() / 60), 0, PRINTER_BONUS_TIER_CAP)
	return hours * PRINTER_BONUS_FRAC_PER_TIER, hours
end

function ENT:GetPrinterScalingBonusNotifyMessage()
	local pct = PRINTER_BONUS_FRAC_PER_TIER * 100
	local maxTierFrac = PRINTER_BONUS_TIER_CAP * PRINTER_BONUS_FRAC_PER_TIER
	-- Hour then stored: at max tiers, multiplier is (1+h)(1+s) on pre-bonus pay; h and s each cap at maxTierFrac.
	local maxCombinedPct = ((1 + maxTierFrac) * (1 + maxTierFrac) - 1) * 100
	local tier = DarkRP.formatMoney(PRINTER_STORED_MONEY_PER_TIER)
	return string.format(
		"Bonuses: +%.1f%% per %s inside and +%.1f%% per hour since spawn (max combined +%.1f%%).",
		pct,
		tier,
		pct,
		maxCombinedPct
	)
end

function ENT:GetMoneyCount()
	local count = BASE_MONEY_COUNT
	for k, v in pairs(DarkRP.PrinterPlugins) do
		if self.dt[k] then
			count = count + v
		end
	end
	-- *10 not *5: base print interval was doubled (300s -> 600s), so per-print cash doubles to keep the same money per minute.
	return count * 10
end

function ENT:CanCarry(ply)
	return !ply:isCP() and !(self:GetParent() and self:GetParent():IsValid())
end

ENT.PluginIndexToName = {
	[0] = "VIP",
	[1] = "Master",
	[2] = "Extra",
	[3] = "Gang"
}

ENT.Plugins = {
	["Master"] = {cost =25000, color=Color(255, 20, 20, 245), index=1},
	["VIP"] = {cost = 50000, color=Color(255,105,180, 245), index=0},
	["Extra"] = {cost=15000, color=Color(255, 120, 20, 245), index=2},
	["Gang"] = {cost=20000, color=Color(0, 255, 20, 245), index=3},
}

local cp_bonus = 10000
function ENT:GetSeizeReward()
	local count = 3500
	for k, v in pairs(self.Plugins) do
		if self.dt[k] then
			count = count + (v.cost / 2)
		end
	end
	local bonus, hours = self:GetHourBonus()
	return count + self:GetStoredMoney() + (hours * cp_bonus)
end
