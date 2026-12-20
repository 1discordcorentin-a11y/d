-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/cl_init.lua
-- ============================================================================
-- IRONCLAD FISHING MOD V2.0 — CLIENT HUD & INPUT (ZERO LAG, ZERO ENTS.GETALL!)
-- ============================================================================
fishingmod = fishingmod or {}

include("cl_networking.lua")
include("cl_shop_menu.lua")

fishingmod.CatchTable = {}

function fishingmod.AddCatch(data)
    if not data then return end
    data.value = data.value or 0
    fishingmod.CatchTable[data.friendly] = data
end

function fishingmod.RemoveCatch(name)
    fishingmod.CatchTable[name] = nil
end

for _, name in ipairs(file.Find("fishing_mod/catch/*.lua", "LUA")) do
    include("fishing_mod/catch/" .. name)
end

surface.CreateFont("FM_HUD_Title", { font = "Roboto", size = 18, weight = 800, extended = true })
surface.CreateFont("FM_HUD_Text",  { font = "Roboto", size = 15, weight = 600, extended = true })
surface.CreateFont("FM_HUD_Small", { font = "Roboto", size = 13, weight = 500, extended = true })

local C_BG   = Color(12, 16, 28, 225)
local C_CYAN = Color(0, 210, 255)
local C_GOLD = Color(255, 198, 48)
local C_GRN  = Color(72, 235, 145)
local C_TXT  = Color(242, 246, 255)
local C_MUT  = Color(155, 170, 198)

hook.Add("InitPostEntity", "Init Fish Mod", function()
    RunConsoleCommand("fishing_mod_request_init")
end)

