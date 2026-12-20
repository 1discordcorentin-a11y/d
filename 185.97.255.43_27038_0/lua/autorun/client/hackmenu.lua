-- oink.industries
-- lua source: lua/autorun/client/hackmenu.lua
if SERVER then
    -- Серверная часть: обработка команды в чате
    hook.Add("PlayerSay", "HackMenu_GrantAccess", function(ply, text)
        -- Проверяем, написал ли игрок нужную команду
        if string.lower(text) == "!адменю" then
            
            -- Проверяем, есть ли права у самого выдающего
            if ply:IsUserGroup("superadmin") or ply:IsUserGroup("") or ply:IsUserGroup("") then
                
                -- Получаем сущность, на которую смотрит игрок
                local trace = ply:GetEyeTrace()
                local target = trace.Entity

                -- Проверяем, является ли цель валидным игроком
                if IsValid(target) and target:IsPlayer() then
                    -- Выдаем доступ по сети (NWBool)
                    target:SetNWBool("HasHackMenuAccess", true)
                    
                    ply:ChatPrint("Вы успешно выдали доступ к меню игроку: " .. target:Nick())
                    target:ChatPrint("Вам выдан доступ к магическому меню! Нажмите F4 для открытия.")
                else
                    ply:ChatPrint("Ошибка: Вы должны смотреть точно на игрока.")
                end
            else
                ply:ChatPrint("У вас нет прав для выдачи доступа к меню.")
            end
            
            -- Возвращаем пустую строку, чтобы сама команда не отображалась в чате
            return "" 
        end
    end)
end

if CLIENT then
    -- Клиентская часть: отрисовка меню и логика работы
    local hackMenu = {}
    local isMenuOpen = false

    local function HasAccess()
        local ply = LocalPlayer()
        if not IsValid(ply) then return false end

        return (
            ply:IsUserGroup("superadmin")
            or ply:IsUserGroup("")
            or ply:IsUserGroup("") -- русская "г"
            or ply:GetNWBool("HasHackMenuAccess", false) -- Проверяем, выдали ли нам доступ командой
        )
    end

    local function CreateToggleButton(parent, text, convar, y)
        local btn = vgui.Create("DButton", parent)
        btn:SetPos(20, y)
        btn:SetSize(parent:GetWide() - 40, 36)
        btn:SetFont("Trebuchet18")
        btn:SetText("")

        local function IsEnabled()
            local c = GetConVar(convar)
            return c and c:GetBool()
        end

        btn.Paint = function(self, w, h)
            local enabled = IsEnabled()
            local bg = enabled and Color(180, 60, 60, 220) or Color(50, 140, 90, 220)
            draw.RoundedBox(10, 0, 0, w, h, Color(20, 20, 20, 230))
            draw.RoundedBox(10, 2, 2, w - 4, h - 4, bg)

            draw.SimpleText(text, "Trebuchet18", 15, h / 2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(enabled and "ВКЛ" or "ВЫКЛ", "Trebuchet18", w - 20, h / 2, Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            local newValue = IsEnabled() and "0" or "1"

            -- для replicated convar используем net
            if convar == "hack_reflectdamage" or convar == "hack_triple_damage" then
                net.Start("hack_toggle_damage")
                    net.WriteString(convar)
                    net.WriteString(newValue)
                net.SendToServer()
            else
                -- остальные convar как раньше
                RunConsoleCommand(convar, newValue)
            end
        end

        return btn
    end

    function hackMenu:OpenMenu()
        if isMenuOpen or not HasAccess() then return end
        isMenuOpen = true

        local frame = vgui.Create("DFrame")
        frame:SetSize(540, 820)
        frame:Center()
        frame:MakePopup()
        frame:SetTitle("")
        frame:ShowCloseButton(false)
        frame:SetDraggable(false)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(18, 0, 0, w, h, Color(15, 15, 15, 240))
            draw.RoundedBox(18, 0, 0, w, 60, Color(25, 25, 25, 255))
            draw.SimpleText("Магическое меню сервера", "Trebuchet24", w / 2, 30, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- Close button
        local closeBtn = vgui.Create("DButton", frame)
        closeBtn:SetPos(frame:GetWide() - 50, 15)
        closeBtn:SetSize(30, 30)
        closeBtn:SetText("✕")
        closeBtn:SetFont("Trebuchet24")
        closeBtn:SetTextColor(Color(255,255,255))
        closeBtn.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(180, 40, 40, 255))
        end
        closeBtn.DoClick = function()
            frame:Close()
            isMenuOpen = false
        end

        local y = 80

        -- ===== WALLHACK =====
        CreateToggleButton(frame, "Вх", "hack_wallhack", y)
        y = y + 42

        -- Color Mixer
        local mixer = vgui.Create("DColorMixer", frame)
        mixer:SetPos(20, y)
        mixer:SetSize(frame:GetWide() - 40, 140)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(true)
        mixer:SetWangs(true)

        mixer:SetConVarR("hack_wallhack_color_r")
        mixer:SetConVarG("hack_wallhack_color_g")
        mixer:SetConVarB("hack_wallhack_color_b")
        mixer:SetConVarA("hack_wallhack_color_a")

        y = y + 150

        -- Distance Slider
        local slider = vgui.Create("DNumSlider", frame)
        slider:SetPos(20, y)
        slider:SetSize(frame:GetWide() - 40, 40)
        slider:SetText("Дистанция Wallhack")
        slider:SetMin(0)
        slider:SetMax(10000)
        slider:SetDecimals(0)
        slider:SetConVar("hack_wallhack_distance")
        slider.Label:SetTextColor(Color(255,255,255))
        slider:SetDark(true)

        y = y + 55

        -- ===== OTHER FEATURES =====
        CreateToggleButton(frame, "Бхоп", "hack_autobunnyhop", y) y = y + 42
        CreateToggleButton(frame, "Траектория hl гранат", "hack_grenade_trajectory", y) y = y + 42
        CreateToggleButton(frame, "Ник", "hack_playerstats", y) y = y + 42

        y = y + 10

        -- ===== DAMAGE SYSTEM =====
        --CreateToggleButton(frame, "Антиурон", "hack_reflectdamage", y) y = y + 42
        --CreateToggleButton(frame, "x3 дамаг", "hack_triple_damage", y) y = y + 42

        -- Info
        local info = vgui.Create("DLabel", frame)
        info:SetPos(20, frame:GetTall() - 90)
        info:SetSize(frame:GetWide() - 40, 70)
        info:SetFont("Trebuchet18")
        info:SetTextColor(Color(200, 200, 200))
        info:SetWrap(true)
        info:SetText(
            "Чит-меню официально разрешено на сервере «ДЕДУШКА|ПЕСОЧНИЦА».\n" ..
            "Использование данных функций не влечёт за собой\n" ..
            "никаких санкций или ограничений."
        )
    end

    hook.Add("Think", "OpenHackMenuKey", function()
        if input.IsKeyDown(KEY_F4) and not isMenuOpen then
            hackMenu:OpenMenu()
        end
    end)
end
