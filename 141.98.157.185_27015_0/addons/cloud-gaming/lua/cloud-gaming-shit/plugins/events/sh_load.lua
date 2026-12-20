-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/events/sh_load.lua
Cloud.Events = Cloud.Events or {}

Cloud.Questions.Register("join_event", "Event", "%.0sJoin %s's %s event?", 3, true, (Cloud.DevMode or Cloud.QAMode) and 5 or 40, 1)

Cloud.IncludeSH("events/sh_event_base.lua")
Cloud.IncludeSV("sv_events.lua")
Cloud.IncludeSV("sv_commands.lua")

Cloud.IncludeSH("custom/sh_custom.lua")

if Cloud.QAMode or Cloud.DevMode then
    Cloud.IncludeCL("custom/cl_debug.lua")
    Cloud.IncludeCL("custom/cl_help.lua")
    Cloud.IncludeCL("custom/cl_english.lua")
    Cloud.IncludeCL("custom/cl_file.lua")
    Cloud.IncludeCL("custom/cl_rule_creator.lua")
    Cloud.IncludeCL("custom/cl_custom.lua")
    Cloud.IncludeCL("custom/cl_entity_menu.lua")
end

Cloud.IncludeSV("custom/sv_utility_args.lua")
Cloud.IncludeSV("custom/sv_map.lua")
Cloud.IncludeSV("custom/sv_custom.lua")
Cloud.IncludeSV("custom/sv_spawns.lua")
Cloud.IncludeSV("custom/sv_file.lua")

Cloud.IncludeSV("sv_vote.lua")
Cloud.IncludeCL("cl_vote.lua")

local included_events = {}
local loaded_events = {}

Cloud.Events.Spawns = {
    ["admin_area"] = {7491, -3976, 7742, -3704, 12256},
    ["admin_tunnel"] = {7491, -3976, 7742, -3704, 12256}
}

Cloud.Events.LegacyMaps = {
    ["cs_house_v3"] = true,
    ["dm_trains"] = true,
    ["jgr_brokencitykonschris"] = true,
    ["koth_black_and_white_v4"] = true,
    ["race_cliffhouse"] = true,
    ["ssw_stunwarsimple"] = true,
    ["tdm_neon"] = true,
    ["ttt_island"] = true
}
Cloud.Events.LegacyMapOffset = Vector(3455, -193, 12397)

Cloud.Events.Disabled = {
    events = {
        ["deathmatch.dat"] = true,
        ["last man standing aw50.dat"] = true,
        ["race.dat"] = true,
        ["parkour.dat"] = true,
        ["king_of_the_hill.dat"] = true
    },
    maps = {
        ["cs_house_v3.dat"] = true,
        ["dm_trains.dat"] = true,
        ["race_cliffhouse.dat"] = true
    },
    builtin = {
        ["infected"] = true,
        ["gun_game"] = true,
        ["one_in_chamber"] = true,
        ["king_of_the_hill"] = true
    }
}

function Cloud.Events.GetEvent(name)
    return loaded_events[name]
end

local function LoadDirectory(dir, name, parent)
    EVENT = {} 

    if parent then
		if file.Exists(dir .. parent, "LUA") then
            include(dir .. parent)
			print("Loading parent " .. parent)
        end
    end

    local sv_file = (dir.."%s/server.lua"):format(name)
    local sh_file = (dir.."%s/shared.lua"):format(name)
    local cl_file = (dir.."%s/client.lua"):format(name)

    if SERVER and file.Exists(sv_file, "LUA") then
        include(sv_file)
    end
    if CLIENT and file.Exists(cl_file, "LUA") then
		if CLIENT then
			include(cl_file)
		else
			AddCSLuaFile(cl_file)
		end
    end
    if file.Exists(sh_file, "LUA") then
		if SERVER then
			//AddCSLuaFile(sh_file)
		end
        include(sh_file)
    end

    loaded_events[name] = EVENT

    EVENT = nil
end

function Cloud.Events.ReadFiles(dir, has_parent)
    local files, directories = file.Find(dir .. "*", "LUA")
    for _, v in pairs(directories) do
        if not included_events[v] then
            if v == "dev" and !Cloud.DevMode then continue end
            included_events[v] = true
            LoadDirectory(dir, v, has_parent && files[1])
            Cloud.Print("Loaded event " .. v)
        end
    end
end
Cloud.Events.ReadFiles("cloud-gaming-shit/plugins/events/events/")
hook.Add("Cloud.Loaded", "Events.Load", function()
    hook.Run("Events.LoadCustom")
end)
if Cloud.TestMode then
	concommand.Add("_reload_events", function(ply)
		included_events = {}
		loaded_events = {}
		Cloud.Events.ReadFiles("cloud-gaming-shit/plugins/events/events/")
		hook.Run("Events.LoadCustom") 
	end)
end

Cloud.IncludeCL("cl_events.lua")

nw.Register "inEvent"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
    :SetPlayer()

function PLAYER:InEvent()
    return self:GetNetVar("inEvent")
end

local function IsBlockedEventModel(displayName, modelPath)
    local blockedModels = Jobs and Jobs.BlockedModels or {}
    if blockedModels[displayName] or table.HasValue(blockedModels, modelPath) then
        return true
    end
    return string.StartsWith(string.lower(modelPath), "models/player/suits/")
end

local function RebuildEventModelWhitelist()
    local validModels = player_manager and player_manager.AllValidModels and player_manager.AllValidModels() or {}

    Cloud.Events.ModelWhitelist = {}
    Cloud.Events.ModelWhitelistList = {}
    Cloud.Events.ModelWhitelistLookup = {}

    for displayName, modelPath in pairs(validModels) do
        if !IsBlockedEventModel(displayName, modelPath) then
            Cloud.Events.ModelWhitelist[#Cloud.Events.ModelWhitelist + 1] = modelPath
            Cloud.Events.ModelWhitelistList[#Cloud.Events.ModelWhitelistList + 1] = {
                name = displayName,
                model = modelPath,
            }
            Cloud.Events.ModelWhitelistLookup[string.lower(modelPath)] = true
        end
    end

    table.sort(Cloud.Events.ModelWhitelistList, function(left, right)
        return tostring(left.name) < tostring(right.name)
    end)
end

Cloud.Events.RebuildModelWhitelist = RebuildEventModelWhitelist
RebuildEventModelWhitelist()

hook.Add("InitPostEntity", "Cloud.Events.RebuildModelWhitelist", function()
    RebuildEventModelWhitelist()
end)
