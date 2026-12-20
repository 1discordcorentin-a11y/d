-- oink.industries
-- lua source: lua/ulx/modules/sh/sh_ulx_skin_admin.lua
--[[
    Система: ULX Ironclad Skin Changer Pro (Fixed & Optimized)
    Установка: garrysmod/lua/autorun/sh_ulx_skin_admin.lua
]]

local COMMAND_NAME = "skin"
local ACCESS_LEVEL = ULib.ACCESS_ADMIN
local DEFAULT_MODEL = "models/player/kleiner.mdl"

local ForcedSkins = ForcedSkins or {}

---------------------------------------------------------
-- SERVER SIDE
---------------------------------------------------------
if SERVER then
    util.AddNetworkString("ulx_skin_open_menu")
    util.AddNetworkString("ulx_skin_apply_server")
    util.AddNetworkString("ulx_skin_ban_server")
    util.AddNetworkString("ulx_skin_req_bans")
    util.AddNetworkString("ulx_skin_send_bans")
    util.AddNetworkString("ulx_skin_unban_server")

    local BANNED_SKINS_FILE = "ulx_banned_skins.txt"
    local BannedSkins = {}

    if file.Exists(BANNED_SKINS_FILE, "DATA") then
        local rawData = file.Read(BANNED_SKINS_FILE, "DATA")
        if rawData and rawData ~= "" then
            BannedSkins = util.JSONToTable(rawData) or {}
        end
    end

    local function SaveBannedSkins()
        file.Write(BANNED_SKINS_FILE, util.TableToJSON(BannedSkins, true))
    end

    function ulx.skin(calling_ply)
        net.Start("ulx_skin_open_menu")
        net.Send(calling_ply)
    end

    local skin_cmd = ulx.command("Custom", "ulx " .. COMMAND_NAME, ulx.skin, "!" .. COMMAND_NAME)
    skin_cmd:defaultAccess(ACCESS_LEVEL)
    skin_cmd:help("Открыть расширенное меню смены скинов.")

    -- Перехват метафункции смены модели без задержек и таймеров
    local entMeta = FindMetaTable("Entity")
    if not entMeta.ULX_OldSetModel then
        entMeta.ULX_OldSetModel = entMeta.SetModel
    end

    function entMeta:SetModel(modelName)
        if IsValid(self) and self:IsPlayer() and type(modelName) == "string" then
            local sid = self:SteamID64()
            local lowerModel = string.lower(modelName)

            if sid and ForcedSkins[sid] then
                modelName = ForcedSkins[sid]
            elseif BannedSkins[lowerModel] then
                modelName = DEFAULT_MODEL
                if not self.ulx_skin_warn or CurTime() > self.ulx_skin_warn then
                    self:ChatPrint("Этот скин заблокирован администрацией! Применена стандартная модель.")
                    self.ulx_skin_warn = CurTime() + 3
                end
            end
        end

        self:ULX_OldSetModel(modelName)
    end

    -- Установка / Сброс
    net.Receive("ulx_skin_apply_server", function(len, ply)
        if not IsValid(ply) or not ULib.ucl.query(ply, "ulx " .. COMMAND_NAME) then return end

        local target = net.ReadEntity()
        local modelPath = string.lower(string.Trim(net.ReadString() or ""))
        local shouldReset = net.ReadBool()

        if not IsValid(target) or not target:IsPlayer() then return end

        if shouldReset then
            local sid = target:SteamID64()
            if sid then ForcedSkins[sid] = nil end
            
            hook.Run("PlayerSetModel", target)
            target:SetupHands() 
            ulx.fancyLogAdmin(ply, "#A сбросил модель игроку #T до стандартной", target)
            return
        end

        if modelPath ~= "" then
            if BannedSkins[modelPath] then
                ULib.tsayError(ply, "ОШИБКА: Эта модель находится в списке запрещенных!")
                return
            end

            if util.IsValidModel(modelPath) then
                local sid = target:SteamID64()
                if sid then ForcedSkins[sid] = modelPath end
                
                target:SetModel(modelPath)
                target:SetupHands()
                ulx.fancyLogAdmin(ply, "#A навсегда установил модель #s игроку #T", modelPath, target)
            else
                ULib.tsayError(ply, "ОШИБКА: Модель '" .. modelPath .. "' не найдена на сервере!")
            end
        end
    end)

    -- Бан скина
    net.Receive("ulx_skin_ban_server", function(len, ply)
        if not IsValid(ply) or not ULib.ucl.query(ply, "ulx " .. COMMAND_NAME) then return end

        local target = net.ReadEntity()
        if not IsValid(target) or not target:IsPlayer() then return end

        local badModel = string.lower(target:GetModel() or "")
        if badModel == "" or badModel == string.lower(DEFAULT_MODEL) then
            ULib.tsayError(ply, "ОШИБКА: Нельзя запретить стандартную модель сервера!")
            return
        end

        BannedSkins[badModel] = {
            nick = target:Nick(),
            steamid = target:SteamID(),
            admin = ply:Nick()
        }
        SaveBannedSkins()

        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and string.lower(p:GetModel() or "") == badModel then
                local sid = p:SteamID64()
                if sid then ForcedSkins[sid] = nil end
                p:SetModel(DEFAULT_MODEL)
                p:SetupHands()
            end
        end

        ulx.fancyLogAdmin(ply, "#A внес скин #s в черный список (снят с игрока #T)", badModel, target)
    end)

    -- Запрос списка банов
    net.Receive("ulx_skin_req_bans", function(len, ply)
        if not IsValid(ply) or not ULib.ucl.query(ply, "ulx " .. COMMAND_NAME) then return end
        net.Start("ulx_skin_send_bans")
        net.WriteTable(BannedSkins)
        net.Send(ply)
    end)

    -- Разблокировка скина
    net.Receive("ulx_skin_unban_server", function(len, ply)
        if not IsValid(ply) or not ULib.ucl.query(ply, "ulx " .. COMMAND_NAME) then return end
        local modelToUnban = string.lower(net.ReadString() or "")
        
        if BannedSkins[modelToUnban] ~= nil then
            BannedSkins[modelToUnban] = nil
            SaveBannedSkins()
            ulx.fancyLogAdmin(ply, "#A разблокировал скин #s", modelToUnban)
        end
    end)
