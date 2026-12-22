-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/artillery_se/shared.lua
ENT.Type            = "anim"
ENT.Base            = "base_entity"
ENT.PrintName       = "Frappe Fumigène"
ENT.Spawnable       = false
ENT.AdminOnly       = true
ENT.Category        = "Projet Patate"
ENT.IconOverride    = "riteunn/arti_icon_fire.png"

ENT.explosionDamage = 0

ENT.explosionRadius = (KMAS and KMAS.convert) and KMAS.convert.meterToHammerunit(0) or 0
ENT.timeToImpactSound = 1.95

