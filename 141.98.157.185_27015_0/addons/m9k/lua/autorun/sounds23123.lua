-- oink.industries
-- lua source: addons/m9k/lua/autorun/sounds23123.lua
-- Minimal soundscripts + kill-feed icons for the two extracted weapons:
--   m9k_akval (AK VAL)            -> fire sound "rpk.single"
--   m9k_mx4   (Beretta MX4 STORM) -> fire sound "TMP.Single"
-- The in-hand weapon-select icons are loaded by the base from
-- materials/vgui/hud/<class>.vtf (m9k_akval.vtf / m9k_mx4.vtf).

local icol = Color(255, 255, 255, 255)

if CLIENT then
	killicon.Add("m9k_akval", "vgui/hud/m9k_akval", icol)
	killicon.Add("m9k_mx4",   "vgui/hud/m9k_mx4",   icol)
end

-- AK VAL primary fire
sound.Add({
	name    = "rpk.single",
	channel = CHAN_ITEM,
	volume  = 1.0,
	sound   = "weapons/RPK2/m249-2.wav"
})

-- Beretta MX4 STORM primary fire
sound.Add({
	name    = "TMP.Single",
	channel = CHAN_ITEM,
	volume  = 1.0,
	sound   = "weapons/stormdan/mx4/shoot1.wav"
})

