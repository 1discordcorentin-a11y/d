-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/entities/npc_hitman_informer.lua
--[[
================================================================================
  IRONCLAD SHADOW CONTRACTS — ИНФОРМАТОР (npc_hitman_informer.lua) V2.0
  Сервер: "ДЕДУШКА | ПЕСОЧНИЦА" | Стандарт: Ironclad Omega + Новая экономика
  - Подогнано под сбалансированную экономику (авто-заказ 250 PTS * econMult,
    лимит стака авто-заказа 600 PTS, мин. заказ от игрока 200 PTS, макс. 25 000)
  - Закрыта критическая дыра ENT.AdminOnly = true (игроки не могут спавнить
    десятки NPC и накручивать авто-заказы!)
  - Заменены net.WriteTable/ReadTable на сжатый JSON + rate-limit + NaN-защита
  - Анти-фарм соклановцев на системных авто-заказах + 0 аллокаций в ENT:Draw
================================================================================
]]

AddCSLuaFile()

ENT.Base      = "base_ai"
ENT.Type      = "ai"
ENT.PrintName = "Informer (Shadow Contracts)"
ENT.Author    = "Ded / Ironclad"
ENT.Category  = "Quests"
ENT.Spawnable = true
ENT.AdminOnly = true

local IsValid = IsValid
local CurTime = CurTime
local math_floor = math.floor
local math_Clamp = math.Clamp
local math_min = math.min
local math_max = math.max
local pairs = pairs
local ipairs = ipairs
local tonumber = tonumber
local tostring = tostring
local istable = istable

