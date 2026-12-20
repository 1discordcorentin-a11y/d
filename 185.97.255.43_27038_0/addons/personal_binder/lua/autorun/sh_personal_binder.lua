-- oink.industries
-- lua source: addons/personal_binder/lua/autorun/sh_personal_binder.lua
-- ==============================================================================
-- Название: Система «Персональный Биндер» (Modern UI Edition)
-- ==============================================================================

if SERVER then
    -- ==========================================
    -- СЕРВЕРНАЯ ЧАСТЬ (SQL, Права, Сеть)
    -- ==========================================
    
    util.AddNetworkString("Binder_RequestOpen")
    util.AddNetworkString("Binder_AllowOpen")
    
    -- Группы, у которых доступ есть по умолчанию
    local AllowedRanks = {
        ["superadmin"] = true,
        ["admin"] = true,
        ["operator"] = true
    }

    local function InitializeBinderDB()
        if not sql.TableExists("binder_access") then
            local query = "CREATE TABLE binder_access (steamid VARCHAR(255) PRIMARY KEY);"
            local result = sql.Query(query)
            if result == false then
                MsgC(Color(255, 0, 0), "[Binder] Ошибка создания таблицы: " .. sql.LastError() .. "\n")
            else
                MsgC(Color(0, 255, 0), "[Binder] Таблица базы данных успешно создана.\n")
            end
        end
    end
    hook.Add("Initialize", "Binder_InitDB", InitializeBinderDB)

    local function HasBinderAccess(ply)
        if not IsValid(ply) then return false end
        if AllowedRanks[ply:GetUserGroup()] then return true end
        
        local sid = ply:SteamID()
        local result = sql.Query("SELECT steamid FROM binder_access WHERE steamid = " .. sql.SQLStr(sid))
        
        if result and result[1] and result[1].steamid == sid then
            return true
        end
        
        return false
    end

    -- Команда !биндвыдача для Супер Админов
    hook.Add("PlayerSay", "Binder_GrantCommand", function(ply, text)
        local lowerText = string.lower(text)
        
        if lowerText == "!биндвыдача" then
            if not ply:IsSuperAdmin() then
                ply:ChatPrint("[Биндер] Только Супер Админ может выдавать доступ.")
                return ""
            end
            
            local tr = ply:GetEyeTrace()
            local target = tr.Entity
            
            if IsValid(target) and target:IsPlayer() then
                local targetSID = target:SteamID()
                
                local check = sql.Query("SELECT steamid FROM binder_access WHERE steamid = " .. sql.SQLStr(targetSID))
                if check and check[1] then
                    ply:ChatPrint("[Биндер] У игрока " .. target:Nick() .. " уже есть доступ.")
                    return ""
                end
                
                local insert = sql.Query("INSERT INTO binder_access (steamid) VALUES (" .. sql.SQLStr(targetSID) .. ")")
                if insert == false then
                    ply:ChatPrint("[Биндер] Ошибка базы данных.")
                else
                    ply:ChatPrint("[Биндер] Доступ выдан игроку: " .. target:Nick())
                    target:ChatPrint("[Биндер] Вам выдан доступ к персональному биндеру!")
                end
            else
                ply:ChatPrint("[Биндер] Вы должны смотреть на игрока.")
            end
            
            return ""
        end
    end)

    net.Receive("Binder_RequestOpen", function(len, ply)
        if not IsValid(ply) then return end
        if HasBinderAccess(ply) then
            net.Start("Binder_AllowOpen")
            net.Send(ply)
        else
            ply:ChatPrint("[Биндер] У вас нет доступа. Попросите администратора.")
        end
    end)

