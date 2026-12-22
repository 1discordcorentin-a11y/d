-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/artillery_he/shared.lua
ENT.Type			=	"anim"
ENT.Base			=	"base_entity"
ENT.PrintName		=	"Frappe 500 kg"
ENT.Spawnable		=	false
ENT.AdminOnly       =   true
ENT.Category 		=   "Projet Patate"
ENT.IconOverride    =   "riteunn/arti_icon_explosif.png"
ENT.isFirstCollide  =   false
ENT.explosionDamage =   1000
ENT.explosionRadius =   (KMAS and KMAS.convert) and KMAS.convert.meterToHammerunit(35) or 1300

