-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/lab_base/shared.lua
ENT.Type = "anim"
ENT.Base = "base_destroyable_ent"
ENT.PrintName = "Lab"
ENT.Author = "DarkRP Developers"
ENT.Spawnable = true 
ENT.CanSetPrice = true
ENT.Explode = true

-- These are variables that should be set in entities that base from this
ENT.model = ""
ENT.initialPrice = 0
ENT.labPhrase = ""
ENT.itemPhrase = ""
ENT.noIncome = false
ENT.camMul = -30
ENT.blastRadius = 200
ENT.blastDamage = 200

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:initVars()
    -- Implement this to set the above variables
end

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
end
