-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/config/config.lua
echat.config = echat.config or {}
local cfg = echat.config

cfg.multiline = true
cfg.emojies = true
cfg.max_message_len = 512
cfg.chat_name = "echat"

cfg.base_font_size = 18
cfg.chat_spacey = 1
cfg.message_time = 8
cfg.maximum_lines = 512
cfg.maximum_autocomplete_hints = 80
cfg.pos_x = 0.01
cfg.pos_y = 0.45
cfg.size_width = 0.36
cfg.size_height = 0.33
cfg.clear_input_on_close = false
cfg.clear_input_on_death = false
cfg.ambilight = true
cfg.ambilight_clr1 = Color(0,225,255,100)
cfg.ambilight_clr2 = Color(0,255,157,100)

cfg.time_format = "{hour}:{minute}"

cfg.message_format = "<clr:gray><adafont_mono><time><adafont> {message}"

cfg.rank_formats = {
    ["superadmin"] = "<clr:white>:fire: <rainbow>[{rank}] {job_color}{nick}",

	["admin"] = "<rgb:255,40,0>[Administrateur]{job_color} {nick}",

    ["__default__"] = "{job_color}{nick}",
}

cfg.me_command = {
    ["enabled"] = false,
    ["format"] = "<clr:pink>[Action] {nick}: {text}",
}

cfg.pm_command = {
    ["enabled"] = false,
    ["sender"] = {
		["format"] = "<clr:green>[MP] <clr:orange>{from}<clr:green> → <clr:orange>{to}<clr:white> : "
    },
    ["reciever"] = {
		["format"] = "<clr:green>[MP] <clr:orange>{from}<clr:green> → <clr:orange>{to}<clr:white> : "
    }
}

cfg.ooc_command = {
    ["enabled"] = false,
	["format"] = "{jobclr}[Hors personnage] {ply}<clr:white> : ",
}

cfg.advert_command = {
    ["enabled"] = false,
	["format"] = "<clr:orange>[Annonce] {ply} : <clr:orange>"
}

cfg.custom_commands = {

}

cfg.game_events = {

    ["player_connect"] = {
        ["enable"] = true,
		["format"] = "<clr:green>[+] <clr:white>Le joueur <clr:gold>{username} <clr:white>s'est connecté au serveur"
    },

    ["player_disconnect"] = {
        ["enable"] = true,
		["format"] = "<clr:red>[-] <clr:white>Le joueur <clr:gold>{username} <clr:white>s'est déconnecté du serveur <clr:gold>[{reason}]"
    },

    ["server_say"] = {
        ["enable"] = true,
        ["format"] = "<clr:gray>[Console]: <clr:white>{text}",
    },
}

cfg.rank_parsers = {
    ["rainbow"] = {
        ["superadmin"] = false,

    },
    ["shake"] = {
        ["superadmin"] = false,
    },
    ["separator"] = {
        ["superadmin"] = false,
    },
    ["rgb"] = {
        ["superadmin"] = false,
    },
    ["clr"] = {
        ["superadmin"] = false,
    },
    ["font"] = {
        ["superadmin"] = false,
    },
    ["adafont"] = {
        ["superadmin"] = false,
    },
    ["adafont_mono"] = {
        ["superadmin"] = false,
    },
    ["bg_col"] = {
        ["superadmin"] = false,
    },
    ["theme"] = {
        ["superadmin"] = false,
    },
    ["time"] = {
        ["superadmin"] = false,
    },

    ["img"] = {},

}

cfg.chatlisteners_access_control = {
    ["enabled"] = false,

    ["jobs"] = {
        ["__inversed__"] = false,
        ["YourSuperCoolJob"] = false,
    },

    ["usergroups"] = {
        ["__inversed__"] = false,
        ["superadmin"] = false,
    },
}

cfg.autocompleters = {
    ["PlayerHelper"] = true,
    ["EmojiHelper"] = true,
    ["ParserHelper"] = true,
    ["DarkRP_Commands"] = true,
    ["SAM_Commands"] = true,
    ["Lyn_Commands"] = true,
    ["sAdmin_Commands"] = true,
}

cfg.pallete = {
    red = Color(255, 0, 0),
    green = Color(0, 255, 0),
    blue = Color(0, 0, 255),
    yellow = Color(255, 255, 0),
    orange = Color(255, 165, 0),
    purple = Color(128, 0, 128),
    pink = Color(255, 192, 204),
    cyan = Color(0, 255, 255),
    white = Color(255, 255, 255),
    black = Color(0, 0, 0),
	gold = Color(255, 215, 0),
	silver = Color(192, 192, 192),
	gray = Color(128, 128, 128),
}

if isfunction(echat.Restart) then echat:Restart() end

