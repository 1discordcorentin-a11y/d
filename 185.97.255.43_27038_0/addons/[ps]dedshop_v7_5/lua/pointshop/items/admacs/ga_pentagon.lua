-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/admacs/ga_pentagon.lua
ITEM.Name = 'Нимб ГА: Пентагон'
ITEM.Price = 0
ITEM.Model = 'models/dav0r/hoverball.mdl'
ITEM.SingleUse = false

-- Выдаем доступ к отрисовке нимба при экипировке
function ITEM:OnEquip(ply, modifications)
    ply:SetNWBool("PS_GAHalo_Equipped", true)

    -- Загружаем сохраненный цвет из базы данных сервера при экипировке/спавне
    if SERVER then
        -- По умолчанию задаем багрово-красный (255, 25, 51)
        local r = tonumber(ply:GetPData("PS_GAHaloColor_R", 255))
        local g = tonumber(ply:GetPData("PS_GAHaloColor_G", 25))
        local b = tonumber(ply:GetPData("PS_GAHaloColor_B", 51))
        
        ply:SetNWVector("PS_GAHaloColor", Vector(r / 255, g / 255, b / 255))
    end
end

-- Забираем нимб при снятии
function ITEM:OnHolster(ply)
    ply:SetNWBool("PS_GAHalo_Equipped", false)
end

-- Блокируем покупку. Выдать сможет только администратор через админ-меню Pointshop
function ITEM:CanPlayerBuy(ply)
    return false, "Этот предмет выдается эксклюзивно Главным Администратором / Супер-Администратором!"
end

-- Блокируем продажу
function ITEM:CanPlayerSell(ply)
    return false
end

-------------------------------------------------------------------------
-- СЕРВЕРНАЯ ЧАСТЬ (Обработка команд и сети)
-------------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("PS_GAHaloColorMenu")
    util.AddNetworkString("PS_GAHaloColorUpdate")

    -- Чат-команда /нимб или !нимб
    hook.Add("PlayerSay", "PS_GAHaloCommand_OpenMenu", function(ply, text)
        local lowerText = string.lower(text)
        if lowerText == "/нимб" or lowerText == "!нимб" then
            -- Скрываем команду и открываем меню ТОЛЬКО если нимб действительно надет
            -- Это предотвращает конфликты с другими нимбами
            if ply:GetNWBool("PS_GAHalo_Equipped") then
                net.Start("PS_GAHaloColorMenu")
                net.Send(ply)
                return "" 
            end
        end
    end)

    -- Получение нового цвета от клиента
    net.Receive("PS_GAHaloColorUpdate", function(len, ply)
        if not ply:GetNWBool("PS_GAHalo_Equipped") then return end

        -- Анти-спам защита (Rate limit 0.5 сек)
        ply.NextGAHaloUpdate = ply.NextGAHaloUpdate or 0
        if CurTime() < ply.NextGAHaloUpdate then return end
        ply.NextGAHaloUpdate = CurTime() + 0.5 

        local col = net.ReadColor()
        
        -- Валидация входных данных
        local r = math.Clamp(tonumber(col.r) or 255, 0, 255)
        local g = math.Clamp(tonumber(col.g) or 255, 0, 255)
        local b = math.Clamp(tonumber(col.b) or 255, 0, 255)

        -- Устанавливаем цвет для отображения
        ply:SetNWVector("PS_GAHaloColor", Vector(r / 255, g / 255, b / 255))

        -- Сохраняем цвет в базу данных (PData) навсегда
        ply:SetPData("PS_GAHaloColor_R", r)
        ply:SetPData("PS_GAHaloColor_G", g)
        ply:SetPData("PS_GAHaloColor_B", b)
    end)
end

