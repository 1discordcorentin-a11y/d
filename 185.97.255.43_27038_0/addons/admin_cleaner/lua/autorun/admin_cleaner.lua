-- oink.industries
-- lua source: addons/admin_cleaner/lua/autorun/admin_cleaner.lua
-- Код выполняется и на сервере, и на клиенте
local function HasAccess(ply)
    local group = ply:GetUserGroup()
    return ply:IsAdmin() or group == "superadmin" or group == "admin"
end

if SERVER then
    util.AddNetworkString("AdminClearProps_Execute")

    net.Receive("AdminClearProps_Execute", function(len, ply)
        if not IsValid(ply) or not HasAccess(ply) then return end

        local target = net.ReadEntity()
        local reason = net.ReadString()

        if not IsValid(target) or not target:IsPlayer() then return end

        local count = 0
        
        -- Гарантированный перебор
        for _, ent in pairs(ents.GetAll()) do
            if not IsValid(ent) or ent:IsPlayer() then continue end

            -- АГРЕССИВНЫЙ ПОИСК ВЛАДЕЛЬЦА
            local owner = nil
            
            -- 1. Стандарт CPPI (FPP, SAM, etc.)
            if ent.CPPIGetOwner then 
                owner = ent:CPPIGetOwner() 
            -- 2. Стандарт FPP/старые системы (SetNWEntity)
            elseif ent:GetNWEntity("Owner") and IsValid(ent:GetNWEntity("Owner")) then
                owner = ent:GetNWEntity("Owner")
            -- 3. Стандартный GMod GetOwner
            elseif IsValid(ent:GetOwner()) then
                owner = ent:GetOwner()
            end

            if owner == target then
                ent:Remove()
                count = count + 1
            end
        end

        if reason and reason ~= "" then
            PrintMessage(HUD_PRINTTALK, "[Admin] " .. ply:Nick() .. " удалил " .. count .. " объектов игрока " .. target:Nick() .. ". Причина: " .. reason)
        else
            PrintMessage(HUD_PRINTTALK, "[Admin] " .. ply:Nick() .. " удалил " .. count .. " объектов игрока " .. target:Nick())
        end
    end)
end

if CLIENT then
    local function OpenPropCleanerMenu()
        if not HasAccess(LocalPlayer()) then return end

        local frame = vgui.Create("DFrame")
        frame:SetTitle("Ультимативная очистка")
        frame:SetSize(300, 400)
        frame:Center()
        frame:MakePopup()

        local list = vgui.Create("DListView", frame)
        list:Dock(FILL)
        list:AddColumn("Игрок")
        
        for _, ply in ipairs(player.GetAll()) do
            local line = list:AddLine(ply:Nick())
            line.PlayerObj = ply
        end

        local reasonEntry = vgui.Create("DTextEntry", frame)
        reasonEntry:Dock(BOTTOM)
        reasonEntry:DockMargin(0, 5, 0, 5)
        reasonEntry:SetPlaceholderText("Причина (необязательно)")

        local btn = vgui.Create("DButton", frame)
        btn:Dock(BOTTOM)
        btn:SetText("УДАЛИТЬ ВСЁ У ИГРОКА")
        btn:SetTextColor(Color(255, 255, 255))
        
        -- ИСПРАВЛЕНИЕ ОШИБКИ: Используем Paint для цвета кнопки
        btn.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(200, 50, 50))
        end
        
        btn.DoClick = function()
            local selected = list:GetSelectedLine()
            if not selected then return end
            
            local target = list:GetLine(selected).PlayerObj
            if IsValid(target) then
                net.Start("AdminClearProps_Execute")
                    net.WriteEntity(target)
                    net.WriteString(reasonEntry:GetValue())
                net.SendToServer()
                frame:Close()
            end
        end
    end

    hook.Add("OnPlayerChat", "AdminCleaner_OpenCommand", function(ply, text)
        if ply ~= LocalPlayer() then return end
        if string.lower(text) == "!оп" and HasAccess(ply) then
            OpenPropCleanerMenu()
            return true 
        end
    end)
end
