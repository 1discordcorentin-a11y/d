-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/ent_coral_shield/shared.lua
AddCSLuaFile()

CORAL_SHIELD_REGISTRY = CORAL_SHIELD_REGISTRY or {}

local function invalidateShieldRegistry()
    if SERVER then CORAL_SHIELD_REGISTRY_REVISION = (CORAL_SHIELD_REGISTRY_REVISION or 0) + 1 end
end

local function onShieldStateChanged(ent, _, previous, current)
    local active = ent.STATE_ACTIVE
    if (previous == active) ~= (current == active) and CORAL_SHIELD_REGISTRY[ent] then
        invalidateShieldRegistry()
    end
end

ENT.Type        = "anim"
ENT.Base        = "base_anim"

ENT.PrintName   = "Générateur de bouclier Hexa-Core"
ENT.Author      = "Noblesse Oblige & ALLMIND-Aux"
ENT.Category    = "Hexa-Core"

ENT.Spawnable      = false
ENT.AdminSpawnable = false

ENT.Model = "models/hunter/plates/plate025x025.mdl"

ENT.RenderGroup = RENDERGROUP_BOTH

ENT.MAX_HP            = 1500
ENT.NPC_DAMAGE_SCALE  = 0.5
ENT.REACTOR_MAX_HP    = 5000
ENT.DEPLOY_DURATION   = 60

local DEFAULT_SHIELD_RADIUS = 197

ENT.BASE_RADIUS = DEFAULT_SHIELD_RADIUS
ENT.SHIELD_RADIUS     = DEFAULT_SHIELD_RADIUS

ENT.REACTOR_FX_Z      = 9

ENT.RECHARGE_RESERVOIR_MAX  = 100
ENT.RECHARGE_RATE_PS        = 5
ENT.RECHARGE_INTERVAL       = 0.2

local CV_FLAGS = bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED)

local CV_DURATION = CreateConVar("hexashield_duration", "60", CV_FLAGS,
    "Compatibility setting. Deployable shield uptime is fixed to 60 seconds.", 60, 60)

local CV_DMG_SCALE = CreateConVar("hexashield_damage_scale", "1", CV_FLAGS,
    "How much battery absorbed damage costs. Lower is tougher. Default 1.", 0, 10)

local CV_REGEN_SCALE = CreateConVar("hexareactor_regen_scale", "1", CV_FLAGS,
    "Multiplies how fast a Palisade field rebuilds. 0 stops it. Default 1.", 0, 10)

ENT.REACTOR_RESIST   = 0.65

ENT.REGEN_FLOOR_PS   = 50
ENT.REGEN_DPS_CUTOFF = 500
ENT.REGEN_WINDOW     = 1.0

function ENT:GetDamageLoad()
    local recent = self.recentDamage or 0
    if recent > 0 and (CurTime() - (self.recentDamageT or 0)) > self.REGEN_WINDOW then
        recent = 0
        self.recentDamage = 0
    end
    return math.Clamp((recent / self.REGEN_WINDOW) / self.REGEN_DPS_CUTOFF, 0, 1)
end

function ENT:GetRegenPS()
    return self:RegenFromLoad(self:GetDamageLoad())
end

CORAL_FIELD_PROFILES = CORAL_FIELD_PROFILES or {
    { key = 1, name = "Hardened", cost = 0.7, regen = 60  },
    { key = 2, name = "Balanced", cost = 1.0, regen = 100 },
    { key = 3, name = "Reactive", cost = 1.4, regen = 160 },
}
CORAL_FIELD_PROFILE_DEFAULT = 2

ENT.FIELD_PROFILES        = CORAL_FIELD_PROFILES
ENT.FIELD_PROFILE_DEFAULT = CORAL_FIELD_PROFILE_DEFAULT

function ENT:GetFieldProfile()
    local k = self.GetFieldProfileID and self:GetFieldProfileID() or 0
    return self.FIELD_PROFILES[k] or self.FIELD_PROFILES[self.FIELD_PROFILE_DEFAULT]
end