-------------------------------------------------------------------------
-- КЛИЕНТСКАЯ ЧАСТЬ (Отрисовка и Дерма-меню)
-------------------------------------------------------------------------
if CLIENT then
    local matGlow = Material("sprites/glow04_noz") -- Мягкое свечение
    local matBeam = Material("cable/physbeam")     -- Электрический/плазменный луч

    hook.Add("PostPlayerDraw", "DrawPS1_GAHalo", function(ply)
        if not IsValid(ply) or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then return end
        if not ply:GetNWBool("PS_GAHalo_Equipped") then return end

        -- ОПТИМИЗАЦИЯ: Дистанция отрисовки не более 1000 юнитов
        if LocalPlayer():GetPos():DistToSqr(ply:GetPos()) > 1000000 then return end

        -- Поиск головы игрока
        local headPos
        local boneId = ply:LookupBone("ValveBiped.Bip01_Head1")
        if boneId then
            local mat = ply:GetBoneMatrix(boneId)
            if mat then
                headPos = mat:GetTranslation()
            end
        end
        if not headPos then
            headPos = ply:GetPos() + Vector(0, 0, 70) 
        end

        -- Багрово-красный цвет по умолчанию для Главного Админа
        local colVec = ply:GetNWVector("PS_GAHaloColor", Vector(1, 0.1, 0.2)) 
        local mainCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 255)
        local faintCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 70) -- Полупрозрачный цвет для внутренних лучей звезды

        local time = CurTime() * 1.8 
        local radius = 9             -- Сохраненный аккуратный радиус
        local bobbing = math.sin(CurTime() * 2) * 1.5
        local centerPos = headPos + Vector(0, 0, 11 + bobbing)

        -- Сохраняем позиции 5 шаров
        local orbs = {}
        local numOrbs = 5
        for i = 1, numOrbs do
            local angle = time + (math.pi * 2 / numOrbs) * i
            local orbPos = centerPos + Vector(math.cos(angle) * radius, math.sin(angle) * radius, 0)
            table.insert(orbs, orbPos)
        end
        
        -- A: Центральная аура
        render.SetMaterial(matGlow)
        render.DrawSprite(centerPos, 28, 28, Color(mainCol.r, mainCol.g, mainCol.b, 30)) 
        
        -- B: Отрисовка энергетических лучей
        render.SetMaterial(matBeam)
        for i = 1, numOrbs do
            local startPos = orbs[i]
            local endPos = orbs[i % numOrbs + 1]            -- Контур (Пентагон)
            local starPos = orbs[(i + 1) % numOrbs + 1]     -- Внутренняя связь через одну точку (Пентаграмма)
            
            -- Внешний жирный контур
            render.DrawBeam(startPos, endPos, 1.5, 0, 1, mainCol)
            -- Внутренняя пятиконечная звезда
            render.DrawBeam(startPos, starPos, 0.5, 0, 1, faintCol)
        end

        -- C: Отрисовка 5 энергетических шаров
        render.SetMaterial(matGlow)
        for i = 1, numOrbs do
            render.DrawSprite(orbs[i], 4, 4, color_white)
            render.DrawSprite(orbs[i], 14, 14, mainCol)
        end
    end)

    -- Меню выбора цвета
    net.Receive("PS_GAHaloColorMenu", function()
        if IsValid(PS_GAHaloMenuFrame) then PS_GAHaloMenuFrame:Remove() end

        local frame = vgui.Create("DFrame")
        frame:SetSize(300, 350)
        frame:SetTitle("Аура: Нимб ГА (Пентагон)")
        frame:Center()
        frame:MakePopup()
        
        frame.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(35, 20, 25, 240)) -- Строгие властные тона меню
            draw.RoundedBox(4, 0, 0, w, 25, Color(25, 10, 15, 255))
        end
        
        PS_GAHaloMenuFrame = frame 

        local mixer = vgui.Create("DColorMixer", frame)
        mixer:Dock(FILL)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)

        local curColVec = LocalPlayer():GetNWVector("PS_GAHaloColor", Vector(1, 0.1, 0.2))
        mixer:SetColor(Color(curColVec.x * 255, curColVec.y * 255, curColVec.z * 255))

        local btn = vgui.Create("DButton", frame)
        btn:Dock(BOTTOM)
        btn:DockMargin(0, 5, 0, 0)
        btn:SetTall(35)
        btn:SetText("Синхронизировать цвет")
        btn:SetTextColor(color_white)
        btn.Paint = function(self, w, h)
            local bgColor = self:IsHovered() and Color(90, 30, 40) or Color(70, 20, 30)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
        end
        btn.DoClick = function()
            local col = mixer:GetColor()
            net.Start("PS_GAHaloColorUpdate")
            net.WriteColor(col)
            net.SendToServer()
            frame:Close()
        end
    end)
end
