-- oink.industries
-- lua source: addons/tfa_at_jw_tti_tr_1_ultralight/lua/tfa/external/tfa_tti_ar_sound_v2.lua
local path = "DDM4"
local pref = "tfa_DDM4"
local hudcolor = Color(255, 80, 0, 191)

--TR1
TFA.AddFireSound("WM2_TTI_TR1.FP", "weapons/retex/mw2_m4_fp_a4.wav", false, ")" )
TFA.AddFireSound("WM2_TTI_TR1.loop1", "weapons/retex/mw2_m4_loop_a4.wav", false, ")" )
TFA.AddFireSound("WM2_TTI_TR1.loop2", "weapons/retex/mw2_m4_tail_a4.wav", false, ")" )

--CA415
TFA.AddFireSound("WM2_chimeri.FP", { "weapons/retex/mw2_chimeri_fp1_s.wav", "weapons/retex/mw2_chimeri_fp2_s.wav", "weapons/retex/mw2_chimeri_fp3_s.wav", }, false, ")" )
TFA.AddFireSound("WM2_chimeri.loop1", "weapons/retex/mw2_chimeri_loop_s.wav", false, ")" )
TFA.AddFireSound("WM2_chimeri.loop2", "weapons/retex/mw2_chimeri_tail_s.wav", false, ")" )

sound.Add( {
    name = "WM2_415_UGRIClipIn",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    --sound =  { "weapons/UGRI_mag_in1.wav", "weapons/UGRI_mag_in2.wav", "weapons/UGRI_mag_in3.wav", }
	sound =  { "weapons/UGRI_mag_in1.ogg", "weapons/UGRI_mag_in2.ogg", "weapons/UGRI_mag_in3.ogg", }
} )

sound.Add( {
    name = "WM2_415_UGRIClipOUT",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    --sound =  { "weapons/UGRI_mag_out1.wav", "weapons/UGRI_mag_out2.wav", "weapons/UGRI_mag_out3.wav", }
	sound =  { "weapons/UGRI_mag_out1.ogg", "weapons/UGRI_mag_out2.ogg", "weapons/UGRI_mag_out3.ogg", }
} )

sound.Add( {
    name = "WM2_415_TFA.UGRI.BASH",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/melee_attack_gun_med_plr_01.wav", "weapons/melee_attack_gun_med_plr_02.wav", "weapons/melee_attack_gun_med_plr_03.wav", "weapons/melee_attack_gun_med_plr_04.wav", "weapons/melee_attack_gun_med_plr_05.wav", "weapons/melee_attack_gun_med_plr_06.wav", }
} )

sound.Add( {
    name = "WM2_415_TFA.UGRI.BASH.HIT.WORLD",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/bash_rifle_hit_world_01.wav", "weapons/bash_rifle_hit_world_02.wav", "weapons/bash_rifle_hit_world_03.wav", "weapons/bash_rifle_hit_world_04.wav", "weapons/bash_rifle_hit_world_05.wav", }
} )

sound.Add( {
    name = "WM2_415_TFA.UGRI.BASH.HIT",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/melee_character_gun_med_steel_plr_01.wav", "weapons/melee_character_gun_med_steel_plr_02.wav", "weapons/melee_character_gun_med_steel_plr_03.wav", "weapons/melee_character_gun_med_steel_plr_04.wav", "weapons/melee_character_gun_med_steel_plr_05.wav", }
} )


TFA.AddWeaponSound("WM2_415_TFA.UGRI.BOLT.BACK", "weapons/retex/m4_bolt_outs.wav")
TFA.AddWeaponSound("WM2_415_TFA.UGRI.BOLT.IN", "weapons/UGRI_bolt_in.wav")
TFA.AddWeaponSound("WM2_415_TFA.UGRI.BOLT.IN.FAST", "weapons/retex/m4_bolt_boltrelease.wav")
TFA.AddWeaponSound("WM2_415_TFA.UGRI.HAND.HIT", "weapons/UGRI_hand_hit.wav")
TFA.AddWeaponSound("WM2_415_TFA.UGRI.Mag", "weapons/UGRI_magrelease_button.wav")
TFA.AddWeaponSound("WM2_415_UGRIFullAutoButton", "weapons/UGRI_boltrelease.wav")
TFA.AddWeaponSound("WM2_415_UGRIempty", "weapons/UGRI_empty.wav")
TFA.AddWeaponSound("WM2_415_UGRIboltBack", "weapons/retex/m4_bolt_outs3.wav")
TFA.AddWeaponSound("WM2_415_UGRIboltForward", "weapons/retex/m4_bolt_in.wav")
TFA.AddWeaponSound("WM2_415_UGRIsf", "weapons/UGRI_fireselctor.wav")

