-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/pp_ammo_crate/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Caisse de munitions"
ENT.Author = "Projet Patate"
ENT.Category = "Projet Patate"

local crateConfig = PP_Core and PP_Core.Config and PP_Core.Config.AmmoCrate or {}
ENT.Spawnable = crateConfig.Enabled ~= false and crateConfig.Spawnable ~= false
ENT.AdminOnly = crateConfig.AdminOnly ~= false

function ENT:SetupDataTables()
end

