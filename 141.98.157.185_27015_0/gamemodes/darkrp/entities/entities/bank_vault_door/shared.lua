-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/bank_vault_door/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bank Vault"
ENT.Author = "Cloud"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.Model = "models/cg/vault/vault.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "VaultOpen")
	self:NetworkVar("Float", 0, "NextDrillTime")
	self:NetworkVar("Float", 1, "OpenUntil")
	self:NetworkVar("Int", 0, "StoredTotal")
end

