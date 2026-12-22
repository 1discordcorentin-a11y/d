-- oink.industries
-- lua source: lua/autorun/episodic_hunter.lua
sound.Add 
{
	name = "NPC_Hunter.FlechetteVolleyWarn",
	channel = CHAN_WEAPON,
	volume = 1.0,
	soundlevel = SNDLVL_120dB,
	sound = {"npc/ministrider/ministrider_preflechette.wav"}
}

sound.Add 
{
	name = "NPC_Hunter.FlechetteShoot",
	channel = CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_130dB,
	pitch =	98,104,
	sound = {"npc/ministrider/ministrider_fire1.wav"}
}

sound.Add 
{
    name = "NPC_Hunter.FlechetteShootLoop",
	channel = CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_130dB,
	pitch =	PITCH_NORM,
	sound =	{"^npc/ministrider/hunter_fire_loop3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FlechetteNearmiss",
	channel = CHAN_BODY,
	volume = 1.0,
	soundlevel = SNDLVL_120dB,
	pitch =	PITCH_NORM,
	sound =	{">npc/ministrider/flechetteLtoR01.wav", ">npc/ministrider/flechetteLtoR02.wav", ">npc/ministrider/flechetteLtoR03.wav", ">npc/ministrider/flechetteLtoR04.wav"}
}

sound.Add 
{
	name = "NPC_Hunter.FlechetteHitBody",
	channel = CHAN_STATIC,
	volume = 0.7,
	soundlevel = SNDLVL_80dB,
	pitch =	93,108,
	sound = {"npc/ministrider/flechette_flesh_impact1.wav", "npc/ministrider/flechette_flesh_impact2.wav", "npc/ministrider/flechette_flesh_impact3.wav", "npc/ministrider/flechette_flesh_impact4.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FlechettePreExplode",
	channel = CHAN_STATIC,
	volume = 0.6,
	soundlevel = SNDLVL_70dB,
	pitch =	93,108,
	sound =	{"npc/ministrider/hunter_flechette_preexplode1.wav", "npc/ministrider/hunter_flechette_preexplode2.wav", "npc/ministrider/hunter_flechette_preexplode3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FlechettePreExplode",
	channel = CHAN_STATIC,
	volume = 0.6,
	soundlevel = SNDLVL_70dB,
	pitch =	93,108,
	sound =	{"npc/ministrider/hunter_flechette_preexplode1.wav", "npc/ministrider/hunter_flechette_preexplode2.wav", "npc/ministrider/hunter_flechette_preexplode3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FlechetteExplode",
	channel = CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_95dB,
	pitch =	93,108,
	sound =	{"npc/ministrider/flechette_explode1.wav", "npc/ministrider/flechette_explode2.wav", "npc/ministrider/flechette_explode3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FlechetteHitWorld",
	channel = CHAN_STATIC,
	volume =.95,1.0,
	soundlevel = SNDLVL_80dB,
	pitch =	110,130,
	sound =	{"npc/ministrider/flechette_explode1.wav", "npc/ministrider/flechette_explode2.wav", "npc/ministrider/flechette_explode3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FlechetteHitWorld",
	channel = CHAN_STATIC,
	volume =.95,1.0,
	soundlevel = SNDLVL_80dB,
	pitch =	110,130,
	sound =	{"npc/ministrider/flechette_impact_stick1.wav", "npc/ministrider/flechette_impact_stick2.wav", "npc/ministrider/flechette_impact_stick3.wav", "npc/ministrider/flechette_impact_stick4.wav", "npc/ministrider/flechette_impact_stick5.wav"}
}

sound.Add
{
    name = "NPC_Hunter.Alert",
	channel = CHAN_VOICE,
	volume = 0.9,
	soundlevel = SNDLVL_80dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_alert1.wav", "npc/ministrider/hunter_alert2.wav", "npc/ministrider/hunter_alert3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.Angry",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_100dB,
	pitch =	90,115,
	sound =	{"npc/ministrider/hunter_angry2.wav", "npc/ministrider/hunter_angry3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.PreCharge",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_120dB,
	pitch =	90,115,
	sound =	{"npc/ministrider/hunter_charge3.wav", "npc/ministrider/hunter_charge4.wav"}
}

sound.Add
{
    name = "NPC_Hunter.PreCharge",
	channel = CHAN_VOICE,
	volume = 0.75,
	soundlevel = SNDLVL_90dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_idle1.wav", "npc/ministrider/hunter_idle2.wav", "npc/ministrider/hunter_idle3.wav"}
}
-- play when hunters are talking to each other (ie: idle)
sound.Add
{
    name = "NPC_Hunter.Idle",
	channel = CHAN_VOICE,
	volume = 0.75,
	soundlevel = SNDLVL_90dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_idle1.wav", "npc/ministrider/hunter_idle2.wav", "npc/ministrider/hunter_idle3.wav"}
}
-- play when hunters are doing something cruel - ie: killing citizens or alyx
sound.Add
{
    name = "NPC_Hunter.Gloat",
	channel = CHAN_VOICE,
	volume = 0.9,
	soundlevel = SNDLVL_90dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_laugh1.wav", "npc/ministrider/hunter_laugh2.wav", "npc/ministrider/hunter_laugh4.wav", "npc/ministrider/hunter_laugh5.wav"}
}
-- play when a squad member finds an enemy
sound.Add
{
    name = "NPC_Hunter.FoundEnemy",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_90dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_foundenemy1.wav", "npc/ministrider/hunter_foundenemy2.wav"}
}
-- other squad members play in response to the above
sound.Add
{
    name = "NPC_Hunter.FoundEnemyAck",
	channel = CHAN_VOICE,
	volume =1.0,
	soundlevel = SNDLVL_120dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_foundenemy_ack1.wav", "npc/ministrider/hunter_foundenemy_ack2.wav", "npc/ministrider/hunter_foundenemy_ack3.wav"}
}
-- play when hunters have been alerted, but can't see player
sound.Add
{
    name = "NPC_Hunter.Scan",
	channel = CHAN_VOICE,
	volume = 0.75,
	soundlevel = SNDLVL_120dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_scan1.wav", "npc/ministrider/hunter_scan3.wav", "npc/ministrider/hunter_scan4.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FlankAnnounce",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_90dB,
	pitch =	80,120,
	sound =	{"npc/ministrider/hunter_flank_announce1.wav", "npc/ministrider/hunter_flank_announce2.wav"}
}

sound.Add
{
    name = "NPC_Hunter.MeleeAnnounce",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_90dB,
	pitch =	100,115,
	sound =	{"npc/ministrider/hunter_prestrike1.wav"}
}

sound.Add
{
    name = "NPC_Hunter.MeleeHit",
	channel = CHAN_VOICE,
	volume = 0.5,
	soundlevel = SNDLVL_100dB,
	pitch =	80,110,
	sound =	{"npc/ministrider/ministrider_skewer1.wav"}
}

sound.Add
{
    name = "NPC_Hunter.TackleAnnounce",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_120dB,
	pitch =	90,105,
	sound =	{"npc/ministrider/hunter_charge3.wav", "npc/ministrider/hunter_charge4.wav"}
}

sound.Add
{
    name = "NPC_Hunter.TackleHit",
	channel = CHAN_BODY,
	volume = 1.0,
	soundlevel = SNDLVL_80dB,
	pitch =	90,100,
	sound =	{"npc/ministrider/body_medium_impact_hard1.wav", "npc/ministrider/body_medium_impact_hard2.wav", "npc/ministrider/body_medium_impact_hard3.wav", "npc/ministrider/body_medium_impact_hard4.wav", "npc/ministrider/body_medium_impact_hard5.wav", "npc/ministrider/body_medium_impact_hard6.wav"}
}

sound.Add
{
    name = "NPC_Hunter.ChargeHitEnemy",
	channel = CHAN_BODY,
	volume = 1.0,
	soundlevel = SNDLVL_80dB,
	pitch =	90,100,
	sound =	{"npc/ministrider/body_medium_impact_hard1.wav", "npc/ministrider/body_medium_impact_hard2.wav", "npc/ministrider/body_medium_impact_hard3.wav", "npc/ministrider/body_medium_impact_hard4.wav", "npc/ministrider/body_medium_impact_hard5.wav", "npc/ministrider/body_medium_impact_hard6.wav" }
}

sound.Add
{
    name = "NPC_Hunter.ChargeHitWorld",
	channel = CHAN_BODY,
	volume = 1.0,
	soundlevel = SNDLVL_80dB,
	pitch =	90,100,
	sound =	{"npc/ministrider/body_medium_impact_hard1.wav", "npc/ministrider/body_medium_impact_hard2.wav", "npc/ministrider/body_medium_impact_hard3.wav", "npc/ministrider/body_medium_impact_hard4.wav", "npc/ministrider/body_medium_impact_hard5.wav", "npc/ministrider/body_medium_impact_hard6.wav" }
}

sound.Add
{
    name = "NPC_Hunter.Pain",
	channel = CHAN_BODY,
	volume = 0.9,
	soundlevel = SNDLVL_100dB,
	pitch =	95,105,
	sound =	{"npc/ministrider/hunter_pain2.wav", "npc/ministrider/hunter_pain4.wav"}
}

sound.Add
{
    name = "NPC_Hunter.Death",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_100dB,
	pitch =	90,110,
	sound =	{"npc/ministrider/hunter_die2.wav", "npc/ministrider/hunter_die3.wav"}
}

sound.Add
{
    name = "NPC_Hunter.FireMinigun",
	channel = CHAN_VOICE,
	volume = 1.0,
	soundlevel = SNDLVL_130dB,
	pitch =	98,104,
	sound =	{"npc/ministrider/ministrider_fire1.wav"}
}

sound.Add
{
    name = "NPC_Hunter.Footstep",
	channel = CHAN_STATIC,
	volume = 0.9,
	soundlevel = SNDLVL_90dB,
	pitch =	100,
	sound =	{"npc/ministrider/ministrider_footstep2.wav", "npc/ministrider/ministrider_footstep3.wav", "npc/ministrider/ministrider_footstep4.wav"}
}

sound.Add
{
    name = "NPC_Hunter.BackFootstep",
	channel = CHAN_STATIC,
	volume = 0.9,
	soundlevel = SNDLVL_90dB,
	pitch =	100,
	sound =	{"npc/ministrider/ministrider_footstep1.wav", "npc/ministrider/ministrider_footstep5.wav"}
}

sound.Add
{
    name = "NPC_Hunter.PhysicsBlast",
	channel = CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_100dB,
	pitch =	90,105,
	sound =	{"npc/ministrider/hunter_repulse_blast1.wav"}
}

sound.Add
{
    name = "NPC_Hunter.BulletShield",
	channel = CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_100dB,
	pitch =	90,105,
	sound =	{"npc/ministrider/bulletshield1.wav"}
}

sound.Add
{
    name = "NPC_Hunter.ShieldFlickerOff",
	channel = CHAN_BODY,
	volume = 1.0,
	soundlevel = SNDLVL_80dB,
	pitch =	90,105,
	sound =	{"npc/ministrider/ministrider_shieldflickeroff1.wav", "npc/ministrider/ministrider_shieldflickeroff2.wav", "npc/ministrider/ministrider_shieldflickeroff3.wav", "npc/ministrider/ministrider_shieldflickeroff4.wav", "npc/ministrider/ministrider_shieldflickeroff5.wav", "npc/ministrider/ministrider_shieldflickeroff6.wav", "npc/ministrider/ministrider_shieldflickeroff7.wav", "npc/ministrider/ministrider_shieldflickeroff8.wav", "npc/ministrider/ministrider_shieldflickeroff9.wav"}
}

sound.Add
{
    name = "NPC_Hunter.ShieldOff",
	channel	=  CHAN_BODY,
	volume =  1.0,
    pitch =	{90,105},
	soundlevel = SNDLVL_90db,
    sound =	{"npc/ministrider/ministrider_shieldoff.wav"}
}

sound.Add
{
    name =     "NPC_Hunter.ShieldOn",
	channel	=	CHAN_BODY,
	volume =	1.0,
    pitch =	{96,105},
	soundlevel = SNDLVL_90db,
    sound =	{"npc/ministrider/ministrider_shieldon.wav"}
}

sound.Add
{
    name =     "NPC_Hunter.DefendStrider",
	channel	=	CHAN_VOICE,
	volume =	0.9,
    pitch =	{96,104},
	soundlevel = SNDLVL_100db,
    sound =	{"npc/ministrider/hunter_defendstrider1.wav", "npc/ministrider/hunter_defendstrider2.wav", "npc/ministrider/hunter_defendstrider3.wav"}
}

sound.Add
{
    name =  "NPC_Hunter.HitByVehicle",
	channel	=	CHAN_VOICE,
	volume =	0.9,
    pitch =	{96,104},
	soundlevel = SNDLVL_100db,
    sound =	{"npc/ministrider/hunter_defendstrider1.wav", "npc/ministrider/hunter_defendstrider2.wav", "npc/ministrider/hunter_defendstrider3.wav"}
}

sound.Add
{
    name =     "NPC_Hunter.HitByVehicle",
	channel	=	CHAN_BODY,
	volume =	1.0,
    pitch =	{96,104},
	soundlevel = SNDLVL_110db,
    sound =	{"physics/body/body_medium_break2.wav",	"physics/body/body_medium_break3.wav"}
}

