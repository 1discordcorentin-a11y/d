-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/vip_plasma_crown.lua
ITEM.Name = 'Плазменная Корона'
ITEM.Price = 0
ITEM.Model = 'models/dav0r/hoverball.mdl'
ITEM.SingleUse = false

-- Выдаем доступ к отрисовке нимба при экипировке
function ITEM:OnEquip(ply, modifications)
    ply:SetNWBool("PS_VIPLightHalo_Equipped", true)
end

-- Забираем нимб при снятии
function ITEM:OnHolster(ply)
    ply:SetNWBool("PS_VIPLightHalo_Equipped", false)
end

-- Блокируем покупку для абсолютно всех игроков. 
-- Выдать сможет только администратор через админ-меню Pointshop -> Management
function ITEM:CanPlayerBuy(ply)
    return false, "Эта плазменная корона не продается. Выдается эксклюзивно Супер-Администратором!"
end

-- Блокируем продажу
function ITEM:CanPlayerSell(ply)
    return false
end

-------------------------------------------------------------------------
-- СЕРВЕРНАЯ ЧАСТЬ (Обработка команд и сети)
-------------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("PS_VIPLightHaloColorMenu")
    util.AddNetworkString("PS_VIPLightHaloColorUpdate")

    -- Чат-команда /нимб или !нимб
    hook.Add("PlayerSay", "PS_VIPLightHaloCommand_OpenMenu", function(ply, text)
        local lowerText = string.lower(text)
        if lowerText == "/нимб" or lowerText == "!нимб" then
            if ply:GetNWBool("PS_VIPLightHalo_Equipped") then
                net.Start("PS_VIPLightHaloColorMenu")
                net.Send(ply)
                return "" -- Скрываем команду из чата
            end
        end
    end)

    -- Получение нового цвета от клиента
    net.Receive("PS_VIPLightHaloColorUpdate", function(len, ply)
        if not ply:GetNWBool("PS_VIPLightHalo_Equipped") then return end

        -- Анти-спам защита (Rate limit 0.5 сек)
        ply.NextVIPLightHaloUpdate = ply.NextVIPLightHaloUpdate or 0
        if CurTime() < ply.NextVIPLightHaloUpdate then return end
        ply.NextVIPLightHaloUpdate = CurTime() + 0.5 

        local col = net.ReadColor()
        
        -- Валидация во избежание эксплойтов
        local r = math.Clamp(tonumber(col.r) or 255, 0, 255)
        local g = math.Clamp(tonumber(col.g) or 255, 0, 255)
        local b = math.Clamp(tonumber(col.b) or 255, 0, 255)

        ply:SetNWVector("PS_VIPLightHaloColor", Vector(r / 255, g / 255, b / 255))
    end)
end

