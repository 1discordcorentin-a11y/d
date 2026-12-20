-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/sh_ironclad_ps_core.lua
-- ============================================================================
-- IRONCLAD POINTSHOP CORE EXTENSION V4.0
-- Полная экономика + Рынок игроков (до 3 лотов) + Заниженные GTA V аксессуары
-- + Цена 0 = Только выдача SuperAdmin + Описания всех предметов и усилений
-- + 100% сохранение существующей базы данных и баланса игроков!
-- ============================================================================

PS.IronCore = PS.IronCore or {}
PS.IronCore.Version = "7.0.0 IRONCLAD FINAL GOLD"
PS.IronCore.GTACategoryName = "Аксессуары GTA V"
PS.IronCore.MaxMarketListings = 3

PS.IronCore.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

function PS.IronCore.IsSuperAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if PS.IronCore.OwnerSteamIDs[ply:SteamID()] or ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

function PS.IronCore.SafeNum(v, minV, maxV, def)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then n = def or 0 end
    if minV then n = math.max(minV, n) end
    if maxV then n = math.min(maxV, n) end
    return n
end

function PS.IronCore.NormalizeModel(mdl)
    local s = string.lower(string.Trim(tostring(mdl or "")))
    return string.Replace(s, "\\", "/")
end

-- Идеальное русское склонение: 1 поинт / 2 поинта / 5 поинтов / 50 000 поинтов
function PS.IronCore.PluralPoints(n)
    local num = math.abs(math.floor(tonumber(n) or 0))
    local mod100 = num % 100
    if mod100 >= 11 and mod100 <= 14 then return "поинтов" end
    local mod10 = num % 10
    if mod10 == 1 then return "поинт" end
    if mod10 >= 2 and mod10 <= 4 then return "поинта" end
    return "поинтов"
end

function PS.IronCore.FormatNumber(n)
    local num = math.floor(tonumber(n) or 0)
    local s = tostring(math.abs(num))
    local formatted = string.reverse(string.gsub(string.reverse(s), "(%d%d%d)", "%1 "))
    formatted = string.Trim(formatted)
    return (num < 0) and ("-" .. formatted) or formatted
end


function PS.IronCore.GetShopName()
    if _G.Ironclad and isfunction(_G.Ironclad.GetShopName) then
        return _G.Ironclad.GetShopName()
    end
    return "DedShop"
end

function PS.IronCore.GetCurrencyName()
    if _G.Ironclad and isfunction(_G.Ironclad.GetCurrencyName) then
        return _G.Ironclad.GetCurrencyName()
    end
    return "поинтов"
end

function PS.IronCore.FormatPoints(n)
    return PS.IronCore.FormatNumber(n) .. " " .. PS.IronCore.PluralPoints(n)
end

-- ============================================================================
-- МОДУЛЬНОЕ API POINTSHOP V7.0:
-- Позволяет добавлять любые новые аксессуары, усиления, скины и категории
-- отдельным файлом в lua/pointshop/modules/ или из любого внешнего аддона
-- БЕЗ единого изменения ядра PointShop!
-- ============================================================================
function PS.IronCore.RegisterCategory(catID, tbl)
    if not isstring(catID) or catID == "" or not istable(tbl) then return false end
    local emptyfunc = function() end
    PS.Categories[catID] = {
        Name              = tostring(tbl.Name or catID),
        Icon              = tostring(tbl.Icon or "star"),
        Order             = tonumber(tbl.Order) or 50,
        AllowedEquipped   = tonumber(tbl.AllowedEquipped) or -1,
        AllowedUserGroups = istable(tbl.AllowedUserGroups) and tbl.AllowedUserGroups or {},
        CanPlayerSee      = isfunction(tbl.CanPlayerSee) and tbl.CanPlayerSee or function() return true end,
        ModifyTab         = isfunction(tbl.ModifyTab) and tbl.ModifyTab or emptyfunc,
    }
    return true
end

function PS.IronCore.RegisterItem(itemID, tbl)
    if not isstring(itemID) or itemID == "" or not istable(tbl) then return false end
    local id = string.lower(string.Trim(itemID))
    local emptyfunc = function() end
    local ITEM = table.Copy(tbl)
    ITEM.__index           = ITEM
    ITEM.ID                = id
    ITEM.Name              = tostring(ITEM.Name or id)
    ITEM.Category          = tostring(ITEM.Category or PS.IronCore.GTACategoryName)
    ITEM.Price             = math.floor(tonumber(ITEM.Price) or 50000)
    ITEM.AdminOnly         = tobool(ITEM.AdminOnly)
    ITEM.AllowedUserGroups = istable(ITEM.AllowedUserGroups) and ITEM.AllowedUserGroups or {}
    ITEM.SingleUse         = tobool(ITEM.SingleUse)
    ITEM.NoPreview         = tobool(ITEM.NoPreview)
    if ITEM.CanPlayerBuy == nil then ITEM.CanPlayerBuy = true end
    if ITEM.CanPlayerSell == nil then ITEM.CanPlayerSell = true end
    if ITEM.CanPlayerEquip == nil then ITEM.CanPlayerEquip = true end
    if ITEM.CanPlayerHolster == nil then ITEM.CanPlayerHolster = true end
    ITEM.OnBuy             = isfunction(ITEM.OnBuy) and ITEM.OnBuy or emptyfunc
    ITEM.OnSell            = isfunction(ITEM.OnSell) and ITEM.OnSell or emptyfunc
    ITEM.OnEquip           = isfunction(ITEM.OnEquip) and ITEM.OnEquip or function(self, ply)
        if (self.Attachment or self.Bone) and IsValid(ply) and ply.PS_AddClientsideModel then
            ply:PS_AddClientsideModel(self.ID)
        end
    end
    ITEM.OnHolster         = isfunction(ITEM.OnHolster) and ITEM.OnHolster or function(self, ply)
        if (self.Attachment or self.Bone) and IsValid(ply) and ply.PS_RemoveClientsideModel then
            ply:PS_RemoveClientsideModel(self.ID)
        end
    end
    ITEM.OnModify          = isfunction(ITEM.OnModify) and ITEM.OnModify or emptyfunc
    ITEM.ModifyClientsideModel = isfunction(ITEM.ModifyClientsideModel) and ITEM.ModifyClientsideModel or function(self, ply, model, pos, ang)
        return model, pos, ang
    end
    if ITEM.Model then util.PrecacheModel(ITEM.Model) end
    ITEM.Description = PS.IronCore.GetItemDescription(ITEM)

    -- Регистрируем игровые хуки усилений/предметов (PlayerSpawn, EntityTakeDamage и т.д.)
    local standardFns = {
        OnBuy = true, OnSell = true, OnEquip = true, OnHolster = true,
        OnModify = true, ModifyClientsideModel = true, CanPlayerBuy = true,
        CanPlayerSell = true, CanPlayerEquip = true, CanPlayerHolster = true,
        SanitizeTable = true, Modify = true,
    }
    for prop, val in pairs(ITEM) do
        if type(val) == "function" and not standardFns[prop] then
            hook.Add(prop, "PS_ModItem_" .. id .. "_" .. prop, function(...)
                for _, ply in pairs(player.GetAll()) do
                    if IsValid(ply) and ply.PS_HasItemEquipped and ply:PS_HasItemEquipped(id) then
                        local mods = (ply.PS_Items and ply.PS_Items[id] and ply.PS_Items[id].Modifiers) or {}
                        ITEM[prop](ITEM, ply, mods, ...)
                    end
                end
            end)
        end
    end

    PS.Items[id] = ITEM
    return true
