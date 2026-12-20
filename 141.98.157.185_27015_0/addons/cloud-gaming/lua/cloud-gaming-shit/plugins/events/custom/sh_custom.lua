-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/events/custom/sh_custom.lua
Event = Event or {}
Event.Custom = Event.Custom or {}

nw.Register('WeaponTable')

Event.Custom.UtilityArgs = {
    ["AllPlayers"] = {type = "player", runner = true},
    ["RandomPlayer"] = {type = "player"},
    ["RandomPlayerOnTeam"] = {type = "player", args="team"},
    ["RandomPlayers"] = {args="amount", type = "player", runner = true},
    ["RandomPlayersPercent"] = {args="percent", type = "player", runner = true},
    ["PlayersWithVariable"] = {args="name", type = "player", runner = true},
    ["PlayersOnTeam"] = {args="name", type = "player", runner = true},
    ["PlayerCount"] = {type = "number"},
    ["TeamPlayerCount"] = {type = "number", args="team"}
}

Event.Custom.TeamOrder = {
	[1] = "blue",
	[2] = "red",
	[3] = "green",
	[4] = "yellow",
	[5] = "pink",
	[6] = "white",
	[7] = "black"
}

Event.Custom.Teams = {
    ["blue"] = Color(0, 0, 255),
    ["red"] = Color(255, 0, 0),
    ["green"] = Color(0, 255, 0),
    ["yellow"] = Color(255, 255, 0),
    ["pink"] = Color(255, 0, 255),
    ["white"] = Color(255, 255, 255),
    ["black"] = Color(0, 0, 0)
}

Event.Custom.ArgChoices = {
    ["realm"] = {"server", "player"},
    ["operation"] = {"+1", "-1"},
    ["color"] = table.GetKeys(Event.Custom.Teams)
}

Event.Custom.Types = {
    ["player"] = {"victim", "attacker"},
    ["input"] = {"var_team", "var_player", "var_server"}
}

function Event.Custom.GetType(arg)
    for k, v in pairs(Event.Custom.Types) do
        if table.HasValue(v, arg) then 
            return k
        end
    end
end

function Event.Custom.PartitionData(data)
    local count = 0
    local tbls = {}
    local index = 1
    for k, v in pairs(data) do
        if !tbls[index] then
            tbls[index] = {}
        end
        count = count + 1
        tbls[index][k] = v
        if count % 100 == 0 then
            index = index + 1
        end
    end
    return tbls
end

function Event.Custom.SendMap(entities, props, props_count, id)
    net.Start("Event.Map")
        net.WriteInt(id, 3)
        net.WriteUInt(props_count, 4)
        net.WriteTable(entities)
    net.SendToServer()
    local index = 1
	if props_count > 0 then
		timer.Create("Event.Map.Net", 0.15, props_count, function()
			net.Start("Event.Map")
				net.WriteInt(id, 3)
				net.WriteTable(props[index])
			net.SendToServer()       
			index = index + 1
		end)
	end
end

local function GetTeamVar(name, ply, event)
    if !ply:IsPlayer() then return false end
    local team_name = event:GetVariable("player", "team", ply)
    return event:GetVariable("team", name, team_name)
end

Event.Custom.Objects = {
    ["var_player"] = {requires_args = true, func=function(name, ply, event) return ply:IsPlayer() and event:GetVariable("player", name, ply) end, type="string"},
    ["var_team"] = {requires_args = true, func=GetTeamVar, type="string"},
    ["var_server"] = {func=function(name, event) return event:GetVariable("server", name) end, type="string"},
}

local function ParseObjects(obj, obj2)
    if isnumber(obj) or isnumber(obj2) then
        if isnumber(obj) and !isnumber(obj2) then
            obj2 = tonumber(obj2)
        elseif isnumber(obj2) and !isnumber(obj) then
            obj = tonumber(obj)
        end
    end
    return obj, obj2
end

Event.Custom.Statements = {
    ["greater than"] = function(obj, obj2) local obj, obj2 = ParseObjects(obj, obj2) return obj > obj2 end,
    ["less than"] = function(obj, obj2) local obj, obj2 = ParseObjects(obj, obj2) return obj < obj2 end,
    ["equals"] = function(obj, obj2) local obj, obj2 = ParseObjects(obj, obj2) return obj == obj2 end,
    ["does not equal"] = function(obj, obj2) local obj, obj2 = ParseObjects(obj, obj2) return obj != obj2 end
}

