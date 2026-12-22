-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/shared/sh_cod2019_extras.lua
sound.Add( {
    name = "COD2019.Snapshot.Explode",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 140,
    sound = {
        "^weapons/cod2019/throwables/snapshot/iw9_snapshot_exp_01.ogg",
        "^weapons/cod2019/throwables/snapshot/iw9_snapshot_exp_02.ogg",
        "^weapons/cod2019/throwables/snapshot/iw9_snapshot_exp_03.ogg"
    }
} )

sound.Add( {
    name = "COD2019.Molotov.Explode",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 140,
    sound = {
        "^weapons/cod2019/throwables/molotov/weap_molotov_bottle_01.ogg",
        "^weapons/cod2019/throwables/molotov/weap_molotov_bottle_02.ogg",
        "^weapons/cod2019/throwables/molotov/weap_molotov_bottle_03.ogg",
        "^weapons/cod2019/throwables/molotov/weap_molotov_bottle_04.ogg",
    }
} )



sound.Add( {
    name = "COD2019.Frag.Explode",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 140,
    sound = {
        "^weapons/cod2019/throwables/frag/frag_expl_01.ogg",
        "^weapons/cod2019/throwables/frag/frag_expl_02.ogg",
        "^weapons/cod2019/throwables/frag/frag_expl_03.ogg",
    }
} )

sound.Add( {
    name = "COD2019.Frag.Bounce",
    channel = CHAN_AUTO,
    volume = 1,
    level = 120,
    pitch = {95, 110},
    sound = {
        "^weapons/cod2019/throwables/frag/phy_frag_bounce_concrete_hard_01.ogg",
        "^weapons/cod2019/throwables/frag/phy_frag_bounce_concrete_hard_02.ogg",
        "^weapons/cod2019/throwables/frag/phy_frag_bounce_concrete_hard_03.ogg",
    }
} )

sound.Add( {
    name = "COD2019.Flash.Explode",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 140,
    sound = {
        "^weapons/cod2019/throwables/flashbang/flash_expl_01.ogg",
        "^weapons/cod2019/throwables/flashbang/flash_expl_02.ogg",
        "^weapons/cod2019/throwables/flashbang/flash_expl_03.ogg",
    }
} )




sound.Add( {
    name = "COD2019.Flash.Bounce",
    channel = CHAN_AUTO,
    volume = 1,
    level = 120,
    pitch = {95, 110},
    sound = {
        "^weapons/cod2019/throwables/flashbang/phy_flash_bounce_concrete_hard_01_ext.ogg",
        "^weapons/cod2019/throwables/flashbang/phy_flash_bounce_concrete_hard_02_ext.ogg",
        "^weapons/cod2019/throwables/flashbang/phy_flash_bounce_concrete_hard_03_ext.ogg",
    }
} )





sound.Add( {
    name = "COD2019.Claymore.Explode",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 140,
    sound = {
        "^weapons/cod2019/throwables/claymore/claymore_expl_01.ogg",
        "^weapons/cod2019/throwables/claymore/claymore_expl_02.ogg",
    }
} )

sound.Add( {
    name = "COD2019.Mine.Explode",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 140,
    sound = {
        "^weapons/cod2019/throwables/mine/proxy_expl_01.ogg",
        "^weapons/cod2019/throwables/mine/proxy_expl_02.ogg",
    }
} )



sound.Add( {
    name = "COD2019.Rock.Throw",
    channel = CHAN_AUTO,
    volume = 0.4,
    level = 120,
    pitch = {95, 110},
    sound = {
        "weapons/cod2019/throwables/rock/melee_attack_fist_plr_01.ogg",
		"weapons/cod2019/throwables/rock/melee_attack_fist_plr_02.ogg",
		"weapons/cod2019/throwables/rock/melee_attack_fist_plr_03.ogg",
    }
} )

sound.Add( {
    name = "COD2019.C4.Explode",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 140,
    sound = {
        "^weapons/cod2019/throwables/c4/exp_c4_bang_01.ogg",
        "^weapons/cod2019/throwables/c4/exp_c4_bang_02.ogg",
    }
} )

sound.Add( {
    name = "COD2019.C4.Plant",
    channel = CHAN_AUTO,
    volume = 1,
    level = 120,
    pitch = {95, 110},
    sound = {
        "weapons/cod2019/throwables/c4/c4_drop_01.ogg",
        "weapons/cod2019/throwables/c4/c4_drop_02.ogg",
    }
} )











sound.Add( {
    name = "COD2019.M32.Trigger",
    channel = ARC9.CHAN_TRIGGER,
    level = 90,
    volume =         0.5,
    pitch = {-2,2},
    sound = {
        "weapons/cod2019/m32/weap_mike32_fire_plr_mech_01.ogg",
        "weapons/cod2019/m32/weap_mike32_fire_plr_mech_02.ogg",
        "weapons/cod2019/m32/weap_mike32_fire_plr_mech_03.ogg",
        "weapons/cod2019/m32/weap_mike32_fire_plr_mech_04.ogg",
    }
} )