end

function PS.IronCore.LoadModules()
    local files = file.Find("pointshop/modules/*.lua", "LUA")
    if istable(files) then
        table.sort(files)
        for i = 1, #files do
            local fn = files[i]
            local path = "pointshop/modules/" .. fn
            local low = string.lower(fn)
            if string.StartWith(low, "sv_") then
                if SERVER then include(path) end
            elseif string.StartWith(low, "cl_") then
                if SERVER then AddCSLuaFile(path) else include(path) end
            else
                if SERVER then AddCSLuaFile(path) end
                include(path)
            end
        end
    end
    hook.Run("PSIron_RegisterModules")
end

-- Встроенный справочник понятных описаний для усилений, VIP, питомцев и аксессуаров
local KNOWN_DESCRIPTIONS = {
    ["100armor"]       = "Усиление: выдаёт 100 единиц брони при каждом спавне.",
    ["125health"]      = "Усиление: увеличивает максимальный запас здоровья до 125 HP.",
    ["armorregen"]     = "Усиление: плавно восстанавливает броню со временем.",
    ["hpregen"]        = "Усиление: плавно восстанавливает здоровье в бою и вне боя.",
    ["jumppack"]       = "Усиление: реактивный прыжок для быстрого перемещения по карте.",
    ["jumppower"]      = "Усиление: заметно увеличивает высоту прыжка персонажа.",
    ["points_x2"]      = "Бустер экономики: удваивает (x2) получение поинтов на сервере.",
    ["points_x3"]      = "Бустер экономики: утраивает (x3) получение поинтов на сервере.",
    ["powerup_shield"] = "Усиление: защитный щит, поглощающий часть входящего урона.",
    ["stopuron"]       = "Усиление: снижает получаемый урон в перестрелках.",
    ["moneyprinter"]   = "Денежный принтер: приносит пассивный доход на сервере.",
    ["clan_license"]   = "VIP-лицензия на создание и развитие собственного клана.",
    ["rainbow_player"] = "VIP-эффект: переливающаяся радужная подсветка персонажа.",
    ["reflect_shield"] = "VIP-щит: отражает часть урона обратно в атакующего.",
    ["vip_plasma_crown"] = "VIP-аксессуар: неоновая плазменная корона над головой.",
    ["headshot_hardcore"] = "VIP-усиление: повышенный урон при точных попаданиях в голову.",
    ["guitar_fire"]    = "VIP-эффект: огненный гитарный шлейф и эффекты.",
    ["minigun"]        = "VIP-оружие: тяжёлый скорострельный миниган.",
}

function PS.IronCore.GetItemDescription(item)
    if not istable(item) then return "Предмет магазина PointShop." end
    if isstring(item.Description) and string.Trim(item.Description) ~= "" then
        return item.Description
    end
    local idLow = string.lower(tostring(item.ID or ""))
    if KNOWN_DESCRIPTIONS[idLow] then return KNOWN_DESCRIPTIONS[idLow] end

    local cat = string.lower(tostring(item.Category or ""))
    if item.IsGTAAccessory then
        return "Аксессуар GTA V (" .. tostring(item.GTA_Type or "Стиль") .. "). Можно точно подогнать по осям X/Y/Z прямо при примерке!"
    elseif item.Attachment or item.Bone then
        return "Аксессуар на персонажа. Виден от 3-го лица и другим игрокам, настраивается по X/Y/Z."
    elseif string.find(cat, "trail", 1, true) or string.find(cat, "след", 1, true) then
        return "Визуальный шлейф (трейл), тянущийся за персонажем при движении."
    elseif string.find(cat, "follow", 1, true) or string.find(cat, "питом", 1, true) then
        return "Питомец-спутник, который летает рядом с твоим персонажем."
    elseif string.find(cat, "weapon", 1, true) or string.find(cat, "оруж", 1, true) or item.WeaponClass then
        return "Особое оружие PointShop - выдаётся при каждом спавне пока надето."
    elseif string.find(cat, "power", 1, true) or string.find(cat, "усил", 1, true) then
        return "Активное усиление характеристик персонажа."
    end
    return "Эксклюзивный предмет из категории «" .. tostring(item.Category or "PointShop") .. "»."
end

-- Стоковая посадка GTA V (V6.0):
--   - Броня/жилеты (armor/vest) -> на тело (chest/Spine2)
--   - Шарфы (scarf) -> ниже на шею (-11.5)
--   - Маски (включая headwrap/headwarp/wrap) -> точно на лицо (0.0)
--   - Шапки -> на голову (+2.5), Очки -> на глаза (-0.5), Рюкзаки -> ниже (-8.5)
--   - Дефолтная цена новых импортируемых GTA V = 50000
function PS.IronCore.GuessTypeAndStockOffset(mdl)
    local low = string.lower(tostring(mdl or ""))
    if string.find(low, "armor", 1, true) or string.find(low, "vest", 1, true) or string.find(low, "kevlar", 1, true) then
        return "Броня", 50000, -2.0, 0.0, -26.0, 1.0
    elseif string.find(low, "scarf", 1, true) then
        return "Шарф", 50000, -3.5, 0.0, -11.5, 1.0
    elseif string.find(low, "bag", 1, true) or string.find(low, "pack", 1, true) or string.find(low, "duffel", 1, true) or string.find(low, "parach", 1, true) or string.find(low, "case", 1, true) or string.find(low, "portfel", 1, true) then
        return "Рюкзак", 50000, -3.5, 0.0, -8.5, 1.0
    elseif string.find(low, "glass", 1, true) or string.find(low, "aviator", 1, true) or string.find(low, "rayban", 1, true) or string.find(low, "shades", 1, true) or string.find(low, "goggle", 1, true) then
        return "Очки", 50000, -2.0, 0.0, -0.5, 1.0
    elseif string.find(low, "mask", 1, true) or string.find(low, "headwrap", 1, true) or string.find(low, "headwarp", 1, true) or string.find(low, "wrap", 1, true) or string.find(low, "warp", 1, true) or string.find(low, "bandana", 1, true) or string.find(low, "ninja", 1, true) or string.find(low, "robber", 1, true) or string.find(low, "monkey", 1, true) or string.find(low, "skull", 1, true) or string.find(low, "clown", 1, true) or string.find(low, "hockey", 1, true) or string.find(low, "tape", 1, true) or string.find(low, "please", 1, true) or string.find(low, "pig", 1, true) or string.find(low, "bear", 1, true) or string.find(low, "fox", 1, true) or string.find(low, "owl", 1, true) or string.find(low, "cat", 1, true) or string.find(low, "wolf", 1, true) or string.find(low, "balaclava", 1, true) or string.find(low, "face", 1, true) or string.find(low, "mummy", 1, true) or string.find(low, "zombie", 1, true) or string.find(low, "devil", 1, true) or string.find(low, "demon", 1, true) or string.find(low, "alien", 1, true) or string.find(low, "santa", 1, true) or string.find(low, "snowman", 1, true) or string.find(low, "ginger", 1, true) or string.find(low, "penguin", 1, true) or string.find(low, "elk", 1, true) or string.find(low, "reindeer", 1, true) or string.find(low, "eagle", 1, true) or string.find(low, "horse", 1, true) or string.find(low, "unicorn", 1, true) or string.find(low, "pogo", 1, true) or string.find(low, "tshirt", 1, true) then
        return "Маска", 50000, -3.5, 0.0, 0.0, 1.0
    elseif string.find(low, "hat", 1, true) or string.find(low, "cap", 1, true) or string.find(low, "beanie", 1, true) or string.find(low, "beret", 1, true) or string.find(low, "helmet", 1, true) or string.find(low, "fedora", 1, true) or string.find(low, "bowler", 1, true) or string.find(low, "chef", 1, true) or string.find(low, "sombrero", 1, true) or string.find(low, "straw", 1, true) or string.find(low, "crown", 1, true) or string.find(low, "ushanka", 1, true) or string.find(low, "headphone", 1, true) then
        return "Шапка", 50000, -3.6, 0.0, 2.5, 1.05
    end
    return "Маска", 50000, -3.5, 0.0, 0.0, 1.0
