-- oink.industries
-- lua source: addons/swep_jihad_bomb/lua/autorun/jihad_auto.lua
resource.AddFile( "sound/JihadBomb/alala.wav" );
resource.AddFile( "materials/vgui/entities/weapon_jihadbomb.vtf" );
resource.AddFile( "materials/vgui/entities/weapon_jihadbomb.vmt" )

sound.Add({
name = "JihadBomb.Taunt",
channel = CHAN_VOICE,
volume = VOL_NORM,
pitch = PITCH_NORM,
soundlevel = SNDLVL_NORM,
sound = {"vo/npc/male01/overhere01.wav","vo/npc/male01/squad_follow02.wav","vo/npc/male01/squad_reinforce_single04.wav","vo/npc/male01/health03.wav","vo/npc/male01/ammo04.wav"}
})
sound.Add({
name = "JihadBomb.Detonate",
channel = CHAN_VOICE,
volume = VOL_NORM,
pitch = PITCH_NORM,
soundlevel = SNDLVL_NORM,
sound = "JihadBomb/alala.wav"
})
