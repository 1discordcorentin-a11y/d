-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/admacs/dedov_geptagon.lua
ITEM.Name = 'Дедов Гептагон'
ITEM.Price = 0
ITEM.Model = 'models/dav0r/hoverball.mdl'
ITEM.SingleUse = false

-- Выдаем доступ к отрисовке нимба при экипировке
function ITEM:OnEquip(ply, modifications)
    ply:SetNWBool("PS_DedHalo_Equipped", true)

    -- Загружаем сохраненный цвет из базы данных сервера при экипировке/спавне
    if SERVER then
        -- По умолчанию задаем оранжевый цвет (255, 76, 0)
        local r = tonumber(ply:GetPData("PS_DedHaloColor_R", 255))
        local g = tonumber(ply:GetPData("PS_DedHaloColor_G", 76))
        local b = tonumber(ply:GetPData("PS_DedHaloColor_B", 0))
        
        ply:SetNWVector("PS_DedHaloColor", Vector(r / 255, g / 255, b / 255))
    end
end

-- Забираем нимб при снятии
function ITEM:OnHolster(ply)
    ply:SetNWBool("PS_DedHalo_Equipped", false)
end

-- Блокируем покупку. Выдать сможет только администратор через админ-меню Pointshop
function ITEM:CanPlayerBuy(ply)
    return false, "Этот предмет выдается эксклюзивно Супер-Администратором!"
end

-- Блокируем продажу
function ITEM:CanPlayerSell(ply)
    return false
end

-------------------------------------------------------------------------
-- СЕРВЕРНАЯ ЧАСТЬ (Обработка команд и сети)
-------------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("PS_DedHaloColorMenu")
    util.AddNetworkString("PS_DedHaloColorUpdate")

    -- Чат-команда /нимб или !нимб
    hook.Add("PlayerSay", "PS_DedHaloCommand_OpenMenu", function(ply, text)
        local lowerText = string.lower(text)
        if lowerText == "/нимб" or lowerText == "!нимб" then
            -- Скрываем команду и открываем меню ТОЛЬКО если надет именно этот нимб
            if ply:GetNWBool("PS_DedHalo_Equipped") then
                net.Start("PS_DedHaloColorMenu")
                net.Send(ply)
                return "" 
            end
        end
    end)

    -- Получение нового цвета от клиента
    net.Receive("PS_DedHaloColorUpdate", function(len, ply)
        if not ply:GetNWBool("PS_DedHalo_Equipped") then return end

        -- Анти-спам защита (Rate limit 0.5 сек)
        ply.NextDedHaloUpdate = ply.NextDedHaloUpdate or 0
        if CurTime() < ply.NextDedHaloUpdate then return end
        ply.NextDedHaloUpdate = CurTime() + 0.5 

        local col = net.ReadColor()
        
        -- Валидация
        local r = math.Clamp(tonumber(col.r) or 255, 0, 255)
        local g = math.Clamp(tonumber(col.g) or 255, 0, 255)
        local b = math.Clamp(tonumber(col.b) or 255, 0, 255)

        -- Устанавливаем цвет для отображения
        ply:SetNWVector("PS_DedHaloColor", Vector(r / 255, g / 255, b / 255))

        -- Сохраняем цвет в базу данных (PData) навсегда
        ply:SetPData("PS_DedHaloColor_R", r)
        ply:SetPData("PS_DedHaloColor_G", g)
        ply:SetPData("PS_DedHaloColor_B", b)
    end)
end

