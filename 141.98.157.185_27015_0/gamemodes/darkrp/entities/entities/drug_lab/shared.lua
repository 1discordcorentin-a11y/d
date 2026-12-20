-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/drug_lab/shared.lua
ENT.Base = "lab_base"
ENT.PrintName = "Drug Lab"
ENT.Spawnable = true
ENT.SalePrice = 10000
ENT.HP = 300
ENT.Model = "models/props_lab/crematorcase.mdl"
ENT.CanSetPrice = false
ENT.itemPhrase = DarkRP.getPhrase("drugs")
ENT.labPhrase = DarkRP.getPhrase("drug_lab")

function ENT:initVars()
    self.initialPrice = 100
    self.noIncome = true
    self.camMul = -39
end
