-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/cinematic/sh_config.lua
PPIntroduction = PPIntroduction or {}
local function film(version, title, seconds)
    local prefix = "data_static/pp_introduction/" .. version .. "_"
    return {
        title = title, duration = seconds, captions = prefix .. "sous_titres.dat",
        profiles = {
            vp8 = {path = prefix .. "vp8.webm.dat", mime = 'video/webm; codecs="vp8, vorbis"'},
            vp9 = {path = prefix .. "vp9.webm.dat", mime = 'video/webm; codecs="vp9, opus"'}
        }
    }
end

-- Le prologue et la première création ont deux historiques indépendants.
local prologue, wake = "bastion_prologue_v2", "bastion_reveil_v1"
PPIntroduction.Config = {
    Version = prologue,
    WakeVersion = wake,
    HoldSeconds = 2,
    StartTimeout = 8,
    Films = {
        [prologue] = film(prologue, "Prologue", 183),
        [wake] = film(wake, "Le Réveil", 58)
    }
}

