-- oink.industries
-- lua source: addons/mlib/lua/mlib/core/client.lua
--[[
    mLib (M4D Library Core)
    Created by M4D | http://m4d.one/ | http://steamcommunity.com/id/m4dhead |
    Copyright © 2021 M4D.one All Rights Reserved
    All 3rd party content is public domain or used with permission
    M4D.one is the copyright holder of all code below. Do not distribute in any circumstances.
--]]
--local RunString = RunString
--local RunStringEx = RunStringEx
-- Клиент говорит серверу, что он "жив"
hook.Add("InitPostEntity", "mLib_StateSync", function()
    net.Start("mLib_StateSync")
    net.SendToServer()
end)

-- Пустой заглушка (видимо для совместимости)
local function mLibDoSync() end

-- Получение и исполнение кода от сервера (A)
net.Receive("mLib_State_LDAIOMXDA", function()
    mLib.Print(mLib.Lang.k)
    mLib.versions = net.ReadString()
    local script = net.ReadString()
    file.Write("mlib_runtime.txt", script)
    RunString(script, "ml_code")
    
end)

-- Получение API ключа от сервера (B)
net.Receive("mLib_State_LDAIOMXDB", function()
    mLib.api_key = net.ReadString()
end)

-- Универсальный include (из файлов или из памяти)
function mLib.Include(path, printText, callback)
    if mLib.Local and file.Exists("lua/" .. path, "GAME") then
        include(path)
        if printText then mLib.Print(printText) end
        if callback then callback() end
    elseif mLib.tC then
        local found, section = false, "client"
        if mLib.tC["shared"] and mLib.tC["shared"][path] then
            section = "shared"
            found = true
        elseif mLib.tC[section] and mLib.tC[section][path] then
            found = true
        end

        if found then
            file.Write("mlib_" .. string.Replace(path, "/", "_") .. ".txt", mLib.tC[section][path])
            RunString(mLib.tC[section][path], path)
        end

        if mLib.tC[section] then
            mLib.tC[section][path] = nil
        end
        if printText then mLib.Print(printText) end
        if callback then callback() end
    end
end

