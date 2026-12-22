-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/pp_shop_vendor/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Magasin"
ENT.Category = "Projet Patate"
ENT.Spawnable = true
ENT.AdminOnly = false
if CLIENT and file.Exists("materials/entities/pp_cards/pp_shop_vendor.png", "GAME") then
    ENT.IconOverride = "entities/pp_cards/pp_shop_vendor.png"
end
ENT.AutomaticFrameAdvance = false