end

---------------------------------------------------------
-- CLIENT SIDE
---------------------------------------------------------
if CLIENT then
    local function OpenBansMenu()
        local banFrame = vgui.Create("DFrame")
        banFrame:SetSize(600, 400)
        banFrame:SetTitle("Черный список скинов")
        banFrame:MakePopup()
        banFrame:Center()
        banFrame.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(45, 45, 45, 250))
            draw.RoundedBoxEx(4, 0, 0, w, 28, Color(20, 20, 20, 255), true, true, false, false)
        end

        local banList = vgui.Create("DListView", banFrame)
        banList:Dock(FILL)
        banList:DockMargin(5, 5, 5, 5)
        banList:AddColumn("Модель скина"):SetFixedWidth(250)
        banList:AddColumn("Последний носитель")
        banList:AddColumn("SteamID")

        banList.OnRowRightClick = function(sm, lineID, line)
            local modelPath = line:GetValue(1)
            local menu = DermaMenu()
            menu:AddOption("Скопировать модель", function() SetClipboardText(modelPath) end):SetIcon("icon16/page_copy.png")
            menu:AddOption("Разблокировать скин", function()
                Derma_Query("Точно разблокировать " .. modelPath .. "?", "Подтверждение", 
                "Да", function()
                    net.Start("ulx_skin_unban_server")
                    net.WriteString(modelPath)
                    net.SendToServer()
                    banFrame:Close()
                end, "Нет", function() end)
            end):SetIcon("icon16/lock_open.png")
            menu:Open()
        end

        net.Start("ulx_skin_req_bans")
        net.SendToServer()

        net.Receive("ulx_skin_send_bans", function()
            if not IsValid(banFrame) then return end
            local data = net.ReadTable()
            banList:Clear()
            for model, info in pairs(data) do
                local nick = istable(info) and info.nick or "Старая запись"
                local steamid = istable(info) and info.steamid or "N/A"
                banList:AddLine(model, nick, steamid)
            end
        end)
    end

    net.Receive("ulx_skin_open_menu", function()
        local frame = vgui.Create("DFrame")
        frame:SetSize(500, 580)
        frame:SetTitle("Skin Manager Pro [ULX]")
        frame:MakePopup()
        frame:Center()
        frame.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(35, 35, 35, 250))
            draw.RoundedBoxEx(4, 0, 0, w, 28, Color(20, 20, 20, 255), true, true, false, false)
        end

        local search = vgui.Create("DTextEntry", frame)
        search:Dock(TOP)
        search:SetPlaceholderText("Поиск игрока по нику...")
        search:DockMargin(5, 5, 5, 5)

        local pList = vgui.Create("DListView", frame)
        pList:Dock(FILL)
        pList:DockMargin(5, 0, 5, 5)
        pList:SetMultiSelect(false)
        pList:AddColumn("Никнейм")
        pList:AddColumn("Ранг"):SetFixedWidth(100)

        local function RefreshList(filter)
            pList:Clear()
            for _, v in ipairs(player.GetAll()) do
                if IsValid(v) then
                    if filter and filter ~= "" and not string.find(string.lower(v:Nick()), string.lower(filter)) then 
                        continue 
                    end
                    pList:AddLine(v:Nick(), v:GetUserGroup()).playerObj = v
                end
            end
        end
        RefreshList()

        search.OnTextChanged = function(self) RefreshList(self:GetValue()) end

        local bottom = vgui.Create("DPanel", frame)
        bottom:Dock(BOTTOM)
        bottom:SetHeight(170)
        bottom.Paint = nil

        local labelPath = vgui.Create("DLabel", bottom)
        labelPath:SetText("Путь к модели (напр. models/player/group01/male_07.mdl):")
        labelPath:Dock(TOP)
        labelPath:DockMargin(10, 5, 10, 0)
        labelPath:SetTextColor(Color(200, 200, 200))

        local txtEntry = vgui.Create("DTextEntry", bottom)
        txtEntry:Dock(TOP)
        txtEntry:SetHeight(30)
        txtEntry:DockMargin(10, 5, 10, 5)
        txtEntry:SetPlaceholderText("Вставьте путь к .mdl сюда...")

        local btnLayout1 = vgui.Create("DPanel", bottom)
        btnLayout1:Dock(TOP)
        btnLayout1:SetHeight(40)
        btnLayout1.Paint = nil

        local btnApply = vgui.Create("DButton", btnLayout1)
        btnApply:SetText("УСТАНОВИТЬ")
        btnApply:Dock(LEFT)
        btnApply:SetWide(235)
        btnApply:DockMargin(10, 5, 5, 5)
        btnApply:SetFont("DermaDefaultBold")
        btnApply:SetTextColor(Color(255, 255, 255))
        btnApply.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and Color(46, 204, 113) or Color(39, 174, 96))
        end

        local btnReset = vgui.Create("DButton", btnLayout1)
        btnReset:SetText("СБРОСИТЬ")
        btnReset:Dock(RIGHT)
        btnReset:SetWide(235)
        btnReset:DockMargin(5, 5, 10, 5)
        btnReset:SetTextColor(Color(255, 255, 255))
        btnReset.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and Color(231, 76, 60) or Color(192, 57, 43))
        end

        local btnLayout2 = vgui.Create("DPanel", bottom)
        btnLayout2:Dock(FILL)
        btnLayout2.Paint = nil

        local btnBan = vgui.Create("DButton", btnLayout2)
        btnBan:SetText("ЗАПРЕТИТЬ СКИН")
        btnBan:Dock(LEFT)
        btnBan:SetWide(235)
        btnBan:DockMargin(10, 5, 5, 10)
        btnBan:SetFont("DermaDefaultBold")
        btnBan:SetTextColor(Color(255, 255, 255))
        btnBan.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and Color(155, 89, 182) or Color(142, 68, 173))
        end

        local btnOpenBans = vgui.Create("DButton", btnLayout2)
        btnOpenBans:SetText("БАН-ЛИСТ СКИНОВ")
        btnOpenBans:Dock(RIGHT)
        btnOpenBans:SetWide(235)
        btnOpenBans:DockMargin(5, 5, 10, 10)
        btnOpenBans:SetFont("DermaDefaultBold")
        btnOpenBans:SetTextColor(Color(255, 255, 255))
        btnOpenBans.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and Color(52, 152, 219) or Color(41, 128, 185))
        end

        local function SendData(reset)
            local line = pList:GetLine(pList:GetSelectedLine())
            if not line then 
                notification.AddLegacy("Выберите игрока!", NOTIFY_ERROR, 3) 
                return 
            end
            
            local target = line.playerObj
            if not IsValid(target) then return end

            local path = txtEntry:GetValue()
            if not reset and (path == "" or not string.EndsWith(path, ".mdl")) then
                notification.AddLegacy("Неверный путь к модели!", NOTIFY_ERROR, 3)
                return
            end

            net.Start("ulx_skin_apply_server")
                net.WriteEntity(target)
                net.WriteString(path)
                net.WriteBool(reset)
            net.SendToServer()
        end

        btnApply.DoClick = function() SendData(false) end
        btnReset.DoClick = function() SendData(true) end
        btnOpenBans.DoClick = function() OpenBansMenu() end

        btnBan.DoClick = function()
            local line = pList:GetLine(pList:GetSelectedLine())
            if not line then 
                notification.AddLegacy("Выберите игрока, чей скин нужно запретить!", NOTIFY_ERROR, 3) 
                return 
            end
            
            local target = line.playerObj
            if not IsValid(target) then return end

            Derma_Query(
                "Вы уверены, что хотите навсегда ЗАПРЕТИТЬ текущий скин игрока " .. target:Nick() .. "?",
                "Подтверждение бана скина",
                "Да, запретить", function()
                    net.Start("ulx_skin_ban_server")
                        net.WriteEntity(target)
                    net.SendToServer()
                end,
                "Отмена", function() end
            )
        end
    end)
end