local function WinEvent(ply, event)
    if Event.Custom.IsTeamEvent(event) then
        local t = event:GetVariable("player", "team", ply)
        event:Won(Event.Custom.GetTeamPlayers(event, t), true, t)
    else
        event:Won(ply, true)
    end
end

local function UpdateVar(name, realm, operation, event, ply)
    if realm != "server" and !ply:IsPlayer() then return false end
    if realm == "team" then
        ply = event:GetVariable("player", "team", ply)
    end
    local var = event:GetVariable(realm, name, ply)
    if !var then
        print("Var: " .. name .. " on realm: " .. realm .. " was not found!")
        return
    end
    if operation == "+1" then
        event:UpdateVariable(realm, name, var + 1, ply)
    elseif operation == "-1" then
        event:UpdateVariable(realm, name, var - 1, ply)
    else
        event:UpdateVariable(realm, name, operation, ply)
    end
end

local function NotifyPlayerVar(ply, name, event)
    local var = event:GetVariable("player", name, ply)
    if !var then return end
    Cloud.Events.Notify(ply, var .. " " .. name)
end

local function NotifyTeamVar(team_ply, name, event)
    if !team_ply:IsPlayer() then return false end
    local team_name = event:GetVariable("player", "team", team_ply)
    local plys = {}
    event:DoToAllPlayers(function(ply)
        if event:GetVariable("player", "team", ply) == team_name then
            table.insert(plys, ply)
        end
    end)
    local var = event:GetVariable("team", name, team_name)
    if !var then
        print(name .. " variable doesn't exist")
        return
    end
    Cloud.Events.Notify(plys, var .. " " .. name)
end

local function ChangeTeam(ply, new_team, event)
    event:UpdateVariable("player", "team", new_team, ply)
    event:AssignPlayerColor(ply)
end

local function DropWeapon(ply)
    local wep = ply:GetActiveWeapon()
    if IsValid(wep) then
        ply:dropDRPWeapon(wep)
    end
end

local function RemoveEntity(id)
    for k, v in pairs(ents.GetAll()) do
        if v:GetClass() == "event_ent" and v:GetID() == id then
            v:Remove()
        end
    end
end

local function CreateArg(name, type)
    return {name = name, type = type}
end

local function SetClip(ply, amount, clip)
    local wep = ply:GetActiveWeapon()
    if IsValid(wep) then
        if clip == "2" then
            wep:SetClip2(amount)
        else
            wep:SetClip1(amount)
        end
    end
end

function Event.Custom.TypeMatches(typ1, typ2)
    return typ1 == typ2 or (typ1 == "number" and typ2 == "string") or (typ1 == "string" and typ2 == "number")
end

local function FadeScreen(ply, color, time, hold)
    if !isnumber(hold) then return end 
    ply:ScreenFade(SCREENFADE.IN, Event.Custom.Teams[color], time, hold)
end

local ply_arg = CreateArg("player", "player")
local amount_arg = CreateArg("amount", "number")
local name_arg = CreateArg("name", "string")
local operation_arg = CreateArg("operation", "string")
local msg_arg = CreateArg("msg", "string")

