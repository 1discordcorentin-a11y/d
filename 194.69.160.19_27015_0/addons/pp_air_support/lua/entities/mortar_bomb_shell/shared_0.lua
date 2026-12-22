-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/mortar_bomb_shell/shared.lua
ENT.Type            = "anim"
ENT.Base            = "base_entity"
ENT.PrintName       = "Frappe HE"
ENT.Spawnable       = false
ENT.AdminOnly       = true
ENT.Category        = "Projet Patate"
ENT.IconOverride    = "riteunn/mortar_icon_explosif.png"

ENT.explosionDamage = 50

ENT.explosionRadius = (KMAS and KMAS.convert) and KMAS.convert.meterToHammerunit(25) or 1000
ENT.timeToImpactSound = 1.95

