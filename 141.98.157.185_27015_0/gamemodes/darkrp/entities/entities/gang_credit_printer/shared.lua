-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gang_credit_printer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gang Credit Printer"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsGangPrinter = true
ENT.NoRemove = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Time = Cloud.TestMode && 30 || 3600

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "GangID")
	self:NetworkVar("Int", 1, "Credits")
	self:NetworkVar("Int", 2, "NextPrint")
	self:NetworkVar("Bool", 0, "Carried")
	self:NetworkVar("Bool", 1, "CPU")
	self:NetworkVar("Float", 0, "LastPrint")
end

function ENT:CanCarry(ply)
	return !ply:isCP() && !ply.GangCreditWithdraw && !self.WithdrawInProgress
end

local base = 50000
function ENT:GetSeizeReward()
	local per_credit = (Gangs.Config.CreditToCash * 1.5)
	return base + (self:GetCredits() * per_credit)
end

local challenges = {
	["gang_printer_destroyed"] = {
        hook = "GangPrinter.Destroyed",
        name = "Destroy %s gang printers.",
		customCheck = function(ply, ent, gang_id) return !ply:GetGangID() || ply:GetGangID() && ply:GetGangID() != gang_id end,
        reward = 30,
		tiers = {
            [1] = 10,
            [2] = 25,
            [3] = 50,
			[4] = 100,
			[5] = 250
        },
		category = "Misc",
        goal = 100
    }
}

for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 
