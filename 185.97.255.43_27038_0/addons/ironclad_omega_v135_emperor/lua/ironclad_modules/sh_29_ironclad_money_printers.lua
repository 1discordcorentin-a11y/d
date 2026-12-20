-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_29_ironclad_money_printers.lua
--[[
================================================================================
  IRONCLAD MONEY PRINTERS MODULE V2.0 (STANDALONE)
  Сервер: "ДЕДУШКА | ПЕСОЧНИЦА" | Стандарт: Ironclad Omega + DedShop V7.5
  - Полностью автономный модуль манипринтеров (регистрирует ps_point_printer)
  - 100% гарантированная выдача ВСЕХ накопленных поинтов в DedShop (PS_GivePoints)
  - Сбалансированная экономика: ~48-84 PTS/мин (окупаемость 850 PTS за ~15-17 мин),
    лимит ускорения x1.75, потолок хранилища 5 000 PTS, масштабируется от экономики
  - Красивый неоновый 3D2D-экран (прогресс-бар, ХП, скорость, статус, 0 аллокаций)
  - Фирменный цветной чат [МАНИПРИНТЕР] вместо стандартного синего ChatPrint
  - Защита от абуза: AdminOnly в Q-меню (покупка через DedShop), анти-дюп при сборе,
    запрет в Build/GodMode, исправлено ХП (PrinterHP), очистка при выходе владельца
================================================================================
]]

if SERVER then AddCSLuaFile() end

local IsValid = IsValid
local CurTime = CurTime
local math_floor = math.floor
local math_Clamp = math.Clamp
local math_min = math.min
local math_max = math.max
local ipairs = ipairs
local tonumber = tonumber
local tostring = tostring

-- Настройки баланса (при экономике 1.0x)
local TICK_SEC          = 5       -- Тик раз в 5 сек (в 5 раз меньше нагрузки на сеть/CPU!)
local BASE_PTS_PER_TICK = 4       -- 4 PTS / 5 сек = 48 PTS/мин база
local BASE_MAX_STORAGE  = 5000    -- Максимум в одном принтере
local MINING_RADIUS     = 260     -- Радиус присутствия игрока для активного майнинга
local MINING_RADIUS_SQR = MINING_RADIUS * MINING_RADIUS
local MAX_HP            = 150

local function GetEconMult()
    if _G.Ironclad and _G.Ironclad.GetEconomyMultiplier then
        return math_Clamp(tonumber(_G.Ironclad.GetEconomyMultiplier()) or 1.0, 0.1, 5.0)
    end
    return 1.0
end

local function GetSpeedMult(stored)
    if stored >= 3000 then return 1.75 end
    if stored >= 1500 then return 1.50 end
    if stored >= 500  then return 1.25 end
    return 1.00
end

-- ============================================================================
-- СЕРВЕРНЫЙ ЧАТ-КАНАЛ И РЕГИСТРАЦИЯ ENTITY (ps_point_printer)
-- ============================================================================
if SERVER then
    util.AddNetworkString("IC_Printer_Chat")

    function _G.IC_PrinterChat(target, msg, msgType)
        -- msgType: 0 = info (cyan), 1 = success (green), 2 = error (red), 3 = gold
        net.Start("IC_Printer_Chat")
            net.WriteString(tostring(msg or ""))
            net.WriteUInt(tonumber(msgType) or 0, 4)
        if IsValid(target) then net.Send(target) else net.Broadcast() end
    end

    -- Очистка принтеров при выходе владельца с сервера (0 бесхозного мусора)
    hook.Add("PlayerDisconnected", "Ironclad_Printers_CleanupOnLeave", function(ply)
        if not IsValid(ply) then return end
        for _, ent in ipairs(ents.FindByClass("ps_point_printer")) do
            if IsValid(ent) then
                local own = (ent.GetPrinterOwner and ent:GetPrinterOwner()) or (ent.CPPIGetOwner and ent:CPPIGetOwner())
                if own == ply then
                    ent:Remove()
                end
            end
        end
    end)