-------------------------------------------------------------------------
-- КЛИЕНТСКАЯ ЧАСТЬ (Отрисовка и Дерма-меню)
-------------------------------------------------------------------------
if CLIENT then
    local matGlow = Material("sprites/glow04_noz") -- Мягкое свечение
    local matBeam = Material("cable/physbeam")     -- Электрический/плазменный луч

    hook.Add("PostPlayerDraw", "DrawPS1_DedHalo", function(ply)
        if not IsValid(ply) or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then return end
        if not ply:GetNWBool("PS_DedHalo_Equipped") then return end

        -- ОПТИМИЗАЦИЯ: Дистанция отрисовки не более 1000 юнитов.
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

        local colVec = ply:GetNWVector("PS_DedHaloColor", Vector(1, 0.3, 0)) -- Оранжевый по умолчанию (под "Деда")
        local mainCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 255)
        local faintCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 60) -- Полупрозрачный цвет для внутренних лучей
        
        local time = CurTime() * 1.5 -- Чуть более плавное вращение для кольца
        local radius = 9             -- Тот же радиус
        local bobbing = math.sin(CurTime() * 2) * 1.5
        local centerPos = headPos + Vector(0, 0, 11 + bobbing)

        -- Сохраняем позиции 7 шаров
        local orbs = {}
        local numOrbs = 7
        for i = 1, numOrbs do
            local angle = time + (math.pi * 2 / numOrbs) * i
            local orbPos = centerPos + Vector(math.cos(angle) * radius, math.sin(angle) * radius, 0)
            table.insert(orbs, orbPos)
        end
        
        -- A: Центральная туманная аура
        render.SetMaterial(matGlow)
        render.DrawSprite(centerPos, 30, 30, Color(mainCol.r, mainCol.g, mainCol.b, 25)) 
        
        -- B: Отрисовка энергетических лучей
        render.SetMaterial(matBeam)
        for i = 1, numOrbs do
            local startPos = orbs[i]
            local endPos = orbs[i % numOrbs + 1]             -- Внешнее кольцо (семиугольник)
            local starPos = orbs[(i + 1) % numOrbs + 1]      -- Внутренняя связь (семиконечная звезда)
            
            -- Жирный луч по контуру
            render.DrawBeam(startPos, endPos, 1.5, 0, 1, mainCol)
            -- Тонкий луч, образующий пентаграмму/звезду внутри кольца для красоты
            render.DrawBeam(startPos, starPos, 0.4, 0, 1, faintCol)
        end

        -- C: Отрисовка самих 7 шаров
        render.SetMaterial(matGlow)
        for i = 1, numOrbs do
            render.DrawSprite(orbs[i], 4, 4, color_white)
            render.DrawSprite(orbs[i], 14, 14, mainCol)
        end
    end)

    -- Меню выбора цвета
    net.Receive("PS_DedHaloColorMenu", function()
        if IsValid(PS_DedHaloMenuFrame) then PS_DedHaloMenuFrame:Remove() end

        local frame = vgui.Create("DFrame")
        frame:SetSize(300, 350)
        frame:SetTitle("Аура: Дедов Гептагон")
        frame:Center()
        frame:MakePopup()
        
        frame.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(35, 25, 20, 240)) -- Легкий теплый оттенок меню
            draw.RoundedBox(4, 0, 0, w, 25, Color(25, 15, 10, 255))
        end
        
        PS_DedHaloMenuFrame = frame 

        local mixer = vgui.Create("DColorMixer", frame)
        mixer:Dock(FILL)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)

        local curColVec = LocalPlayer():GetNWVector("PS_DedHaloColor", Vector(1, 0.3, 0))
        mixer:SetColor(Color(curColVec.x * 255, curColVec.y * 255, curColVec.z * 255))

        local btn = vgui.Create("DButton", frame)
        btn:Dock(BOTTOM)
        btn:DockMargin(0, 5, 0, 0)
        btn:SetTall(35)
        btn:SetText("Синхронизировать цвет")
        btn:SetTextColor(color_white)
        btn.Paint = function(self, w, h)
            local bgColor = self:IsHovered() and Color(80, 50, 30) or Color(60, 40, 20)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
        end
        btn.DoClick = function()
            local col = mixer:GetColor()
            net.Start("PS_DedHaloColorUpdate")
            net.WriteColor(col)
            net.SendToServer()
            frame:Close()
        end
    end)
end
