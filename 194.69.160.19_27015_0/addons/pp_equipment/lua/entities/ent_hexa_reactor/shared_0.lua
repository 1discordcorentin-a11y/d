-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/ent_hexa_reactor/shared.lua
ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"

ENT.PrintName = "Réacteur Hexa-Core"
ENT.Author    = "Noblesse Oblige & ALLMIND-Aux"
ENT.Category  = "Hexa-Core"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.WireDebugName = "Hexa-Core Reactor"

ENT.MODEL          = "models/shield/emitter_mk3.mdl"
ENT.FALLBACK_MODEL = "models/props_combine/combine_mine01.mdl"

ENT.DOME_ORIGIN_Z = 12.00

ENT.MAX_HEALTH = 1000

ENT.SPINUP_TIME = 1.8

ENT.BREACH_COST = 250

ENT.BREACH_COOLDOWN = 25

ENT.HOLD_TIME = 0.7

ENT.CORE_WARN_THR  = 0.50
ENT.CORE_ALERT_THR = 0.25

ENT.MELTDOWN_TIME = 3.5

ENT.BASE_SHIELD_RADIUS = 197

function ENT:SetupDataTables()
    self:NetworkVar("Bool",   0, "Deployed")
    self:NetworkVar("Bool",   1, "SpinningUp")
    self:NetworkVar("Bool",   2, "Meltdown")
    self:NetworkVar("Float",  3, "MeltdownStart")

    self:NetworkVar("Float",  4, "CooldownEnd")
    self:NetworkVar("Entity", 0, "Dome")
    self:NetworkVar("Float",  0, "Integrity")
    self:NetworkVar("Float",  1, "Load")

    self:NetworkVar("Float",  2, "CoreHealth")

    self:NetworkVar("Int",    0, "ShieldRadius")

    self:NetworkVar("Int",    1, "FieldProfileID")
end

