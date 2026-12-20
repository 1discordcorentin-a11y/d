-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_30_ironclad_indestructible_props_fps.lua
--[[
================================================================================
  IRONCLAD INDESTRUCTIBLE PROPS & ZERO-DECAL FPS BOOSTER V1.0
  Сервер: "ДЕДУШКА | ПЕСОЧНИЦА" | Стандарт: Ironclad Omega
  Назначение:
    1. 100% Неразрушимые пропы (столы, ящики, стёкла, мебель не ломаются и
       не плодят физические осколки/гибы, убивающие TPS и FPS)
    2. Полное отключение/очистка декалей (следов от пуль, крови, взрывов)
       на сервере и клиентах — стабильный высокий FPS и меньше сетевого мусора
    3. Полная совместимость с NPC, VIP-питомцами, манипринтерами, транспортом
       и игровыми энтити (ничего лишнего не блокируется)
================================================================================
]]

if SERVER then AddCSLuaFile() end

local IsValid = IsValid
local string_lower = string.lower
local string_StartsWith = string.StartsWith
local timer = timer
local hook = hook

-- Классы пропов, которым запрещено разрушение и спавн осколков
local INDESTRUCTIBLE_CLASSES = {
    ["prop_physics"]             = true,
    ["prop_physics_multiplayer"] = true,
    ["prop_physics_override"]    = true,
    ["prop_physics_respawnable"] = true,
    ["prop_dynamic"]             = true,
    ["prop_dynamic_override"]    = true,
}

-- Исключения: игровые/интерактивные энтити, которые не должны считаться обычными пропами
local function IsProtectedProp(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() or ent:IsVehicle() then return false end
    if ent.XDE_ShopPet or ent._IC_AllowBreak then return false end
    local cls = ent:GetClass()
    if not INDESTRUCTIBLE_CLASSES[cls] then return false end
    -- Не трогаем транспорт и сиденья
    if string_StartsWith(cls, "prop_vehicle") or string_StartsWith(cls, "glide_") then return false end
    return true
end

-- ============================================================================
-- SERVER: НЕРАЗРУШИМЫЕ ПРОПЫ + ZERO-GIBS + КОНТРОЛЬ СЕРВЕРНЫХ ДЕКАЛЕЙ
-- ============================================================================
if SERVER then
    local function HardenProp(ent)
        if not IsProtectedProp(ent) then return end
        ent:SetKeyValue("minhealthdmg", "999999")
        ent:SetKeyValue("PerformanceMode", "1")
        ent:SetHealth(999999)
        ent:SetMaxHealth(999999)
    end

    -- 1. Блокируем любой урон по пропам (выстрелы, взрывы, удары, огонь)
    hook.Add("EntityTakeDamage", "Ironclad_IndestructibleProps_DMG", function(target, dmg)
        if IsProtectedProp(target) then
            if dmg then
                dmg:SetDamage(0)
                dmg:ScaleDamage(0)
            end
            return true
        end
    end)

    -- 2. Блокируем движковые Input'ы Break / RemoveHealth (чтобы пропы не ломались даже от взрывов/триггеров)
    hook.Add("AcceptInput", "Ironclad_IndestructibleProps_Input", function(ent, inputName)
        if not IsProtectedProp(ent) then return end
        local low = string_lower(tostring(inputName or ""))
        if low == "break" or low == "removehealth" or low == "sethealth" then
            return true
        end
    end)

    -- 3. Укрепляем каждый созданный проп + мгновенно убираем случайные движковые gib-обломки
    hook.Add("OnEntityCreated", "Ironclad_IndestructibleProps_Spawn", function(ent)
        if not IsValid(ent) then return end
        local cls = ent:GetClass()
        if cls == "gib" or cls == "prop_ragdoll_attached" then
            timer.Simple(0, function()
                if IsValid(ent) then ent:Remove() end
            end)
            return
        end
        if INDESTRUCTIBLE_CLASSES[cls] then
            timer.Simple(0, function()
                HardenProp(ent)
            end)
        end
    end)

    -- 4. Укрепляем все пропы карты при старте / очистке карты
    local function HardenAllMapProps()
        for cls, _ in pairs(INDESTRUCTIBLE_CLASSES) do
            local list = ents.FindByClass(cls)
            for i = 1, #list do
                HardenProp(list[i])
            end
        end
    end
    hook.Add("InitPostEntity", "Ironclad_IndestructibleProps_Init", function()
        timer.Simple(1, HardenAllMapProps)
    end)
    hook.Add("PostCleanupMap", "Ironclad_IndestructibleProps_Cleanup", function()
        timer.Simple(0.5, HardenAllMapProps)
    end)

    -- 5. Анти-спам серверных декалей (снижаем нагрузку на сеть и FPS клиентов)
    if not _G._IC_DECAL_GUARD_SV then
        _G._IC_DECAL_GUARD_SV = true
        local origDecal = util.Decal
        if isfunction(origDecal) then
            util.Decal = function(name, startPos, endPos, filter)
                -- Глушим серверную рассылку следов от пуль, крови и ожогов
                return
            end
        end
    end
end

-- ============================================================================
-- CLIENT: ОТКЛЮЧЕНИЕ ДЕКАЛЕЙ И МУСОРНЫХ ОСКОЛКОВ ДЛЯ МАКСИМАЛЬНОГО FPS
-- ============================================================================
if CLIENT then
    local cvarNoDecals = CreateClientConVar("ironclad_no_decals", "1", true, false, "Отключить декали (следы пуль/крови/взрывов) для повышения FPS")

    local function SafeCmd(cmd, ...)
        pcall(RunConsoleCommand, cmd, ...)
    end

    local function ApplyNoDecalSettings()
        if not cvarNoDecals:GetBool() then return end
        -- Используем только разрешённые GMod команды (mp_decals и др. заблокированы движком)
        SafeCmd("r_decals", "0")
        SafeCmd("r_cleardecals")
    end

    -- Блокируем клиентский спам декалей из Lua-скриптов/оружия
    if not _G._IC_DECAL_GUARD_CL then
        _G._IC_DECAL_GUARD_CL = true
        local origDecalCL = util.Decal
        if isfunction(origDecalCL) then
            util.Decal = function(name, startPos, endPos, filter)
                if cvarNoDecals:GetBool() then return end
                return origDecalCL(name, startPos, endPos, filter)
            end
        end
        local origDecalExCL = util.DecalEx
        if isfunction(origDecalExCL) then
            util.DecalEx = function(mat, ent, pos, norm, col, w, h)
                if cvarNoDecals:GetBool() then return end
                return origDecalExCL(mat, ent, pos, norm, col, w, h)
            end
        end
    end

    hook.Add("InitPostEntity", "Ironclad_ZeroDecals_Init", function()
        timer.Simple(2, ApplyNoDecalSettings)
    end)

    -- Лёгкая периодическая чистка C++ декалей (раз в 15 сек, 0 нагрузки)
    timer.Create("Ironclad_ZeroDecals_Sweep", 15, 0, function()
        if cvarNoDecals:GetBool() then
            SafeCmd("r_cleardecals")
        end
    end)
end