sound.Add( {
    name = "COD2019.M32.UnTrigger",
    channel = ARC9.CHAN_TRIGGER,
	volume = 0.8,
	pitch = {100,100},
    sound = {
        "weapons/cod2019/m32/weap_mike32_fire_plr_disconnector_01.ogg",
        "weapons/cod2019/m32/weap_mike32_fire_plr_disconnector_02.ogg",
        "weapons/cod2019/m32/weap_mike32_fire_plr_disconnector_03.ogg",
        "weapons/cod2019/m32/weap_mike32_fire_plr_disconnector_04.ogg",
    }
} )






sound.Add({
    name = "COD2019.Knife.Swing",
    channel = CHAN_AUTO,
    volume = 1,
    level = 100,
    pitch = {90, 110},
    sound = {
    "weapons/cod2019/melee/knife/melee_attack_knife_plr_01.ogg",
    "weapons/cod2019/melee/knife/melee_attack_knife_plr_02.ogg",
    "weapons/cod2019/melee/knife/melee_attack_knife_plr_03.ogg",
    "weapons/cod2019/melee/knife/melee_attack_knife_plr_04.ogg",
    "weapons/cod2019/melee/knife/melee_attack_knife_plr_05.ogg",
    "weapons/cod2019/melee/knife/melee_attack_knife_plr_06.ogg",
	} 
})

sound.Add({
    name = "COD2019.Knife.Hit_Flesh",
    channel = CHAN_AUTO,
    volume = 1,
    level = 100,
    pitch = {90, 110},
    sound = {
    "weapons/cod2019/melee/knife/melee_character_knife_plr_01.ogg",
    "weapons/cod2019/melee/knife/melee_character_knife_plr_02.ogg",
    "weapons/cod2019/melee/knife/melee_character_knife_plr_03.ogg",
    "weapons/cod2019/melee/knife/melee_character_knife_plr_04.ogg",
    "weapons/cod2019/melee/knife/melee_character_knife_plr_05.ogg",
	} 
})

sound.Add({
    name = "COD2019.Knife.Hit_World",
    channel = CHAN_AUTO,
    volume = 1,
    level = 100,
    pitch = {90, 110},
    sound = {
    "weapons/cod2019/melee/knife/melee_world_knife_cement_plr_01.ogg",
    "weapons/cod2019/melee/knife/melee_world_knife_cement_plr_02.ogg",
    "weapons/cod2019/melee/knife/melee_world_knife_cement_plr_03.ogg",
    "weapons/cod2019/melee/knife/melee_world_knife_cement_plr_04.ogg",
    "weapons/cod2019/melee/knife/melee_world_knife_cement_plr_05.ogg",
	} 
})

sound.Add( {
    name = "COD2019.Melee.Swing",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 125,
    pitch = {95, 115},
    sound = {
        "weapons/cod2019/melee/default/melee_swing_01.ogg",
        "weapons/cod2019/melee/default/melee_swing_02.ogg",
        "weapons/cod2019/melee/default/melee_swing_03.ogg",
        "weapons/cod2019/melee/default/melee_swing_04.ogg",
    }
} )

sound.Add( {
    name = "COD2019.Melee.HitBody",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 125,
    pitch = {95, 115},
    sound = {
        "weapons/cod2019/melee/default/melee_hit_flesh_01.ogg",
        "weapons/cod2019/melee/default/melee_hit_flesh_02.ogg",
        "weapons/cod2019/melee/default/melee_hit_flesh_03.ogg",
        "weapons/cod2019/melee/default/melee_hit_flesh_04.ogg",
    }
} )

sound.Add( {
    name = "COD2019.Melee.HitWall",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 125,
    pitch = {95, 115},
    sound = {
        "weapons/cod2019/melee/default/melee_hit_world_01.ogg",
        "weapons/cod2019/melee/default/melee_hit_world_02.ogg",
        "weapons/cod2019/melee/default/melee_hit_world_03.ogg",
        "weapons/cod2019/melee/default/melee_hit_world_04.ogg",
        "weapons/cod2019/melee/default/melee_hit_world_05.ogg",
    }
} )





sound.Add( {
    name = "COD2019.Knife.Throw",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 125,
    pitch = {95, 115},
    sound = {
        "weapons/cod2019/throwables/throwing_knife/weap_throwing_knife_throw_01.ogg",
        "weapons/cod2019/throwables/throwing_knife/weap_throwing_knife_throw_02.ogg",
        "weapons/cod2019/throwables/throwing_knife/weap_throwing_knife_throw_03.ogg",
    }
} )

sound.Add( {
    name = "COD2019.Knife.Prepare",
    channel = CHAN_AUTO,
    volume = 1.0,
    level = 125,
    pitch = {95, 115},
    sound = {
        "weapons/cod2019/throwables/throwing_knife/weap_throwing_knife_prepare_01.ogg",
        "weapons/cod2019/throwables/throwing_knife/weap_throwing_knife_prepare_02.ogg",
    }
} )