end

function PS.IronCore.PrettyName(mdl)
    local b = string.StripExtension(string.GetFileFromFilename(tostring(mdl or "")) or "item")
    b = string.Trim(string.Replace(string.Replace(b, "_", " "), "-", " "))
    if b == "" then return "Аксессуар GTA" end
    return string.upper(string.sub(b, 1, 1)) .. string.sub(b, 2)
end

-- Zero-Trust санитизация пользовательских модификаторов
function PS.IronCore.SanitizeModifiers(raw)
    if not istable(raw) then return {} end
    local out = {}
    if raw.ox ~= nil then out.ox = math.Round(PS.IronCore.SafeNum(raw.ox, -15, 15, 0), 2) end
    if raw.oy ~= nil then out.oy = math.Round(PS.IronCore.SafeNum(raw.oy, -15, 15, 0), 2) end
    if raw.oz ~= nil then out.oz = math.Round(PS.IronCore.SafeNum(raw.oz, -40, 40, 0), 2) end
    if raw.ap ~= nil then out.ap = math.Round(PS.IronCore.SafeNum(raw.ap, -180, 180, 0), 1) end
    if raw.ay ~= nil then out.ay = math.Round(PS.IronCore.SafeNum(raw.ay, -180, 180, 0), 1) end
    if raw.ar ~= nil then out.ar = math.Round(PS.IronCore.SafeNum(raw.ar, -180, 180, 0), 1) end
    if raw.scale ~= nil then out.scale = math.Round(PS.IronCore.SafeNum(raw.scale, 0.5, 1.5, 1.0), 2) end
    if raw.skin ~= nil then out.skin = math.floor(PS.IronCore.SafeNum(raw.skin, 0, 32, 0)) end
    if istable(raw.color) then
        out.color = Color(
            math.floor(PS.IronCore.SafeNum(raw.color.r, 0, 255, 255)),
            math.floor(PS.IronCore.SafeNum(raw.color.g, 0, 255, 255)),
            math.floor(PS.IronCore.SafeNum(raw.color.b, 0, 255, 255)),
            255
        )
    end
    if isstring(raw.text) then
        out.text = string.sub(raw.text, 1, 64)
    end
    if raw.hidden ~= nil then
        out.hidden = (raw.hidden == true)
    end
    return out
end

function PS.IronCore.GetActiveModifiers(ply, item_id)
    if CLIENT then
        local live = PS.IronCore.LivePreviewMods
        if live and live.item_id == item_id and ply == LocalPlayer() and istable(live.mods) then
            return live.mods
        end
    end
    if IsValid(ply) and istable(ply.PS_Items) and istable(ply.PS_Items[item_id]) and istable(ply.PS_Items[item_id].Modifiers) then
        return ply.PS_Items[item_id].Modifiers
    end
    return nil
end

function PS.IronCore.ApplyOffsetToModel(item, ply, model, pos, ang, mods)
    if not istable(mods) then return model, pos, ang end
    local baseScale = (istable(item) and tonumber(item.BaseScale)) or 1.0
    local sc = tonumber(mods.scale)
    if sc and IsValid(model) then
        model:SetModelScale(math.Clamp(baseScale * sc, 0.35, 2.0), 0)
    end
    local sk = tonumber(mods.skin)
    if sk and IsValid(model) then
        model:SetSkin(math.Clamp(math.floor(sk), 0, 32))
    end
    local fwd, right, up = ang:Forward(), ang:Right(), ang:Up()
    local ox, oy, oz = tonumber(mods.ox) or 0, tonumber(mods.oy) or 0, tonumber(mods.oz) or 0
    if ox ~= 0 or oy ~= 0 or oz ~= 0 then
        pos = pos + fwd * ox + right * oy + up * oz
    end
    local ay, ap, ar = tonumber(mods.ay) or 0, tonumber(mods.ap) or 0, tonumber(mods.ar) or 0
    if ay ~= 0 then ang:RotateAroundAxis(up, ay) end
    if ap ~= 0 then ang:RotateAroundAxis(right, ap) end
    if ar ~= 0 then ang:RotateAroundAxis(fwd, ar) end
    return model, pos, ang
end

local KNOWN_GTA_DIRS = {
    "models/modified",
    "models/sal",
    "models/gtav",
    "models/gta_v",
    "models/gmod_tower",
    "models/accessories",
    "models/hats",
    "models/masks",
}

