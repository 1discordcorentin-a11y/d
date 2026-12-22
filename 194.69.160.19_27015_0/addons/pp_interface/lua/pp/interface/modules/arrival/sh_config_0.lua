-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/arrival/sh_config.lua
PPCharacterIntro = PPCharacterIntro or {}
PPCharacterIntro.Config = {
    Enabled = true,
    ReadyDelay = 0.4,
    RankWaitTimeout = 60,
    CharactersPerSecond = 28,
    HangTime = 5,
    BootExtraHold = 5,
    LineDelay = 0.35,
    Operation = "Prise de service",
    MapNames = {
        gm_deep_underground_military_base = "Base militaire souterraine",
        gm_construct = "Zone de construction",
        gm_flatgrass = "Plaine d'entraînement"
    },
    WriteSound = "mw_intro/cod_write.mp3",
    FadeSound = "mw_intro/cod_dissapear.mp3",
    WriteSoundInterval = .15,
    FadeSoundInterval = .35,
    WriteSoundMaxDuration = .15,
    FadeSoundMaxDuration = 1
}