-- ============================================================================
-- СЕРВЕРНАЯ ЧАСТЬ
-- ============================================================================
if SERVER then
    util.AddNetworkString("Hitman_MainMenu")
    util.AddNetworkString("Hitman_CreateContract")
    util.AddNetworkString("Hitman_AcceptContract")
    util.AddNetworkString("Hitman_CancelContract")
    util.AddNetworkString("Hitman_ChatMsg")

    active_contracts     = active_contracts or {}
    active_auto_flags    = active_auto_flags or {}
    player_hunters       = player_hunters or {}
    local hitmanCooldown = {}

    local function GetEconMult()
        if _G.Ironclad and _G.Ironclad.GetEconomyMultiplier then
            return math_Clamp(tonumber(_G.Ironclad.GetEconomyMultiplier()) or 1.0, 0.1, 5.0)
        end
        return 1.0
    end

    local function GetMinOrder()
        return math_max(50, math_floor(200 * GetEconMult()))
    end

    local function GetMaxOrder()
        return math_max(5000, math_floor(25000 * GetEconMult()))
    end

    local function GetAutoBounty()
        return math_max(50, math_floor(250 * GetEconMult()))
    end

    local function GetAutoBountyCap()
        return math_max(200, math_floor(600 * GetEconMult()))
    end

    local function SendHitChat(target, prefix, text, isErr)
        net.Start("Hitman_ChatMsg")
            net.WriteString(tostring(prefix or "[ИНФОРМАТОР]"))
            net.WriteString(tostring(text or ""))
            net.WriteBool(isErr == true)
        if IsValid(target) then net.Send(target) else net.Broadcast() end
    end

    local function CheckNetCD(ply, key, cd)
        if not IsValid(ply) then return false end
        local now = CurTime()
        ply._icHitCD = ply._icHitCD or {}
        if (ply._icHitCD[key] or 0) > now then return false end
        ply._icHitCD[key] = now + (cd or 0.5)
        return true
    end

    local function CleanContracts()
        local online = {}
        for _, p in ipairs(player.GetHumans()) do
            if IsValid(p) then online[p:SteamID()] = true end
        end
        for id, _ in pairs(active_contracts) do
            if not online[id] then
                active_contracts[id] = nil
                active_auto_flags[id] = nil
                for hunter, target in pairs(player_hunters) do
                    if target == id then player_hunters[hunter] = nil end
                end
            end
        end
    end

    function ENT:Initialize()
        self:SetModel("models/gman.mdl")
        self:SetHullType(HULL_HUMAN)
        self:SetHullSizeNormal()
        self:SetNPCState(NPC_STATE_IDLE)
        self:SetSolid(SOLID_BBOX)
        self:SetUseType(SIMPLE_USE)
        self:DropToFloor()

        self:CapabilitiesAdd(bit.bor(CAP_ANIMATEDFACE, CAP_TURN_HEAD))
        self:SetMaxYawSpeed(90)

        -- Единый глобальный таймер авто-заказов (даже если на карте 2 Информатора — не дублирует награды!)
        if not timer.Exists("Ironclad_InformerAutoHit_Global") then
            timer.Create("Ironclad_InformerAutoHit_Global", 300, 0, function()
                local informers = ents.FindByClass("npc_hitman_informer")
                if #informers == 0 then return end

                local plys = {}
                for _, p in ipairs(player.GetHumans()) do
                    if IsValid(p) and p:Alive() and not p:HasGodMode() and not p:GetNWBool("BuildMode", false) then
                        plys[#plys + 1] = p
                    end
                end
                if #plys < 2 then return end

                local target = plys[math.random(#plys)]
                if not IsValid(target) then return end

                local targetID = target:SteamID()
                local autoAmt  = GetAutoBounty()
                local autoCap  = GetAutoBountyCap()
                local curAmt   = tonumber(active_contracts[targetID]) or 0

                if curAmt >= autoCap then return end
                local newAmt = math_min(autoCap, curAmt + autoAmt)
                active_contracts[targetID] = newAmt
                if curAmt == 0 then active_auto_flags[targetID] = true end

                SendHitChat(nil, "[ТЕНЕВОЙ АВТО-ЗАКАЗ]", "Информатор назначил награду " .. newAmt .. " PTS за голову " .. target:Nick() .. "! Подробности у Информатора.", false)
            end)
        end
    end

    function ENT:OnRemove()
        timer.Simple(0.1, function()
            if #ents.FindByClass("npc_hitman_informer") == 0 then
                timer.Remove("Ironclad_InformerAutoHit_Global")
            end
        end)
    end

    function ENT:AcceptInput(name, activator)
        if name == "Use" and IsValid(activator) and activator:IsPlayer() then
            if not CheckNetCD(activator, "use", 1.0) then return end

            CleanContracts()
            local players = {}
            for _, p in ipairs(player.GetHumans()) do
                if IsValid(p) and p ~= activator then
                    local killCount = math_max(0, p:Frags())
                    local starCount = math_min(math_floor(killCount / 10), 7)
                    players[#players + 1] = {
                        nick  = p:Nick(),
                        id    = p:SteamID(),
                        stars = starCount,
                    }
                end
            end

            local payload = util.Compress(util.TableToJSON({
                plys        = players,
                contracts   = active_contracts,
                hasContract = (player_hunters[activator:SteamID()] ~= nil),
                minOrder    = GetMinOrder(),
                maxOrder    = GetMaxOrder(),
            }) or "{}")
            if not payload or #payload > 58000 then return end

            net.Start("Hitman_MainMenu")
                net.WriteUInt(#payload, 16)
                net.WriteData(payload, #payload)
            net.Send(activator)
        end
    end

    hook.Add("PlayerDisconnected", "Hitman_Cleanup", function(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()

        active_contracts[sid]  = nil
        active_auto_flags[sid] = nil
        player_hunters[sid]    = nil

        for hunter, target in pairs(player_hunters) do
            if target == sid then
                player_hunters[hunter] = nil
                local hPly = player.GetBySteamID(hunter)
                if IsValid(hPly) then
                    SendHitChat(hPly, "[ИНФОРМАТОР]", "Ваша цель покинула сервер. Контракт аннулирован — можно взять новый.", true)
                end
            end
        end
    end)

    net.Receive("Hitman_CreateContract", function(len, ply)
        if not IsValid(ply) or len > 256 then return end
        if not CheckNetCD(ply, "create", 1.2) then return end

        local targetID = string.Trim(net.ReadString() or "")
        local amount   = math_floor(tonumber(net.ReadInt(32)) or 0)
        local minOrd   = GetMinOrder()
        local maxOrd   = GetMaxOrder()

        if amount ~= amount or amount < minOrd or amount > maxOrd then
            SendHitChat(ply, "[ИНФОРМАТОР]", "Сумма заказа должна быть от " .. minOrd .. " до " .. maxOrd .. " PTS!", true)
            return
        end

        if ply:SteamID() == targetID then
            SendHitChat(ply, "[ИНФОРМАТОР]", "Вы не можете заказать самого себя!", true)
            return
        end

        local targetPly = nil
        for _, p in ipairs(player.GetHumans()) do
            if IsValid(p) and p:SteamID() == targetID then targetPly = p break end
        end
        if not IsValid(targetPly) then
            SendHitChat(ply, "[ИНФОРМАТОР]", "Цель не найдена на сервере!", true)
            return
        end

        if ply.PS_HasPoints and ply:PS_HasPoints(amount) then
            ply:PS_TakePoints(amount)
            -- 5% комиссия Теневой Биржи для баланса экономики
            local taxPct = (_G.Ironclad and _G.Ironclad.GetEconomyTax) and math_Clamp(tonumber(_G.Ironclad.GetEconomyTax()) or 5, 0, 15) or 5
            local netBounty = math_max(1, math_floor(amount * (1 - taxPct / 100)))
            active_contracts[targetID]  = (active_contracts[targetID] or 0) + netBounty
            active_auto_flags[targetID] = false -- реальный заказ от игрока

            SendHitChat(ply, "[ИНФОРМАТОР]", "Заказ оформлен! В награду зачислено " .. netBounty .. " PTS (комиссия биржи " .. taxPct .. "%).", false)
            SendHitChat(nil, "[ТЕНЕВОЙ ЗАКАЗ]", "Аноним выставил награду за голову игрока. Подробности у Информатора!", false)
        else
            SendHitChat(ply, "[ИНФОРМАТОР]", "Недостаточно поинтов DedShop!", true)
        end
    end)

    net.Receive("Hitman_AcceptContract", function(len, ply)
        if not IsValid(ply) or len > 128 then return end
        if not CheckNetCD(ply, "accept", 0.8) then return end

        local targetID = string.Trim(net.ReadString() or "")
        local plyID    = ply:SteamID()

        if plyID == targetID then
            SendHitChat(ply, "[ИНФОРМАТОР]", "Вы не можете взять контракт на самого себя!", true)
            return
        end

        if player_hunters[plyID] then
            SendHitChat(ply, "[ИНФОРМАТОР]", "У вас уже есть активный контракт! Сначала выполните или расторгните его.", true)
            return
        end

        local targetPly = nil
        for _, p in ipairs(player.GetHumans()) do
            if IsValid(p) and p:SteamID() == targetID then targetPly = p break end
        end

        if IsValid(targetPly) and active_contracts[targetID] then
            -- Анти-фарм: нельзя брать системный авто-заказ на своего соклановца
            if active_auto_flags[targetID] then
                local cA, cV = ply:GetNWInt("CLN_ID", 0), targetPly:GetNWInt("CLN_ID", 0)
                if cA > 0 and cA == cV then
                    SendHitChat(ply, "[ИНФОРМАТОР]", "Нельзя брать системный авто-заказ на своего соклановца!", true)
                    return
                end
            end
            player_hunters[plyID] = targetID
            SendHitChat(ply, "[ИНФОРМАТОР]", "Контракт принят! Ликвидируйте " .. targetPly:Nick() .. " за " .. active_contracts[targetID] .. " PTS.", false)
        else
            SendHitChat(ply, "[ИНФОРМАТОР]", "Контракт больше не действителен или цель покинула сервер.", true)
            CleanContracts()
        end
    end)

    net.Receive("Hitman_CancelContract", function(len, ply)
        if not IsValid(ply) or len > 32 then return end
        if not CheckNetCD(ply, "cancel", 1.0) then return end

        local plyID = ply:SteamID()
        if player_hunters[plyID] then
            player_hunters[plyID] = nil
            SendHitChat(ply, "[ИНФОРМАТОР]", "Вы расторгли текущий контракт. Теперь можно взять новый.", false)
        else
            SendHitChat(ply, "[ИНФОРМАТОР]", "У вас нет активного контракта!", true)
        end
    end)

    hook.Add("PlayerDeath", "Hitman_Final_Logic", function(victim, inflictor, attacker)
        if not IsValid(victim) or not IsValid(attacker) or not attacker:IsPlayer() or attacker == victim then return end
        local kID = attacker:SteamID()
        local vID = victim:SteamID()

        if player_hunters[kID] == vID and active_contracts[vID] then
            local isAuto = (active_auto_flags[vID] == true)
            if isAuto then
                local cA, cV = attacker:GetNWInt("CLN_ID", 0), victim:GetNWInt("CLN_ID", 0)
                if cA > 0 and cA == cV then return end
                if (hitmanCooldown[kID] or 0) > CurTime() then
                    SendHitChat(attacker, "[ИНФОРМАТОР]", "Слишком частые системные заказы — подождите немного перед следующей наградой.", true)
                    return
                end
                hitmanCooldown[kID] = CurTime() + 90
            end

            local reward = math_max(1, math_floor(tonumber(active_contracts[vID]) or 0))
            if attacker.PS_GivePoints then
                attacker:PS_GivePoints(reward)
                SendHitChat(nil, "[КОНТРАКТ ВЫПОЛНЕН]", "Киллер " .. attacker:Nick() .. " ликвидировал " .. victim:Nick() .. " и забрал " .. reward .. " PTS!", false)

                active_contracts[vID]  = nil
                active_auto_flags[vID] = nil
                for h, t in pairs(player_hunters) do
                    if t == vID then player_hunters[h] = nil end
                end
            end
        end
    end)
end

-- ============================================================================
-- КЛИЕНТСКАЯ ЧАСТЬ (0 АЛЛОКАЦИЙ В DRAW, ЧИСТЫЙ НЕОНОВЫЙ СТИЛЬ)
-- ============================================================================
if CLIENT then
    surface.CreateFont("Hitman_Title", { font = "Roboto", size = 26, weight = 900, extended = true })
    surface.CreateFont("Hitman_Btn",   { font = "Roboto", size = 19, weight = 700, extended = true })
    surface.CreateFont("Hitman_List",  { font = "Roboto", size = 16, weight = 600, extended = true })
    surface.CreateFont("Hitman_Small", { font = "Roboto", size = 15, weight = 700, extended = true })

    local clr = {
        bg           = Color(14, 18, 30, 248),
        header       = Color(22, 28, 46, 255),
        accent       = Color(255, 68, 88),
        accent_hover = Color(210, 45, 65),
        btn          = Color(34, 44, 68),
        btn_hover    = Color(48, 62, 94),
        green        = Color(40, 190, 110),
        green_hover  = Color(32, 160, 92),
        orange       = Color(230, 126, 34),
        orange_hover = Color(200, 98, 22),
        text         = Color(245, 248, 255),
        star         = Color(255, 210, 60),
        list_bg      = Color(18, 23, 38, 240),
        col_hdr      = Color(30, 38, 58),
        sel_bg       = Color(255, 68, 88, 75),
        hov_bg       = Color(255, 255, 255, 10),
        tag_bg       = Color(10, 14, 24, 225),
    }
    local VEC_UP = Vector(0, 0, 85)
    local ANG_3D = Angle(0, 0, 90)

    net.Receive("Hitman_ChatMsg", function()
        local pref  = net.ReadString()
        local msg   = net.ReadString()
        local isErr = net.ReadBool()
        chat.AddText(isErr and clr.accent or clr.star, pref .. " ", clr.text, msg)
        surface.PlaySound(isErr and "buttons/button10.wav" or "buttons/button15.wav")
    end)

    local function StyleListView(lv)
        lv.Paint = function(_, w, h) draw.RoundedBox(8, 0, 0, w, h, clr.list_bg) end
        for _, col in pairs(lv.Columns) do
            col.Header.Paint = function(s, w, h)
                draw.RoundedBox(0, 0, 0, w, h, clr.col_hdr)
                s:SetTextColor(clr.text)
            end
            col.Header:SetFont("Hitman_Small")
        end

        lv.OldAddLine = lv.AddLine
        lv.AddLine = function(s, ...)
            local line = s:OldAddLine(...)
            for i, label in pairs(line.Columns) do
                if i == 2 and string.find(label:GetText(), "*", 1, true) then
                    label:SetTextColor(clr.star)
                else
                    label:SetTextColor(clr.text)
                end
                label:SetFont("Hitman_List")
            end
            line.Paint = function(p, w, h)
                if p:IsSelected() then
                    draw.RoundedBox(0, 0, 0, w, h, clr.sel_bg)
                elseif p:IsHovered() then
                    draw.RoundedBox(0, 0, 0, w, h, clr.hov_bg)
                end
            end
            return line
        end
    end

    local function StyleFrame(frame, title)
        frame.Paint = function(_, w, h)
            draw.RoundedBox(12, 0, 0, w, h, clr.bg)
            draw.RoundedBoxEx(12, 0, 0, w, 38, clr.header, true, true, false, false)
            surface.SetDrawColor(clr.accent)
            surface.DrawRect(0, 36, w, 2)
            draw.SimpleText(title, "Hitman_Small", 15, 19, clr.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        frame:SetTitle("")
    end

    local function StyleButton(btn, color, hoverColor)
        btn.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and hoverColor or color)
            s:SetTextColor(clr.text)
        end
        btn:SetFont("Hitman_Btn")
    end

    function ENT:Draw()
        self:DrawModel()
        local lp = LocalPlayer()
        if not IsValid(lp) or lp:GetPos():DistToSqr(self:GetPos()) > 250000 then return end

        local pos = self:GetPos() + VEC_UP
        local ang = EyeAngles()
        ANG_3D.y = ang.y - 90
        cam.Start3D2D(pos, ANG_3D, 0.1)
            draw.RoundedBox(8, -120, -35, 240, 70, clr.tag_bg)
            draw.SimpleText("ТЕНЕВОЙ ИНФОРМАТОР", "Hitman_Title", 0, -24, clr.accent, TEXT_ALIGN_CENTER)
            draw.SimpleText("[ Нажми E — Контракты ]", "Hitman_Small", 0, 12, clr.text, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end

    local hitmanFrame = nil
    net.Receive("Hitman_MainMenu", function()
        local len = net.ReadUInt(16)
        if not len or len <= 0 or len > 58000 then return end
        local raw = net.ReadData(len)
        local json = raw and util.Decompress(raw)
        if not json then return end
        local ok, st = pcall(util.JSONToTable, json)
        if not ok or not istable(st) then return end

        local plys        = istable(st.plys) and st.plys or {}
        local contracts   = istable(st.contracts) and st.contracts or {}
        local hasContract = (st.hasContract == true)
        local minOrder    = tonumber(st.minOrder) or 200
        local maxOrder    = tonumber(st.maxOrder) or 25000

        if IsValid(hitmanFrame) then hitmanFrame:Close() end
        local frameHeight = hasContract and 370 or 268

        local Main = vgui.Create("DFrame")
        hitmanFrame = Main
        Main:SetSize(460, frameHeight)
        Main:Center()
        Main:MakePopup()
        StyleFrame(Main, "ТЕНЕВЫЕ КОНТРАКТЫ — ИНФОРМАТОР")

        local btnOrder = vgui.Create("DButton", Main)
        btnOrder:SetText("ОФОРМИТЬ ЗАКАЗ (от " .. minOrder .. " PTS)")
        btnOrder:Dock(TOP); btnOrder:SetTall(82); btnOrder:DockMargin(15, 48, 15, 0)
        StyleButton(btnOrder, clr.btn, clr.btn_hover)

        btnOrder.DoClick = function()
            Main:Close()
            local Sub = vgui.Create("DFrame")
            hitmanFrame = Sub
            Sub:SetSize(460, 500); Sub:Center(); Sub:MakePopup()
            StyleFrame(Sub, "ВЫБЕРИТЕ ЦЕЛЬ ДЛЯ ЗАКАЗА")

            local L = vgui.Create("DListView", Sub)
            L:Dock(FILL); L:DockMargin(15, 48, 15, 15); L:SetMultiSelect(false)
            L:AddColumn("Имя игрока")
            L:AddColumn("Розыск"):SetFixedWidth(120)
            local idCol = L:AddColumn("ID")
            idCol:SetFixedWidth(0)
            StyleListView(L)

            for _, p in ipairs(plys) do
                local stCnt = math_Clamp(tonumber(p.stars) or 0, 0, 7)
                local stars = stCnt > 0 and string.rep("*", stCnt) or "-"
                L:AddLine(p.nick, stars, p.id)
            end

            L.OnRowSelected = function(_, _, line)
                local tid = line:GetValue(3)
                Sub:Close()
                Derma_StringRequest("ТЕНЕВОЙ КОНТРАКТ", "Сумма награды (от " .. minOrder .. " до " .. maxOrder .. " PTS):", tostring(minOrder), function(val)
                    net.Start("Hitman_CreateContract")
                        net.WriteString(tid)
                        net.WriteInt(tonumber(val) or minOrder, 32)
                    net.SendToServer()
                end)
            end
        end

        local btnTake = vgui.Create("DButton", Main)
        btnTake:SetText("СПИСОК АКТИВНЫХ КОНТРАКТОВ")
        btnTake:Dock(TOP); btnTake:SetTall(82); btnTake:DockMargin(15, 14, 15, 0)
        StyleButton(btnTake, clr.accent, clr.accent_hover)

        btnTake.DoClick = function()
            Main:Close()
            local ListW = vgui.Create("DFrame")
            hitmanFrame = ListW
            ListW:SetSize(460, 540); ListW:Center(); ListW:MakePopup()
            StyleFrame(ListW, "АКТИВНЫЕ ТЕНЕВЫЕ ЗАКАЗЫ")

            local T = vgui.Create("DListView", ListW)
            T:Dock(FILL); T:DockMargin(15, 48, 15, 15); T:SetMultiSelect(false)
            T:AddColumn("Имя цели")
            T:AddColumn("Награда (PTS)"):SetFixedWidth(140)
            local cidCol = T:AddColumn("SID")
            cidCol:SetFixedWidth(0)
            StyleListView(T)

            for id, amt in pairs(contracts) do
                for _, p in ipairs(plys) do
                    if p.id == id then
                        T:AddLine(p.nick, tostring(amt) .. " PTS", id)
                        break
                    end
                end
            end

            local Acc = vgui.Create("DButton", ListW)
            Acc:Dock(BOTTOM); Acc:SetTall(54); Acc:SetText("ВЗЯТЬ КОНТРАКТ"); Acc:DockMargin(15, 0, 15, 15)
            StyleButton(Acc, clr.green, clr.green_hover)

            Acc.DoClick = function()
                local s = T:GetSelected()[1]
                if s then
                    local targetID = tostring(s:GetValue(3) or "")
                    if targetID ~= "" then
                        net.Start("Hitman_AcceptContract")
                            net.WriteString(targetID)
                        net.SendToServer()
                        ListW:Close()
                    end
                end
            end
        end

        if hasContract then
            local btnCancel = vgui.Create("DButton", Main)
            btnCancel:SetText("РАСТОРГНУТЬ ТЕКУЩИЙ КОНТРАКТ")
            btnCancel:Dock(TOP); btnCancel:SetTall(82); btnCancel:DockMargin(15, 14, 15, 0)
            StyleButton(btnCancel, clr.orange, clr.orange_hover)

            btnCancel.DoClick = function()
                net.Start("Hitman_CancelContract")
                net.SendToServer()
                Main:Close()
            end
        end
    end)
end

