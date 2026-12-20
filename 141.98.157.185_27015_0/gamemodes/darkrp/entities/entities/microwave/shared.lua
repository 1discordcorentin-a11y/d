-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/microwave/shared.lua
ENT.Base = "lab_base"
ENT.PrintName = "Microwave"

function ENT:initVars()
    self.model = "models/props/cs_office/microwave.mdl"
    self.initialPrice = GAMEMODE.Config.microwavefoodcost
    self.labPhrase = DarkRP.getPhrase("microwave")
    self.itemPhrase = string.lower(DarkRP.getPhrase("food"))
end

