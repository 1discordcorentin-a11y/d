-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud.lua
Cloud = Cloud or {}

Cloud.IncludeSV = (SERVER) and include or function() end
Cloud.IncludeCL = (SERVER) and AddCSLuaFile or include
Cloud.IncludeSH = function(path) 
	Cloud.IncludeSV(path) 
	Cloud.IncludeCL(path)
end

function Cloud.Print(msg)
	print("Cloud Gaming | " .. msg)
end

Cloud.DevMode = GetHostName() == "dev"
Cloud.QAMode = GetHostName() == "qa" or GetHostName() == "events"
Cloud.TestMode = Cloud.QAMode || Cloud.DevMode
Cloud.Season = "christmas"
Cloud.MapName = "rp_downtown_cloud_v2"

GiftR = GiftR or {}
GiftR.GetModel = function()
	return "models/props_junk/PlasticCrate01a.mdl"
end

Cloud.Seasons = {
	["halloween"] = {
		model = "models/halloween2015/pumbkin_n_f01.mdl",
		name = "Pumpkin",
		tag = "Halloween",
		color = Color(235, 97, 35),
	},
	["christmas"] = {
		model = "models/items/cs_gift.mdl",
		name = "Present",
		tag = "Christmas",
		color = Color(13, 89, 1),
	},
}

timer.Simple(1, function()
	function CanSubscribe(pl,unsubscribe)
		return Cloud.DevMode or Cloud.QAMode
	end
end)

Dev = Dev || {}
QA = QA || {Commands={}}
Test = Test or {Registered = {}}

if Cloud.TestMode then
	local function NormalizeQAArg(index, arg_data)
		if isstring(arg_data) then
			return {
				name = arg_data,
				type = "string",
				description = "",
			}
		end

		if !istable(arg_data) then
			return {
				name = "arg" .. index,
				type = "string",
				description = "",
			}
		end

		local arg_type = string.lower(tostring(arg_data.type || arg_data.kind || "string"))
		if arg_type != "list" then
			arg_type = "string"
		end

		local options = nil
		if istable(arg_data.options) then
			options = table.Copy(arg_data.options)
		end

		return {
			name = tostring(arg_data.name || arg_data.label || ("arg" .. index)),
			type = arg_type,
			description = tostring(arg_data.description || ""),
			options = options,
			getOptions = isfunction(arg_data.getOptions) and arg_data.getOptions or nil,
		}
	end

	function QA.Command(cmd, cback, info, metadata)
		if !isstring(cmd) or cmd == "" then return end
		if !isfunction(cback) then return end

		if istable(info) and !metadata then
			metadata = info
			info = nil
		end

		metadata = metadata || {}
		local args = {}
		for i, arg_data in ipairs(metadata.args || {}) do
			table.insert(args, NormalizeQAArg(i, arg_data))
		end

		concommand.Add("qa_" .. cmd, function(ply, console_cmd, console_args)
			cback(ply, console_args)
			Cloud.NotifyAll(ply:Nick() .. " ran QA command: " .. cmd .. " " .. table.concat(console_args, " "))
		end)

		QA.Commands[cmd] = {
			name = cmd,
			description = tostring(info || metadata.description || "No info provided."),
			category = tostring(metadata.category || "Other"),
			args = args,
		}
	end
else
	QA.Command = function() end
end

if Cloud.DevMode then
	function Dev.Command(cmd, cback)
		concommand.Add(cmd, cback)
	end

	function Dev.GetBot(index)
		return player.GetBots()[index || 1]
	end

	function Dev.Me()
		return player.GetHumans()[1]
	end

	function Dev.Ent()
		return Dev.Me():GetEyeTrace().Entity
	end

	Cloud.IncludeCL("cl_dev.lua")
	Cloud.IncludeSV("sv_dev.lua")
	Cloud.IncludeSH("sv_test.lua")
else
	function Dev.Command() end
	function Test.Register() end
end

PLAYER = FindMetaTable("Player")
ENTITY = FindMetaTable("Entity")
VECTOR = FindMetaTable("Vector")

Cloud.IncludeSH("cloud-lib/load_lib.lua")
if CLIENT then
	function Cloud.WordWrap(font, text, width)
		return DankUI.WordWrap(font, text, width)
	end
end
Cloud.IncludeSV("sv_mysql.lua")
Cloud.IncludeSV("sv_secure.lua")

Cloud.IncludeSH("npcs/sh_npcs.lua")
Cloud.IncludeSV("npcs/sv_npcs.lua")

Cloud.IncludeCL("votes/cl_votes.lua")
Cloud.IncludeSH("votes/sh_votes.lua")
Cloud.IncludeSV("votes/sv_votes.lua")

Cloud.IncludeCL("waypoints/cl_waypoint.lua")
Cloud.IncludeSV("waypoints/sv_waypoint.lua")
Cloud.IncludeSV("sv_commands.lua")
Cloud.IncludeCL("cl_player_data.lua")
Cloud.IncludeSV("sv_player_data.lua")
Cloud.IncludeCL("cl_timed_action.lua")
Cloud.IncludeSV("sv_timed_action.lua")
Cloud.IncludeSV("sv_util.lua")
Cloud.IncludeSH("sh_util.lua")
Cloud.IncludeSH("sh_bad_word.lua")
Cloud.IncludeSH("sh_"..engine.ActiveGamemode().."_cfg.lua")

function Cloud.NotifyAll(msg)
	net.Start("Cloud.Notify")
		net.WriteString(msg)
	net.Broadcast()
end

local commands_to_register = {}
function Cloud.CGACommand(name, desc, flag, args, func, cmdtable)
	commands_to_register[name] = {name=name, desc=desc, flag=flag, args=args, func=func, cmdtable=cmdtable}
end
hook.Add("D3A_Initialize", "CGA.CommandsAPI", function()
	for k, v in pairs(commands_to_register) do
		D3A.Commands.Register(k, v.desc, v.flag, v.args, v.func, v.cmdtable)
	end
end)

Cloud.IncludeSV("sv_event_queue.lua")
Cloud.IncludeCL("cl_event_queue.lua")

local files, folders = file.Find("cloud-gaming-shit/plugins/*", "LUA")
for k, v in ipairs(folders) do
	if Cloud.CFG.DevPlugins[v] and !Cloud.DevMode and !Cloud.QAMode then continue end
	if Cloud.CFG.DisabledPlugins[v] and !Cloud.DevMode then continue end
	if v == "seasonal" && !Cloud.Season then
		continue
	end
	Cloud.Print("Loaded plugin: " .. v)
	if v == "misc" then
		Cloud.IncludeSH("plugins/"..v.."/sh_"..engine.ActiveGamemode().."_load.lua")
	else
		Cloud.IncludeSH("plugins/" .. v .. "/sh_load.lua")
	end
end

Cloud.Print("Loaded.")

hook.Add("Initialize", "Cloud.Initialize", function() hook.Call("Cloud.Loaded", GAMEMODE) end)
