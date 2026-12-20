-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr_rack/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Money Printer Rack"
ENT.Author = "godofwar"
ENT.Category = "GoDofWaR"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsPrinter = false
ENT.LongRemove = false
ENT.CanHack = true
ENT.RackMaxHealth = 1000
ENT.RepairCost = 200000

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "Power")
	self:NetworkVar("Int", 1, "MoneyPool")
	self:NetworkVar("Int", 2, "UpgradePowerLevel")
	self:NetworkVar("Int", 3, "UpgradeCoolingLevel")
	self:NetworkVar("Int", 4, "UpgradeSoundIsolationLevel")
	self:NetworkVar("Int", 5, "UpgradeSecurityLevel")
	self:NetworkVar("Int", 6, "UpgradeInsuranceLevel")
	self:NetworkVar("Int", 7, "UpgradeRemoteManagement")
	self:NetworkVar("Int", 8, "OfflinePrinters")
	self:NetworkVar("Bool", 0, "Hacked")
	self:NetworkVar("Entity", 1, "Hacker")
	self:NetworkVar("Int", 9, "BankerMoney")
	self:NetworkVar("Int", 10, "BankerRate")
	self:NetworkVar("Bool", 1, "Locked")
end

ENT.UpgradeIndexToName = {
	[0] = "UpgradePowerLevel",
	[1] = "UpgradeCoolingLevel",
	[2] = "UpgradeSoundIsolationLevel",
	[3] = "UpgradeSecurityLevel",
	[4] = "UpgradeInsuranceLevel",
	[5] = "UpgradeRemoteManagement",
}

ENT.Upgrades = {
	["UpgradePowerLevel"] = {index = 0, cost = 20000, levels = 5, name = "Power", desc = "Increase the power capacity of the printer rack by 300.\nMax power at level 5 is 3000."},
	["UpgradeCoolingLevel"] = {index = 1, cost = 10000, levels = 5, name = "Cooling", desc = "Install better cooling fans to keep the rack from overheating (also increases printing speed)\nEach level makes the printers print 5 seconds faster."},
	["UpgradeSoundIsolationLevel"] = {index = 2, cost = 5000, levels = 5, name = "Sound Isolation", desc = "Reduce the sound the printers make by 20%\nYes, you can go completely silent, but is it worth it?"},
	["UpgradeSecurityLevel"] = {index = 3, cost = 50000, levels = 5, name = "Security", desc = "Make it harder for raiders to get root access by implementing 2FA and strict firewall rules.\nEach level increases the time it takes to hack by 12 seconds.\nLevel 1 also unlocks the \"Lock\" feature where other bankers will not have access to this rack.\nLevel 3 also unlocks making a raider wanted on a successful hack."},
	["UpgradeInsuranceLevel"] = {index = 4, cost = 20000, levels = 5, name = "Insurance", desc = "Cloud Gaming Banking Insurance is your #1 insurance provider for all your printing needs, we'll keep a portion of your money safe in case of a raid.\nEach level secures 5% of the printers' balance and Banker Pot.\nYou can insure up to 25% of all balances, but it'll cost ya!"},
	["UpgradeRemoteManagement"] = {index = 5, cost = 100000, levels = 1, name = "Remote Management", desc = "Becaue no one wants to walk back & forth from the counter?\nUse !remotebank to manage this rack remotely"},
}

function ENT:GetMaxPower()
	return 1500 + (self:GetUpgradePowerLevel() * 300)
end
