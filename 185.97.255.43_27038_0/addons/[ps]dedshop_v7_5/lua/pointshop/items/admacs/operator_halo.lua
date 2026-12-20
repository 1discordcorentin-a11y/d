-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/admacs/operator_halo.lua
ITEM.Name = 'Нимб Оператора'
ITEM.Price = 0
ITEM.Model = 'models/dav0r/hoverball.mdl'
ITEM.SingleUse = false

-- Выдаем доступ к отрисовке нимба при экипировке
function ITEM:OnEquip(ply, modifications)
    ply:SetNWBool("PS_OperHalo_Equipped", true)

    -- Загружаем сохраненный цвет из базы данных сервера при экипировке/спавне
    if SERVER then
        -- По умолчанию задаем зеленоватый цвет (51, 229, 76) -> Vector(0.2, 0.9, 0.3)
        local r = tonumber(ply:GetPData("PS_OperHaloColor_R", 51))
        local g = tonumber(ply:GetPData("PS_OperHaloColor_G", 229))
        local b = tonumber(ply:GetPData("PS_OperHaloColor_B", 76))
        
        ply:SetNWVector("PS_OperHaloColor", Vector(r / 255, g / 255, b / 255))
    end
end

-- Забираем нимб при снятии
function ITEM:OnHolster(ply)
    ply:SetNWBool("PS_OperHalo_Equipped", false)
end

-- Блокируем покупку. Выдать сможет только администратор через админ-меню Pointshop
function ITEM:CanPlayerBuy(ply)
    return false, "Этот предмет выдается эксклюзивно Операторам и Администраторам!"
end

-- Блокируем продажу
function ITEM:CanPlayerSell(ply)
    return false
end

-------------------------------------------------------------------------
-- СЕРВЕРНАЯ ЧАСТЬ (Обработка команд и сети)
-------------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("PS_OperHaloColorMenu")
    util.AddNetworkString("PS_OperHaloColorUpdate")

    -- Чат-команда /нимб или !нимб
    hook.Add("PlayerSay", "PS_OperHaloCommand_OpenMenu", function(ply, text)
        local lowerText = string.lower(text)
        if lowerText == "/нимб" or lowerText == "!нимб" then
            -- Скрываем команду и открываем меню ТОЛЬКО если надет именно этот нимб
            if ply:GetNWBool("PS_OperHalo_Equipped") then
                net.Start("PS_OperHaloColorMenu")
                net.Send(ply)
                return "" 
            end
        end
    end)

    -- Получение нового цвета от клиента
    net.Receive("PS_OperHaloColorUpdate", function(len, ply)
        if not ply:GetNWBool("PS_OperHalo_Equipped") then return end

        -- Анти-спам защита (Rate limit 0.5 сек)
        ply.NextOperHaloUpdate = ply.NextOperHaloUpdate or 0
        if CurTime() < ply.NextOperHaloUpdate then return end
        ply.NextOperHaloUpdate = CurTime() + 0.5 

        local col = net.ReadColor()
        
        -- Валидация
        local r = math.Clamp(tonumber(col.r) or 255, 0, 255)
        local g = math.Clamp(tonumber(col.g) or 255, 0, 255)
        local b = math.Clamp(tonumber(col.b) or 255, 0, 255)

        -- Устанавливаем цвет для отображения
        ply:SetNWVector("PS_OperHaloColor", Vector(r / 255, g / 255, b / 255))

        -- Сохраняем цвет в базу данных (PData) навсегда
        ply:SetPData("PS_OperHaloColor_R", r)
        ply:SetPData("PS_OperHaloColor_G", g)
        ply:SetPData("PS_OperHaloColor_B", b)
    end)
end

