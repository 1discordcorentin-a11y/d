-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/crypto_miner/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Crypto Miner"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsCryptoMiner = true
ENT.Seconds = 10 //Crypto.MinerSeconds

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("String", 0, "Symbol")
    self:NetworkVar("Float", 0, "Amount")
    self:NetworkVar("Float", 1, "Rate")
    self:NetworkVar("Float", 2, "LastMine")
    self:NetworkVar("Bool", 0, "Crashed")
    self:NetworkVar("Bool", 1, "Boosted")
end
