-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/turfs/sh_cfg.lua
Turfs = Turfs || {Registered={}}

Turfs.Spots = {
    ["residential"] = {
    	['residential'] = {
			circle =  Vector(-4239.9135742188, -6396.7592773438, -203.96875),
			enclosed = {
				x1      =       -4684.2143554688,
				x2      =       -3062.6157226562,
				y1      =       -7487.6791992188,
				y2      =       -3945.6740722656,
				z1      =       -235,
				z2      =       500
	   }
	}
    },
    ["farm"] = {
		['farm'] = {
			circle = Vector(5405.789063, 941.672913, -200)
		}
    },
    ["beach"] = {
		line_z = -205,
		['beach'] = {
        	circle = Vector(4481.266113, -6204.304688, -305),
			line_z = -300,
			enclosed = {
				x1      =       3800,
				x2      =       5352,
				y1      =       -7500,
				y2      =       -4580,
				z1      =       -350,
				z2      =       500,
			}
		}
    },
    ["industrial"] = {
    	['industrial'] = {
			circle = Vector(-3645, 2825, -200)
		}
    },
	["meth buyer"] = {
		['meth buyer'] = {circle = Vector(3426, 1708, -200)},
	},
	["hoboville"] = {
		['hoboville'] = {circle=Vector(3195.239258, 3396.408936, -190)}
	},
	["underground garage"] = {
		['underground garage'] = {
			circle = Vector(-5324.1865234375, -1882.4431152344, -436.96875),
			line_z = -411
		}
	},
	["suburban"] = {
		['suburban'] = {circle = Vector(-1342.9810791016, -9670.521484375, -203.96875)}
	},
	["sewers"] = {
		['sewers'] = {
			circle = Vector(-1240.9760742188, 4016.0952148438, -439.96875),
			line_z = -433,
			enclosed = {
				x1      =       -1520.166015625,
				x2      =       -171.03143310547,
				y1      =       3304.1372070312,
				y2      =       4225.900390625,
				z1      =       -1050,
				z2      =       -250,
			}
		}
	}
}

-- score_mode: "zone" = points from holding capture zone; "kills" = points from kills only; "lives" = no NLR but each gang has limited lives, eliminated gangs get NLR. kills_to_win: optional. lives_per_gang: for "lives" mode (e.g. 20)
function Turfs.Register(id, get_team_func, get_color_func, on_start, on_end, required_teams, color, score_mode, kills_to_win, lives_per_gang, display_name)
	Turfs.Registered[id] = {
		get_team = get_team_func,
		get_color = get_color_func,
		on_start = on_start,
		on_end = on_end,
		required_teams = required_teams,
		color = color,
		score_mode = score_mode or "zone",
		kills_to_win = kills_to_win,
		lives_per_gang = lives_per_gang or 20,
		display_name = display_name,
	}
end
