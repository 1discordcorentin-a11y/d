-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/mortar_fire_shell/shared.lua
ENT.Type            = "anim"
ENT.Base            = "base_entity"
ENT.PrintName       = "Frappe Napalm"
ENT.Spawnable       = false
ENT.AdminOnly       = true
ENT.Category        = "Projet Patate"
ENT.IconOverride    = "riteunn/mortar_icon_fire.png"

ENT.explosionDamage = 10
ENT.explosionRadius = (KMAS and KMAS.convert) and KMAS.convert.meterToHammerunit(35) or 1300
ENT.timeToImpactSound = 1.95