function ENT:GetRegenMax()
    local prof = self:GetFieldProfile()
    return math.max(prof.regen, self.REGEN_FLOOR_PS) * CV_REGEN_SCALE:GetFloat()
end

function ENT:RegenFromLoad(load)
    local scale = CV_REGEN_SCALE:GetFloat()
    local floor = self.REGEN_FLOOR_PS * scale
    local top   = math.max(self:GetFieldProfile().regen * scale, floor)
    return floor + (top - floor) * (1 - math.Clamp(load, 0, 1))
end

function ENT:GetBatteryDrainPS()

    return 0
end

function ENT:GetShieldCapacityValue()
    local networked = self.GetShieldCapacity and self:GetShieldCapacity() or 0
    if networked > 0 then return networked end
    if self.reactorMode or self:GetNW2Bool("HexaReactorMode", false) then
        return self.REACTOR_MAX_HP
    end
    return self.MAX_HP
end

function ENT:GetRemainingRuntime()
    if self.reactorMode or self:GetNW2Bool("HexaReactorMode", false) then return 0 end
    local runtimeEnd = self.GetRuntimeEnd and self:GetRuntimeEnd() or 0
    if runtimeEnd <= 0 then return self.DEPLOY_DURATION end
    return math.max(0, runtimeEnd - CurTime())
end

function ENT:IsShieldSquadMember(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end

    local owner = self:GetShieldOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return false end
    if ply == owner then return true end

    local policy = PPGM and PPGM.RadioPolicy
    return policy and policy.IsSameSubSquad and policy:IsSameSubSquad(owner, ply) or false
end

function ENT:GetPlayerArmorLimit(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return 0 end

    local maximum = 0
    if isfunction(ply.GetMaxArmor) then
        maximum = tonumber(ply:GetMaxArmor()) or 0
    end
    if maximum <= 0 and ply.GetNW2Int then
        maximum = tonumber(ply:GetNW2Int("PP_MaxArmor", 0)) or 0
    end
    if maximum <= 0 then maximum = 100 end
    return math.max(0, math.floor(maximum))
end

function ENT:GetDamageScale()
    local s = CV_DMG_SCALE:GetFloat()
    if s < 0 then return 0 end
    return s
end

ENT.STATE_GRENADE = 0
ENT.STATE_ACTIVE  = 1
ENT.STATE_DYING   = 2
ENT.STATE_JAMMED  = 3

ENT.IMPACT_BATCH_BITS = 5
ENT.IMPACT_BATCH_MAX  = 31

function ENT:SetupDataTables()

    self:NetworkVar("Int", 0, "ShieldHP")

    self:NetworkVar("Int", 1, "ShieldState")

    self:NetworkVar("Float", 0, "DeployTime")

    self:NetworkVar("Float", 1, "RechargeReservoir")

    self:NetworkVar("Float", 2, "RuntimeEnd")

    self:NetworkVar("Entity", 0, "ShieldOwner")

    self:NetworkVar("Bool", 0, "DiedFromBattery")

    self:NetworkVar("Int", 2, "ShieldRadius")

    self:NetworkVar("Int", 3, "FieldProfileID")

    self:NetworkVar("Int", 4, "ShieldCapacity")
    if SERVER then self:NetworkVarNotify("ShieldState", onShieldStateChanged) end
end

function ENT:RegisterShield()
    CORAL_SHIELD_REGISTRY[self] = true
    invalidateShieldRegistry()
end

function ENT:UnregisterShield()
    CORAL_SHIELD_REGISTRY[self] = nil
    invalidateShieldRegistry()
end

hook.Add("OnReloaded", "CoralShield_RebuildRegistry", function()
    for _, ent in ipairs(ents.FindByClass("ent_coral_shield")) do
        if IsValid(ent) then
            CORAL_SHIELD_REGISTRY[ent] = true
            if SERVER then ent:NetworkVarNotify("ShieldState", onShieldStateChanged) end
        end
    end
    invalidateShieldRegistry()
end)

function ENT:ApplyRadius()
    local r = self:GetShieldRadius()
    if not r or r <= 0 then
        r = DEFAULT_SHIELD_RADIUS
    end
    self.SHIELD_RADIUS = r
    return r
end

