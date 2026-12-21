-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/spawned_money/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Spawned Money"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "amount")
	self:NetworkVar("Int", 1, "CashPreview") -- Display only: -1 hides the bag; positive values preview a drop or merge.

	--[[if SERVER then
		self:NetworkVarNotify("amount", function(self, str, old, new)
			self:SetSkin((new >= 500 and 5) or (new >= 100 and 4) or (new >= 50 and 3) or (new >= 20 and 2) or (new >= 10 and 1) or 0)
		end)
	end]]
end

