-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_20_teleport_menu.lua
-- ============================================================================
-- IRONCLAD NEON TELEPORT MENU (ЗАЩИТА ОТ ПОБЕГА ИЗ БОЯ / ДУЭЛИ + КУЛДАУН)
-- Команды: menuteleport, !tplist, !тплист, !точки, !tpadmin, !spawn <имя>
-- ============================================================================
AddCSLuaFile()

if SERVER then
    util.AddNetworkString("TPMenu_Open")
    util.AddNetworkString("TPMenu_Teleport")
    util.AddNetworkString("TPMenu_Rename")
    util.AddNetworkString("TPMenu_Delete")
    util.AddNetworkString("TPMenu_Create")

    local MAP  = game.GetMap()
    local DIR  = "teleport_menu"
    local FILE = DIR .. "/" .. MAP .. ".json"
    local TeleportPoints = {}

    local function SavePoints()
        if not file.IsDir(DIR, "DATA") then file.CreateDir(DIR) end
        file.Write(FILE, util.TableToJSON(TeleportPoints, true))
    end

    local function LoadPoints()
        if file.Exists(FILE, "DATA") then
            TeleportPoints = util.JSONToTable(file.Read(FILE, "DATA") or "") or {}
        else
            TeleportPoints = {}
        end
    end

    LoadPoints()
    hook.Add("Initialize", "TPMenu_LoadPoints", LoadPoints)

    -- Отслеживаем бой (5 сек после получения урона нельзя сбежать телепортом!)
    hook.Add("EntityTakeDamage", "TPMenu_CombatTag", function(ent, dmg)
        if IsValid(ent) and ent:IsPlayer() and dmg and dmg:GetDamage() > 0 then
            local att = dmg:GetAttacker()
            if IsValid(att) and att ~= ent and (att:IsPlayer() or att:IsNPC()) then
                ent._tpCombatUntil = CurTime() + 5
            end
        end
    end)

    local function OpenTPMenu(ply)
        if not IsValid(ply) then return end
        net.Start("TPMenu_Open")
            net.WriteTable(TeleportPoints)
        net.Send(ply)
    end

    concommand.Add("menuteleport", function(ply)
        if IsValid(ply) then OpenTPMenu(ply) end
    end)

    hook.Add("PlayerSay", "TPMenu_ChatCommands", function(ply, text)
        if not IsValid(ply) then return end
        local lower = string.lower(string.Trim(text or ""))
        if lower == "!tplist" or lower == "!тплист" or lower == "!точки" then
            OpenTPMenu(ply)
            return ""
        end
        if lower == "!tpadmin" or lower == "!тпадмин" then
            if not ply:IsSuperAdmin() then
                ply:ChatPrint("[Телепорт] Нет прав SuperAdmin!")
                return ""
            end
            OpenTPMenu(ply)
            return ""
        end
        if string.StartWith(lower, "!spawn ") then
            if not ply:IsSuperAdmin() then return "" end
            local name = string.sub(string.Trim(string.sub(text, 8)), 1, 48)
            if name == "" then return "" end
            local tr = ply:GetEyeTrace()
            table.insert(TeleportPoints, { name = name, pos = tr.HitPos + Vector(0, 0, 10), ang = ply:EyeAngles() })
            SavePoints()
            ply:ChatPrint("[Телепорт] Точка создана: " .. name)
            return ""
        end
    end)

    net.Receive("TPMenu_Create", function(_, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local name = string.sub(string.Trim(net.ReadString() or ""), 1, 48)
        if name == "" then return end
        local tr = ply:GetEyeTrace()
        table.insert(TeleportPoints, { name = name, pos = tr.HitPos + Vector(0, 0, 10), ang = ply:EyeAngles() })
        SavePoints()
        OpenTPMenu(ply)
    end)

    net.Receive("TPMenu_Teleport", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not ply:Alive() then
            ply:ChatPrint("[Телепорт] Нельзя телепортироваться мёртвым!")
            return
        end
        if not ply:IsSuperAdmin() then
            if ply:GetNWBool("DuelElite_InDuel", false) then
                ply:ChatPrint("[Телепорт] Телепорт запрещён во время дуэли!")
                return
            end
            local now = CurTime()
            if (ply._tpCombatUntil or 0) > now then
                ply:ChatPrint("[Телепорт] Нельзя телепортироваться в бою! Подожди " .. math.ceil(ply._tpCombatUntil - now) .. " сек.")
                return
            end
            if (ply._tpCooldown or 0) > now then
                ply:ChatPrint("[Телепорт] Подожди " .. math.ceil(ply._tpCooldown - now) .. " сек. перед следующим телепортом.")
                return
            end
            ply._tpCooldown = now + 5
        end

        local id = net.ReadUInt(16)
        local point = TeleportPoints[id]
        if not point or not point.pos then return end
        if ply:InVehicle() then ply:ExitVehicle() end
        ply:SetPos(point.pos)
        if point.ang then ply:SetEyeAngles(point.ang) end

        local ef = EffectData()
        ef:SetOrigin(point.pos)
        util.Effect("TeslaHitBoxes", ef, true, true)
    end)

    net.Receive("TPMenu_Rename", function(_, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local id = net.ReadUInt(16)
        local newName = string.sub(string.Trim(net.ReadString() or ""), 1, 48)
        if newName ~= "" and TeleportPoints[id] then
            TeleportPoints[id].name = newName
            SavePoints()
            OpenTPMenu(ply)
        end
    end)

    net.Receive("TPMenu_Delete", function(_, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local id = net.ReadUInt(16)
        if TeleportPoints[id] then
            table.remove(TeleportPoints, id)
            SavePoints()
            OpenTPMenu(ply)
        end
    end)
end

if CLIENT then
    local C_BG   = Color(9, 13, 24, 250)
    local C_HDR  = Color(15, 21, 38, 255)
    local C_CARD = Color(19, 27, 48, 248)
    local C_HOV  = Color(28, 40, 68, 255)
    local C_BDR  = Color(48, 66, 108, 200)
    local C_CYAN = Color(0, 218, 255, 255)
    local C_GRN  = Color(42, 232, 138, 255)
    local C_RED  = Color(255, 72, 92, 255)
    local C_TXT  = Color(242, 246, 255, 255)
    local C_MUT  = Color(155, 176, 210, 255)
    local C_DARK = Color(10, 14, 26, 255)

    net.Receive("TPMenu_Open", function()
        local points = net.ReadTable() or {}
        local isSA = LocalPlayer():IsSuperAdmin()

        if IsValid(TPMenu_Frame) then TPMenu_Frame:Remove() end
        TPMenu_Frame = vgui.Create("DFrame")
        local f = TPMenu_Frame
        f:SetSize(440, 560)
        f:Center()
        f:SetTitle("")
        f:ShowCloseButton(false)
        f:MakePopup()
        f:DockPadding(12, 58, 12, 12)
        f.Paint = function(_, w, h)
            draw.RoundedBox(12, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(12, 0, 0, w, 48, C_HDR, true, true, false, false)
            surface.SetDrawColor(C_CYAN) surface.DrawRect(0, 46, w, 2)
            surface.SetDrawColor(C_BDR) surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText(isSA and "IRONCLAD | ТЕЛЕПОРТЫ (ADMIN)" or "IRONCLAD | ТОЧКИ ТЕЛЕПОРТА", "Trebuchet18", 16, 24, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local cls = vgui.Create("DButton", f)
        cls:SetSize(32, 28) cls:SetPos(f:GetWide() - 42, 10) cls:SetText("X") cls:SetFont("DermaDefaultBold") cls:SetTextColor(C_TXT) cls:SetCursor("hand")
        cls.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_RED or C_CARD) end
        cls.DoClick = function() f:Close() end

        if isSA then
            local addBtn = vgui.Create("DButton", f)
            addBtn:Dock(TOP) addBtn:SetTall(36) addBtn:DockMargin(0, 0, 0, 10) addBtn:SetText("") addBtn:SetCursor("hand")
            addBtn.Paint = function(s, w, h)
                draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_TXT or C_GRN)
                draw.SimpleText("+ СОЗДАТЬ НОВУЮ ТОЧКУ (ПО ПРИЦЕЛУ)", "DermaDefaultBold", w * 0.5, h * 0.5, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            addBtn.DoClick = function()
                Derma_StringRequest("Новая точка", "Название точки телепорта:", "", function(text)
                    if string.Trim(text or "") == "" then return end
                    net.Start("TPMenu_Create") net.WriteString(text) net.SendToServer()
                end)
            end
        end

        local scroll = vgui.Create("DScrollPanel", f)
        scroll:Dock(FILL)

        if #points == 0 then
            local lbl = scroll:Add("DLabel")
            lbl:SetText("Точек телепорта пока нет") lbl:SetFont("Trebuchet18") lbl:SetTextColor(C_MUT)
            lbl:Dock(TOP) lbl:SetTall(40) lbl:SetContentAlignment(5)
            return
        end

        for id, point in ipairs(points) do
            local btn = scroll:Add("DButton")
            btn:SetTall(42) btn:Dock(TOP) btn:DockMargin(0, 0, 4, 6) btn:SetText("") btn:SetCursor("hand")
            btn.Paint = function(s, w, h)
                draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_HOV or C_CARD)
                surface.SetDrawColor(s:IsHovered() and C_CYAN or C_BDR)
                surface.DrawRect(0, 0, 3, h)
                draw.SimpleText(tostring(point.name or "Точка"), "Trebuchet18", 14, h * 0.5, s:IsHovered() and C_CYAN or C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(isSA and "ЛКМ: ТП | ПКМ: Ред." or "ТЕЛЕПОРТ ->", "DermaDefaultBold", w - 12, h * 0.5, C_MUT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            btn.DoClick = function()
                surface.PlaySound("UI/buttonclick.wav")
                net.Start("TPMenu_Teleport") net.WriteUInt(id, 16) net.SendToServer()
                f:Close()
            end
            if isSA then
                btn.DoRightClick = function()
                    local m = DermaMenu()
                    m:AddOption("Переименовать", function()
                        Derma_StringRequest("Переименовать", "Новое название:", point.name, function(t)
                            if string.Trim(t or "") == "" then return end
                            net.Start("TPMenu_Rename") net.WriteUInt(id, 16) net.WriteString(t) net.SendToServer()
                        end)
                    end):SetIcon("icon16/pencil.png")
                    m:AddOption("Удалить точку", function()
                        net.Start("TPMenu_Delete") net.WriteUInt(id, 16) net.SendToServer()
                    end):SetIcon("icon16/delete.png")
                    m:Open()
                end
            end
        end
    end)
end

