-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/shared/sh_cod2019_effects.lua
-- Add and precache particles.
local particlefiles = {
    "mw2019_effects.pcf",
    "mw2019_rockettrail.pcf",
    "mw2019_explosions_pak.pcf",
}

for k, v in pairs(particlefiles) do
    game.AddParticles("particles/"..v)
end

local particlenames = {
    "thermite_thrown_trail",
    "smoke_thrown_trail",
    "grenadetrail",
    "rockettrail",
    "smoketrail",
    "weapon_molotov_fp",
    "Generic_explo_emp",
    "Generic_explo_flash",
    "Generic_explo_vhigh",
    "Generic_explo_high",
    "Generic_explo_mid",
    "Generic_explo_tiny"
}

for k, v in pairs(particlenames) do
    PrecacheParticleSystem(v)
end

