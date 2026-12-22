-- oink.industries
-- lua source: lua/autorun/xdetanksnpc.lua
sound.Add( { name = "XDETK.Pain",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/pain/tank_pain_01.wav",
        "player/tank/voice/pain/tank_pain_02.wav",
        "player/tank/voice/pain/tank_pain_03.wav",
        "player/tank/voice/pain/tank_pain_04.wav",
        "player/tank/voice/pain/tank_pain_05.wav",
        "player/tank/voice/pain/tank_pain_06.wav",
        "player/tank/voice/pain/tank_pain_07.wav",
        "player/tank/voice/pain/tank_pain_08.wav",
        "player/tank/voice/pain/tank_pain_09.wav",
        "player/tank/voice/pain/tank_pain_10.wav",
    }
} )
sound.Add( { name = "XDETK.Dead",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/die/tank_death_01.wav",
        "player/tank/voice/die/tank_death_02.wav",
        "player/tank/voice/die/tank_death_03.wav",
        "player/tank/voice/die/tank_death_04.wav",
        "player/tank/voice/die/tank_death_05.wav",
        "player/tank/voice/die/tank_death_06.wav",
        "player/tank/voice/die/tank_death_07.wav",
    }
} )
sound.Add( { name = "XDETK.Fire",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/pain/tank_fire_01.wav",
        "player/tank/voice/pain/tank_fire_02.wav",
        "player/tank/voice/pain/tank_fire_03.wav",
        "player/tank/voice/pain/tank_fire_04.wav",
        "player/tank/voice/pain/tank_fire_05.wav",
        "player/tank/voice/pain/tank_fire_06.wav",
        "player/tank/voice/pain/tank_fire_07.wav",
        "player/tank/voice/pain/tank_fire_08.wav",
    }
} )
sound.Add( { name = "XDETK.Found",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/yell/tank_yell_01.wav",
        "player/tank/voice/yell/tank_yell_02.wav",
        "player/tank/voice/yell/tank_yell_03.wav",
        "player/tank/voice/yell/tank_yell_04.wav",
        "player/tank/voice/yell/tank_yell_05.wav",
        "player/tank/voice/yell/tank_yell_06.wav",
        "player/tank/voice/yell/tank_yell_07.wav",
        "player/tank/voice/yell/tank_yell_08.wav",
        "player/tank/voice/yell/tank_yell_09.wav",
        "player/tank/voice/yell/tank_yell_10.wav",
        "player/tank/voice/yell/tank_yell_12.wav",
        "player/tank/voice/yell/tank_yell_16.wav",
    }
} )
sound.Add( { name = "XDETK.Attack",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/attack/tank_attack_01.wav",
        "player/tank/voice/attack/tank_attack_02.wav",
        "player/tank/voice/attack/tank_attack_03.wav",
        "player/tank/voice/attack/tank_attack_04.wav",
        "player/tank/voice/attack/tank_attack_05.wav",
        "player/tank/voice/attack/tank_attack_06.wav",
        "player/tank/voice/attack/tank_attack_07.wav",
        "player/tank/voice/attack/tank_attack_08.wav",
        "player/tank/voice/attack/tank_attack_09.wav",
        "player/tank/voice/attack/tank_attack_10.wav",
    }
} )
sound.Add( { name = "XDETK.Pickup",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/attack/rip_up_rock_1.wav",
    }
} )
sound.Add( { name = "XDETK.Throw",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/yell/tank_throw_01.wav",
        "player/tank/voice/yell/tank_throw_02.wav",
        "player/tank/voice/yell/tank_throw_03.wav",
        "player/tank/voice/yell/tank_throw_04.wav",
        "player/tank/voice/yell/tank_throw_05.wav",
        "player/tank/voice/yell/tank_throw_06.wav",
        "player/tank/voice/yell/tank_throw_09.wav",
        "player/tank/voice/yell/tank_throw_10.wav",
        "player/tank/voice/yell/tank_throw_11.wav",
    }
} )
sound.Add( { name = "XDETK.Climb",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/growl/tank_climb_01.wav",
        "player/tank/voice/growl/tank_climb_02.wav",
        "player/tank/voice/growl/tank_climb_03.wav",
        "player/tank/voice/growl/tank_climb_04.wav",
        "player/tank/voice/growl/tank_climb_05.wav",
    }
} )
sound.Add( { name = "XDETK.Fail",
	channel = CHAN_VOICE,
	volume = 0.9,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/growl/tank_fail_01.wav",
        "player/tank/voice/growl/tank_fail_02.wav",
        "player/tank/voice/growl/tank_fail_03.wav",
        "player/tank/voice/growl/tank_fail_04.wav",
        "player/tank/voice/growl/tank_fail_05.wav",
    }
} )
sound.Add( { name = "XDETK.Idle",
	channel = CHAN_VOICE,
	volume = 0.8,
	level = 80,
	pitch = { 95, 105 },
	sound = {
        "player/tank/voice/idle/tank_breathe_01.wav",
        "player/tank/voice/idle/tank_breathe_02.wav",
        "player/tank/voice/idle/tank_breathe_03.wav",
        "player/tank/voice/idle/tank_breathe_04.wav",
        "player/tank/voice/idle/tank_breathe_05.wav",
        "player/tank/voice/idle/tank_breathe_06.wav",
        "player/tank/voice/idle/tank_breathe_07.wav",
        "player/tank/voice/idle/tank_breathe_08.wav",
        "player/tank/voice/idle/tank_growl_01.wav",
        "player/tank/voice/idle/tank_growl_02.wav",
        "player/tank/voice/idle/tank_growl_03.wav",
        "player/tank/voice/idle/tank_growl_09.wav",
        "player/tank/voice/idle/tank_growl_10.wav",
        "player/tank/voice/idle/tank_growl_11.wav",
        "player/tank/voice/idle/tank_growl_12.wav",
    }
} )
sound.Add( { name = "XDETK.Hit",
	channel = CHAN_BODY,
	volume = 1,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/hit/hulk_punch_1.wav",
    }
} )
sound.Add( { name = "XDETK.Miss",
	channel = CHAN_BODY,
	volume = 0.8,
	level = 85,
	pitch = { 85, 95 },
	sound = {
        "player/pz/miss/claw_miss_1.wav",
        "player/pz/miss/claw_miss_2.wav",
    }
} )
sound.Add( { name = "XDETK.BeHit",
	channel = CHAN_BODY,
	volume = 0.6,
	level = 75,
	pitch = { 95, 105 },
	sound = {
        "player/pz/hit/zombie_slice_1.wav",
        "player/pz/hit/zombie_slice_2.wav",
        "player/pz/hit/zombie_slice_3.wav",
        "player/pz/hit/zombie_slice_4.wav",
        "player/pz/hit/zombie_slice_5.wav",
        "player/pz/hit/zombie_slice_6.wav",
    }
} )
sound.Add( { name = "XDETK.Footstep",
	channel = CHAN_STATIC,
	volume = { 0.6, 0.75 },
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/footsteps/tank/walk/tank_walk01.wav",
        "player/footsteps/tank/walk/tank_walk02.wav",
        "player/footsteps/tank/walk/tank_walk03.wav",
        "player/footsteps/tank/walk/tank_walk04.wav",
        "player/footsteps/tank/walk/tank_walk05.wav",
        "player/footsteps/tank/walk/tank_walk06.wav",
    }
} )
sound.Add( { name = "XDETK.FootWater",
	channel = CHAN_STATIC,
	volume = { 0.6, 0.75 },
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/footsteps/tank/walk/tank_walk_water_01.wav",
        "player/footsteps/tank/walk/tank_walk_water_02.wav",
        "player/footsteps/tank/walk/tank_walk_water_03.wav",
        "player/footsteps/tank/walk/tank_walk_water_04.wav",
        "player/footsteps/tank/walk/tank_walk_water_05.wav",
        "player/footsteps/tank/walk/tank_walk_water_06.wav",
    }
} )
sound.Add( { name = "XDETK.Rock",
	channel = CHAN_ITEM,
	volume = 1,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/hit/thrown_projectile_hit_01.wav",
    }
} )
sound.Add( { name = "XDETK.Ground",
	channel = CHAN_ITEM,
	volume = 1,
	level = 90,
	pitch = { 95, 105 },
	sound = {
        "player/tank/fall/tank_death_bodyfall_01.wav",
    }
} )