else
    -- ==========================================
    -- КЛИЕНТСКАЯ ЧАСТЬ (UI, Данные, Анти-спам)
    -- ==========================================
    
    surface.CreateFont("Binder.Title", { font = "Roboto", size = 22, weight = 700, extended = true })
    surface.CreateFont("Binder.RowTitle", { font = "Roboto", size = 18, weight = 600, extended = true })
    surface.CreateFont("Binder.RowCmd", { font = "Roboto", size = 14, weight = 400, extended = true })
    surface.CreateFont("Binder.Input", { font = "Roboto", size = 16, weight = 500, extended = true })
    
    local Theme = {
        bg = Color(25, 25, 29, 250),
        topbar = Color(18, 18, 22, 255),
        row = Color(35, 35, 40, 255),
        rowHover = Color(45, 45, 52, 255),
        rowSelected = Color(41, 128, 185, 255),
        input = Color(20, 20, 24, 255),
        btnGreen = Color(46, 204, 113),
        btnGreenH = Color(39, 174, 96),
        btnRed = Color(231, 76, 60),
        btnRedH = Color(192, 57, 43),
        btnBlue = Color(52, 152, 219),
        btnBlueH = Color(41, 128, 185)
    }

    local SAVE_FILE = "personal_binder_data.txt"
    local BindData = { open_cmd = "!бинд", list = {} }
    local nextCommandTime = 0
    local selectedIndex = nil

    local function SaveBindData() file.Write(SAVE_FILE, util.TableToJSON(BindData, true)) end
    local function LoadBindData()
        if file.Exists(SAVE_FILE, "DATA") then
            local raw = file.Read(SAVE_FILE, "DATA")
            local parsed = util.JSONToTable(raw)
            if parsed then
                BindData.open_cmd = parsed.open_cmd or "!бинд"
                BindData.list = parsed.list or {}
            end
        end
    end
    LoadBindData()

    local function CreateModernButton(parent, text, defaultColor, hoverColor)
        local btn = vgui.Create("DButton", parent)
        btn:SetText(text)
        btn:SetFont("Binder.RowTitle")
        btn:SetTextColor(color_white)
        btn.CurrentColor = table.Copy(defaultColor)
        btn.Paint = function(self, w, h)
            local target = self:IsHovered() and hoverColor or defaultColor
            self.CurrentColor.r = Lerp(FrameTime() * 12, self.CurrentColor.r, target.r)
            self.CurrentColor.g = Lerp(FrameTime() * 12, self.CurrentColor.g, target.g)
            self.CurrentColor.b = Lerp(FrameTime() * 12, self.CurrentColor.b, target.b)
            draw.RoundedBox(6, 0, 0, w, h, self.CurrentColor)
        end
        return btn
    end

    local function CreateModernEntry(parent, placeholder)
        local entry = vgui.Create("DTextEntry", parent)
        entry:SetFont("Binder.Input")
        entry:SetTextColor(color_white)
        entry:SetCursorColor(color_white)
        entry.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Theme.row)
            draw.RoundedBox(6, 1, 1, w-2, h-2, Theme.input)
            self:DrawTextEntryText(color_white, Theme.btnBlue, color_white)
            if self:GetText() == "" and not self:IsEditing() then
                draw.SimpleText(placeholder, "Binder.Input", 8, h/2, Color(120, 120, 120), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        return entry
    end

    local function OpenBinderMenu()
        if IsValid(BinderFrame) then BinderFrame:Remove() end
        selectedIndex = nil
        
        BinderFrame = vgui.Create("DFrame")
        BinderFrame:SetSize(500, 650)
        BinderFrame:Center()
        BinderFrame:MakePopup()
        BinderFrame:SetTitle("")
        BinderFrame:ShowCloseButton(false)
        
        BinderFrame.Paint = function(self, w, h)
            draw.RoundedBox(12, 0, 0, w, h, Theme.bg)
            draw.RoundedBoxEx(12, 0, 0, w, 40, Theme.topbar, true, true, false, false)
            draw.SimpleText("ПЕРСОНАЛЬНЫЙ БИНДЕР", "Binder.Title", 15, 20, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        local closeBtn = vgui.Create("DButton", BinderFrame)
        closeBtn:SetSize(40, 40)
        closeBtn:SetPos(BinderFrame:GetWide() - 40, 0)
        closeBtn:SetText("✕")
        closeBtn:SetFont("Binder.Title")
        closeBtn.Paint = function(self, w, h)
            if self:IsHovered() then
                draw.RoundedBoxEx(12, 0, 0, w, h, Theme.btnRed, false, true, false, false)
                self:SetTextColor(color_white)
            else
                self:SetTextColor(Color(150, 150, 150))
            end
        end
        closeBtn.DoClick = function() BinderFrame:Close() end

        local scroll = vgui.Create("DScrollPanel", BinderFrame)
        scroll:Dock(FILL)
        scroll:DockMargin(15, 55, 15, 15)
        
        local function RefreshList()
            scroll:Clear()
            for k, v in ipairs(BindData.list) do
                local row = scroll:Add("DButton")
                row:Dock(TOP)
                row:DockMargin(0, 0, 10, 8)
                row:SetTall(55)
                row:SetText("")
                row.CurrentColor = table.Copy(Theme.row)
                
                row.Paint = function(self, w, h)
                    local isSelected = (selectedIndex == k)
                    local targetColor = isSelected and Theme.rowSelected or (self:IsHovered() and Theme.rowHover or Theme.row)
                    self.CurrentColor.r = Lerp(FrameTime() * 10, self.CurrentColor.r, targetColor.r)
                    self.CurrentColor.g = Lerp(FrameTime() * 10, self.CurrentColor.g, targetColor.g)
                    self.CurrentColor.b = Lerp(FrameTime() * 10, self.CurrentColor.b, targetColor.b)
                    draw.RoundedBox(8, 0, 0, w, h, self.CurrentColor)
                    draw.SimpleText(v.desc, "Binder.RowTitle", 15, h/2 - 8, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(v.cmd, "Binder.RowCmd", 15, h/2 + 12, Color(200, 200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    
                    if self:IsHovered() and not isSelected then
                        draw.SimpleText("Двойной клик для выполнения", "Binder.RowCmd", w - 15, h/2, Color(255, 255, 255, 100), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end
                
                row.DoClick = function()
                    selectedIndex = k
                end
                
                row.DoDoubleClick = function()
                    if CurTime() < nextCommandTime then
                        chat.AddText(Theme.btnRed, "[Биндер] ", color_white, "Не спамьте командами! (Задержка 1 сек)")
                        return
                    end
                    nextCommandTime = CurTime() + 1
                    RunConsoleCommand("say", v.cmd)
                    BinderFrame:Close()
                end
            end
        end
        RefreshList()

        local controlPanel = vgui.Create("DPanel", BinderFrame)
        controlPanel:Dock(BOTTOM)
        controlPanel:SetTall(200)
        controlPanel:DockMargin(15, 0, 15, 15)
        controlPanel.Paint = function() end

        local addLayout = vgui.Create("DPanel", controlPanel)
        addLayout:Dock(TOP)
        addLayout:SetTall(35)
        addLayout.Paint = function() end

        local descEntry = CreateModernEntry(addLayout, "Описание")
        descEntry:Dock(LEFT)
        descEntry:SetWide(230)

        local cmdEntry = CreateModernEntry(addLayout, "Команда")
        cmdEntry:Dock(RIGHT)
        cmdEntry:SetWide(230)

        local btnLayout = vgui.Create("DPanel", controlPanel)
        btnLayout:Dock(TOP)
        btnLayout:DockMargin(0, 10, 0, 0)
        btnLayout:SetTall(35)
        btnLayout.Paint = function() end

        local btnAdd = CreateModernButton(btnLayout, "Добавить бинд", Theme.btnGreen, Theme.btnGreenH)
        btnAdd:Dock(LEFT)
        btnAdd:SetWide(230)
        btnAdd.DoClick = function()
            local desc, cmd = string.Trim(descEntry:GetText()), string.Trim(cmdEntry:GetText())
            if desc == "" or cmd == "" then return end
            table.insert(BindData.list, {desc = desc, cmd = cmd})
            SaveBindData()
            RefreshList()
            descEntry:SetText(""); cmdEntry:SetText("")
        end

        local btnRemove = CreateModernButton(btnLayout, "Удалить выбранный", Theme.btnRed, Theme.btnRedH)
        btnRemove:Dock(RIGHT)
        btnRemove:SetWide(230)
        btnRemove.DoClick = function()
            if selectedIndex and BindData.list[selectedIndex] then
                table.remove(BindData.list, selectedIndex)
                selectedIndex = nil
                SaveBindData(); RefreshList()
            end
        end

        local divider = vgui.Create("DPanel", controlPanel)
        divider:Dock(TOP)
        divider:DockMargin(0, 15, 0, 15)
        divider:SetTall(2)
        divider.Paint = function(self, w, h) draw.RoundedBox(0, 0, 0, w, h, Theme.row) end

        local settingsLayout = vgui.Create("DPanel", controlPanel)
        settingsLayout:Dock(TOP)
        settingsLayout:SetTall(35)
        settingsLayout.Paint = function() end

        local openCmdEntry = CreateModernEntry(settingsLayout, "Команда меню")
        openCmdEntry:Dock(LEFT)
        openCmdEntry:SetWide(230)
        openCmdEntry:SetText(BindData.open_cmd)

        local btnSaveCmd = CreateModernButton(settingsLayout, "Сохранить команду", Theme.btnBlue, Theme.btnBlueH)
        btnSaveCmd:Dock(RIGHT)
        btnSaveCmd:SetWide(230)
        btnSaveCmd.DoClick = function()
            local newCmd = string.Trim(openCmdEntry:GetText())
            if newCmd == "" then return end
            BindData.open_cmd = newCmd
            SaveBindData()
            chat.AddText(Theme.btnGreen, "[Биндер] ", color_white, "Команда открытия: " .. newCmd)
        end
    end

    hook.Add("OnPlayerChat", "Binder_InterceptCustomCommand", function(ply, text)
        if ply == LocalPlayer() then
            if string.lower(text) == string.lower(BindData.open_cmd) then
                net.Start("Binder_RequestOpen")
                net.SendToServer()
                return true
            end
        end
    end)
    
    net.Receive("Binder_AllowOpen", function() OpenBinderMenu() end)
end
