-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/config/es2_config.lua
local cfg = escore2.config

cfg.ScoreboardOwner=cfg.ScoreboardOwner or "escore2"

cfg.size_width = 0.8
cfg.default_logo_url = "https://i.imgur.com/mFe56Qf.png"
cfg.logo_w = 400
cfg.logo_h = 85
cfg.interval = 3
cfg.rounding = 8
cfg.toggle_mode = false
cfg.multiopen = false
cfg.mouse_interaction = true
cfg.merge_jobs = true
cfg.animate = true
cfg.blur = true
cfg.enable_effect = true

cfg.admin_mod = "sam"

cfg.effect = "dots"

cfg.default_subtitle = "En ligne {online} • Ping {ping} • Heure {time}"

