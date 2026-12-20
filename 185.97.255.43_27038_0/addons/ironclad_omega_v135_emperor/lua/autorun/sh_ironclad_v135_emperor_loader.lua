-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/autorun/sh_ironclad_v135_emperor_loader.lua
-- ============================================================================
-- IRONCLAD OMEGA V135.5 EMPEROR - UNIQUE BULLETPROOF MODULE LOADER
-- Уникальное имя файла (не конфликтует со старым sh_ironclad_loader.lua!)
-- Гарантированно грузит ядро (00_01..00_04) САМЫМ ПЕРВЫМ до всех модулей!
-- ============================================================================

AddCSLuaFile()

if _G._IRONCLAD_V135_BOOTSTRAPPED then return end
_G._IRONCLAD_V135_BOOTSTRAPPED = true

_G.IRONCLAD_VERSION = "135.5 EMPEROR FINAL"
_G.IRONCLAD_LOADED_MODULES = {}
_G.IRONCLAD_SKIPPED_MODULES = {}
_G.IRONCLAD_FOUND_DUPES = {}

local MOD_DIR = "ironclad_modules/"

-- 1. ЖЁСТКИЙ ПРИОРИТЕТ ЗАГРУЗКИ ЯДРА (ВСЕГДА ПЕРВЫМ, ДО ЛЮБЫХ МОДУЛЕЙ)
local PRIORITY_CORE = {
    "sh_00_01_ironclad_config.lua",
    "sv_00_02_ironclad_core_engine.lua",
    "cl_00_03_ironclad_ui.lua",
    "cl_00_04_ironclad_sync.lua",
}
local coreSet = {}
for i = 1, #PRIORITY_CORE do coreSet[PRIORITY_CORE[i]] = true end

local function LoadOneModule(fn)
    local path = MOD_DIR .. fn
    local prefix = string.sub(fn, 1, 3)
    local ok, err = true, nil

    if prefix == "sv_" then
        if SERVER then
            ok, err = xpcall(function() include(path) end, debug.traceback)
        end
    elseif prefix == "cl_" then
        if SERVER then
            AddCSLuaFile(path)
        else
            ok, err = xpcall(function() include(path) end, debug.traceback)
        end
    else
        if SERVER then AddCSLuaFile(path) end
        ok, err = xpcall(function() include(path) end, debug.traceback)
    end

    _G.IRONCLAD_LOADED_MODULES[#_G.IRONCLAD_LOADED_MODULES + 1] = { file = fn, ok = ok, err = err }
    if not ok then
        ErrorNoHalt("[IRONCLAD V135.5 ERROR] " .. fn .. ":\n" .. tostring(err) .. "\n")
    end
    return ok
end

for i = 1, #PRIORITY_CORE do
    LoadOneModule(PRIORITY_CORE[i])
end

-- 2. ЗАГРУЗКА ВСЕХ ОСТАЛЬНЫХ МОДУЛЕЙ КОНСТРУКТОРА
local files = file.Find(MOD_DIR .. "*.lua", "LUA") or {}
table.sort(files)

local loadedCount = #PRIORITY_CORE
for _, fn in ipairs(files) do
    if not coreSet[fn] then
        local enabled = true
        if SERVER and _G.Ironclad and isfunction(_G.Ironclad.IsModuleEnabled) then
            enabled = _G.Ironclad.IsModuleEnabled(fn)
        end
        if not enabled then
            _G.IRONCLAD_SKIPPED_MODULES[#_G.IRONCLAD_SKIPPED_MODULES + 1] = fn
        else
            if LoadOneModule(fn) then loadedCount = loadedCount + 1 end
        end
    end
end

MsgC(Color(0, 220, 255), "[IRONCLAD OMEGA V135.5 EMPEROR] ", Color(255, 255, 255),
    string.format("Ядро загружено первым! Модулей: %d | Отключено: %d | Стиль: %s\n",
        loadedCount, #_G.IRONCLAD_SKIPPED_MODULES,
        (_G.Ironclad and _G.Ironclad.Settings and _G.Ironclad.Settings.active_theme) or "cyber_neon"))

