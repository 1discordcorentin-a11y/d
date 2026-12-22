-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_kmas_core.lua
local function load()
if SERVER then AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_kmas_core.lua") end
KMAS = KMAS or {}
KMAS.Config = KMAS.Config or {}

KMAS.Config.GlobalDebug = false

KMAS.Config.mortarHE = {
    explosionDamage = 500,
    explosionRadius = 25 * 39.37,
}

  KMAS.Config.artilleryHE = {
    explosionDamage = 10000,
    explosionRadius = 80 * 39.37,
    blastPush = 1000,
}

KMAS.convert = KMAS.convert or {}
function KMAS.convert.meterToHammerunit(meter)
    return (tonumber(meter or 0) or 0) * 39.37
end

function KMAS.convert.hammerunitToMeter(hu)
    return (tonumber(hu or 0) or 0) / 39.37
end

KMAS.utils = KMAS.utils or {}
function KMAS.utils.generateRandomOffset(maxOffset)
    maxOffset = math.abs(tonumber(maxOffset or 0) or 0)
    return math.Rand(-maxOffset, maxOffset)
end

function KMAS.debugPrint(level, msg)
    if KMAS.Config.GlobalDebug then print("[KMAS " .. level .. "] " .. msg) end
end

local particles = {
    "particles/h-500lb.pcf",
    "particles/h_rustracers_cardamage.pcf",
    "particles/doi_explosion_fx_new.pcf",
    "particles/doi_explosion_fx.pcf",
    "particles/doi_explosions_smoke.pcf",
    "particles/explodey.pcf",
    "particles/vman_explosion.pcf"
}
for _, p in ipairs(particles) do
    if file.Exists(p, "GAME") then game.AddParticles(p) end
end

if CLIENT then

    local systems = {
        "h_500lb",
        "doi_smoke_artillery",
        "h_rustracers_carexplosion",
        "full_explode",
        "dusty_explosion_shockwave"
    }
    for _, s in ipairs(systems) do
        PrecacheParticleSystem(s)
    end
end

end
load()
return true

