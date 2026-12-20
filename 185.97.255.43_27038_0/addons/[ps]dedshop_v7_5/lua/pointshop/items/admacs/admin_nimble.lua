-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/admacs/admin_nimble.lua
ITEM.Name = 'Админ-Нимб'
ITEM.Price = 0
ITEM.Model = 'models/dav0r/hoverball.mdl' 
ITEM.SingleUse = false

-- Выдаем доступ к отрисовке нимба при экипировке
function ITEM:OnEquip(ply, modifications)
    ply:SetNWBool("PS_AdminNimble_Equipped", true)

    -- Загружаем сохраненный цвет из базы данных сервера при экипировке/спавне
    if SERVER then
        -- По умолчанию задаем небесно-голубой цвет (51, 153, 255) -> Vector(0.2, 0.6, 1)
        local r = tonumber(ply:GetPData("PS_AdminNimbleColor_R", 51))
        local g = tonumber(ply:GetPData("PS_AdminNimbleColor_G", 153))
        local b = tonumber(ply:GetPData("PS_AdminNimbleColor_B", 255))
        
        ply:SetNWVector("PS_AdminNimbleColor", Vector(r / 255, g / 255, b / 255))
    end
end

-- Забираем нимб при снятии
function ITEM:OnHolster(ply)
    ply:SetNWBool("PS_AdminNimble_Equipped", false)
end

-- Блокируем покупку для всех. Выдать сможет только администратор через админ-меню Pointshop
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
    util.AddNetworkString("PS_AdminNimbleColorMenu")
    util.AddNetworkString("PS_AdminNimbleColorUpdate")

    -- Чат-команда /нимб или !нимб
    hook.Add("PlayerSay", "PS_AdminNimbleCommand_OpenMenu", function(ply, text)
        local lowerText = string.lower(text)
        if lowerText == "/нимб" or lowerText == "!нимб" then
            -- Скрываем команду и открываем меню ТОЛЬКО если надет именно этот нимб
            if ply:GetNWBool("PS_AdminNimble_Equipped") then
                net.Start("PS_AdminNimbleColorMenu")
                net.Send(ply)
                return "" 
            end
        end
    end)

    -- Получение нового цвета от клиента
    net.Receive("PS_AdminNimbleColorUpdate", function(len, ply)
        if not ply:GetNWBool("PS_AdminNimble_Equipped") then return end

        -- Анти-спам защита (Rate limit 0.5 сек)
        ply.NextAdminNimbleUpdate = ply.NextAdminNimbleUpdate or 0
        if CurTime() < ply.NextAdminNimbleUpdate then return end
        ply.NextAdminNimbleUpdate = CurTime() + 0.5 

        local col = net.ReadColor()
        
        -- Валидация
        local r = math.Clamp(tonumber(col.r) or 255, 0, 255)
        local g = math.Clamp(tonumber(col.g) or 255, 0, 255)
        local b = math.Clamp(tonumber(col.b) or 255, 0, 255)

        -- Устанавливаем цвет для отображения
        ply:SetNWVector("PS_AdminNimbleColor", Vector(r / 255, g / 255, b / 255))

        -- Сохраняем цвет в базу данных (PData) навсегда
        ply:SetPData("PS_AdminNimbleColor_R", r)
        ply:SetPData("PS_AdminNimbleColor_G", g)
        ply:SetPData("PS_AdminNimbleColor_B", b)
    end)
end

-------------------------------------------------------------------------
-- КЛИЕНТСКАЯ ЧАСТЬ (Отрисовка и Дерма-меню)
-------------------------------------------------------------------------
if CLIENT then
    local matGlow = Material("sprites/glow04_noz") -- Мягкое свечение
    local matBeam = Material("cable/physbeam")     -- Электрический/плазменный луч

    hook.Add("PostPlayerDraw", "DrawPS1_AdminNimble", function(ply)
        -- 1. Базовые проверки на валидность и экипировку
        if not IsValid(ply) or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then return end
        if not ply:GetNWBool("PS_AdminNimble_Equipped") then return end

        -- 2. ОПТИМИЗАЦИЯ: Дистанция отрисовки не более 1000 юнитов.
        if LocalPlayer():GetPos():DistToSqr(ply:GetPos()) > 1000000 then return end

        -- 3. Поиск головы игрока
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

        -- 4. Получаем выбранный цвет
        local colVec = ply:GetNWVector("PS_AdminNimbleColor", Vector(0.2, 0.6, 1)) 
        local mainCol = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 255)
        
        -- 5. Математика анимации
        local time = CurTime() * 2.5 
        local radius = 9             
        local bobbing = math.sin(CurTime() * 3) * 1.5
        local centerPos = headPos + Vector(0, 0, 11 + bobbing) 

        -- Сохраняем позиции 3-х шаров для соединения их лучами
        local orbs = {}
        for i = 1, 3 do
            local angle = time + (math.pi * 2 / 3) * i
            local orbPos = centerPos + Vector(math.cos(angle) * radius, math.sin(angle) * radius, 0)
            table.insert(orbs, orbPos)
        end

        -- 6. Отрисовка
        
        -- A: Завораживающее центральное свечение внутри треугольника
        render.SetMaterial(matGlow)
        render.DrawSprite(centerPos, 25, 25, Color(mainCol.r, mainCol.g, mainCol.b, 30)) 
        
        -- B: Отрисовка энергетических лучей (молний), соединяющих шары
        render.SetMaterial(matBeam)
        for i = 1, 3 do
            local startPos = orbs[i]
            local endPos = orbs[i % 3 + 1] 
            render.DrawBeam(startPos, endPos, 1.5, 0, 1, mainCol)
        end

        -- C: Отрисовка самих шаров (поверх лучей для красоты)
        render.SetMaterial(matGlow)
        for i = 1, 3 do
            render.DrawSprite(orbs[i], 5, 5, color_white)
            render.DrawSprite(orbs[i], 16, 16, mainCol)
        end
    end)

    -- Меню выбора цвета
    net.Receive("PS_AdminNimbleColorMenu", function()
        if IsValid(PS_AdminNimbleMenuFrame) then PS_AdminNimbleMenuFrame:Remove() end

        local frame = vgui.Create("DFrame")
        frame:SetSize(300, 350)
        frame:SetTitle("Аура: Админ-Нимб")
        frame:Center()
        frame:MakePopup()
        
        -- Стилизация окошка в темные тона для красоты
        frame.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(30, 30, 35, 240))
            draw.RoundedBox(4, 0, 0, w, 25, Color(20, 20, 25, 255))
        end
        
        PS_AdminNimbleMenuFrame = frame 

        local mixer = vgui.Create("DColorMixer", frame)
        mixer:Dock(FILL)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)

        local curColVec = LocalPlayer():GetNWVector("PS_AdminNimbleColor", Vector(0.2, 0.6, 1))
        mixer:SetColor(Color(curColVec.x * 255, curColVec.y * 255, curColVec.z * 255))

        local btn = vgui.Create("DButton", frame)
        btn:Dock(BOTTOM)
        btn:DockMargin(0, 5, 0, 0)
        btn:SetTall(35)
        btn:SetText("Синхронизировать цвет")
        btn:SetTextColor(color_white)
        btn.Paint = function(self, w, h)
            local bgColor = self:IsHovered() and Color(60, 60, 70) or Color(50, 50, 60)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
        end
        btn.DoClick = function()
            local col = mixer:GetColor()
            net.Start("PS_AdminNimbleColorUpdate")
            net.WriteColor(col)
            net.SendToServer()
            frame:Close()
        end
    end)
end
