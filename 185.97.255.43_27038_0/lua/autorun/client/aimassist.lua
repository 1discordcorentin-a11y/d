-- oink.industries
-- lua source: lua/autorun/client/aimassist.lua
-- ВАЖНО: Файл всё так же должен лежать в lua/autorun/ (например: lua/autorun/aimassist.lua)

if SERVER then
    -- Серверу больше не нужно ничего делать, кроме как раздать этот код клиентам
    AddCSLuaFile() 
end

if CLIENT then
    -- Базовые настройки
    local aimAssistKey = MOUSE_LEFT
    local aimTargetBone = "ValveBiped.Bip01_Head1"
    local aimMaxDistance = 10000 
    
    local fovLevels = {
        [1] = 2,
        [2] = 4,
        [3] = 7,
        [4] = 11,
        [5] = 15
    }

    CreateClientConVar("hack_aimassist_on", "1", true, false)
    CreateClientConVar("hack_aimassist_radius", "3", true, false) 
    CreateClientConVar("hack_aimassist_smooth", "0.5", true, false) 
    CreateClientConVar("hack_aimassist_draw_ring", "1", true, false) 
    CreateClientConVar("hack_aimassist_draw_crosshair", "1", true, false)

    -- СТРОГИЙ ДОСТУП: Специально адаптировано под ядро ULX
    local function HasAccess(ply)
        if not IsValid(ply) then return false end
        -- ply:IsUserGroup() — это родная функция ULib (ULX), она сработает 100%
        return ply:IsUserGroup("superadmin") or ply:IsSuperAdmin()
    end

    local AimAssistMenuFrame = nil

    local function OpenAimMenu()
        -- Защита от спама (чтобы не открыть 10 окон)
        if IsValid(AimAssistMenuFrame) then AimAssistMenuFrame:Remove() end
        
        AimAssistMenuFrame = vgui.Create("DFrame")
        AimAssistMenuFrame:SetSize(320, 260)
        AimAssistMenuFrame:Center()
        AimAssistMenuFrame:SetTitle("Секретные техники | SuperAdmin")
        AimAssistMenuFrame:MakePopup()
        AimAssistMenuFrame:SetDrawOnTop(true)

        -- Кнопка Вкл/Выкл
        local toggleBtn = vgui.Create("DButton", AimAssistMenuFrame)
        toggleBtn:SetPos(10, 30)
        toggleBtn:SetSize(300, 30)
        local isOn = GetConVar("hack_aimassist_on"):GetBool()
        toggleBtn:SetText(isOn and "АИМ: ВКЛЮЧЕН" or "АИМ: ВЫКЛЮЧЕН")
        toggleBtn.DoClick = function()
            isOn = not isOn
            RunConsoleCommand("hack_aimassist_on", isOn and "1" or "0")
            toggleBtn:SetText(isOn and "АИМ: ВКЛЮЧЕН" or "АИМ: ВЫКЛЮЧЕН")
        end

        -- Ползунок радиуса FOV
        local slider = vgui.Create("DNumSlider", AimAssistMenuFrame)
        slider:SetPos(10, 70)
        slider:SetSize(300, 40)
        slider:SetText("Радиус захвата (1-5)")
        slider:SetMin(1)
        slider:SetMax(5)
        slider:SetDecimals(0)
        slider:SetConVar("hack_aimassist_radius")

        -- Ползунок плавности
        local smoothSlider = vgui.Create("DNumSlider", AimAssistMenuFrame)
        smoothSlider:SetPos(10, 110)
        smoothSlider:SetSize(300, 40)
        smoothSlider:SetText("Плавность аима")
        smoothSlider:SetMin(0.01) 
        smoothSlider:SetMax(1.0)  
        smoothSlider:SetDecimals(2)
        smoothSlider:SetConVar("hack_aimassist_smooth")

        -- Чекбоксы визуала
        local chkRing = vgui.Create("DCheckBoxLabel", AimAssistMenuFrame)
        chkRing:SetPos(10, 165)
        chkRing:SetText("Отображать кольцо FOV (выключи перед записью)")
        chkRing:SetConVar("hack_aimassist_draw_ring")
        chkRing:SizeToContents()

        local chkCross = vgui.Create("DCheckBoxLabel", AimAssistMenuFrame)
        chkCross:SetPos(10, 195)
        chkCross:SetText("Включить четкий лазерный прицел (зеленый)")
        chkCross:SetConVar("hack_aimassist_draw_crosshair")
        chkCross:SizeToContents()
    end

    -- ПЕРЕХВАТ В КЛИЕНТЕ: Обходит любые блокировки от серверного ULX
    hook.Add("OnPlayerChat", "ShaolinAimAssist_ClientChat", function(ply, text)
        -- Проверяем, что сообщение написал именно ты
        if ply ~= LocalPlayer() then return end
        
        local msg = string.Trim(text)
        
        if msg == "!a" or msg == "!A" or msg == "!а" or msg == "!А" or msg == "/a" or msg == "/A" then
            if HasAccess(LocalPlayer()) then
                OpenAimMenu()
            end
            -- Возвращаем true, чтобы сообщение ВООБЩЕ не отправлялось на сервер и не светилось в чате
            return true 
        end
    end)
    
    -- Резервная консольная команда
    concommand.Add("aim_menu", function(ply)
        ply = ply or LocalPlayer()
        if HasAccess(ply) then
            OpenAimMenu()
        end
    end)

    local function GetAimPixelRadius(ply)
        local currentRadiusLvl = math.Clamp(GetConVar("hack_aimassist_radius"):GetInt(), 1, 5)
        local fovAim = fovLevels[currentRadiusLvl]
        local fovView = ply:GetFOV()
        
        if fovView <= 0 then fovView = 90 end 

        return (ScrW() / 2) * (math.tan(math.rad(fovAim) / 2) / math.tan(math.rad(fovView) / 2))
    end

    local function GetAimOrigin(ply)
        local viewEnt = ply:GetViewEntity()
        if IsValid(viewEnt) and viewEnt ~= ply then
            return viewEnt:GetPos() 
        end
        return ply:GetShootPos()
    end

    -- ИДЕАЛЬНЫЙ ЗАХВАТ
    local function GetTargetInPixelRadius(radius)
        local ply = LocalPlayer()
        local bestTarget = nil
        local bestDistSqr = radius * radius 
        local cx, cy = ScrW() / 2, ScrH() / 2
        
        local aimOrigin = GetAimOrigin(ply)
        local viewEnt = ply:GetViewEntity()

        for _, ent in ipairs(player.GetAll()) do
            if IsValid(ent) and ent ~= ply and ent:Alive() then
                if aimOrigin:DistToSqr(ent:GetPos()) > (aimMaxDistance * aimMaxDistance) then continue end

                local boneIndex = ent:LookupBone(aimTargetBone)
                if boneIndex then
                    local headPos = ent:GetBonePosition(boneIndex)
                    
                    local screenPos = headPos:ToScreen()
                    if not screenPos.visible then continue end

                    local distSqr = (screenPos.x - cx)^2 + (screenPos.y - cy)^2

                    if distSqr <= bestDistSqr then
                        local trace = util.TraceLine({
                            start = aimOrigin,
                            endpos = headPos,
                            filter = {ply, viewEnt}
                        })

                        if trace.Entity == ent then
                            bestDistSqr = distSqr
                            bestTarget = ent
                        end
                    end
                end
            end
        end

        return bestTarget
    end

    -- Логика наведения (Работает ТОЛЬКО у суперадмина ULX)
    hook.Add("CreateMove", "AimAssistLogic", function(cmd)
        local ply = LocalPlayer()
        if not HasAccess(ply) then return end
        if not GetConVar("hack_aimassist_on"):GetBool() then return end
        if not input.IsMouseDown(aimAssistKey) then return end 

        local currentPixelRadius = GetAimPixelRadius(ply)
        local target = GetTargetInPixelRadius(currentPixelRadius)

        if IsValid(target) then
            local boneIndex = target:LookupBone(aimTargetBone)
            if boneIndex then
                local headPos = target:GetBonePosition(boneIndex)
                local aimOrigin = GetAimOrigin(ply)
                
                local angleToTarget = (headPos - aimOrigin):Angle()
                
                local smoothFactor = GetConVar("hack_aimassist_smooth"):GetFloat()
                local currentAngles = cmd:GetViewAngles()
                
                local smoothedAngles = LerpAngle(smoothFactor, currentAngles, angleToTarget)
                
                smoothedAngles:Normalize() 
                smoothedAngles.p = math.Clamp(smoothedAngles.p, -89, 89)
                smoothedAngles.r = 0 
                
                cmd:SetViewAngles(smoothedAngles)
            end
        end
    end)

    -- Визуальная часть (Отображается ТОЛЬКО у суперадмина ULX)
    hook.Add("HUDPaint", "AimAssistDrawRing", function()
        local ply = LocalPlayer()
        if not HasAccess(ply) then return end
        if not GetConVar("hack_aimassist_on"):GetBool() then return end

        local cx, cy = ScrW() / 2, ScrH() / 2

        if GetConVar("hack_aimassist_draw_ring"):GetBool() then
            local radius = GetAimPixelRadius(ply)
            surface.DrawCircle(cx, cy, radius, Color(255, 255, 255, 60))
        end
        
        if GetConVar("hack_aimassist_draw_crosshair"):GetBool() then
            surface.SetDrawColor(0, 255, 0, 220) 
            
            local gap = 4      
            local length = 8    
            local thickness = 2 

            surface.DrawRect(cx - gap - length, cy - (thickness / 2), length, thickness)
            surface.DrawRect(cx + gap, cy - (thickness / 2), length, thickness)
            surface.DrawRect(cx - (thickness / 2), cy - gap - length, thickness, length)
            surface.DrawRect(cx - (thickness / 2), cy + gap, thickness, length)
            
            surface.DrawRect(cx - 1, cy - 1, 2, 2)
        end
    end)
end
