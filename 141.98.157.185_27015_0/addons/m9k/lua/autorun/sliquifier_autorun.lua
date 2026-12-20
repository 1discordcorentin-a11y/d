-- oink.industries
-- lua source: addons/m9k/lua/autorun/sliquifier_autorun.lua
--AddCSLuaFile("autorun/particle_additions.lua")

if CLIENT then
	local hudcolor = Color(255, 255, 255, 255)
	killicon.Add("m9k_sliquifier", "vgui/hud/m9k_sliquifier", hudcolor)
end



game.AddParticles("particles/sliquifier.pcf")
PrecacheParticleSystem("slipgun_muzzle")
PrecacheParticleSystem("slipgun_blob")
PrecacheParticleSystem("slipgun_impact")
PrecacheParticleSystem("slipgun_floorgoo")
PrecacheParticleSystem("slipgun_pop")

PrecacheParticleSystem("slipgun_muzzle_pap")
PrecacheParticleSystem("slipgun_blob_pap")
PrecacheParticleSystem("slipgun_impact_pap")
PrecacheParticleSystem("slipgun_floorgoo_pap")
PrecacheParticleSystem("slipgun_pop_pap")

--PrecacheParticleSystem("slipgun_muzzle_white")
--PrecacheParticleSystem("slipgun_blob_white")
--PrecacheParticleSystem("slipgun_floorgoo_white") -- Uncomment these to make the funny available.
--PrecacheParticleSystem("slipgun_impact_white")

PrecacheParticleSystem("acidgat_explode")

game.AddParticles("particles/thundergun_smokering.pcf")
	PrecacheParticleSystem("thundergun_smokerings")
	PrecacheParticleSystem("thundergun_clouds2")
	PrecacheParticleSystem("thundergun_vm_steam")

-- -tools -nop4

sound.Add(
{
    name = "Weapon_Slipgun.Insert",
    channel = CHAN_WEAPON,
    volume = 0.4,
    soundlevel = 60,
    sound = "weapons/slipgun/reload_insert.ogg"
})
sound.Add(
{
    name = "Weapon_Slipgun.Eject",
    channel = CHAN_WEAPON,
    volume = 0.6,
    soundlevel = 60,
    sound = "weapons/slipgun/reload_eject.ogg"
})
sound.Add(
{
    name = "Weapon_Slipgun.Ready",
    channel = CHAN_WEAPON,
    volume = 0.6,
    soundlevel = 60,
    sound = "weapons/slipgun/reload_plunge.ogg"
})
sound.Add(
{
    name = "Weapon_Slipgun.Raise",
    channel = CHAN_WEAPON,
    volume = 0.6,
    soundlevel = 60,
    sound = "weapons/slipgun/slipgun_raise.ogg"
})
