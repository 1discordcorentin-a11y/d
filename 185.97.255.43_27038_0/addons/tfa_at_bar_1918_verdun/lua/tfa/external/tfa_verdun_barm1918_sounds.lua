-- oink.industries
-- lua source: addons/tfa_at_bar_1918_verdun/lua/tfa/external/tfa_verdun_barm1918_sounds.lua
local path = "weapons/tfa_verdun_bar1918/"
local pref = "TFA_VERDUN_BAR1918"
local hudcolor = Color(255, 255, 255, 255)

sound.Add( {
	name = "TFA_VERDUN_BAR1918.1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 93,
	pitch = { 100 },
	sound = {"weapons/tfa_verdun_bar1918/bar-1.wav", "weapons/tfa_verdun_bar1918/bar-2.wav", "weapons/tfa_verdun_bar1918/bar-3.wav"}
} )

TFA.AddWeaponSound(pref .. ".Magrelease", path .. "bar1918_magrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "bar1918_magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "bar1918_magin.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "bar1918_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "bar1918_boltback.wav")
TFA.AddWeaponSound(pref .. ".MagHit", path .. "bar1918_maghit.wav")

if killicon and killicon.Add then
	killicon.Add("tfa_coldwar_stoner63a", "vgui/hud/tfa_coldwar_stoner63a", hudcolor)
end
