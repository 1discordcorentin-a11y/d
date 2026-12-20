-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_24_build_control.lua
-- ============================================================================
-- IRONCLAD NEON УПРАВЛЕНИЕ BUILD-РЕЖИМОМ (!билд - SUPERADMIN / GA)
-- ============================================================================
AddCSLuaFile()

local admin_ranks = { ["superadmin"] = true, ["ga"] = true }
local function HasMenuAccess(ply)
    return IsValid(ply) and (admin_ranks[string.lower(ply:GetUserGroup() or "")] or ply:IsSuperAdmin())
end

if SERVER then
    util.AddNetworkString("BuildMode_OpenMenu")
    util.AddNetworkString("BuildMode_Action")

    if GetGlobalBool("GlobalBuildDisabled", nil) == nil then
        SetGlobalBool("GlobalBuildDisabled", false)
    end

    local cmds_menu = { ["!билд"] = true }
    local cmds_all  = { ["!build"] = true, ["!билд"] = true }

    hook.Add("PlayerSay", "GlobalBuild_MenuControl", function(ply, text)
        if not IsValid(ply) then return end
        local lower_text = string.lower(string.Trim(text or ""))
        if cmds_menu[lower_text] and HasMenuAccess(ply) then
            net.Start("BuildMode_OpenMenu") net.Send(ply)
            return ""
        end
        if cmds_all[lower_text] then
            if GetGlobalBool("GlobalBuildDisabled", false) then
                ply:ChatPrint("[Билд] Билд-режим отключён на сервере! Все в PvP.")
                return ""
            end
            if ply:GetNWBool("BuildLocallyLocked", false) then
                ply:ChatPrint("[Билд] Администратор запретил вам Билд-режим!")
                return ""
            end
        end
    end)

    local function ForcePvP(p, msg)
        if not IsValid(p) or not p.BuildMode then return end
        p.BuildMode = false
        p:SetNWBool("build_pvp", false)
        p:GodDisable()
        if p:GetMoveType() == MOVETYPE_NOCLIP then p:SetMoveType(MOVETYPE_WALK) end
        p:Spawn()
        if msg then p:ChatPrint(msg) end
    end

    net.Receive("BuildMode_Action", function(_, ply)
        if not HasMenuAccess(ply) then return end
        local action = net.ReadUInt(3)

        if action == 1 then
            SetGlobalBool("GlobalBuildDisabled", false)
            PrintMessage(HUD_PRINTTALK, "[Билд] Администратор " .. ply:Nick() .. " разрешил Билд-режим (!build).")
        elseif action == 2 then
            SetGlobalBool("GlobalBuildDisabled", true)
            PrintMessage(HUD_PRINTTALK, "[Билд] Администратор " .. ply:Nick() .. " отключил Билд-режим! Все переведены в PvP.")
            for _, p in ipairs(player.GetAll()) do ForcePvP(p, "[Билд] Билд выключен! Возврат в PvP.") end
        elseif action == 3 then
            local target = net.ReadEntity()
            if IsValid(target) and target:IsPlayer() then
                if GetGlobalBool("GlobalBuildDisabled", false) then
                    ply:ChatPrint("[Билд] Сначала разрешите Билд глобально!")
                    return
                end
                target:SetNWBool("BuildLocallyLocked", false)
                timer.Remove("BuildLockTimer_" .. target:SteamID64())
                if not target.BuildMode then
                    target.BuildMode = true
                    target:SetNWBool("build_pvp", true)
                    target:GodEnable()
                    target:SetMoveType(MOVETYPE_NOCLIP)
                    ply:ChatPrint("[Билд] Включён билд игроку " .. target:Nick())
                    target:ChatPrint("[Билд] Администратор включил вам Билд-режим!")
                end
            end
        elseif action == 4 then
            local target = net.ReadEntity()
            local mins = math.Clamp(net.ReadUInt(16) or 0, 0, 1440)
            if IsValid(target) and target:IsPlayer() then
                target:SetNWBool("BuildLocallyLocked", true)
                ForcePvP(target, nil)
                if mins > 0 then
                    ply:ChatPrint("[Билд] Выключен билд игроку " .. target:Nick() .. " на " .. mins .. " мин.")
                    target:ChatPrint("[Билд] Администратор запретил вам Билд-режим на " .. mins .. " мин.")
                    timer.Create("BuildLockTimer_" .. target:SteamID64(), mins * 60, 1, function()
                        if IsValid(target) then
                            target:SetNWBool("BuildLocallyLocked", false)
                            target:ChatPrint("[Билд] Блокировка Билд-режима снята.")
                        end
                    end)
                else
                    ply:ChatPrint("[Билд] Выключен билд игроку " .. target:Nick() .. " до перезахода.")
                    target:ChatPrint("[Билд] Администратор запретил вам Билд-режим до перезахода.")
                end
            end
        end
    end)

    timer.Create("GlobalBuild_SafeEnforcer", 1, 0, function()
        local global_off = GetGlobalBool("GlobalBuildDisabled", false)
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p.BuildMode and (global_off or p:GetNWBool("BuildLocallyLocked", false)) then
                ForcePvP(p, "[Билд] Доступ в билд закрыт! Возврат в PvP.")
            end
        end
    end)
end

