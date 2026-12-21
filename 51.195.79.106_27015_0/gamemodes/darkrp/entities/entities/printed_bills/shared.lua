-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printed_bills/shared.lua
ENT.Base = "nx_item"
ENT.Type = "anim"
ENT.PrintName = CLIENT and DarkRP.getPhrase("counterfeit_money") or "Counterfeit Money"
ENT.Model = "models/grinchfox/rp/euro.mdl"
ENT.Skin = 4
ENT.CanPocket = true
ENT.MaxStack = 10000
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "count")
end