local Category = "Zombies + Enemy Aliens"
local function AddNPC( t, class )
	if ( !t.Name ) then t.Name = "#" .. ( class or t.Class ) end
	list.Set( "NPC", class or t.Class, t )
end
AddNPC( {
    Name = "Tank",
	Class = "npc_xdetk",
	Category = Category,
	KeyValues = { SquadName = "zombies" }
} )
AddNPC( {
    Name = "Tank(L4D1)",
	Class = "npc_xdetk_l4d1",
	Category = Category,
	KeyValues = { SquadName = "zombies" }
} )
AddNPC( {
    Name = "Tank(Sacrifice)",
	Class = "npc_xdetk_dlc3",
	Category = Category,
	KeyValues = { SquadName = "zombies" }
} )

hook.Add( "EntityTakeDamage", "xdetk_killprops", function( tar, dmg )
    local atk, inf = dmg:GetAttacker(), dmg:GetInflictor()
    if IsValid( atk ) and IsValid( inf ) and tar != atk and atk.XDETK then
        if ( !tar:IsNPC() and !tar:IsPlayer() and !tar:IsNextBot() ) and ( IsValid( tar:GetPhysicsObject() ) or tar:Health() > 0 ) then
            dmg:ScaleDamage( 100 )
        end
    end
end )
hook.Add( "NetworkEntityCreated", "xdetk_netent", function( tar, dmg )
    if tar:GetClass() == "prop_ragdoll" and IsValid( tar:GetOwner() ) and ( tar:GetOwner():GetClass() == "npc_xdetk" or tar:GetOwner().Base == "npc_xdetk" ) then
        tar:SetNWFloat( "BBQLevel", tar:GetOwner():GetNWFloat( "BBQLevel" ) )
    end
end )
