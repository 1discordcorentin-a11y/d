-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/webws/extraflags_cl.lua
-- ============================================================
-- Доп. флаги игрока — клиентская часть.
-- Сервер (extraflags_sv.lua) шлёт КАЖДОМУ игроку только его собственный набор
-- флагов. Нужно это затем, что часть ограничений режется не только на сервере,
-- но и в UI: Q-меню выпиливает вкладки по юзергруппе (addons/rp_dev/.../
-- client/cl_proplist.lua → RemoveSandboxTabs), и без этого списка игрок
-- с флагом spawn_props получал bypass на сервере, но не видел вкладку «Обзор».
--
-- Проверка: rp.ExtraFlags.HasLocal("<key>").
-- ============================================================

rp.ExtraFlags = rp.ExtraFlags or {}
rp.ExtraFlags.Mine = rp.ExtraFlags.Mine or {}   -- [flag] = true

function rp.ExtraFlags.HasLocal(flag)
    if not flag then return false end
    return rp.ExtraFlags.Mine[flag] == true
end

local FLAG_TABS = {
        spawn_props    = {"spawnmenu.content_tab"},
        spawn_entities = {"spawnmenu.category.npcs", "spawnmenu.category.entities"},
        spawn_media    = {"spawnmenu.category.entities"}, -- радио и телевизор (rp_media)
        spawn_weapons  = {"spawnmenu.category.weapons"},
        give_weapons   = {"spawnmenu.category.weapons"},
        spawn_vehicles = {"spawnmenu.category.vehicles"},
}

-- Проверяется и при создании вкладок, и при их фильтрации в cl_proplist.
function rp.ExtraFlags.KeepTab(text)
    for flag, phrases in pairs(FLAG_TABS) do
        if rp.ExtraFlags.HasLocal(flag) then
            for _, phrase in ipairs(phrases) do
                if text == '#' .. phrase or text == language.GetPhrase(phrase) then return true end
            end
        end
    end
    return false
end

net.Receive("ExtraFlags_Mine", function()
    local set = {}
    local n = net.ReadUInt(8)
    for _ = 1, n do
        local flag = net.ReadString()
        if flag ~= "" then set[flag] = true end
    end

    -- Вкладки Q-меню закрываются безвозвратно (CloseTab), поэтому при выдаче
    -- флага на лету меню нужно пересобрать — иначе вкладка появится только
    -- после перезахода.
    local changed = false
    for flag in pairs(set) do
        if not rp.ExtraFlags.Mine[flag] then changed = true break end
    end
    if not changed then
        for flag in pairs(rp.ExtraFlags.Mine) do
            if not set[flag] then changed = true break end
        end
    end

    rp.ExtraFlags.Mine = set
    hook.Run("ExtraFlags_Updated", set)

    if not changed then return end
    if IsValid(g_SpawnMenu) and g_SpawnMenu:IsVisible() then
        hook.Add("OnSpawnMenuClose", "ExtraFlags_Reload", function()
            hook.Remove("OnSpawnMenuClose", "ExtraFlags_Reload")
            timer.Simple(0, function() RunConsoleCommand("spawnmenu_reload") end)
        end)
    else
        RunConsoleCommand("spawnmenu_reload")
    end
end)