function PS.IronCore.ScanGTAModels(customDir)
    local found, seen = {}, {}
    local function Walk(dir, depth)
        if #found >= 300 or depth > 4 then return end
        local files, dirs = file.Find(dir .. "/*", "GAME")
        if istable(files) then
            for i = 1, #files do
                local fn = files[i]
                if string.EndsWith(string.lower(fn), ".mdl") then
                    local full = PS.IronCore.NormalizeModel(dir .. "/" .. fn)
                    if not seen[full] then
                        seen[full] = true
                        found[#found + 1] = full
                        if #found >= 300 then return end
                    end
                end
            end
        end
        if istable(dirs) then
            for i = 1, #dirs do
                if dirs[i] ~= "." and dirs[i] ~= ".." then
                    Walk(dir .. "/" .. dirs[i], depth + 1)
                    if #found >= 300 then return end
                end
            end
        end
    end
    local cd = string.Trim(string.Replace(tostring(customDir or ""), "\\", "/"), "/")
    if cd ~= "" then
        local lowCD = string.lower(cd)
        if string.StartWith(lowCD, "models") then
            Walk(cd, 0)
        else
            -- Если ввели просто имя папки/модуля (например my_hats), ищем в models/<имя>
            Walk("models/" .. cd, 0)
            if #found == 0 then Walk(cd, 0) end
        end
    else
        for i = 1, #KNOWN_GTA_DIRS do Walk(KNOWN_GTA_DIRS[i], 0) end
    end
    table.sort(found)
    return found
end

PS.IronCore.Overrides = PS.IronCore.Overrides or {}
PS.IronCore.GTAItems  = PS.IronCore.GTAItems or {}
PS.IronCore.Market    = PS.IronCore.Market or {}

function PS.IronCore.BuildGTAItemTable(rec)
    local id = tostring(rec.id)
    local emptyfunc = function() end
    util.PrecacheModel(rec.model)

    local ITEM = {}
    ITEM.__index           = ITEM
    ITEM.ID                = id
    ITEM.Category          = PS.IronCore.GTACategoryName
    ITEM.Name              = tostring(rec.name or "Аксессуар GTA")
    ITEM.Price             = math.floor(tonumber(rec.price) or 5000)
    ITEM.Model             = rec.model
    if rec.gtype == "Броня" then
        ITEM.Attachment    = "chest"
        ITEM.Bone          = "ValveBiped.Bip01_Spine2"
    else
        ITEM.Attachment    = "eyes"
        ITEM.Bone          = "ValveBiped.Bip01_Head1"
    end
    ITEM.Skin              = math.floor(tonumber(rec.skin) or 0)
    ITEM.AdminOnly         = false
    ITEM.AllowedUserGroups = {}
    ITEM.SingleUse         = false
    ITEM.NoPreview         = false
    ITEM.CanPlayerBuy      = true
    ITEM.CanPlayerSell     = true
    ITEM.CanPlayerEquip    = true
    ITEM.CanPlayerHolster  = true
    ITEM.OnBuy             = emptyfunc
    ITEM.OnSell            = emptyfunc
    ITEM.OnModify          = emptyfunc
    ITEM.IsGTAAccessory    = true
    ITEM.GTA_Type          = rec.gtype or "Шапка"
    ITEM.BaseOX            = tonumber(rec.ox) or -3.6
    ITEM.BaseOY            = tonumber(rec.oy) or 0.0
    ITEM.BaseOZ            = tonumber(rec.oz) or -7.5
    ITEM.BaseScale         = tonumber(rec.scale) or 1.0
    ITEM.Description       = PS.IronCore.GetItemDescription(ITEM)

    function ITEM:OnEquip(ply, modifications)
        if IsValid(ply) and ply.PS_AddClientsideModel then ply:PS_AddClientsideModel(self.ID) end
    end

    function ITEM:OnHolster(ply)
        if IsValid(ply) and ply.PS_RemoveClientsideModel then ply:PS_RemoveClientsideModel(self.ID) end
    end

    function ITEM:ModifyClientsideModel(ply, model, pos, ang)
        if IsValid(model) then
            model:SetModelScale(self.BaseScale or 1.0, 0)
            model:SetSkin(self.Skin or 0)
        end
        local fwd, right, up = ang:Forward(), ang:Right(), ang:Up()
        pos = pos + fwd * (self.BaseOX or -3.6) + right * (self.BaseOY or 0.0) + up * (self.BaseOZ or 2.5)
        return model, pos, ang
    end

    return ITEM
end

function PS.IronCore.WrapAllAccessoryModifiers()
    for _, ITEM in pairs(PS.Items) do
        if not isstring(ITEM.Description) or ITEM.Description == "" then
            ITEM.Description = PS.IronCore.GetItemDescription(ITEM)
        end
    end
end

function PS.IronCore.ApplyOverridesAndGTA()
    if not PS.Categories["gta_accessories"] then
        PS.Categories["gta_accessories"] = {
            Name              = PS.IronCore.GTACategoryName,
            Icon              = "award_star_gold_1",
            Order             = 2,
            AllowedEquipped   = 3,
            AllowedUserGroups = {},
            CanPlayerSee      = function() return true end,
            ModifyTab         = function() end,
        }
    end

    for i = 1, #PS.IronCore.GTAItems do
        local rec = PS.IronCore.GTAItems[i]
        PS.Items[tostring(rec.id)] = PS.IronCore.BuildGTAItemTable(rec)
    end

    PS.IronCore.WrapAllAccessoryModifiers()

    for id, ITEM in pairs(PS.Items) do
        if ITEM._OrigPrice == nil then ITEM._OrigPrice = ITEM.Price end
        local ov = PS.IronCore.Overrides[id]
        if istable(ov) then
            if ov.price ~= nil then ITEM.Price = math.floor(tonumber(ov.price) or ITEM._OrigPrice) end
            ITEM.IronDisabled = (ov.disabled == true)
        else
            ITEM.Price = ITEM._OrigPrice
            ITEM.IronDisabled = false
        end
    end

    if CLIENT then
        hook.Run("PSIron_StateUpdated")
    end
end

-- ============================================================================
-- SERVER: SQLITE БАЗЫ (АКСЕССУАРЫ + ЦЕНЫ + РЫНОК ИГРОКОВ + ОФФЛАЙН-ВЫПЛАТЫ)
-- ============================================================================
if SERVER then
    util.AddNetworkString("PSIron_SyncState")
    util.AddNetworkString("PSIron_AdminAction")
    util.AddNetworkString("PSIron_MarketSync")
    util.AddNetworkString("PSIron_MarketAction")
    util.AddNetworkString("PSIron_Notify")
    util.AddNetworkString("PSIron_RequestFullSync")
    util.AddNetworkString("PSIron_MarketChatAd")

    local function SendComp(ch, tbl, target)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 62000 then return end
        net.Start(ch)
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        if target then net.Send(target) else net.Broadcast() end
    end

    local function ReadComp()
        local len = net.ReadUInt(16)
        if not len or len == 0 or len > 62000 then return nil end
        local raw = net.ReadData(len)
        local json = raw and util.Decompress(raw)
        return json and util.JSONToTable(json) or nil
    end

    local function Notify(ply, msg, isErr)
        if not IsValid(ply) then return end
        net.Start("PSIron_Notify")
            net.WriteString(tostring(msg or ""))
            net.WriteBool(tobool(isErr))
        net.Send(ply)
    end

    -- Отдельные таблицы (НИКАК не трогают родную базу PointShop игроков!)
    sql.Query("CREATE TABLE IF NOT EXISTS ps_iron_meta (k TEXT PRIMARY KEY, v TEXT)")
    sql.Query("CREATE TABLE IF NOT EXISTS ps_iron_overrides (item_id TEXT PRIMARY KEY, price INTEGER, disabled INTEGER NOT NULL DEFAULT 0)")
    sql.Query([[
        CREATE TABLE IF NOT EXISTS ps_iron_gta_items (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            gtype TEXT NOT NULL DEFAULT 'Шапка',
            model TEXT NOT NULL,
            price INTEGER NOT NULL DEFAULT 5000,
            skin INTEGER NOT NULL DEFAULT 0,
            ox REAL NOT NULL DEFAULT -3.6,
            oy REAL NOT NULL DEFAULT 0.0,
            oz REAL NOT NULL DEFAULT -7.5,
            scale REAL NOT NULL DEFAULT 1.0
        )
    ]])
    sql.Query([[
        CREATE TABLE IF NOT EXISTS ps_iron_market (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            seller_sid TEXT NOT NULL,
            seller_nick TEXT NOT NULL,
            item_id TEXT NOT NULL,
            price INTEGER NOT NULL,
            created_at INTEGER NOT NULL DEFAULT 0
        )
    ]])
    sql.Query([[
        CREATE TABLE IF NOT EXISTS ps_iron_payouts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sid TEXT NOT NULL,
            amount INTEGER NOT NULL,
            item_name TEXT NOT NULL,
            buyer_nick TEXT NOT NULL
        )
    ]])
    sql.Query([[
        CREATE TABLE IF NOT EXISTS ps_iron_returns (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sid TEXT NOT NULL,
            item_id TEXT NOT NULL
        )
    ]])

    -- Однократная авто-миграция V5: возвращаем шапки/маски/очки на голову, а рюкзаки/портфели держим внизу (-8.5)!
    if sql.QueryValue("SELECT v FROM ps_iron_meta WHERE k = 'v5_restore_head_lower_bags'") ~= "1" then
        sql.Query("UPDATE ps_iron_gta_items SET oz = 2.5 WHERE gtype = 'Шапка'")
        sql.Query("UPDATE ps_iron_gta_items SET oz = 0.0 WHERE gtype = 'Маска'")
        sql.Query("UPDATE ps_iron_gta_items SET oz = -0.5 WHERE gtype = 'Очки'")
        sql.Query("UPDATE ps_iron_gta_items SET oz = -8.5 WHERE gtype NOT IN ('Шапка', 'Маска', 'Очки')")
        sql.Query("REPLACE INTO ps_iron_meta (k, v) VALUES ('v5_restore_head_lower_bags', '1')")
    end

    -- Однократная авто-миграция V6: точная посадка scarf, armor/vest, headwrap/headwarp (цены НЕ трогаем!)
    if sql.QueryValue("SELECT v FROM ps_iron_meta WHERE k = 'v6_exact_offsets'") ~= "1" then
        sql.Query("UPDATE ps_iron_gta_items SET gtype = 'Шарф', ox = -3.5, oy = 0.0, oz = -11.5 WHERE LOWER(model) LIKE '%scarf%'")
        sql.Query("UPDATE ps_iron_gta_items SET gtype = 'Броня', ox = -1.5, oy = 0.0, oz = -3.0 WHERE LOWER(model) LIKE '%armor%' OR LOWER(model) LIKE '%vest%' OR LOWER(model) LIKE '%kevlar%'")
        sql.Query("UPDATE ps_iron_gta_items SET gtype = 'Маска', ox = -3.5, oy = 0.0, oz = 0.0 WHERE LOWER(model) LIKE '%headwrap%' OR LOWER(model) LIKE '%headwarp%' OR LOWER(model) LIKE '%wrap%' OR LOWER(model) LIKE '%warp%'")
        sql.Query("REPLACE INTO ps_iron_meta (k, v) VALUES ('v6_exact_offsets', '1')")
    end

    -- Однократная авто-миграция V7.1: опускаем armor01 / бронежилеты с головы точно на тело (oz = -26.0)!
    if sql.QueryValue("SELECT v FROM ps_iron_meta WHERE k = 'v7_fix_armor01_body'") ~= "1" then
        sql.Query("UPDATE ps_iron_gta_items SET gtype = 'Броня', ox = -2.0, oy = 0.0, oz = -26.0 WHERE LOWER(model) LIKE '%armor%' OR LOWER(name) LIKE '%armor%' OR LOWER(model) LIKE '%vest%' OR LOWER(model) LIKE '%kevlar%'")
        sql.Query("REPLACE INTO ps_iron_meta (k, v) VALUES ('v7_fix_armor01_body', '1')")
    end

    function PS.IronCore.LoadDB()
        PS.IronCore.Overrides = {}
        local oRows = sql.Query("SELECT * FROM ps_iron_overrides")
        if istable(oRows) then
            for i = 1, #oRows do
                local r = oRows[i]
                PS.IronCore.Overrides[tostring(r.item_id)] = {
                    price    = (r.price ~= nil and r.price ~= "NULL") and tonumber(r.price) or nil,
                    disabled = (tonumber(r.disabled) == 1),
                }
            end
        end

        PS.IronCore.GTAItems = {}
        local gRows = sql.Query("SELECT * FROM ps_iron_gta_items ORDER BY gtype ASC, name ASC")
        if istable(gRows) then
            for i = 1, #gRows do
                local r = gRows[i]
                PS.IronCore.GTAItems[#PS.IronCore.GTAItems + 1] = {
                    id    = tostring(r.id),
                    name  = tostring(r.name),
                    gtype = tostring(r.gtype or "Шапка"),
                    model = PS.IronCore.NormalizeModel(r.model),
                    price = math.floor(tonumber(r.price) or 5000),
                    skin  = math.floor(tonumber(r.skin) or 0),
                    ox    = tonumber(r.ox) or -3.6,
                    oy    = tonumber(r.oy) or 0.0,
                    oz    = tonumber(r.oz) or -7.5,
                    scale = tonumber(r.scale) or 1.0,
                }
            end
        end

        PS.IronCore.Market = {}
        local mRows = sql.Query("SELECT * FROM ps_iron_market ORDER BY id DESC")
        if istable(mRows) then
            for i = 1, #mRows do
                local r = mRows[i]
                PS.IronCore.Market[#PS.IronCore.Market + 1] = {
                    id          = tonumber(r.id),
                    seller_sid  = tostring(r.seller_sid),
                    seller_nick = tostring(r.seller_nick or "Игрок"),
                    item_id     = tostring(r.item_id),
                    price       = math.floor(tonumber(r.price) or 100),
                    created_at  = tonumber(r.created_at) or 0,
                }
            end
        end
    end

    function PS.IronCore.ImportGTADir(dirStr)
        local mdls = PS.IronCore.ScanGTAModels(dirStr)
        local existing = {}
        for _, it in ipairs(PS.IronCore.GTAItems) do existing[it.model] = true end
        local added = 0
        for i = 1, #mdls do
            local m = mdls[i]
            if not existing[m] then
                existing[m] = true
                local gt, pr, ox, oy, oz, sc = PS.IronCore.GuessTypeAndStockOffset(m)
                local nm = PS.IronCore.PrettyName(m)
                local id = "gta_" .. util.CRC(m)
                sql.Query(string.format(
                    "REPLACE INTO ps_iron_gta_items (id, name, gtype, model, price, skin, ox, oy, oz, scale) VALUES (%s,%s,%s,%s,%d,0,%.2f,%.2f,%.2f,%.2f)",
                    sql.SQLStr(id), sql.SQLStr(nm), sql.SQLStr(gt), sql.SQLStr(m), pr, ox, oy, oz, sc
                ))
                added = added + 1
            end
        end
        PS.IronCore.LoadDB()
        return added, #mdls
    end

    function PS.IronCore.SyncState(target)
        SendComp("PSIron_SyncState", {
            overrides = PS.IronCore.Overrides,
            gtaItems  = PS.IronCore.GTAItems,
            market    = PS.IronCore.Market,
        }, target)
    end

    function PS.IronCore.SyncMarket(target)
        SendComp("PSIron_MarketSync", PS.IronCore.Market, target)
    end

    function PS.IronCore.OnLoadItemsComplete()
        PS.IronCore.LoadDB()
        if #PS.IronCore.GTAItems == 0 then
            PS.IronCore.ImportGTADir("")
        end
        PS.IronCore.ApplyOverridesAndGTA()
    end

    -- Регистрация в ядре Ironclad Omega (если установлено на сервере)
    timer.Simple(3, function()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("pointshop_ironclad", {
                name    = "PointShop Ironclad V7.0 FINAL GOLD (Экономика + Рынок + Модули)",
                version = PS.IronCore.Version,
                author  = "Дедушка | Ironclad Omega"
            })
        end
    end)

    -- Доставка оффлайн-выплат и возвратов с рынка при входе игрока
    local function DeliverPendingForPlayer(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()

        local pays = sql.Query("SELECT * FROM ps_iron_payouts WHERE sid = " .. sql.SQLStr(sid))
        if istable(pays) then
            for i = 1, #pays do
                local r = pays[i]
                local amt = math.floor(tonumber(r.amount) or 0)
                if amt > 0 and ply.PS_GivePoints then
                    ply:PS_GivePoints(amt)
                    Notify(ply, string.format("Рынок: %s купил ваш «%s» за %s!", tostring(r.buyer_nick), tostring(r.item_name), PS.IronCore.FormatPoints(amt)), false)
                end
                sql.Query("DELETE FROM ps_iron_payouts WHERE id = " .. tonumber(r.id))
            end
        end

        local rets = sql.Query("SELECT * FROM ps_iron_returns WHERE sid = " .. sql.SQLStr(sid))
        if istable(rets) then
            for i = 1, #rets do
                local r = rets[i]
                local item_id = tostring(r.item_id or "")
                if PS.Items[item_id] and ply.PS_GiveItem and not ply:PS_HasItem(item_id) then
                    ply:PS_GiveItem(item_id)
                    Notify(ply, "Рынок: ваш предмет «" .. PS.Items[item_id].Name .. "» возвращён в инвентарь.", false)
                end
                sql.Query("DELETE FROM ps_iron_returns WHERE id = " .. tonumber(r.id))
            end
        end
    end

    hook.Add("PlayerInitialSpawn", "PSIron_SyncOnJoin", function(ply)
        timer.Simple(0.8, function()
            if IsValid(ply) then PS.IronCore.SyncState(ply) end
        end)
        timer.Simple(3.0, function()
            if IsValid(ply) then
                PS.IronCore.SyncState(ply)
                if ply.PS_SendItems then pcall(ply.PS_SendItems, ply) end
                DeliverPendingForPlayer(ply)
            end
        end)
    end)

    -- Полная синхронизация всех игроков по запросу клиента после InitPostEntity (100% видимость всех аксов!)
    net.Receive("PSIron_RequestFullSync", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local now = CurTime()
        if (ply._psFullSyncCD or 0) > now then return end
        ply._psFullSyncCD = now + 2.0

        PS.IronCore.SyncState(ply)
        for _, other in ipairs(player.GetAll()) do
            if IsValid(other) then
                if istable(other.PS_Items) then
                    net.Start("PS_Items")
                        net.WriteEntity(other)
                        net.WriteTable(other.PS_Items)
                    net.Send(ply)
                end
                net.Start("PS_Points")
                    net.WriteEntity(other)
                    net.WriteInt(other.PS_Points or 0, 32)
                net.Send(ply)
            end
        end
        if ply.PS_SendClientsideModels then pcall(ply.PS_SendClientsideModels, ply) end
        DeliverPendingForPlayer(ply)
    end)

    -- Периодическое красивое оповещение в чат о Рынке игроков (каждые 7 минут)
    timer.Create("PSIron_MarketAdTimer", 420, 0, function()
        if #player.GetHumans() == 0 then return end
        net.Start("PSIron_MarketChatAd")
            net.WriteUInt(#PS.IronCore.Market, 16)
        net.Broadcast()
    end)

    -- ОБРАБОТЧИК РЫНКА ИГРОКОВ (0 ДЮПОВ, ЛИМИТ 3 ЛОТА, ЭСКРОУ!)
    net.Receive("PSIron_MarketAction", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local now = CurTime()
        ply._psMktCD = ply._psMktCD or 0
        if ply._psMktCD > now then return end
        ply._psMktCD = now + 0.4

        local d = ReadComp()
        if not istable(d) or not isstring(d.act) then return end
        local act = d.act
        local sid = ply:SteamID()

        if act == "list_item" then
            local item_id = tostring(d.item_id or "")
            local price = math.floor(PS.IronCore.SafeNum(d.price, 1, 100000000, 0))
            local ITEM = PS.Items[item_id]
            if not ITEM then Notify(ply, "Предмет не найден!", true) return end
            if price < 1 then Notify(ply, "Цена на рынке должна быть больше 0!", true) return end
            if not ply:PS_HasItem(item_id) then Notify(ply, "У тебя нет этого предмета в инвентаре!", true) return end

            -- Проверяем лимит: максимум 3 активных лота на 1 игрока
            local cnt = tonumber(sql.QueryValue("SELECT COUNT(*) FROM ps_iron_market WHERE seller_sid = " .. sql.SQLStr(sid))) or 0
            if cnt >= PS.IronCore.MaxMarketListings then
                Notify(ply, "Достигнут лимит: одновременно можно продавать максимум " .. PS.IronCore.MaxMarketListings .. " товара!", true)
                return
            end

            -- Снимаем предмет (даже если игрок мёртв) и переводим в эскроу рынка (0 дюпов!)
            if ply:PS_HasItemEquipped(item_id) then
                ply.PS_Items[item_id].Equipped = false
                if ITEM.OnHolster then pcall(ITEM.OnHolster, ITEM, ply) end
            end
            ply:PS_TakeItem(item_id)

            sql.Query(string.format(
                "INSERT INTO ps_iron_market (seller_sid, seller_nick, item_id, price, created_at) VALUES (%s,%s,%s,%d,%d)",
                sql.SQLStr(sid), sql.SQLStr(ply:Nick()), sql.SQLStr(item_id), price, os.time()
            ))
            PS.IronCore.LoadDB()
            PS.IronCore.SyncMarket(nil)
            Notify(ply, string.format("Выставлено на рынок: «%s» за %s (%d/%d слотов).", ITEM.Name, PS.IronCore.FormatPoints(price), cnt + 1, PS.IronCore.MaxMarketListings), false)
            return
        end

        if act == "buy_listing" then
            local lotId = math.floor(PS.IronCore.SafeNum(d.lot_id, 1, 999999999, 0))
            local rows = sql.Query("SELECT * FROM ps_iron_market WHERE id = " .. lotId .. " LIMIT 1")
            if not istable(rows) or not rows[1] then
                Notify(ply, "Этот лот уже купили или сняли с продажи!", true)
                PS.IronCore.LoadDB(); PS.IronCore.SyncMarket(ply)
                return
            end
            local lot = rows[1]
            local sellerSid = tostring(lot.seller_sid)
            local item_id   = tostring(lot.item_id)
            local price     = math.floor(tonumber(lot.price) or 0)
            local ITEM      = PS.Items[item_id]

            if not ITEM then
                sql.Query("DELETE FROM ps_iron_market WHERE id = " .. lotId)
                PS.IronCore.LoadDB(); PS.IronCore.SyncMarket(nil)
                return
            end
            if sellerSid == sid then
                Notify(ply, "Нельзя купить собственный лот! Нажми «Снять с продажи».", true)
                return
            end
            if ply:PS_HasItem(item_id) then
                Notify(ply, "Этот предмет уже есть у тебя в инвентаре!", true)
                return
            end
            if not ply:PS_HasPoints(price) then
                Notify(ply, "Недостаточно поинтов! Нужно: " .. PS.IronCore.FormatPoints(price), true)
                return
            end

            -- Атомарное удаление лота ДО выдачи (100% защита от дюпа!)
            sql.Query("DELETE FROM ps_iron_market WHERE id = " .. lotId)
            ply:PS_TakePoints(price)
            ply:PS_GiveItem(item_id)

            -- Выплата продавцу (онлайн сразу, оффлайн - в таблицу выплат!)
            local sellerPly = nil
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:SteamID() == sellerSid then sellerPly = p; break end
            end
            if IsValid(sellerPly) then
                local taxRate = (_G.Ironclad and isfunction(_G.Ironclad.GetMarketTax)) and _G.Ironclad.GetMarketTax() or 0.05
                local payout = math.max(1, math.floor(price * (1 - taxRate)))
                sellerPly:PS_GivePoints(payout)
                Notify(sellerPly, string.format("Рынок: %s купил ваш «%s» за %s!", ply:Nick(), ITEM.Name, PS.IronCore.FormatPoints(payout) .. (taxRate > 0 and (" (налог рынка " .. math.floor(taxRate*100) .. "%)") or "")), false)
            else
                sql.Query(string.format(
                    "INSERT INTO ps_iron_payouts (sid, amount, item_name, buyer_nick) VALUES (%s,%d,%s,%s)",
                    sql.SQLStr(sellerSid), price, sql.SQLStr(ITEM.Name), sql.SQLStr(ply:Nick())
                ))
            end

            PS.IronCore.LoadDB()
            PS.IronCore.SyncMarket(nil)
            Notify(ply, string.format("Куплено на рынке: «%s» за %s!", ITEM.Name, PS.IronCore.FormatPoints(price)), false)
            return
        end

        if act == "cancel_listing" then
            local lotId = math.floor(PS.IronCore.SafeNum(d.lot_id, 1, 999999999, 0))
            local rows = sql.Query("SELECT * FROM ps_iron_market WHERE id = " .. lotId .. " LIMIT 1")
            if not istable(rows) or not rows[1] then return end
            local lot = rows[1]
            local sellerSid = tostring(lot.seller_sid)
            local item_id   = tostring(lot.item_id)
            if sellerSid ~= sid and not PS.IronCore.IsSuperAdmin(ply) then
                Notify(ply, "Снять чужой лот может только продавец или SuperAdmin!", true)
                return
            end

            sql.Query("DELETE FROM ps_iron_market WHERE id = " .. lotId)
            local sellerPly = nil
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:SteamID() == sellerSid then sellerPly = p; break end
            end
            if IsValid(sellerPly) and PS.Items[item_id] and not sellerPly:PS_HasItem(item_id) then
                sellerPly:PS_GiveItem(item_id)
                Notify(sellerPly, "Лот «" .. PS.Items[item_id].Name .. "» снят с рынка и возвращён в инвентарь.", false)
            else
                sql.Query(string.format("INSERT INTO ps_iron_returns (sid, item_id) VALUES (%s,%s)", sql.SQLStr(sellerSid), sql.SQLStr(item_id)))
            end

            PS.IronCore.LoadDB()
            PS.IronCore.SyncMarket(nil)
            return
        end
    end)

    -- SUPERADMIN УПРАВЛЕНИЕ ЦЕНАМИ (0 = ТОЛЬКО ВЫДАЧА), СКРЫТИЕМ И ИМПОРТОМ GTA V
    net.Receive("PSIron_AdminAction", function(_, ply)
        if not IsValid(ply) or not PS.IronCore.IsSuperAdmin(ply) then return end
        local now = CurTime()
        ply._psIronCD = ply._psIronCD or 0
        if ply._psIronCD > now then return end
        ply._psIronCD = now + 0.25

        local d = ReadComp()
        if not istable(d) or not isstring(d.act) then return end
        local act = d.act

        if act == "set_price" then
            local id = tostring(d.id or "")
            if not PS.Items[id] then return end
            local pr = math.floor(PS.IronCore.SafeNum(d.price, 0, 100000000, PS.Items[id].Price))
            local curDis = (PS.IronCore.Overrides[id] and PS.IronCore.Overrides[id].disabled) and 1 or 0
            sql.Query(string.format("REPLACE INTO ps_iron_overrides (item_id, price, disabled) VALUES (%s, %d, %d)", sql.SQLStr(id), pr, curDis))
            PS.IronCore.LoadDB()
            PS.IronCore.ApplyOverridesAndGTA()
            PS.IronCore.SyncState(nil)
            local info = (pr == 0) and "0 (НЕ ПРОДАЁТСЯ - только выдача SuperAdmin!)" or PS.IronCore.FormatPoints(pr)
            Notify(ply, "Цена для «" .. PS.Items[id].Name .. "»: " .. info, false)
            return
        end

        if act == "toggle_disabled" then
            local id = tostring(d.id or "")
            if not PS.Items[id] then return end
            local cur = PS.IronCore.Overrides[id]
            local newDis = not (cur and cur.disabled == true)
            local prVal = (cur and cur.price ~= nil) and tostring(math.floor(cur.price)) or "NULL"
            sql.Query(string.format("REPLACE INTO ps_iron_overrides (item_id, price, disabled) VALUES (%s, %s, %d)", sql.SQLStr(id), prVal, newDis and 1 or 0))
            PS.IronCore.LoadDB()
            PS.IronCore.ApplyOverridesAndGTA()
            PS.IronCore.SyncState(nil)
            Notify(ply, "Предмет «" .. PS.Items[id].Name .. "» " .. (newDis and "СКРЫТ ИЗ МАГАЗИНА!" or "ВОЗВРАЩЁН В МАГАЗИН!"), false)
            return
        end

        if act == "import_gta" then
            local added, total = PS.IronCore.ImportGTADir(tostring(d.dir or ""))
            PS.IronCore.ApplyOverridesAndGTA()
            PS.IronCore.SyncState(nil)
            for _, p in ipairs(player.GetHumans()) do
                if IsValid(p) and p.PS_SendItems then pcall(p.PS_SendItems, p) end
            end
            Notify(ply, string.format("Найдено моделей: %d | Добавлено новых в PointShop: %d!", total, added), false)
            return
        end

        if act == "bulk_gta_price" then
            local gt = tostring(d.gtype or "all")
            local pr = math.floor(PS.IronCore.SafeNum(d.price, 0, 100000000, 5000))
            if gt == "all" then
                sql.Query("UPDATE ps_iron_gta_items SET price = " .. pr)
            else
                sql.Query("UPDATE ps_iron_gta_items SET price = " .. pr .. " WHERE gtype = " .. sql.SQLStr(gt))
            end
            PS.IronCore.LoadDB()
            PS.IronCore.ApplyOverridesAndGTA()
            PS.IronCore.SyncState(nil)
            Notify(ply, "Цена обновлена для группы «" .. gt .. "»: " .. PS.IronCore.FormatPoints(pr), false)
            return
        end

        if act == "bulk_category_price" then
            local catName = tostring(d.category or "")
            local pr = math.floor(PS.IronCore.SafeNum(d.price, 0, 100000000, 50000))
            if catName == "" then return end
            local changed = 0
            if catName == PS.IronCore.GTACategoryName or catName == "Все категории" then
                sql.Query("UPDATE ps_iron_gta_items SET price = " .. pr)
            end
            for id, it in pairs(PS.Items) do
                if catName == "Все категории" or it.Category == catName then
                    local curDis = (PS.IronCore.Overrides[id] and PS.IronCore.Overrides[id].disabled) and 1 or 0
                    sql.Query(string.format("REPLACE INTO ps_iron_overrides (item_id, price, disabled) VALUES (%s, %d, %d)", sql.SQLStr(id), pr, curDis))
                    changed = changed + 1
                end
            end
            PS.IronCore.LoadDB()
            PS.IronCore.ApplyOverridesAndGTA()
            PS.IronCore.SyncState(nil)
            Notify(ply, string.format("Цена %s установлена для категории «%s» (%d предм.)!", PS.IronCore.FormatPoints(pr), catName, changed), false)
            return
        end
    end)
end

if CLIENT then
    local function ReadComp()
        local len = net.ReadUInt(16)
        if not len or len == 0 or len > 62000 then return nil end
        local raw = net.ReadData(len)
        local json = raw and util.Decompress(raw)
        return json and util.JSONToTable(json) or nil
    end

    function PS.IronCore.SendAdminAction(tbl)
        local comp = util.Compress(util.TableToJSON(tbl or {}) or "{}")
        if not comp or #comp > 62000 then return end
        net.Start("PSIron_AdminAction")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.SendToServer()
    end

    function PS.IronCore.SendMarketAction(tbl)
        local comp = util.Compress(util.TableToJSON(tbl or {}) or "{}")
        if not comp or #comp > 62000 then return end
        net.Start("PSIron_MarketAction")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.SendToServer()
    end

    net.Receive("PSIron_Notify", function()
        local msg = net.ReadString()
        local isErr = net.ReadBool()
        chat.AddText(Color(0, 218, 255), "[PointShop] ", isErr and Color(255, 72, 92) or Color(42, 232, 138), msg)
        surface.PlaySound(isErr and "buttons/button10.wav" or "buttons/button14.wav")
    end)

    net.Receive("PSIron_SyncState", function()
        local st = ReadComp()
        if not istable(st) then return end
        PS.IronCore.Overrides = st.overrides or {}
        PS.IronCore.GTAItems  = st.gtaItems or {}
        if istable(st.market) then PS.IronCore.Market = st.market end
        PS.IronCore.ApplyOverridesAndGTA()
    end)

    net.Receive("PSIron_MarketSync", function()
        local list = ReadComp()
        if not istable(list) then return end
        PS.IronCore.Market = list
        hook.Run("PSIron_MarketUpdated")
    end)

    net.Receive("PSIron_MarketChatAd", function()
        local cnt = net.ReadUInt(16) or 0
        chat.AddText(
            Color(255, 198, 48), "[РЫНОК ИГРОКОВ] ",
            Color(242, 246, 255), "Покупай и продавай аксессуары, скины и усиления другим игрокам! ",
            Color(0, 218, 255), "Активных лотов: " .. tostring(cnt) .. ". ",
            Color(42, 232, 138), "Нажми [F3] или кликни по кнопке РЫНОК (через C-меню)!"
        )
    end)
end


-- V7.5: Временные акционные / эксклюзивные лоты (promo_tag, promo_until)
function PS.IronCore.IsItemPromoExpired(itemId)
    local ov = PS.IronCore.ItemOverrides and PS.IronCore.ItemOverrides[itemId]
    if not ov then return false end
    local untilT = tonumber(ov.promo_until) or 0
    return untilT > 0 and os.time() > untilT
end

function PS.IronCore.GetItemPromo(itemId)
    local ov = PS.IronCore.ItemOverrides and PS.IronCore.ItemOverrides[itemId]
    if not ov then return nil, 0 end
    local tag = tostring(ov.promo_tag or "")
    local untilT = tonumber(ov.promo_until) or 0
    if tag == "" and untilT <= 0 then return nil, 0 end
    if untilT > 0 and os.time() > untilT then return "EXPIRED", 0 end
    return tag, math.max(0, untilT - os.time())
end


-- ============================================================================
-- V8.0 АВТО-МИГРАЦИЯ АДЕКВАТНЫХ ЦЕН DEDSHOP (ПОИНТЫ ИМЕЮТ ВЕС, НЕ ПО 50 000!)
-- Выполняется ровно 1 раз и приводит старые завышенные цены к живой экономике.
-- Любые ручные правки Дедушки после миграции сохраняются навсегда!
-- ============================================================================
if SERVER then
    local function RunBalancedPricesMigrationV8()
        if not PS or not PS.Items then return end
        sql.Query("CREATE TABLE IF NOT EXISTS ps_iron_meta (k TEXT PRIMARY KEY, v TEXT NOT NULL)")
        local done = sql.Query("SELECT v FROM ps_iron_meta WHERE k = 'v8_balanced_prices' LIMIT 1")
        if istable(done) and done[1] then return end

        local catRules = {
            ["headshatsmasks"]   = { min = 350,  max = 1400 },
            ["gta_accessories"]  = { min = 500,  max = 2200 },
            ["trails"]           = { min = 900,  max = 2500 },
            ["followers"]        = { min = 1500, max = 4000 },
            ["powerups"]         = { min = 1800, max = 4800 },
            ["prochee"]          = { min = 1200, max = 3800 },
            ["moneyprinters"]    = { min = 2500, max = 6500 },
            ["specialweapon"]    = { min = 3500, max = 12000 },
            ["admacs"]           = { min = 6000, max = 18000 },
            ["vip"]              = { min = 4500, max = 14000 },
        }

        local updated = 0
        for id, item in pairs(PS.Items) do
            if istable(item) then
                local curP = tonumber(item.Price) or 0
                -- Не трогаем предметы с ценой 0 (Только выдача SuperAdmin)
                if curP > 0 then
                    local cat = string.lower(tostring(item.Category or ""))
                    local rule = catRules[cat]
                    if not rule then
                        -- Определение по русским названиям категорий
                        if string.find(cat, "голов", 1, true) or string.find(cat, "шапк", 1, true) or string.find(cat, "маск", 1, true) then
                            rule = catRules["headshatsmasks"]
                        elseif string.find(cat, "оружи", 1, true) or string.find(cat, "weapon", 1, true) then
                            rule = catRules["specialweapon"]
                        elseif string.find(cat, "усил", 1, true) or string.find(cat, "бонус", 1, true) then
                            rule = catRules["powerups"]
                        elseif string.find(cat, "адм", 1, true) or string.find(cat, "крыл", 1, true) then
                            rule = catRules["admacs"]
                        else
                            rule = { min = 600, max = 3500 }
                        end
                    end

                    -- Если цена выше адекватного потолка категории (например 50 000!) -> сжимаем пропорционально в красивый диапазон
                    if curP > rule.max then
                        local ratio = math.Clamp(math.log10(curP) / 6.0, 0.25, 1.0)
                        local newP = math.floor((rule.min + (rule.max - rule.min) * ratio) / 50) * 50
                        newP = math.Clamp(newP, rule.min, rule.max)
                        item.Price = newP
                        PS.IronCore.ItemOverrides = PS.IronCore.ItemOverrides or {}
                        PS.IronCore.ItemOverrides[id] = PS.IronCore.ItemOverrides[id] or {}
                        PS.IronCore.ItemOverrides[id].price = newP
                        sql.Query(string.format(
                            "REPLACE INTO ps_iron_item_overrides (item_id, price, hidden) VALUES (%s, %d, %d)",
                            sql.SQLStr(id), newP, (PS.IronCore.ItemOverrides[id].hidden and 1 or 0)
                        ))
                        updated = updated + 1
                    end
                end
            end
        end

        sql.Query("REPLACE INTO ps_iron_meta (k, v) VALUES ('v8_balanced_prices', '1')")
        if updated > 0 then
            MsgC(Color(0, 220, 255), "[DEDSHOP V8 ECONOMY] ", Color(255, 255, 255), "Сбалансировано завышенных цен: " .. updated .. " предметов!\n")
            if PS.IronCore.BroadcastState then PS.IronCore.BroadcastState() end
        end
    end

    timer.Simple(5.0, RunBalancedPricesMigrationV8)
end

