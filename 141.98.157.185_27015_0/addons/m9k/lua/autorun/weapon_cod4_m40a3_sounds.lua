-- oink.industries
-- lua source: addons/m9k/lua/autorun/weapon_cod4_m40a3_sounds.lua
sound.Add(
{
name = "Weapon_CoD4_M40A3.Single",
channel = 		CHAN_USER_BASE+10,
volume = 1.0,
sound = "cod4/weapons/m40a3/weap_762mm_sniper_slst_4.wav"
} )
sound.Add(
{
name = "Weapon_CoD4_M40A3.End",
channel = CHAN_ITEM,
volume = 0.5,
sound = "cod4/weapons/m40a3/wpfoly_m40a3_end_v1.wav"
} )
sound.Add(
{
name = "Weapon_CoD4_M40A3.Loop",
channel = CHAN_ITEM,
volume = 0.5,
sound = { "cod4/weapons/m40a3/wpfoly_m40a3_loop_v1.wav",
"cod4/weapons/m40a3/wpfoly_m40a3_loop_v2.wav" }
} )
sound.Add(
{
name = "Weapon_CoD4_M40A3.Rechamber",
channel = CHAN_ITEM,
volume = 0.5,
sound = "cod4/weapons/m40a3/wpfoly_m40a3_rechamber_v1.wav"
} )
sound.Add(
{
name = "Weapon_CoD4_M40A3.Start",
channel = CHAN_ITEM,
volume = 0.5,
sound = "cod4/weapons/m40a3/wpfoly_m40a3_start_v2.wav"
} )