-------------------------------------------------------------------------
-- КЛИЕНТСКАЯ ЧАСТЬ (Отрисовка и Дерма-меню)
-------------------------------------------------------------------------
if CLIENT then
    local matGlow = Material("sprites/glow04_noz") -- Мягкое свечение
    local matBeam = Material("cable/physbeam")     -- Электрический/плазменный луч

    hook.Add("PostPlayerDraw", "DrawPS1_OperHalo", function(ply)
        -- Базовые проверки на валидность
        if not IsValid(ply) or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then return end
        if not ply:GetNWBool("PS_OperHalo_Equipped") then return end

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

        -- Зеленоватый цвет по умолчанию (под "Оператора")
        local colVec = ply:GetNWVector("PS_OperHaloColor", Vector(0.2, 0.9, 0.3)) 
        local mainCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 255)
        local threadCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 90) -- Полупрозрачный цвет для нити круга
        
        local time = CurTime() * 2.5 -- Скорость вращения шара
        local radius = 9             -- Тот же аккуратный радиус
        local bobbing = math.sin(CurTime() * 2) * 1.5
        local centerPos = headPos + Vector(0, 0, 11 + bobbing)
        
        -- A: Отрисовка сплошной нити-орбиты (составляем круг из 24 сегментов)
        render.SetMaterial(matBeam)
        local segments = 24
        for i = 1, segments do
            local a1 = (math.pi * 2 / segments) * i
            local a2 = (math.pi * 2 / segments) * (i + 1)
            
            local p1 = centerPos + Vector(math.cos(a1) * radius, math.sin(a1) * radius, 0)
            local p2 = centerPos + Vector(math.cos(a2) * radius, math.sin(a2) * radius, 0)
            
            -- Рисуем тонкую нить, образующую ровный круг
            render.DrawBeam(p1, p2, 0.8, 0, 1, threadCol)
        end

        -- B: Отрисовка единственного шара, скользящего по нити
        local orbPos = centerPos + Vector(math.cos(time) * radius, math.sin(time) * radius, 0)
        
        render.SetMaterial(matGlow)
        -- Белое горячее ядро внутри шара
        render.DrawSprite(orbPos, 5, 5, color_white)
        -- Цветная неоновая аура вокруг шара
        render.DrawSprite(orbPos, 16, 16, mainCol)
        
        -- C: Легкое свечение в центре орбиты для эстетики
        render.DrawSprite(centerPos, 15, 15, Color(mainCol.r, mainCol.g, mainCol.b, 15))
    end)

    -- Меню выбора цвета (Дерма)
    net.Receive("PS_OperHaloColorMenu", function()
        if IsValid(PS_OperHaloMenuFrame) then PS_OperHaloMenuFrame:Remove() end

        local frame = vgui.Create("DFrame")
        frame:SetSize(300, 350)
        frame:SetTitle("Аура: Нимб Оператора")
        frame:Center()
        frame:MakePopup()
        
        -- Стилизация окошка
        frame.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(20, 30, 20, 240)) -- Темно-зеленоватый фон
            draw.RoundedBox(4, 0, 0, w, 25, Color(15, 20, 15, 255))
        end
        
        PS_OperHaloMenuFrame = frame 

        local mixer = vgui.Create("DColorMixer", frame)
        mixer:Dock(FILL)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)

        local curColVec = LocalPlayer():GetNWVector("PS_OperHaloColor", Vector(0.2, 0.9, 0.3))
        mixer:SetColor(Color(curColVec.x * 255, curColVec.y * 255, curColVec.z * 255))

        local btn = vgui.Create("DButton", frame)
        btn:Dock(BOTTOM)
        btn:DockMargin(0, 5, 0, 0)
        btn:SetTall(35)
        btn:SetText("Синхронизировать цвет")
        btn:SetTextColor(color_white)
        btn.Paint = function(self, w, h)
            local bgColor = self:IsHovered() and Color(40, 70, 40) or Color(30, 50, 30)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
        end
        btn.DoClick = function()
            local col = mixer:GetColor()
            net.Start("PS_OperHaloColorUpdate")
            net.WriteColor(col)
            net.SendToServer()
            frame:Close()
        end
    end)
end
