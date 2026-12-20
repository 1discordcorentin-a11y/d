-- oink.industries
-- lua source: lua/tfa/external/tfa_ins2_aug_a3.lua
local path = "/nb_aug_a3/"
local pref = "TFA_INS2_AUG_A3"

TFA.AddFireSound(pref .. ".1", path .. "fire.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "fire_sup.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Boltback", path .. "boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Empty", path .. "empty.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "magrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "magin.wav")
TFA.AddWeaponSound(pref .. ".Rattle", path .. "rattle.wav")
TFA.AddWeaponSound(pref .. ".MagoutRattle", path .. "magout_rattle.wav")

