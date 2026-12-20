-- oink.industries
-- lua source: lua/autorun/admhud.lua
-- ==========================================
-- ADMIN HUD (ULX + HARD BAN SYSTEM + F-SPECTATE)
-- ==========================================

-- Таблица прав доступа к меню (кто может открывать и управлять)
local AdminGroups = {
    ["superadmin"] = true,
    ["ga"] = true,
    ["admin"] = true
}

-- Группы, которые ОТОБРАЖАЮТСЯ в списке
local TargetGroups = {
    ["user"] = true,
    ["postoyany"] = true,
    ["pro"] = true,
    ["legendary"] = true,
    ["vip"] = true
}

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("adminhud_players")
    util.AddNetworkString("adminhud_request")
    util.AddNetworkString("adminhud_hardban")

    -- ==========================================
    -- СИСТЕМА ЖЁСТКОГО БАНА (HARD BAN)
    -- ==========================================
    file.CreateDir("ban_admin_hud")

    local BannedIPs = {}
    local BannedSteamIDs = {}
    local BannedSteamID64s = {}

    -- Функция кэширования банов (вызывается каждые 10 сек для синхронизации с папкой)
    local function RefreshHardBans()
        BannedIPs = {}
        BannedSteamIDs = {}
        BannedSteamID64s = {}
        
        local files = file.Find("ban_admin_hud/*.txt", "DATA")
        for _, f in ipairs(files) do
            local sid64 = f:sub(1, -5) -- Убираем .txt
            local content = file.Read("ban_admin_hud/" .. f, "DATA")
            
            if not content or content == "" then continue end

            -- Пытаемся прочитать как JSON (новый формат)
            local data = util.JSONToTable(content)
            
            if data and type(data) == "table" then
                if data.ip then BannedIPs[data.ip] = true end
                if data.steamid then BannedSteamIDs[data.steamid] = true end
                if data.steamid64 then BannedSteamID64s[data.steamid64] = true end
            else
                -- Совместимость со старыми банами (где записан только IP)
                BannedSteamID64s[sid64] = true
                BannedIPs[content] = true
            end
        end
    end

    -- Автообновление кэша (если файл удалить вручную - бан снимется)
    timer.Create("AdminHUD_BanSync", 10, 0, RefreshHardBans)
    hook.Add("Initialize", "AdminHUD_InitBans", RefreshHardBans)

    -- Блокировка входа на самом раннем этапе (до загрузки файлов сервера)
    hook.Add("CheckPassword", "AdminHUD_HardBanCheck", function(steamID64, ipAddress, svPassword, clPassword, name)
        local ip = string.Split(ipAddress, ":")[1] or ipAddress
        local steamID = util.SteamIDFrom64(steamID64) -- Получаем стандартный STEAM_0:X:XXXXX

        -- Проверяем по всем трем фронтам для максимальной надежности
        if BannedSteamID64s[steamID64] or BannedSteamIDs[steamID] or BannedIPs[ip] then
            return false, "HARD BAN: Ваш аккаунт в черном списке сервера. Доступ закрыт навсегда."
        end
    end)

    -- ==========================================
    -- ЛОГИКА МЕНЮ
    -- ==========================================
    local function SendPlayers(ply)
        local players = {}

        for _, v in ipairs(player.GetAll()) do
            local group = string.lower(v:GetUserGroup())
            -- Проверяем, есть ли игрок в разрешенных для отображения списках
            if TargetGroups[group] then
                table.insert(players, v)
            end
        end

        net.Start("adminhud_players")
        net.WriteUInt(#players, 8)

        for _, v in ipairs(players) do
            net.WriteEntity(v)
            net.WriteString(v:SteamID())
            net.WriteString(v:IsBot() and "BOT_" .. v:EntIndex() or v:SteamID64())
            net.WriteString(v:GetUserGroup())
            local time = (v.GetUTimeTotalTime and v:GetUTimeTotalTime()) or 0
            net.WriteUInt(time, 32)
        end

        if ply then net.Send(ply) else net.Broadcast() end
    end

    hook.Add("PlayerInitialSpawn", "AdminHUD_Join", function()
        timer.Simple(1.5, function() SendPlayers() end)
    end)

    hook.Add("PlayerDisconnected", "AdminHUD_Leave", function()
        timer.Simple(0, function() SendPlayers() end)
    end)

    net.Receive("adminhud_request", function(len, ply)
        if not AdminGroups[string.lower(ply:GetUserGroup())] then return end
        SendPlayers(ply)
    end)

    -- Прием запроса на жесткий бан
    net.Receive("adminhud_hardban", function(len, ply)
        if not AdminGroups[string.lower(ply:GetUserGroup())] then return end -- Защита от эксплойтов

        local target_sid64 = net.ReadString()
        local reason = net.ReadString() or "Причина не указана"
        
        -- Обрезаем причину, чтобы злоумышленник не забил память сервера огромным текстом
        reason = string.sub(reason, 1, 200) 
        if reason == "" then reason = "Без причины" end

        local target = player.GetBySteamID64(target_sid64)

        if IsValid(target) then
            local t_group = string.lower(target:GetUserGroup())
            -- Защита от случайного/намеренного бана администрации
            if AdminGroups[t_group] then 
                ply:ChatPrint("[AdminHUD] Ошибка: Нельзя забанить администратора!")
                return 
            end

            local ip = string.Split(target:IPAddress(), ":")[1] or target:IPAddress()
            
            -- Структурируем данные для сохранения
            local banData = {
                ip = ip,
                steamid = target:SteamID(),
                steamid64 = target_sid64,
                nick = target:Nick(),
                admin = ply:Nick(),
                admin_steamid = ply:SteamID(),
                reason = reason,
                date = os.date("%d.%m.%Y %H:%M:%S")
            }
            
            -- Записываем файл в дату в формате JSON с красивыми отступами
            file.Write("ban_admin_hud/" .. target_sid64 .. ".txt", util.TableToJSON(banData, true))
            RefreshHardBans() -- Сразу обновляем кэш банов

            target:Kick("HARD BAN: Вы были заблокированы администратором. Причина: " .. reason)
            
            -- Оповещение администрации
            for _, admin in ipairs(player.GetAll()) do
                if AdminGroups[string.lower(admin:GetUserGroup())] then
                    admin:ChatPrint("[AdminHUD] " .. ply:Nick() .. " выдал HARD BAN игроку " .. target:Nick() .. " (" .. reason .. ")")
                end
            end
        end
    end)

end

if CLIENT then

    local players = {}
    local hud
    local container
    local openedPanel = nil

    -- Эффект размытия фона
    local blur = Material("pp/blurscreen")
    local function DrawBlur(panel, amount)
        local x, y = panel:LocalToScreen(0, 0)
        local scrW, scrH = ScrW(), ScrH()
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(blur)
        for i = 1, 3 do
            blur:SetFloat("$blur", (i / 3) * (amount or 6))
            blur:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
        end
    end

    net.Receive("adminhud_players", function()
        players = {}
        local count = net.ReadUInt(8)

        for i = 1, count do
            table.insert(players, {
                ply = net.ReadEntity(),
                steamid = net.ReadString(),
                steamid64 = net.ReadString(),
                group = net.ReadString(),
                playtime = net.ReadUInt(32)
            })
        end

        if IsValid(container) then
            local vbar = container:GetVBar()
            local scroll = vbar:GetScroll() -- Запоминаем позицию скролла
            container:Clear()
            BuildPlayers()
            timer.Simple(0, function()
                if IsValid(vbar) then vbar:SetScroll(scroll) end
            end)
        end
    end)

    -- Красивые цвета для групп
    local GroupColors = {
        ["user"] = Color(200, 200, 200),
        ["postoyany"] = Color(100, 255, 100),
        ["pro"] = Color(50, 150, 255),
        ["legendary"] = Color(255, 150, 50),
        ["vip"] = Color(255, 50, 255)
    }

    function BuildPlayers()
        for _, data in ipairs(players) do
            local ply = data.ply
            if not IsValid(ply) then continue end

            local panel = container:Add("DPanel")
            panel:SetTall(60)
            panel:Dock(TOP)
            panel:DockMargin(10, 10, 10, 0)
            panel.expanded = false

            function panel:Paint(w, h)
                local bg = self.expanded and Color(40, 40, 50, 240) or Color(30, 30, 30, 230)
                if self:IsHovered() then bg = Color(50, 50, 60, 250) end
                draw.RoundedBox(8, 0, 0, w, h, bg)
            end

            local avatar = vgui.Create("AvatarImage", panel)
            avatar:SetSize(40, 40)
            avatar:SetPos(10, 10)
            avatar:SetPlayer(ply, 64)

            local name = vgui.Create("DLabel", panel)
            name:SetPos(60, 5)
            name:SetText(ply:Nick())
            name:SetFont("DermaDefaultBold")
            name:SizeToContents()

            -- Отображение группы
            local gColor = GroupColors[string.lower(data.group)] or Color(200, 200, 200)
            local groupLbl = vgui.Create("DLabel", panel)
            groupLbl:SetPos(60, 22)
            groupLbl:SetText("[" .. string.upper(data.group) .. "]")
            groupLbl:SetTextColor(gColor)
            groupLbl:SetFont("DermaDefaultBold")
            groupLbl:SizeToContents()

            local sid = vgui.Create("DLabel", panel)
            sid:SetPos(60 + groupLbl:GetWide() + 10, 22)
            sid:SetText(data.steamid)
            sid:SetTextColor(Color(180, 180, 180))
            sid:SizeToContents()

            local hours = math.floor(data.playtime / 3600)
            local timeDisplay = vgui.Create("DLabel", panel)
            timeDisplay:SetPos(60, 38)
            timeDisplay:SetText("Время: " .. hours .. " ч.")
            timeDisplay:SetTextColor(Color(150, 255, 150))
            timeDisplay:SizeToContents()

            local ping = vgui.Create("DLabel", panel)
            ping:SetPos(150, 38)
            ping:SetText("Ping: " .. ply:Ping())
            ping:SetTextColor(Color(120, 200, 255))
            ping:SizeToContents()

            local cmdPanel
            local reasons = { "читы", "спам", "реклама", "крашер", "троль", "нарушение правил сервера" }

            -- Генератор выпадающего меню с кастомной причиной
            local function OpenReasonMenu(callback, includeNoReason)
                local menu = DermaMenu()
                for _, r in ipairs(reasons) do
                    menu:AddOption(r, function() callback(r) end)
                end
                
                menu:AddSpacer()
                
                menu:AddOption("Своя причина...", function()
                    Derma_StringRequest(
                        "Своя причина", 
                        "Введите причину действия:", 
                        "", 
                        function(text) callback(text) end, 
                        function() end
                    )
                end)

                if includeNoReason then
                    menu:AddOption("Без причины", function() callback("") end)
                end
                
                menu:Open()
            end

            local function StyledButton(parent, text, x, y, w, h, isRed, callback)
                local b = vgui.Create("DButton", parent)
                b:SetText(text)
                b:SetSize(w, h)
                b:SetPos(x, y)
                b:SetTextColor(Color(255, 255, 255))
                b:SetFont("DermaDefaultBold")
                b.Paint = function(s, bw, bh)
                    local baseCol = isRed and Color(150, 30, 30) or Color(60, 60, 70)
                    if s:IsHovered() then baseCol = isRed and Color(220, 40, 40) or Color(80, 80, 90) end
                    draw.RoundedBox(4, 0, 0, bw, bh, baseCol)
                end
                b.DoClick = callback
                return b
            end

            panel.OnMousePressed = function()
                if IsValid(openedPanel) and openedPanel ~= panel then
                    openedPanel:SetTall(60)
                    if IsValid(openedPanel.cmdPanel) then openedPanel.cmdPanel:Remove() end
                    openedPanel.expanded = false
                end

                if panel.expanded then
                    if IsValid(cmdPanel) then cmdPanel:Remove() end
                    panel:SetTall(60)
                    panel.expanded = false
                    openedPanel = nil
                    return
                end

                panel.expanded = true
                openedPanel = panel
                panel:SetTall(135)

                cmdPanel = vgui.Create("DPanel", panel)
                cmdPanel:SetPos(0, 60)
                cmdPanel:SetSize(panel:GetWide(), 75)
                panel.cmdPanel = cmdPanel

                function cmdPanel:Paint(w, h)
                    draw.RoundedBoxEx(8, 0, 0, w, h, Color(20, 20, 25, 150), false, false, true, true)
                end

                -- Оптимизированное расположение команд
                StyledButton(cmdPanel, "Кик", 10, 5, 62, 25, false, function()
                    OpenReasonMenu(function(r) RunConsoleCommand("ulx", "kick", ply:Nick(), r) end, false)
                end)
                StyledButton(cmdPanel, "К себе", 77, 5, 62, 25, false, function() RunConsoleCommand("ulx", "bring", ply:Nick()) end)
                StyledButton(cmdPanel, "К нему", 144, 5, 62, 25, false, function() RunConsoleCommand("ulx", "goto", ply:Nick()) end)
                
                -- КНОПКА SPEC (Вызов !spectate под аддон f-spectate)
                StyledButton(cmdPanel, "Spec", 211, 5, 62, 25, false, function() 
                    RunConsoleCommand("say", "!spectate " .. ply:Nick()) 
                end)
                
                StyledButton(cmdPanel, "Мут", 278, 5, 62, 25, false, function() RunConsoleCommand("ulx", "mute", ply:Nick()) end)
                StyledButton(cmdPanel, "Гаг", 345, 5, 62, 25, false, function() RunConsoleCommand("ulx", "gag", ply:Nick()) end)

                -- Кнопки стандартного бана (5 кнопок в нижнем ряду)
                local function AddBanBtn(txt, x, y, time)
                    StyledButton(cmdPanel, txt, x, y, 75, 25, false, function()
                        OpenReasonMenu(function(r) RunConsoleCommand("ulx", "ban", ply:Nick(), time, r) end, false)
                    end)
                end

                AddBanBtn("Бан 30м", 10, 38, "30")
                AddBanBtn("Бан 1ч", 90, 38, "60")
                AddBanBtn("Бан 12ч", 170, 38, "720")
                AddBanBtn("Бан 24ч", 250, 38, "1440")
                AddBanBtn("Перма", 330, 38, "0")

                -- Кнопка ХАРД БАНА с выбором причины перед подтверждением
                StyledButton(cmdPanel, "HARD BAN (IP+Steam)", 415, 5, 175, 58, true, function()
                    OpenReasonMenu(function(r)
                        Derma_Query(
                            "Вы УВЕРЕНЫ, что хотите НАМЕРТВО забанить " .. ply:Nick() .. " по IP и SteamID?\nОбойти этот бан будет невозможно.",
                            "Подтверждение Hard Ban",
                            "ДА, УНИЧТОЖИТЬ", function()
                                net.Start("adminhud_hardban")
                                net.WriteString(data.steamid64)
                                net.WriteString(r)
                                net.SendToServer()
                            end,
                            "Отмена", function() end
                        )
                    end, true)
                end)
            end
        end
    end

    local function CreateHUD()
        if IsValid(hud) then 
            hud:Remove() 
        end

        hud = vgui.Create("DFrame")
        hud:SetSize(640, 650)
        hud:SetTitle("Секретный Админ HUD")
        hud:SetPos(100, ScrH() / 2 - 325)
        hud:SetDraggable(true)
        hud:ShowCloseButton(false)
        hud:MakePopup() 
        hud:SetKeyboardInputEnabled(false) 

        function hud:Paint(w, h)
            DrawBlur(self, 4)
            draw.RoundedBox(10, 0, 0, w, h, Color(25, 25, 30, 240))
            draw.RoundedBoxEx(10, 0, 0, w, 25, Color(15, 15, 20, 255), true, true, false, false)
        end

        container = vgui.Create("DScrollPanel", hud)
        container:SetPos(0, 25)
        container:SetSize(640, 615)

        local sbar = container:GetVBar()
        function sbar:Paint(w, h) end
        function sbar.btnUp:Paint(w, h) end
        function sbar.btnDown:Paint(w, h) end
        function sbar.btnGrip:Paint(w, h)
            draw.RoundedBox(4, 4, 0, w - 8, h, Color(80, 80, 90, 200))
        end

        net.Start("adminhud_request")
        net.SendToServer()
    end

    local nextPress = 0

    -- Биндим на "Твёрдый знак" (KEY_RBRACKET)
    hook.Add("PlayerButtonDown", "AdminHUD_Key", function(ply, key)
        if not IsFirstTimePredicted() then return end
        if key ~= KEY_RBRACKET then return end 
        
        if not AdminGroups[string.lower(LocalPlayer():GetUserGroup())] then return end

        if CurTime() < nextPress then return end
        nextPress = CurTime() + 0.3

        if IsValid(hud) then
            hud:Remove()
            hud = nil
        else
            CreateHUD()
        end
    end)

end