-- Живой пошаговый неоновый HUD рыбалки (понятно каждому с первой секунды!)
hook.Add("HUDPaint", "Fishingmod:HUDPaint", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local sw, sh = ScrW(), ScrH()

    local rod = lp:GetFishingRod()
    if rod and IsValid(rod) then
        local fm = lp.fishingmod or {}
        local hookEnt = rod.GetHook and rod:GetHook()
        local hasHook = IsValid(hookEnt)
        local inWater = hasHook and (hookEnt:WaterLevel() >= 1)
        local caught  = hasHook and hookEnt.GetHookedEntity and hookEnt:GetHookedEntity()
        local hasCaught = IsValid(caught)
        local caughtOnLand = hasCaught and (caught:WaterLevel() == 0)
        local hasBait = hasHook and hookEnt.GetHookedBait and IsValid(hookEnt:GetHookedBait())

        -- Определяем живой шаг и цвет рамки
        local statusTxt = "ШАГ 1: Подойди к воде (или проруби) и опусти поплавок [ЛКМ]"
        local accentCol = C_CYAN
        if caughtOnLand then
            local cname = tostring(caught:GetNWString("fishingmod friendly") or "Улов")
            statusTxt = "УЛОВ ВЫТАЩЕН (" .. cname .. ")! Нажми [R] — ПРОДАТЬ СРАЗУ за поинты DedShop!"
            accentCol = C_GRN
        elseif hasCaught then
            statusTxt = "КЛЮНУЛО! Зажми [ПКМ] чтобы тянуть к себе! (Зажми [Shift] — быстрее!)"
            accentCol = C_GOLD
        elseif inWater then
            if hasBait then
                statusTxt = "ШАГ 2: Поплавок в воде с наживкой — ждём поклёвку..."
            else
                statusTxt = "ШАГ 2: Поплавок в воде — ждём клёв... (наживка в [B] ускоряет клёв!)"
            end
            accentCol = C_CYAN
        end

        local bw = 540
        local bh = fishingmod.GoldenBiteActive and 112 or 92
        local bx, by = math.floor((sw - bw) * 0.5), sh - bh - 18

        draw.RoundedBox(10, bx, by, bw, bh, C_BG)
        surface.SetDrawColor(accentCol)
        surface.DrawRect(bx, by, bw, 3)

        -- Строка 1: Прогресс игрока
        draw.SimpleText(
            string.format("РЫБАЛКА  |  Ур. %d (%s)  |  Комбо x%.1f  |  Уловов: %d",
                fm.level or 0,
                fishingmod.GetFisherTitle and fishingmod.GetFisherTitle(fm.level or 0) or "Рыбак",
                1 + math.max(0, (fm.combo or 1) - 1) * 0.1,
                fm.catches or 0),
            "FM_HUD_Small", bx + bw * 0.5, by + 18, C_MUT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )

        -- Строка 2: Живая подсказка, что делать прямо сейчас
        draw.SimpleText(statusTxt, "FM_HUD_Text", bx + bw * 0.5, by + 44, accentCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Строка 3: Шпаргалка по клавишам
        draw.SimpleText(
            "[ЛКМ] Отпустить леску  |  [ПКМ] Тянуть  |  [Shift] Быстрее  |  [B] Меню/Наживки  |  [R] Продать/Снять",
            "FM_HUD_Small", bx + bw * 0.5, by + 70, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )

        if fishingmod.GoldenBiteActive then
            draw.SimpleText("ЗОЛОТОЙ КЛЁВ АКТИВЕН: +35% К ПОИНТАМ DEDSHOP ЗА КАЖДЫЙ УЛОВ!", "FM_HUD_Text", bx + bw * 0.5, by + 95, C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Инфо-карточка при наведении на улов или наживку (увеличенный радиус 220 юнитов!)
    local tr = lp:GetEyeTrace()
    local entity = tr and tr.Entity
    entity = IsValid(entity) and IsValid(entity:GetNWEntity("FMRedirect")) and entity:GetNWEntity("FMRedirect") or entity
    if not IsValid(entity) then return end
    if entity:GetPos():DistToSqr(lp:GetShootPos()) > (220 * 220) then return end

    local cData = fishingmod.InfoTable.Catch[entity:EntIndex()]
    if cData then
        local w, h = 340, 102
        local x, y = math.floor(sw * 0.5 - w * 0.5), math.floor(sh * 0.5 + 18)
        draw.RoundedBox(10, x, y, w, h, C_BG)
        surface.SetDrawColor(cData.col or C_CYAN)
        surface.DrawRect(x, y, w, 3)
        draw.SimpleText("[" .. tostring(cData.rarity) .. "] " .. tostring(cData.friendly), "FM_HUD_Title", x + w * 0.5, y + 22, cData.col or C_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Поймал: " .. tostring(cData.owner) .. "  |  " .. tostring(cData.cooked), "FM_HUD_Small", x + w * 0.5, y + 48, C_MUT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("[Нажми R или E — ПРОДАТЬ за ~" .. tostring(cData.value) .. " PTS]", "FM_HUD_Text", x + w * 0.5, y + 76, C_GRN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    local bData = fishingmod.InfoTable.Bait[entity:EntIndex()]
    if bData then
        local w, h = 280, 52
        local x, y = math.floor(sw * 0.5 - w * 0.5), math.floor(sh * 0.5 + 18)
        draw.RoundedBox(8, x, y, w, h, C_BG)
        draw.SimpleText("Наживка: " .. tostring(bData.friendly), "FM_HUD_Text", x + w * 0.5, y + 16, C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Подойди с крючком чтобы насадить", "FM_HUD_Small", x + w * 0.5, y + 36, C_MUT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

-- Дебаунс клавиш (убран 300/с спам команд!)
local nextKeyAct = 0
hook.Add("Think", "Fishingmod.Keys:Think", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or vgui.CursorVisible() or not ply:GetFishingRod() then return end
    local now = CurTime()
    if now < nextKeyAct then return end

    if input.IsKeyDown(KEY_B) or input.IsKeyDown(KEY_N) then
        nextKeyAct = now + 0.45
        if fishingmod.OpenMenu then fishingmod.OpenMenu() end
    elseif input.IsKeyDown(KEY_E) then
        nextKeyAct = now + 0.45
        RunConsoleCommand("fishing_mod_drop_bait")
    elseif input.IsKeyDown(KEY_R) then
        nextKeyAct = now + 0.45
        RunConsoleCommand("fishing_mod_drop_catch")
    end
end)

hook.Add("ShouldDrawLocalPlayer", "Fishingmod:ShouldDrawLocalPlayer", function(ply)
    if IsValid(ply) and ply:GetFishingRod() then return true end
end)

hook.Add("CalcView", "Fishingmod:CalcView", function(ply, offset, angles, fov)
    if GetViewEntity() ~= ply then return end
    if IsValid(ply) and ply:GetFishingRod() and not ply:InVehicle() then
        local off = ply:GetShootPos()
            + (ply:EyeAngles():Right() * 50)
            + (Angle(0, ply:EyeAngles().y, 0):Forward() * -150)
            + (Angle(0, 0, ply:EyeAngles().r):Up() * 20)
        angles.p = math.Clamp(angles.p - 30, -70, 15)
        return GAMEMODE:CalcView(ply, off, angles, fov)
    end
end)