Event.Custom.Actions = {
    ["strip"] = {args = {[1] = ply_arg}, func = function(ply) ply:StripWeapons() end, desc="strips the given player of weapons"},
    ["give_weapon"] = {args = {[1] = ply_arg, [2] = name_arg}, func = function(ply, name) print(ply, name) ply:Give(name) end, desc="gives the given player the given weapon"},
    ["set_health"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) ply:SetHealth(amount) end, desc="sets the given players health to the given amount"},
    ["add_health"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) ply:SetHealth(ply:Health() + amount) end, desc="adds the given amount to the given players health amount"},
    ["add_armor"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) ply:SetArmor(ply:Armor() + amount) end, desc="adds the given amount to the given players armor amount"},
    ["set_armor"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) ply:SetArmor(amount) end, desc="sets the given players armor to the given amount"},
    ["strip_ammo"] = {args = {[1] = ply_arg}, func = function(ply) ply:StripAmmo() end, desc="strips the given players ammo"},
    ["give_ammo"] = {args = {[1] = ply_arg, [2] = amount_arg, [3] = name_arg}, func = function(ply, amount, name) ply:GiveAmmo(amount, name) end, desc="gives the given player, the given amount of the given ammo type"},
    ["set_ammo"] = {args = {[1] = ply_arg, [2] = amount_arg, [3] = name_arg}, func = function(ply, amount, name) ply:SetAmmo(amount, name) end, desc="sets the given players, to the given amount of the given ammo type"},
    ["set_clip1"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) SetClip(ply, amount, "1") end, desc="sets the players clip 1 ammo of their active weapon to the given amount"},
    ["set_clip2"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) SetClip(ply, amount, "2") end, desc="sets the players clip 2 ammo of their active weapon to the given amount"},
    ["add_clip1"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) SetClip(ply, ply:Clip1() + amount, "1") end, desc="adds the players clip 1 ammo of their active weapon to the given amount"},
    ["add_clip2"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount) SetClip(ply, ply:Clip2() + amount, "2") end, desc="adds the players clip 2 ammo of their active weapon to the given amount"},
    ["change_team"] = {args = {[1] = ply_arg, [2] = CreateArg("new_team", "string")}, func = ChangeTeam, desc="changes the team of the given player to the given team"},
    ["freeze"] = {args = {[1] = ply_arg}, func = function(ply) ply:Freeze(true) end, desc="freezes the given player"},
    ["drop_weapon"] = {args = {[1] = ply_arg}, func = DropWeapon, desc="drops the players active weapon"},
    ["remove_entity"] = {args = {[1] = CreateArg("id", "string")}, func = RemoveEntity, desc="removes the entity with the given id"},
    ["unfreeze"] = {args = {[1] = ply_arg}, func = function(ply) ply:Freeze(false) end, desc="unfreezes the given player"},
    ["respawn"] = {args = {[1] = ply_arg}, func = function(ply, event) ply:KillSilent() end, desc="respawns the player"},
    ["notify"] = {args = {[1] = ply_arg, [2] = msg_arg}, func = function(ply, msg) print(ply, msg) Cloud.Events.Notify(ply, msg) end, desc="puts message in chat for the given player"},
    ["win_event"] = {args = {[1] = ply_arg}, func = WinEvent, desc="makes the given player win the event"},
    ["remove_player"] = {args = {[1] = ply_arg}, func = function(ply, event) event:RemovePlayer(ply) end, desc="removes player from event and respawns them"},
    ["gravity_multiply"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount, event) ply:SetGravity(amount) end, desc="multiplies the gravity of given player (0.5 lowers gravity by half)"},
    ["set_run_speed"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount, event) ply:SetRunSpeed(amount) end, desc="sets the given players run speed to the given amount (default is around 600)"},
    ["set_walk_speed"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount, event) ply:SetWalkSpeed(amount) end, desc="sets the given players walk speed to the given amount (default is around 400)"},
    ["multiply_crouch_speed"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount, event) ply:SetCrouchedWalkSpeed(amount) end, desc="multiplys the given players crouch speed relative to their walk speed (works with values 0 to 1, using 1 would mean crouch speed is the same as walk speed)"},
    ["set_slow_walk_speed"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount, event) ply:SetSlowWalkSpeed(amount) end, desc="sets the given players slow walk speed to the given amount"},
    ["set_step_size"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount, event) ply:SetStepSize(amount) end, desc="sets the given players step size to the given amount (default is 18)"},
    ["set_jump_power"] = {args = {[1] = ply_arg, [2] = amount_arg}, func = function(ply, amount, event) ply:SetJumpPower(amount) end, desc="sets the given players jump power to the given amount (default is 205)"},
    ["set_model"] = {args = {[1] = ply_arg, [2] = CreateArg("model", "string")}, func = function(ply, mdl, event) ply:SetModel(mdl) end, desc="sets the given players model to the given model (https://csite.io/tools to see a player model list)"},
    ["fade_screen"] = {args = {[1] = ply_arg, [2] = CreateArg("color", "string"), [3] = CreateArg("fade_time", "number"), [4] = CreateArg("fade_time", "number")}, func = FadeScreen, desc="fades the players screen"},
    ["notify_p_var"] = {args = {[1] = ply_arg, [2] = name_arg}, func = NotifyPlayerVar, desc="notifys the given player of their own player variable"},
    ["notify_t_var"] = {args = {[1] = ply_arg, [2] = name_arg}, func = NotifyTeamVar, desc="notifys the given team of their own team variable"},
    ["update_variable_s"] = {args = {[1] = name_arg, [2] = operation_arg}, func = function(name, operation, event) UpdateVar(name, "server", operation, event) end, desc="updates the given server variable"},
    ["update_variable_p"] = {args = {[1] = name_arg, [2] = operation_arg, [3] = ply_arg}, func = function(name, operation, ply, event) UpdateVar(name, "player", operation, event, ply) end, desc="updates the given player variable for the given player"},
    ["update_variable_t"] = {args = {[1] = name_arg, [2] = operation_arg, [3] = ply_arg}, func = function(name, operation, ply, event) UpdateVar(name, "team", operation, event, ply) end, desc="updates the given team variable for the given team"},
    ["trigger_rule"] = {args = {[1] = name_arg}, func = function(...) 
		local args = {...}
		local name = args[1]
		local event = args[#args]
		table.remove(args, 1)
		table.remove(args, #args)
		event:RunRule(name, unpack(args)) 
	end, desc=""},
}

Event.Custom.Events = {
    ["OnStart"] = {name = "Event Starts", is_event_func = true, desc="the event starts"},
    ["Trigger"] = {name = "Rule Triggered", is_event_func = true, desc="triggered by rule", args={[1] = CreateArg("arg1", "arg"), [2] = CreateArg("arg2", "arg"), [3] = CreateArg("arg3", "arg"), [4] = CreateArg("arg4", "arg")}},
    ["PlayerLoadout"] = {name = "Player Loadout", is_event_func = true, desc="a player is spawning/starting the event, use this to give players weapons, set their health etc", args = {[1] = CreateArg("player", "player")}},
    ["PlayerSpawn"] = {name = "Player Respawns", is_event_func = true, desc="a player respawns, is not called when the event starts, only after the player dies and spawns", args = {[1] = CreateArg("player", "player")}},
    ["PlayerDeath"] = {name = "Player Dies", is_event_func = false, desc="a player dies", args = {[1] = CreateArg("victim", "player"), [2] = CreateArg("weapon", "entity"), [3] = CreateArg("attacker", "player")}},
    ["EntityTakeDamage"] = {name = "Entity Takes Damage", is_event_func = false, desc="a entity takes damage", args = {[1] = CreateArg("victim", "player"), [2] = CreateArg("dmg info", "dmg info")}},
    ["PlayerPickupDarkRPWeapon"] = {name = "Picks Up Weapon", is_event_func = false, desc="a player picks up a weapon", args = {[1] = CreateArg("player", "player"), [2] = CreateArg("weapon", "entity"), [3] = CreateArg("weapon_class", "string")}},
    ["PlayerHurt"] = {name = "Player Takes Damage", is_event_func = false, desc="a player takes damage", args = {[1] = CreateArg("victim", "player"), [2] = CreateArg("attacker", "player"), [3] = CreateArg("health_remaining", "number"), [4] = CreateArg("damage_taken", "number")}},
    ["PlayerSay"] = {name = "Player Chats", is_event_func = false, desc="a player talks in chat", args = {[1] = CreateArg("talker", "player"), [2] = msg_arg}},
    ["Event.Ent.Touch"] = {name = "Entity Touched", is_event_func = false, desc="a player touches the entity", args = {[1] = CreateArg("id", "string"), [2] = CreateArg("player", "player")}},
    ["Event.Ent.Use"] = {name = "Entity Used", is_event_func = false, desc="a player uses the entity", args = {[1] = CreateArg("id", "string"), [2] = CreateArg("player", "player")}}
}

function Event.Custom.EventNameToID(event_name)
    for k, v in pairs(Event.Custom.Events) do
        if v.name == event_name then
            return k
        end
    end
end

function Event.Custom.ActionArgIndex(action, arg)
    for k, v in pairs(Event.Custom.Actions[action].args) do
        if v.name == arg then
            return k
        end
    end
end