-------------------------------------------------------------------------
-- КЛИЕНТСКАЯ ЧАСТЬ (Отрисовка и Дерма-меню)
-------------------------------------------------------------------------
if CLIENT then
    local matGlow = Material("sprites/glow04_noz") -- Мягкое фоновое свечение (без шаров)
    local matBeam = Material("cable/physbeam")     -- Электрический плазменный луч

    hook.Add("PostPlayerDraw", "DrawPS1_VIPLightHalo", function(ply)
        -- Базовые проверки на валидность
        if not IsValid(ply) or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then return end
        if not ply:GetNWBool("PS_VIPLightHalo_Equipped") then return end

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

        local colVec = ply:GetNWVector("PS_VIPLightHaloColor", Vector(0.6, 0.1, 0.9)) -- Неоново-фиолетовый по умолчанию
        local mainCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 255)
        local arcCol  = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 120) -- Полупрозрачный для внутренних дуг
        
        local time = CurTime()
        local centerPos = headPos + Vector(0, 0, 12 + math.sin(time * 1.5))
        
        -- A: Гипнотическая пульсирующая аура в центре (без плотных границ, просто мягкий туман)
        local pulse = math.abs(math.sin(time * 4)) * 8
        render.SetMaterial(matGlow)
        render.DrawSprite(centerPos, 25 + pulse, 25 + pulse, Color(mainCol.r, mainCol.g, mainCol.b, 15))

        -- Вычисление узлов для плазменных колец
        local numNodes = 9
        local nodesOuter = {}
        local nodesInner = {}
        
        for i = 1, numNodes do
            -- Внешнее кольцо: Вращается по часовой, сильно искажается (эффект молнии)
            local angle1 = (time * 2.5) + (math.pi * 2 / numNodes) * i
            local noiseR1 = math.sin(time * 20 + i * 3) * 2.5 -- Дрожание радиуса
            local noiseZ1 = math.cos(time * 15 + i * 2) * 2.0 -- Дрожание высоты
            table.insert(nodesOuter, centerPos + Vector(math.cos(angle1) * (11 + noiseR1), math.sin(angle1) * (11 + noiseR1), noiseZ1))

            -- Внутреннее кольцо: Вращается против часовой, искажается иначе
            local angle2 = (-time * 1.5) + (math.pi * 2 / numNodes) * i
            local noiseR2 = math.cos(time * 18 + i * 4) * 2.0
            local noiseZ2 = math.sin(time * 12 + i * 3) * 1.5
            table.insert(nodesInner, centerPos + Vector(math.cos(angle2) * (6 + noiseR2), math.sin(angle2) * (6 + noiseR2), noiseZ2))
        end

        -- B: Отрисовка Тесла-Шторма (соединение узлов линиями)
        render.SetMaterial(matBeam)
        for i = 1, numNodes do
            local next_i = (i % numNodes) + 1
            
            -- Рисуем зубчатый контур внешнего плазменного кольца
            render.DrawBeam(nodesOuter[i], nodesOuter[next_i], 2.0, 0, 1, mainCol)
            
            -- Рисуем контур внутреннего кольца (более тонкий)
            render.DrawBeam(nodesInner[i], nodesInner[next_i], 1.2, 0, 1, mainCol)
            
            -- C: Внутренние вспыхивающие дуги, связывающие два кольца (эффект нестабильной энергии)
            -- math.sin генерирует быстрые вспышки, чтобы лучи мерцали, а не горели постоянно
            if math.sin(time * 25 + i) > 0.4 then
                render.DrawBeam(nodesOuter[i], nodesInner[i], 0.8, 0, 1, arcCol)
            end
        end
    end)

    -- Меню выбора цвета (Дерма)
    net.Receive("PS_VIPLightHaloColorMenu", function()
        if IsValid(PS_VIPLightHaloMenuFrame) then PS_VIPLightHaloMenuFrame:Remove() end

        local frame = vgui.Create("DFrame")
        frame:SetSize(300, 350)
        frame:SetTitle("Аура: Плазменная Корона")
        frame:Center()
        frame:MakePopup()
        
        -- Стилизация окошка под премиальный вид
        frame.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(25, 20, 35, 245)) -- Темно-фиолетовый оттенок
            draw.RoundedBox(4, 0, 0, w, 25, Color(15, 10, 25, 255))
        end
        
        PS_VIPLightHaloMenuFrame = frame 

        local mixer = vgui.Create("DColorMixer", frame)
        mixer:Dock(FILL)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)

        local curColVec = LocalPlayer():GetNWVector("PS_VIPLightHaloColor", Vector(0.6, 0.1, 0.9))
        mixer:SetColor(Color(curColVec.x * 255, curColVec.y * 255, curColVec.z * 255))

        local btn = vgui.Create("DButton", frame)
        btn:Dock(BOTTOM)
        btn:DockMargin(0, 5, 0, 0)
        btn:SetTall(35)
        btn:SetText("Откалибровать плазму")
        btn:SetTextColor(color_white)
        btn.Paint = function(self, w, h)
            local bgColor = self:IsHovered() and Color(90, 40, 140) or Color(70, 30, 110)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
        end
        btn.DoClick = function()
            local col = mixer:GetColor()
            net.Start("PS_VIPLightHaloColorUpdate")
            net.WriteColor(col)
            net.SendToServer()
            frame:Close()
        end
    end)
end