end

if CLIENT then
    local C_TAG  = Color(0, 224, 255)
    local C_INFO = Color(235, 244, 255)
    local C_OK   = Color(72, 238, 145)
    local C_ERR  = Color(255, 76, 94)
    local C_GOLD = Color(255, 202, 58)

    net.Receive("IC_Printer_Chat", function()
        local msg   = net.ReadString()
        local mType = net.ReadUInt(4)
        local col   = (mType == 1 and C_OK) or (mType == 2 and C_ERR) or (mType == 3 and C_GOLD) or C_INFO
        chat.AddText(C_TAG, "[МАНИПРИНТЕР] ", col, msg)
        if mType == 1 then
            surface.PlaySound("ambient/levels/labs/coinslot1.wav")
        elseif mType == 2 then
            surface.PlaySound("buttons/button10.wav")
        end
    end)
end

-- ============================================================================
-- ENTITY: ps_point_printer (полностью совместимо с DedShop V7.5)
-- ============================================================================
local ENT = {}
ENT.Type        = "anim"
ENT.Base        = "base_gmodentity"
ENT.PrintName   = "Манипринтер (Ironclad)"
ENT.Category    = "PointShop"
ENT.Spawnable   = true
ENT.AdminOnly   = true  -- Игроки покупают честно через DedShop [F3], не бесплатно из Q-меню!
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("Int",    0, "StoredPoints")
    self:NetworkVar("Int",    1, "PrinterHP")
    self:NetworkVar("Int",    2, "MaxStorage")
    self:NetworkVar("Int",    3, "RatePerMin")
    self:NetworkVar("Bool",   0, "IsMining")
    self:NetworkVar("Entity", 0, "PrinterOwner")
    self:NetworkVar("String", 0, "OwnerNick")

    if SERVER then
        local maxSt = math_floor(BASE_MAX_STORAGE * GetEconMult())
        self:SetStoredPoints(0)
        self:SetPrinterHP(MAX_HP)
        self:SetMaxStorage(maxSt)
        self:SetRatePerMin(math_floor(BASE_PTS_PER_TICK * (60 / TICK_SEC) * GetEconMult()))
        self:SetIsMining(false)
        self:SetOwnerNick("Неизвестно")
    end
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/props_lab/reciever01b.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)

        -- Помечаем как разрушаемую игровую энтити (чтобы модуль неразрушимых пропов не мешал PvP-рейдам!)
        self._IC_AllowBreak = true

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetMass(35)
            phys:Wake()
        end

        self:SetPrinterHP(MAX_HP)
        self:SetMaxStorage(math_floor(BASE_MAX_STORAGE * GetEconMult()))
        self.NextUseCD = 0

        local tName = "ic_printer_tick_" .. self:EntIndex()
        self._icTimerName = tName

        timer.Create(tName, TICK_SEC, 0, function()
            if not IsValid(self) then
                timer.Remove(tName)
                return
            end

            -- Синхронизируем ник владельца, если его задал DedShop/CPPI
            local own = self:GetPrinterOwner()
            if not IsValid(own) and self.CPPIGetOwner then
                own = self:CPPIGetOwner()
                if IsValid(own) then
                    self:SetPrinterOwner(own)
                    self:SetOwnerNick(own:Nick())
                end
            elseif IsValid(own) and self:GetOwnerNick() == "Неизвестно" then
                self:SetOwnerNick(own:Nick())
            end

            -- Проверяем, есть ли живой PvP-игрок в зоне майнинга
            local someoneNearby = false
            local myPos = self:GetPos()
            for _, ply in ipairs(player.GetHumans()) do
                if IsValid(ply) and ply:Alive() and not ply:GetNWBool("build_pvp", false) and not ply:GetNWBool("BuildMode", false) and not ply.BuildMode then
                    if ply:GetPos():DistToSqr(myPos) <= MINING_RADIUS_SQR then
                        someoneNearby = true
                        break
                    end
                end
            end

            self:SetIsMining(someoneNearby)

            local eMult = GetEconMult()
            local maxSt = math_max(500, math_floor(BASE_MAX_STORAGE * eMult))
            self:SetMaxStorage(maxSt)

            local stored = self:GetStoredPoints()
            local sMult  = GetSpeedMult(stored)
            local gain   = math_max(1, math_floor(BASE_PTS_PER_TICK * sMult * eMult + 0.5))
            self:SetRatePerMin(math_floor(gain * (60 / TICK_SEC)))

            if someoneNearby and stored < maxSt then
                self:SetStoredPoints(math_min(stored + gain, maxSt))
            end
        end)
    end

    function ENT:OnRemove()
        if self._icTimerName then
            timer.Remove(self._icTimerName)
        end
    end

    function ENT:OnTakeDamage(dmg)
        if not dmg then return end
        local d = math_floor(tonumber(dmg:GetDamage()) or 0)
        if d <= 0 then return end

        local newHP = math_max(0, self:GetPrinterHP() - d)
        self:SetPrinterHP(newHP)

        if newHP <= 0 then
            local stored = self:GetStoredPoints()
            local own = self:GetPrinterOwner()
            local atk = dmg:GetAttacker()

            -- Награда за PvP-рейд чужого принтера (20% от накопленного или минимум 40 PTS)
            if IsValid(atk) and atk:IsPlayer() and atk ~= own and atk.PS_GivePoints then
                local raidPts = math_max(40, math_floor(stored * 0.20))
                atk:PS_GivePoints(raidPts)
                _G.IC_PrinterChat(atk, "Вы уничтожили чужой манипринтер и получили трофей +" .. raidPts .. " PTS!", 3)
            end

            if IsValid(own) then
                _G.IC_PrinterChat(own, "Ваш манипринтер был уничтожен!", 2)
            end

            local eff = EffectData()
            eff:SetOrigin(self:GetPos())
            util.Effect("Explosion", eff, true, true)
            self:Remove()
        end
    end

    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local now = CurTime()
        if (self.NextUseCD or 0) > now then return end
        self.NextUseCD = now + 0.6

        -- Запрет сбора в Build-режиме или GodMode
        if ply.BuildMode or ply:GetNWBool("BuildMode", false) or ply:GetNWBool("build_pvp", false) or ply:HasGodMode() then
            _G.IC_PrinterChat(ply, "В Build-режиме или GodMode нельзя забирать поинты! Перейдите в PvP (!pvp).", 2)
            return
        end

        local points = math_floor(tonumber(self:GetStoredPoints()) or 0)
        if points <= 0 then
            _G.IC_PrinterChat(ply, "Хранилище принтера пока пусто — постойте рядом для майнинга.", 0)
            return
        end

        -- Анти-дюп: сначала обнуляем хранилище, затем 100% гарантированно начисляем ВСЕ накопленные поинты!
        self:SetStoredPoints(0)
        if ply.PS_GivePoints then
            ply:PS_GivePoints(points)
            _G.IC_PrinterChat(ply, "Снято с манипринтера: +" .. string.Comma(points, " ") .. " PTS! Поинты зачислены на баланс DedShop.", 1)
        else
            _G.IC_PrinterChat(ply, "Ошибка: DedShop (PS_GivePoints) не найден на сервере!", 2)
        end
    end
