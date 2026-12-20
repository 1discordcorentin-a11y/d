-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/logs/sh_cfg.lua
Logs = Logs || {}

Logs.Types = {
	["deaths"] = {
		columns={
			[1] = {"attacker", .3},
			[2] = {"victim", .3},
			[3] = {"wep", .15},
			[4] = {"during", .15},
		},
	},
	["police"] = {
		columns={
			[1] = {"attacker", .3},
			[2] = {"action", .1},
			[3] = {"victim", .3},
			[4] = {"info", .3},
		}
	},
	["damage"] = {
		columns = {
			[1] = {"attacker", .3}, 
			[2] = {"victim", .3},
			[3] = {"wep", .2}, 
			[4] = {"amount", .2}, 
		},
		on_duty = true,
	},
	["props"] = {
		columns = {
			[1] = {"victim", .3}, 
			[2] = {"prop", .3},
		}
	},
	["tools"] = {
		columns = {
			[1] = {"victim", .3}, 
			[2] = {"tool", .3},
			[3] = {"ent", .3},
		}
	},
	["textscreens"] = {
		columns = {
			[1] = {"victim", .3}, 
			[2] = {"ent", .25},
			[3] = {"text", .25},
		}
	},
	["advdupe"] = {
		columns = {
			[1] = {"victim", .3}, 
			[2] = {"constraints", .25},
			[3] = {"ents", .25},
		}
	},
	["hits"] = {
		columns = { 
			[1] = {"attacker", .3}, 
			[2] = {"customer", .25},
			[3] = {"victim", .25},
			[4] = {"info", .25},
		},
		on_duty = true,
	},
	["chat"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"type", .25},
			[3] = {"chat", .25},
		},
		on_duty = true,
	},
	["chat commands"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"command", .25},
			[3] = {"arguments", .25},
		},
		on_duty = true,
	},
	["cga"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"command", .1},
			[3] = {"arguments", .25},
			[4] = {"target", .3},
		}
	},
	["money"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"cost", .2},
			[3] = {"entity", .25},
			[4] = {"type", .2},
		},
		on_duty = true,
	},
	["undo"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"name", .25},
		}
	},
	["weapon switches"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"old", .25},
			[3] = {"new", .25},
		},
		on_duty = true,
	},
	["entity movement"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"entity", .25},
			[3] = {"type", .25},
		},
		on_duty = true,
	},
	["carry"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"entity", .25},
			[3] = {"type", .25},
		},
		on_duty = true,
	},
	["actions"] = {
		columns = {
			[1] = {"attacker", .3}, 
			[2] = {"victim", .3},
			[3] = {"type", .3},
		},
		on_duty = true,
	},
	["inventory"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"item", .2},
			[3] = {"type", .2},
		},
		on_duty = true,
	},
	["voice"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"type", .2},
		},
		on_duty = true,
	},
	["raids"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"type", .15},
			[3] = {"entity", .5},
		},
		on_duty = true,
	},
	["connections"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"type", .3},
		}
	},
	["jobs"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"old", .3},
			[3] = {"new", .3},
		}
	},
	["names"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"old", .3},
			[3] = {"new", .3},
		}
	},
	["demotions"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"demoter", .25},
			[2] = {"result", .05},
			[3] = {"reason", .3},
		}
	},
	["laws"] = {
		columns = {
			[1] = {"player", .3}, 
			[2] = {"type", .1},
			[3] = {"law", .6},
		}
	},
}

Logs.SAOnlyCommands = {
	["pm"] = true,
	["p"] = true,
	["r"] = true,
	["ga"] = true,
	["ac"] = true,
}

for k, v in pairs(Logs.Types) do
	table.insert(Logs.Types[k].columns, 1, {"date", .075})
end

Logs.Cache = {}
local function SetupTypeCache(k, v)
	Logs.Cache[k] = {}
	if v.to_collect then
		for key, _ in pairs(v.to_collect) do
			Logs.Cache[key] = {}
		end
	end
end
for k, v in pairs(Logs.Types) do
	SetupTypeCache(k, v)
end

function Logs.RegisterType(type, columns)
	Logs.Types[type] = {
		columns = columns
	}
	Logs.Cache[type] = {}
end

local limit = 300
function Logs.CacheEvent(key, data)
	local now = os.time()
	data.date = os.date('%H:%M:%S', now)
	-- Numeric timestamp for correct chronological sorting across midnight.
	data.date_sort = now
	data.event = key
	table.insert(Logs.Cache[key], 1, data)
	if #Logs.Cache[key] > limit then
		Logs.Cache[key][#Logs.Cache[key]] = nil
	end

	Logs.Store(data)
end

function Logs.FindParentLogType(type)
	for k, v in pairs(Logs.Types) do
		if v.to_collect && v.to_collect[type] then
			return v
		end
	end
end

--

plogs = plogs || {PlayerLog=function() end}

timer.Simple(0, function()
	DarkRP.log = function() end
end)