--DEVL base
sound.Add( {
    name = "WM2_415_TFA_DEVL.IronIn",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/uni_ads_in_01.wav", "weapons/devl/base/thanksgrovez/uni_ads_in_02.wav", "weapons/devl/base/thanksgrovez/uni_ads_in_03.wav", "weapons/devl/base/thanksgrovez/uni_ads_in_04.wav", "weapons/devl/base/thanksgrovez/uni_ads_in_05.wav", "weapons/devl/base/thanksgrovez/uni_ads_in_06.wav" }
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.IronOut",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/uni_ads_out_01.wav" }
} )
sound.Add( {
    name = "WM2_415_DEVL_SUBSONIC.1",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 50,
    pitch = { 90, 110 },
    sound =  { "weapons/devl/base/thanksgrovez/cs5_subsonic.wav" }
} ) --The first of them, this was from a L4D2 mod, a McMillan CS5. Typically used for semi-auto weapons like Sniper rifles or handguns.
sound.Add( {
    name = "WM2_415_DEVL_SUBSONIC.5_LOW",
    channel = CHAN_STATIC,
    volume = 1.25,
    level = 50,
    pitch = { 99, 101 },
    sound =  { "weapons/devl/base/thanksgrovez/smc_val_1.wav", "weapons/devl/base/thanksgrovez/smc_val_1.wav", "weapons/devl/base/thanksgrovez/smc_val_1.wav", "weapons/devl/base/thanksgrovez/smc_val_2.wav" }
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.Draw",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/uni_weapon_draw_01.wav", "weapons/devl/base/thanksgrovez/uni_weapon_draw_02.wav", "weapons/devl/base/thanksgrovez/uni_weapon_draw_03.wav" }
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.GearMovement",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/gear_fast_stereo1.wav", "weapons/devl/base/thanksgrovez/gear_fast_stereo2.wav", "weapons/devl/base/thanksgrovez/gear_fast_stereo3.wav", "weapons/devl/base/thanksgrovez/gear_fast_stereo4.wav", "weapons/devl/base/thanksgrovez/gear_fast_stereo5.wav", "weapons/devl/base/thanksgrovez/gear_fast_stereo6.wav",  }
} )
sound.Add( {
    name = "WM2_415_TFA_EFT.Holster",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/retex/uni_weapon_holster.wav"  }
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.ClothMovement",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/generic_cloth_movement1.wav", "weapons/devl/base/thanksgrovez/generic_cloth_movement2.wav", "weapons/devl/base/thanksgrovez/generic_cloth_movement3.wav", "weapons/devl/base/thanksgrovez/generic_cloth_movement4.wav" }
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.MagPullout",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/weap_mag_pullout.wav"}
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.MagPullin",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/weap_magin_rig.wav", "weapons/devl/base/thanksgrovez/weap_magin_sbrosnik.wav"}
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.HandGrip",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/hand_grip1.wav", "weapons/devl/base/thanksgrovez/hand_grip2.wav", "weapons/devl/base/thanksgrovez/hand_grip3.wav", "weapons/devl/base/thanksgrovez/hand_grip4.wav", "weapons/devl/base/thanksgrovez/hand_grip5.wav", "weapons/devl/base/thanksgrovez/hand_grip6.wav", "weapons/devl/base/thanksgrovez/hand_grip7.wav" }
} )
sound.Add( {
    name = "WM2_415_TFA_DEVL.MagDrop",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 100,
    pitch = { 98, 102 },
    sound =  { "weapons/devl/base/thanksgrovez/weap_magdrop_plastic.wav"}
} )



--retex
TFA.AddWeaponSound("AzusaM4.IronIn",  "weapons/retex/zoom_in_01.wav", "weapons/retex/zoom_in_02.wav", "weapons/retex/zoom_in_03.wav")
TFA.AddWeaponSound("AzusaM4.IronOut",  "weapons/retex/zoom_out_01.wav", "weapons/retex/zoom_out_02.wav", "weapons/retex/zoom_out_03.wav")
TFA.AddWeaponSound("AzusaM4.Empty", "weapons/retex/highhi_m4sopmod_empty.wav")

--TR1 SP
sound.Add( {
    name = "WM2_TTI_TR1.SP",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 85,
    pitch = { 98, 102 },
    sound =  "weapons/retex/mw2_m4_sp.wav"
	--sound =  { "weapons/UGRI_mag_in1.ogg", "weapons/UGRI_mag_in2.ogg", "weapons/UGRI_mag_in3.ogg", }
} )

sound.Add( {
    name = "WM2_TTI_TR1.loop3",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 85,
    pitch = { 98, 102 },
    sound =  "weapons/retex/mw2_m4mod0_loop3a.wav"
	--sound =  { "weapons/UGRI_mag_out1.ogg", "weapons/UGRI_mag_out2.ogg", "weapons/UGRI_mag_out3.ogg", }
} )

sound.Add( {
    name = "WM2_TTI_TR1.loop4",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 85,
    pitch = { 98, 102 },
    sound =  "weapons/retex/mw2_m4mod0_loop4a.wav"
	--sound =  { "weapons/UGRI_mag_in1.ogg", "weapons/UGRI_mag_in2.ogg", "weapons/UGRI_mag_in3.ogg", }
} )

--CA415 SP
sound.Add( {
    name = "WM2_415.SP",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 85,
    pitch = { 98, 102 },
    sound =  "weapons/retex/mw2_m4_sp.wav"
	--sound =  { "weapons/UGRI_mag_in1.ogg", "weapons/UGRI_mag_in2.ogg", "weapons/UGRI_mag_in3.ogg", }
} )

sound.Add( {
    name = "WM2_415.loop3",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 85,
    pitch = { 98, 102 },
    sound =  "weapons/retex/mw2_m4_sp_loop.wav"
	--sound =  { "weapons/UGRI_mag_out1.ogg", "weapons/UGRI_mag_out2.ogg", "weapons/UGRI_mag_out3.ogg", }
} )

sound.Add( {
    name = "WM2_415.loop4",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 85,
    pitch = { 98, 102 },
    sound =  "weapons/retex/mw2_m4_sp_tail.wav"
	--sound =  { "weapons/UGRI_mag_in1.ogg", "weapons/UGRI_mag_in2.ogg", "weapons/UGRI_mag_in3.ogg", }
} )

if killicon and killicon.Add then
	killicon.Add("tfa_tti_ca415", "vgui/killicons/tfa_tti_ca415_k", hudcolor)
	killicon.Add("tfa_tti_tr1_ar15", "vgui/killicons/tfa_tti_tr1_ar15_k", hudcolor)
end
