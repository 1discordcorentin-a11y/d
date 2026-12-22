-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/ent_hexa_reactor/cl_init.lua
include("shared.lua")
if not CORAL_EMITTER_MK3 then include("pp/equipment/modules/shield_generator/emitter_mk3_model.lua") end

local MELT = {
    Z     = 34,
    SCALE = 0.22,
    GROW  = 0.25,
}

local COOL = {
    LENS_Z  = 17.64,
    Z       = 46,
    SCALE   = 0.10,
    SPIN    = 42,

    RAYS    = 40,
    RAY_W   = 1.0,
    RAY_A   = 14,
    RAY_A_MID = 40,
    CORE_W  = 2.6,
    CORE_A  = 90,
    GLOW    = 9,
    GLOW_A  = 150,
    W       = 170,
    H       = 70,

    COLOR   = Color(255, 170, 60),
}
local COOL_BEAM = Material("trails/laser")
local COOL_GLOW = Material("sprites/light_glow02_add")

local function CoolRand(n)
    return (math.sin(n * 12.9898) * 43758.5453) % 1
end

local function CoolFaceAxes(dir)
    local ang = dir:Angle()
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    return ang:Forward(), ang:Right()
end

function ENT:Initialize()

    self:SetRenderBounds(Vector(-40, -40, -2), Vector(40, 40, 64))
end

function ENT:Draw()
    if CORAL_EMITTER_MK3 and CORAL_EMITTER_MK3.DrawOpaque
       and CORAL_EMITTER_MK3.DrawOpaque(self) then return end
    self:DrawModel()
end

function ENT:DrawMeltdownWarning()
    local dur = self.MELTDOWN_TIME or 3.5
    local now = CurTime()
    local t   = math.Clamp((now - self:GetMeltdownStart()) / dur, 0, 1)

    local grow  = math.Clamp(t / MELT.GROW, 0, 1)
    local beat  = 0.5 + 0.5 * math.abs(math.sin(now * (6 + 14 * t)))
    local alpha = math.floor(255 * grow * (0.45 + 0.55 * beat))
    if alpha < 4 then return end

    local pos = self:LocalToWorld(Vector(0, 0, MELT.Z))
    local ang = (EyePos() - pos):Angle()
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    if PP and PP.UI then
        PP.UI.World.ReactorSignal(pos,ang,MELT.SCALE*(0.55+0.45*grow),{meltdown=true,alpha=alpha})
    end
end

function ENT:DrawCooldownFace(pos, dir, left, total, alpha)
    local ang = dir:Angle()
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    if PP and PP.UI then
        PP.UI.World.ReactorSignal(pos,ang,COOL.SCALE,{left=left,total=total,alpha=alpha})
    end
end

function ENT:DrawCooldownHologram()
    local left = self:GetCooldownEnd() - CurTime()
    if left <= 0 then return end

    local total = self.BREACH_COOLDOWN or 25

    local fade  = math.min(1, math.min(left, total - left) / 0.6)
    local alpha = math.floor(235 * math.Clamp(fade, 0, 1))
    if alpha < 4 then return end

    local now = CurTime()
    local lens = self:LocalToWorld(Vector(0, 0, COOL.LENS_Z))
    local base = self:LocalToWorld(Vector(0, 0, COOL.Z))
    local c    = COOL.COLOR

    local dir = Angle(0, now * COOL.SPIN, 0):Forward()

    local flick = 0.82 + 0.18 * math.sin(now * 11.3) * math.sin(now * 4.1)

    local fwd, rgt = CoolFaceAxes(dir)
    local botY = COOL.H * COOL.SCALE
    local halfW = COOL.W * COOL.SCALE

    render.SetMaterial(COOL_BEAM)
    local seed = math.floor(now * 7)
    for i = 0, COOL.RAYS do
        local t   = i / COOL.RAYS
        local tip = base + fwd * ((t * 2 - 1) * halfW) + rgt * botY

        local mid = 1 - math.abs(t - 0.5) * 2
        local fl  = 0.45 + 0.55 * CoolRand(seed + i * 13)
        local a   = (COOL.RAY_A * fl + COOL.RAY_A_MID * mid) * flick * (alpha / 235)
        render.DrawBeam(lens, tip, COOL.RAY_W, 0, 1, Color(c.r, c.g, c.b, a))
    end

    render.DrawBeam(lens, base + rgt * botY, COOL.CORE_W, 0, 1,
        Color(255, 255, 255, COOL.CORE_A * flick * (alpha / 235)))

    render.SetMaterial(COOL_GLOW)
    render.DrawSprite(lens, COOL.GLOW, COOL.GLOW,
        Color(c.r, c.g, c.b, COOL.GLOW_A * flick * (alpha / 235)))

    self:DrawCooldownFace(base, dir,  left, total, alpha)
    self:DrawCooldownFace(base, -dir, left, total, alpha)
end

function ENT:DrawTranslucent()
    if CORAL_EMITTER_MK3 and CORAL_EMITTER_MK3.DrawTranslucent then
        CORAL_EMITTER_MK3.DrawTranslucent(self)
    end

    if render.GetRenderTarget() ~= nil then return end

    if self:GetMeltdown() then
        self:DrawMeltdownWarning()
    else

        local dome = self:GetDome()
        if not IsValid(dome) or dome:GetShieldState() ~= dome.STATE_ACTIVE then
            self:DrawCooldownHologram()
        end
    end
end

