-- oink.industries
-- lua source: lua/entities/custom_spawn_mine.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Точка спавна групп (Мина)"
ENT.Author = "Dedjo"
ENT.Category = "Custom Spawners"
ENT.Spawnable = true
ENT.AdminOnly = true

-- Настройки сети
if SERVER then
    util.AddNetworkString("CustomSpawn_OpenMenu")
    util.AddNetworkString("CustomSpawn_ApplySettings")
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- SHARED: Базовые параметры
-----------------------------------------------------------------------------------------------------------------------------------------
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "AllowedGroups") -- Храним группы в строке через запятую
end

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/props_combine/combine_mine01.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
        
        if self:GetAllowedGroups() == "" then
            self:SetAllowedGroups("superadmin")
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVER: Логика спавна и сохранения
-----------------------------------------------------------------------------------------------------------------------------------------
if SERVER then
    local isCleaningUp = false

    local function GetSavePath()
        return "custom_spawns_" .. game.GetMap() .. ".json"
    end

    -- Сохранение всех мин на карте (если сервер не в процессе выключения или очистки)
    local function SaveCustomSpawns()
        if isCleaningUp then return end 

        local data = {}
        for _, ent in ipairs(ents.FindByClass("custom_spawn_mine")) do
            if IsValid(ent) then
                table.insert(data, {
                    pos = ent:GetPos(),
                    ang = ent:GetAngles(),
                    groups = ent:GetAllowedGroups()
                })
            end
        end
        file.Write(GetSavePath(), util.TableToJSON(data, true))
    end

    -- Функция загрузки
    local function LoadCustomSpawns()
        local rawData = file.Read(GetSavePath(), "DATA")
        if not rawData then return end
        
        local data = util.JSONToTable(rawData)
        if not data then return end
        
        for _, info in pairs(data) do
            local ent = ents.Create("custom_spawn_mine")
            if not IsValid(ent) then continue end
            
            ent:SetPos(info.pos)
            ent:SetAngles(info.ang)
            ent:Spawn()
            ent:SetAllowedGroups(info.groups or "superadmin")
            
            local phys = ent:GetPhysicsObject()
            if IsValid(phys) then phys:EnableMotion(false) end
        end
    end

    -- Хуки для предотвращения перезаписи файла пустым списком во время очистки или рестарта
    hook.Add("PreCleanupMap", "CustomSpawn_PreventSaveOnCleanup", function()
        isCleaningUp = true
    end)

    hook.Add("ShutDown", "CustomSpawn_PreventSaveOnShutdown", function()
        isCleaningUp = true
    end)

    -- Восстановление после очистки
    hook.Add("PostCleanupMap", "CustomSpawn_RespawnAfterCleanup", function()
        isCleaningUp = false
        LoadCustomSpawns()
    end)

    -- Загрузка при старте
    hook.Add("InitPostEntity", "LoadCustomSpawns", LoadCustomSpawns)

    -- АБСОЛЮТНЫЙ ПРИОРИТЕТ СПАВНА
    -- 1. Сначала перехватываем логику выбора точки (если стоит ULib, приоритет -2 отработает самым первым)
    hook.Add("PlayerSelectSpawn", "000_AA_CustomSpawnPriorityLogic", function(ply)
        local userGroup = ply:GetUserGroup()
        local validSpawns = {}

        local allMines = ents.FindByClass("custom_spawn_mine")
        for _, ent in ipairs(allMines) do
            local allowed = string.Explode(",", ent:GetAllowedGroups())
            if table.HasValue(allowed, userGroup) then
                table.insert(validSpawns, ent)
            end
        end

        if #validSpawns > 0 then
            local target = validSpawns[math.random(#validSpawns)]
            if IsValid(target) then
                ply.CustomSpawnPointAssigned = target -- Запоминаем для жесткого форсирования
                return target
            end
        end
    end, -2)

    -- 2. Затем жестко телепортируем игрока туда же (бьет вообще любые другие аддоны)
    hook.Add("PlayerSpawn", "000_AA_ForceCustomSpawnPos", function(ply)
        if IsValid(ply.CustomSpawnPointAssigned) then
            local targetEnt = ply.CustomSpawnPointAssigned
            ply.CustomSpawnPointAssigned = nil
            
            -- Таймер в 0.01 сек нужен, чтобы перебить аддоны, которые тоже меняют позицию в PlayerSpawn
            timer.Simple(0.01, function()
                if IsValid(ply) and ply:Alive() and IsValid(targetEnt) then
                    ply:SetPos(targetEnt:GetPos() + Vector(0, 0, 10))
                    ply:SetEyeAngles(targetEnt:GetAngles())
                end
            end)
        end
    end)

    -- Обработка открытия меню
    function ENT:Use(activator)
        if IsValid(activator) and activator:IsPlayer() and activator:IsSuperAdmin() then
            net.Start("CustomSpawn_OpenMenu")
            net.WriteEntity(self)
            net.WriteString(self:GetAllowedGroups())
            net.Send(activator)
        end
    end

    -- Принятие настроек от клиента
    net.Receive("CustomSpawn_ApplySettings", function(len, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        
        local ent = net.ReadEntity()
        local groupString = net.ReadString()
        
        if IsValid(ent) and ent:GetClass() == "custom_spawn_mine" then
            ent:SetAllowedGroups(groupString)
            ply:ChatPrint("Настройки спавна обновлены и сохранены.")
            SaveCustomSpawns()
        end
    end)

    -- Сохранение при создании или удалении (если это делает игрок, а не консоль при рестарте)
    hook.Add("OnEntityCreated", "SyncSpawnsCreate", function(ent)
        if ent:GetClass() == "custom_spawn_mine" then
            timer.Create("CustomSpawnsSaveTimer", 0.5, 1, SaveCustomSpawns)
        end
    end)

    hook.Add("EntityRemoved", "SyncSpawnsRemove", function(ent)
        if ent:GetClass() == "custom_spawn_mine" then
            timer.Create("CustomSpawnsSaveTimer", 0.5, 1, SaveCustomSpawns)
        end
    end)

    -- ЗАЩИТА: Никто кроме суперадмина не может двигать или удалять спавнер
    hook.Add("PhysgunPickup", "CustomSpawn_ProtectPhysgun", function(ply, ent)
        if ent:GetClass() == "custom_spawn_mine" then
            return ply:IsSuperAdmin()
        end
    end)

    hook.Add("CanTool", "CustomSpawn_ProtectTool", function(ply, tr, tool)
        if IsValid(tr.Entity) and tr.Entity:GetClass() == "custom_spawn_mine" then
            return ply:IsSuperAdmin()
        end
    end)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CLIENT: UI и Визуал (Кастомный Дизайн)
-----------------------------------------------------------------------------------------------------------------------------------------
if CLIENT then
    -- Шрифты для красивого меню
    surface.CreateFont("CustomSpawn_Header", { font = "Montserrat", size = 22, weight = 600, extended = true })
    surface.CreateFont("CustomSpawn_Item", { font = "Montserrat", size = 18, weight = 500, extended = true })
    surface.CreateFont("CustomSpawn_Button", { font = "Montserrat", size = 18, weight = 600, extended = true })

    function ENT:Draw()
        self:DrawModel()
    end

    net.Receive("CustomSpawn_OpenMenu", function()
        local ent = net.ReadEntity()
        local currentGroups = string.Explode(",", net.ReadString())

        if not IsValid(ent) then return end

        local colors = {
            bg = Color(30, 30, 34, 250),
            header = Color(40, 40, 46, 255),
            accent = Color(60, 130, 210),
            item_bg = Color(45, 45, 52, 255),
            text = Color(240, 240, 240),
            btn = Color(46, 204, 113),
            btn_hover = Color(56, 224, 133)
        }

        local frame = vgui.Create("DFrame")
        frame:SetSize(350, 450)
        frame:Center()
        frame:SetTitle("")
        frame:MakePopup()
        frame:ShowCloseButton(false)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, colors.bg)
            draw.RoundedBoxEx(8, 0, 0, w, 40, colors.header, true, true, false, false)
            draw.SimpleText("Выбор групп для спавна", "CustomSpawn_Header", 15, 20, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local closeBtn = vgui.Create("DButton", frame)
        closeBtn:SetSize(30, 30)
        closeBtn:SetPos(frame:GetWide() - 35, 5)
        closeBtn:SetText("✖")
        closeBtn.Paint = function(self, w, h)
            self:SetTextColor(self:IsHovered() and Color(255, 100, 100) or Color(200, 200, 200))
        end
        closeBtn.DoClick = function() frame:Close() end

        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:Dock(FILL)
        scroll:DockMargin(10, 10, 10, 10)

        local sbar = scroll:GetVBar()
        sbar:SetWide(6)
        sbar.Paint = function() end
        sbar.btnUp.Paint = function() end
        sbar.btnDown.Paint = function() end
        sbar.btnGrip.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, Color(100, 100, 100, 100))
        end

        local checkboxes = {}
        local groupList = {}

        if ULib and ULib.ucl and ULib.ucl.groups then
            for groupName, _ in pairs(ULib.ucl.groups) do table.insert(groupList, groupName) end
            table.sort(groupList)
        else
            groupList = {"superadmin", "admin", "user"}
        end

        for _, group in ipairs(groupList) do
            local row = scroll:Add("DButton")
            row:SetText("")
            row:Dock(TOP)
            row:SetTall(40)
            row:DockMargin(0, 0, 5, 5)

            local isChecked = table.HasValue(currentGroups, group)
            checkboxes[group] = { checked = isChecked }

            row.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, colors.item_bg)
                local boxSize = 20
                local boxY = h / 2 - boxSize / 2
                draw.RoundedBox(4, 10, boxY, boxSize, boxSize, Color(25, 25, 30))
                
                if checkboxes[group].checked then
                    draw.RoundedBox(4, 10, boxY, boxSize, boxSize, colors.accent)
                    draw.SimpleText("✔", "DermaDefault", 10 + boxSize/2, h/2, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                draw.SimpleText(group, "CustomSpawn_Item", 40, h/2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if self:IsHovered() then draw.RoundedBox(6, 0, 0, w, h, Color(255, 255, 255, 5)) end
            end

            row.DoClick = function() checkboxes[group].checked = not checkboxes[group].checked end
        end

        local btnApply = vgui.Create("DButton", frame)
        btnApply:Dock(BOTTOM)
        btnApply:SetTall(45)
        btnApply:DockMargin(10, 0, 10, 10)
        btnApply:SetText("СОХРАНИТЬ И ПРИМЕНИТЬ")
        btnApply:SetFont("CustomSpawn_Button")
        btnApply:SetTextColor(Color(255, 255, 255))
        
        btnApply.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and colors.btn_hover or colors.btn)
        end

        btnApply.DoClick = function()
            local result = {}
            for group, data in pairs(checkboxes) do
                if data.checked then table.insert(result, group) end
            end
            local finalString = table.concat(result, ",")
            if finalString == "" then finalString = "superadmin" end

            net.Start("CustomSpawn_ApplySettings")
            net.WriteEntity(ent)
            net.WriteString(finalString)
            net.SendToServer()
            frame:Close()
        end
    end)
end
