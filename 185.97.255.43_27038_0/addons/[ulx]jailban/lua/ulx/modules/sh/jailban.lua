-- oink.industries
-- lua source: addons/[ulx]jailban/lua/ulx/modules/sh/jailban.lua
-- sh_jailban.lua
-- Финальное расширение ULX: Jailban + Unjailban с меню

---------------------------------
-- Jailban по игроку
---------------------------------
function ulx.jailban( calling_ply, target_ply, minutes, reason )
    local time = "for #s"
    if minutes == 0 then time = "permanently" end
    local str = "#A jail-banned #T " .. time
    if reason and reason ~= "" then str = str .. " (#s)" end
    ulx.fancyLogAdmin(calling_ply, str, target_ply, minutes ~= 0 and ULib.secondsToStringTime( minutes * 60 ) or reason, reason )
    ULib.queueFunctionCall( GJailBan.jailban, calling_ply, target_ply, minutes, reason, calling_ply )
end

local ban = ulx.command( "Utility", "ulx jailban", ulx.jailban, "!jailban", false, false, true )
ban:addParam{ type=ULib.cmds.PlayerArg }
ban:addParam{ type=ULib.cmds.NumArg, hint="minutes, 0 for perma", ULib.cmds.optional, ULib.cmds.allowTimeString, min=0 }
ban:addParam{ type=ULib.cmds.StringArg, hint="reason", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes=ulx.common_kick_reasons }
ban:defaultAccess( ULib.ACCESS_ADMIN )
ban:help( "Jailbans target." )

---------------------------------
-- Jailban по SteamID
---------------------------------
function ulx.jailbanid( calling_ply, target_steamid, minutes, reason )
    if not ULib.isValidSteamID( target_steamid ) then
        ULib.tsayError( calling_ply, "Invalid steamid." )
        return
    end

    local time = "for #s"
    if minutes == 0 then time = "permanently" end
    local str = "#A jail-banned #s " .. time
    if reason and reason ~= "" then str = str .. " (#s)" end
    ulx.fancyLogAdmin(calling_ply, str, target_steamid, minutes ~= 0 and ULib.secondsToStringTime( minutes * 60 ) or reason, reason )
    ULib.queueFunctionCall( GJailBan.jailbanid, calling_ply, target_steamid, minutes, reason, calling_ply )
end

local banid = ulx.command( "Utility", "ulx jailbanid", ulx.jailbanid, "!jailbanid", false, false, true )
banid:addParam{ type=ULib.cmds.StringArg, hint="steamid" }
banid:addParam{ type=ULib.cmds.NumArg, hint="minutes, 0 for perma", ULib.cmds.optional, ULib.cmds.allowTimeString, min=0 }
banid:addParam{ type=ULib.cmds.StringArg, hint="reason", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes=ulx.common_kick_reasons }
banid:defaultAccess( ULib.ACCESS_ADMIN )
banid:help( "Jailbans steamid." )

---------------------------------
-- Unjailban по игроку (список)
---------------------------------
function ulx.unjailban_player( calling_ply, target_ply )
    if not IsValid(target_ply) then
        ULib.tsayError( calling_ply, "Игрок не найден.", true )
        return
    end

    ulx.fancyLogAdmin( calling_ply, "#A unjail-banned #T", target_ply )
    ULib.queueFunctionCall( GJailBan.unjailban, target_ply:SteamID() )
end

local unban = ulx.command( "Utility", "ulx unjailban", ulx.unjailban_player, "!unjailban", false, false, true )
unban:addParam{
    type = ULib.cmds.PlayerArg,
    hint = "игрок",
    completes = function()
        local jailbanned = {}
        for _, ply in ipairs(player.GetAll()) do
            if ply.jailbanned then
                table.insert(jailbanned, ply:Nick())
            end
        end
        return jailbanned
    end
}
unban:defaultAccess( ULib.ACCESS_ADMIN )
unban:help( "Unjailbans target (список только jailbanned игроков)." )

---------------------------------
-- Unjailban по SteamID
---------------------------------
function ulx.unjailban_id( calling_ply, target_steamid )
    if not ULib.isValidSteamID( target_steamid ) then
        ULib.tsayError( calling_ply, "Invalid steamid." )
        return
    end

    ulx.fancyLogAdmin( calling_ply, "#A unjail-banned #s", target_steamid )
    ULib.queueFunctionCall( GJailBan.unjailban, target_steamid )
end

local unban_id = ulx.command( "Utility", "ulx unjailbanid", ulx.unjailban_id, "!unjailbanid", false, false, true )
unban_id:addParam{ type=ULib.cmds.StringArg, hint="steamid" }
unban_id:defaultAccess( ULib.ACCESS_ADMIN )
unban_id:help( "Unjailbans target by SteamID." )

---------------------------------
-- Добавление в ULX меню
---------------------------------
if ulx and ulx.menu then
    -- Jailban
    ulx.menu.Register( "Jailban", "Utility", "Посадить игрока в jailban", function()
        local options = {}
        for _, ply in ipairs(player.GetAll()) do
            table.insert(options, ply:Nick())
        end
        return options
    end, function( target_name )
        Derma_StringRequest("Jailban", "Введите время (минуты, 0 = перма):", "10", function(time)
            Derma_StringRequest("Jailban", "Введите причину:", "Jailban через меню", function(reason)
                RunConsoleCommand("ulx", "jailban", target_name, time, reason)
            end)
        end)
    end )

    -- Unjailban
    ulx.menu.Register( "Unjailban", "Utility", "Снять jailban с игрока", function()
        local options = {}
        for _, ply in ipairs(player.GetAll()) do
            if ply.jailbanned then
                table.insert(options, ply:Nick())
            end
        end
        return options
    end, function( target_name )
        RunConsoleCommand("ulx", "unjailban", target_name)
    end )
end

-- Таблица активных jailban'ов (SteamID -> данные)
local activeJailbans = {}

-- Загружаем из файла при старте
local jailFile = "active_jailbans.txt"
if file.Exists(jailFile, "DATA") then
    local data = file.Read(jailFile, "DATA")
    activeJailbans = util.JSONToTable(data) or {}
end

local function SaveActiveJailbans()
    file.Write(jailFile, util.TableToJSON(activeJailbans, true))
end

-- Хук: при заходе игрока проверяем его SteamID
hook.Add("PlayerInitialSpawn", "RestoreJailban", function(ply)
    local sid = ply:SteamID()
    if activeJailbans[sid] then
        local jb = activeJailbans[sid]
        -- повторно применяем наказание
        GJailBan.jailbanid(nil, sid, jb.minutes, jb.reason, nil)
        ply.jailbanned = true
        ply:ChatPrint("Ваш jailban восстановлен.")
    end
end)

-- Перехват ulx.jailbanid чтобы сохранять в файл
local old_jailbanid = ulx.jailbanid
function ulx.jailbanid(calling_ply, target_steamid, minutes, reason)
    old_jailbanid(calling_ply, target_steamid, minutes, reason)
    activeJailbans[target_steamid] = {
        minutes = minutes,
        reason = reason,
        start = os.time()
    }
    SaveActiveJailbans()
end

-- Перехват ulx.unjailban_id чтобы удалять из файла
local old_unjailban_id = ulx.unjailban_id
function ulx.unjailban_id(calling_ply, target_steamid)
    old_unjailban_id(calling_ply, target_steamid)
    activeJailbans[target_steamid] = nil
    SaveActiveJailbans()
end

