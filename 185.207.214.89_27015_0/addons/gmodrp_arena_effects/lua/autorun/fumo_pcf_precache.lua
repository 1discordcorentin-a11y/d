-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/autorun/fumo_pcf_precache.lua

game.AddParticles( "particles/flexparticles.pcf" )
game.AddParticles( "particles/pfx_redux.pcf" )
game.AddParticles( "particles/cruel_base.pcf" )

local particleName = {
--
	"Grav_curve", --
	"[4]arcs_electric_2", --
	"[8]magic_portal*_rnd**", --
--
	"[4]matrix_core", --
	"[5]black_hole_mmicro", --
	"[8]orb_1", --
	"[6]gunfire_ar2", --
	"[9]colorful_trail_1", --
	"[8]magic_flame", --
	"[1]flametrail", --
	"[1]_campfire_blue", -- FIND EMBER
	"[1]groundflame", --
	"[1]_campfire_green", -- FIND EMBER
	"[1]_campfire_purple", -- FIND EMBER
	"[1]_campfire_red", -- FIND EMBER
	"[2]acid_ground", --
	"[5]_cursed_aura", --
	"[1]_electro_aura_purple", --
	"[2]_fire_aura", --
	"[3]_green_energy", --
	"[4]_golden_energy", --
	"[3]_healing_buff" --
--
}

for _,v in ipairs( particleName ) do PrecacheParticleSystem( v ) end