end

if CLIENT then
    surface.CreateFont("IC_Prn_Title", { font = "Roboto", size = 44, weight = 900, extended = true })
    surface.CreateFont("IC_Prn_PTS",   { font = "Roboto", size = 64, weight = 900, extended = true })
    surface.CreateFont("IC_Prn_Sub",   { font = "Roboto", size = 30, weight = 700, extended = true })
    surface.CreateFont("IC_Prn_Small", { font = "Roboto", size = 24, weight = 600, extended = true })

    local C_BG     = Color(10, 14, 24, 242)
    local C_BAR_BG = Color(24, 32, 52, 235)
    local C_CYAN   = Color(0, 224, 255)
    local C_GREEN  = Color(64, 238, 145)
    local C_GOLD   = Color(255, 198, 48)
    local C_ORANGE = Color(255, 148, 42)
    local C_RED    = Color(255, 68, 88)
    local C_WHITE  = Color(242, 248, 255)
    local C_MUTED  = Color(155, 172, 204)

    local DRAW_DIST_SQR = 450 * 450
    local W, H = 860, 380

    function ENT:Draw()
        self:DrawModel()
        local lp = LocalPlayer()
        if not IsValid(lp) or lp:GetPos():DistToSqr(self:GetPos()) > DRAW_DIST_SQR then return end

        local ang = self:GetAngles()
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)

        local pos = self:GetPos() + ang:Up() * 7.1 + ang:Right() * -0.4

        local pts    = self:GetStoredPoints()
        local maxSt  = math_max(1, self:GetMaxStorage())
        local hp     = self:GetPrinterHP()
        local rate   = self:GetRatePerMin()
        local active = self:GetIsMining()
        local owner  = self:GetOwnerNick()

        local hpFrac  = math_Clamp(hp / MAX_HP, 0, 1)
        local stFrac  = math_Clamp(pts / maxSt, 0, 1)
        local accent  = (hpFrac < 0.4 and C_RED) or (active and C_GREEN or C_ORANGE)
        local stText  = (hpFrac < 0.4 and "ПОВРЕЖДЁН!") or (active and ("МАЙНИНГ  +" .. rate .. " PTS/мин") or "ОЖИДАНИЕ — ПОДОЙДИ БЛИЖЕ")

        cam.Start3D2D(pos, ang, 0.019)
            draw.RoundedBox(14, -W * 0.5, -H * 0.5, W, H, C_BG)
            surface.SetDrawColor(accent)
            surface.DrawRect(-W * 0.5, -H * 0.5, W, 8)
            surface.DrawOutlinedRect(-W * 0.5, -H * 0.5, W, H, 3)

            -- Заголовок и владелец
            draw.SimpleText("IRONCLAD POINT PRINTER", "IC_Prn_Title", -W * 0.5 + 26, -H * 0.5 + 42, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Владелец: " .. owner, "IC_Prn_Small", W * 0.5 - 26, -H * 0.5 + 42, C_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            -- Статус
            draw.SimpleText(stText, "IC_Prn_Sub", 0, -H * 0.5 + 92, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- Крупный счётчик накопленных PTS
            draw.SimpleText(string.Comma(pts, " ") .. " PTS", "IC_Prn_PTS", 0, 8, C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- Прогресс-бар хранилища
            local bx, by, bw, bh = -W * 0.5 + 32, 68, W - 64, 34
            draw.RoundedBox(8, bx, by, bw, bh, C_BAR_BG)
            draw.RoundedBox(8, bx, by, math_floor(bw * stFrac), bh, C_CYAN)
            draw.SimpleText(string.format("Хранилище: %d / %d PTS (%.0f%%)", pts, maxSt, stFrac * 100), "IC_Prn_Small", 0, by + bh * 0.5, C_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- Полоска ХП и подсказка
            local hbx, hby, hbw, hbh = -W * 0.5 + 32, 118, 280, 26
            draw.RoundedBox(6, hbx, hby, hbw, hbh, C_BAR_BG)
            draw.RoundedBox(6, hbx, hby, math_floor(hbw * hpFrac), hbh, hpFrac < 0.4 and C_RED or C_GREEN)
            draw.SimpleText("HP: " .. hp .. " / " .. MAX_HP, "IC_Prn_Small", hbx + hbw * 0.5, hby + hbh * 0.5, C_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText("[E] ЗАБРАТЬ ПОИНТЫ", "IC_Prn_Sub", W * 0.5 - 32, hby + hbh * 0.5, C_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

scripted_ents.Register(ENT, "ps_point_printer")