if CLIENT then
    local C_BG   = Color(9, 13, 24, 252)
    local C_HDR  = Color(15, 21, 38, 255)
    local C_CARD = Color(19, 27, 48, 248)
    local C_HOV  = Color(28, 40, 68, 255)
    local C_INP  = Color(11, 16, 28, 255)
    local C_BDR  = Color(48, 66, 108, 200)
    local C_CYAN = Color(0, 218, 255, 255)
    local C_GRN  = Color(42, 232, 138, 255)
    local C_RED  = Color(255, 72, 92, 255)
    local C_TXT  = Color(242, 246, 255, 255)
    local C_MUT  = Color(155, 176, 210, 255)
    local C_DARK = Color(10, 14, 26, 255)

    local function MakeBtn(parent, txt, col, fn)
        local b = vgui.Create("DButton", parent) b:SetText("") b:SetCursor("hand")
        b.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_TXT or col)
            draw.SimpleText(txt, "DermaDefaultBold", w * 0.5, h * 0.5, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() surface.PlaySound("UI/buttonclick.wav") if fn then fn() end end
        return b
    end

    net.Receive("BuildMode_OpenMenu", function()
        local f = vgui.Create("DFrame")
        timer.Simple(0.02, function() if IsValid(f) and _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(f) end end)
        f:SetSize(640, 520) f:Center() f:MakePopup() f:SetTitle("") f:ShowCloseButton(false)
        f:DockPadding(12, 56, 12, 12)
        f.Paint = function(_, w, h)
            local off = GetGlobalBool("GlobalBuildDisabled", false)
            draw.RoundedBox(12, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(12, 0, 0, w, 46, C_HDR, true, true, false, false)
            surface.SetDrawColor(off and C_RED or C_GRN) surface.DrawRect(0, 44, w, 2)
            surface.SetDrawColor(C_BDR) surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("IRONCLAD | УПРАВЛЕНИЕ BUILD / PvP", "Trebuchet18", 16, 23, off and C_RED or C_GRN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local cls = vgui.Create("DButton", f)
        cls:SetSize(30, 26) cls:SetPos(f:GetWide() - 40, 10) cls:SetText("X") cls:SetFont("DermaDefaultBold") cls:SetTextColor(C_TXT) cls:SetCursor("hand")
        cls.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_RED or C_CARD) end
        cls.DoClick = function() f:Close() end

        -- Глобальные кнопки сверху
        local gRow = vgui.Create("DPanel", f) gRow:Dock(TOP) gRow:SetTall(40) gRow:DockMargin(0, 0, 0, 10) gRow.Paint = function() end
        local bAllow = MakeBtn(gRow, "ГЛОБАЛЬНО РАЗРЕШИТЬ БИЛД", C_GRN, function()
            net.Start("BuildMode_Action") net.WriteUInt(1, 3) net.SendToServer()
        end)
        local bDeny = MakeBtn(gRow, "ГЛОБАЛЬНО ОТКЛЮЧИТЬ (ВСЕ В PvP)", C_RED, function()
            net.Start("BuildMode_Action") net.WriteUInt(2, 3) net.SendToServer()
        end)
        gRow.PerformLayout = function(_, w, h) local bw = math.floor((w - 10) / 2) bAllow:SetPos(0, 0) bAllow:SetSize(bw, h) bDeny:SetPos(bw + 10, 0) bDeny:SetSize(bw, h) end

        local tRow = vgui.Create("DPanel", f) tRow:Dock(TOP) tRow:SetTall(30) tRow:DockMargin(0, 0, 0, 8) tRow.Paint = function() end
        local tl = vgui.Create("DLabel", tRow) tl:Dock(LEFT) tl:SetWide(240) tl:SetFont("DermaDefaultBold") tl:SetTextColor(C_MUT) tl:SetText("Время локальной блокировки (мин, 0 = навсегда):")
        local tIn = vgui.Create("DTextEntry", tRow) tIn:Dock(LEFT) tIn:SetWide(80) tIn:SetNumeric(true) tIn:SetText("10") tIn:SetTextColor(C_TXT)
        tIn.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, C_INP) surface.SetDrawColor(C_BDR) surface.DrawOutlinedRect(0, 0, w, h, 1) s:DrawTextEntryText(C_TXT, C_CYAN, C_CYAN) end

        local sc = vgui.Create("DScrollPanel", f) sc:Dock(FILL)
        local function Rebuild()
            if not IsValid(sc) then return end
            sc:Clear()
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) then
                    local row = sc:Add("DPanel") row:Dock(TOP) row:SetTall(44) row:DockMargin(0, 0, 4, 5)
                    row.Paint = function(_, w, h)
                        if not IsValid(p) then return end
                        local inB = p:GetNWBool("build_pvp", false)
                        local lck = p:GetNWBool("BuildLocallyLocked", false)
                        draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                        surface.SetDrawColor(lck and C_RED or (inB and C_CYAN or C_GRN)) surface.DrawRect(0, 0, 3, h)
                        draw.SimpleText(p:Nick(), "DermaDefaultBold", 12, 14, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText((inB and "В БИЛДЕ" or "PvP") .. "  |  " .. (lck and "ЗАБЛОКИРОВАН" or "Доступ открыт"), "DermaDefault", 12, 30, lck and C_RED or C_MUT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                    local bOff = MakeBtn(row, "В PvP / БЛОК", C_RED, function()
                        if not IsValid(p) then return end
                        net.Start("BuildMode_Action") net.WriteUInt(4, 3) net.WriteEntity(p) net.WriteUInt(tonumber(tIn:GetValue()) or 0, 16) net.SendToServer()
                        timer.Simple(0.25, Rebuild)
                    end)
                    bOff:Dock(RIGHT) bOff:SetWide(110) bOff:DockMargin(4, 6, 6, 6)
                    local bOn = MakeBtn(row, "В БИЛД", C_GRN, function()
                        if not IsValid(p) then return end
                        net.Start("BuildMode_Action") net.WriteUInt(3, 3) net.WriteEntity(p) net.SendToServer()
                        timer.Simple(0.25, Rebuild)
                    end)
                    bOn:Dock(RIGHT) bOn:SetWide(90) bOn:DockMargin(4, 6, 0, 6)
                end
            end
        end
        Rebuild()
    end)
end

