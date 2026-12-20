-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/entities/nps_darkroom_qest.lua
-- nps_darkroom_qest.lua
-- Теневой Рынок V2.5 — Полная синхронизация с экономикой Ironclad, отмена контракта, учет всех враждебных NPC
-- Архитектор: Ironclad Omega

local IsValid = IsValid
local CurTime = CurTime
local Vector = Vector
local Angle = Angle
local math = math
local net = net
local ipairs = ipairs
local string = string
local util = util
local hook = hook
local ents = ents
local surface = CLIENT and surface or nil
local draw = CLIENT and draw or nil
local vgui = CLIENT and vgui or nil
local Color = Color

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Теневой Контракт"
ENT.Category = "Quests"
ENT.Spawnable = true
ENT.AdminOnly = true

-- Уровни сложности контрактов Теневого рынка (синхронизировано с экономикой Ironclad!)
local QUEST_TIERS = {
    [1] = { kills = 200, mult = 1.00, reward = 1600, desc = "Рекрут: Уничтожить 200 целей." },
    [2] = { kills = 300, mult = 1.05, reward = 2520, desc = "Ветеран: Уничтожить 300 целей." },
    [3] = { kills = 400, mult = 1.12, reward = 3584, desc = "Элита: Уничтожить 400 целей." },
    [4] = { kills = 500, mult = 1.25, reward = 5000, desc = "Легенда: Уничтожить 500 целей." }
}

local function GetLiveDarkroomReward(tierID)
    local t = QUEST_TIERS[tierID]
    if not t then return 1600 end
    local perNpc = (_G.Ironclad and _G.Ironclad.Settings and tonumber(_G.Ironclad.Settings.grek_pts_per_npc)) or 8
    local eMult  = (_G.Ironclad and _G.Ironclad.GetEconomyMultiplier) and _G.Ironclad.GetEconomyMultiplier() or 1.0
    perNpc = math.Clamp(perNpc, 1, 100)
    eMult  = math.Clamp(eMult, 0.1, 5.0)
    return math.Clamp(math.floor(t.kills * perNpc * (t.mult or 1.0) * eMult), 50, 12000)
end

-- Мирные / служебные NPC, убийство которых не идет в зачет контракта
local IGNORED_NPCS = {
    ["npc_drek"] = true,
    ["npc_ironclad_mika"] = true,
    ["npc_hitman_informer"] = true,
    ["nps_darkroom_qest"] = true,
    ["npc_viphub"] = true,
    ["npc_citizen"] = true,
    ["npc_alyx"] = true,
    ["npc_barney"] = true,
    ["npc_kleiner"] = true,
    ["npc_eli"] = true,
    ["npc_mossman"] = true,
    ["npc_monk"] = true,
    ["npc_breen"] = true,
    ["npc_gman"] = true,
    ["npc_dog"] = true,
    ["npc_magnusson"] = true,
    ["npc_crow"] = true,
    ["npc_pigeon"] = true,
    ["npc_seagull"] = true,
    ["monster_scientist"] = true,
    ["monster_barney"] = true,
}

if SERVER then
    local DR_NET_CHANNELS = {
        "DR_Quest_OpenMenu",
        "DR_Quest_Accept",
        "DR_Quest_Cancel",
        "DR_Quest_Update",
        "DR_Quest_Complete",
        "DR_Quest_Warning",
        "DR_SetModel",
    }
    for i = 1, #DR_NET_CHANNELS do
        util.AddNetworkString(DR_NET_CHANNELS[i])
    end

    local function RegisterDarkroomWithIronclad()
        if _G.Ironclad and isfunction(_G.Ironclad.RegisterNetChannel) then
            for i = 1, #DR_NET_CHANNELS do
                pcall(_G.Ironclad.RegisterNetChannel, DR_NET_CHANNELS[i], "ironclad_darkroom_quest")
            end
        end
    end
    hook.Add("Ironclad_CoreReady", "DR_Quest_RegisterNet", RegisterDarkroomWithIronclad)
    timer.Simple(1.5, RegisterDarkroomWithIronclad)

    -- IRONCLAD: Network Rate Limiting
    local function CheckRateLimit(ply, id, cooldown)
        if not IsValid(ply) then return false end
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        local now = CurTime()
        if (ply._ironcladNetCD[id] or 0) > now then return false end
        ply._ironcladNetCD[id] = now + cooldown
        return true
    end

    local VEC_MIN = Vector(-16, -16, 0)
    local VEC_MAX = Vector(16, 16, 72)

    function ENT:Initialize()
        local mdl = self:GetNWString("NPC_Model", "models/player/combine_super_soldier.mdl")
        if mdl == "" or not util.IsValidModel(mdl) then mdl = "models/player/combine_super_soldier.mdl" end

        self:SetModel(mdl)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(VEC_MIN, VEC_MAX)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
        self:SetBloodColor(DONT_BLEED)

        self:SetPos(self:GetPos() + Vector(0, 0, 5))
        self:DropToFloor()

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:Sleep()
        end

        self:CreateShotgun()
        self:UpdateAnimation()
    end

    function ENT:OnTakeDamage() return false end

    function ENT:UpdateAnimation()
        local seqs = {
            "idle_ar2",
            "idle_submachinegun",
            "combat_idle_shotgun",
            "idle_angry_shotgun",
            "idle_all_01",
            "idle"
        }

        local seqID = 0
        for _, seq in ipairs(seqs) do
            local id = self:LookupSequence(seq)
            if id and id > 0 then
                seqID = id
                break
            end
        end

        if seqID > 0 then
            self:ResetSequence(seqID)
            self:SetPlaybackRate(1.0)
            self:SetCycle(0)
        end
    end

    function ENT:CreateShotgun()
        if IsValid(self.WeaponProp) then self.WeaponProp:Remove() end
        local wep = ents.Create("prop_dynamic")
        if not IsValid(wep) then return end
        wep:SetModel("models/weapons/w_shotgun.mdl")
        wep:SetParent(self)
        wep:Fire("SetParentAttachment", "anim_attachment_RH")
        wep:SetLocalAngles(Angle(0, 0, 0))
        wep:Spawn()
        self.WeaponProp = wep
    end

    function ENT:Think()
        self:NextThink(CurTime() + 0.5)
        return true
    end

    local function OpenMenuForPlayer(p)
        if not IsValid(p) or not p:IsPlayer() then return end
        local kills = p:GetNWInt("dr_quest_kills", -1)
        local tier  = p:GetNWInt("dr_quest_tier", 0)

        net.Start("DR_Quest_OpenMenu")
            net.WriteInt(kills, 16)
            net.WriteUInt(math.Clamp(tier, 0, #QUEST_TIERS), 4)
            for i = 1, #QUEST_TIERS do
                net.WriteUInt(GetLiveDarkroomReward(i), 32)
            end
        net.Send(p)
    end

    function ENT:Use(p)
        if not IsValid(p) or not p:IsPlayer() then return end
        if not CheckRateLimit(p, "UseQuestNPC", 0.75) then return end
        OpenMenuForPlayer(p)
    end

    function ENT:AcceptInput(name, activator, caller)
        if name == "Use" then
            local p = IsValid(caller) and caller:IsPlayer() and caller or activator
            if IsValid(p) and p:IsPlayer() then
                self:Use(p)
            end
        end
    end

    net.Receive("DR_SetModel", function(len, p)
        if not IsValid(p) or not p:IsSuperAdmin() then return end
        if not CheckRateLimit(p, "SetNPCModel", 1) then return end

        local ent = net.ReadEntity()
        local mdl = string.Trim(net.ReadString() or "")

        if IsValid(ent) and ent:GetClass() == "nps_darkroom_qest" and mdl ~= "" and (util.IsValidModel(mdl) or file.Exists(mdl, "GAME")) then
            util.PrecacheModel(mdl)
            ent:SetModel(mdl)
            ent:SetCollisionBounds(VEC_MIN, VEC_MAX)
            ent:SetNWString("NPC_Model", mdl)
            ent:CreateShotgun()
            ent:UpdateAnimation()

            net.Start("DR_Quest_Warning")
                net.WriteString("Система")
                net.WriteString("Модель Теневого Дилера успешно обновлена.")
                net.WriteUInt(3, 4)
            net.Send(p)
        end
    end)

    hook.Add("PlayerSay", "DR_AdminSetup", function(p, text)
        local low = string.lower(string.Trim(text or ""))
        if low == "!настройка" and IsValid(p) and p:IsSuperAdmin() then
            local ent = p:GetEyeTrace().Entity
            if IsValid(ent) and ent:GetClass() == "nps_darkroom_qest" then
                net.Start("DR_SetModel")
                    net.WriteEntity(ent)
                net.Send(p)
                return ""
            end
        end
    end)

    net.Receive("DR_Quest_Accept", function(len, p)
        if not IsValid(p) then return end
        if not CheckRateLimit(p, "AcceptQuest", 0.8) then return end

        local tierID = net.ReadUInt(4)
        if not QUEST_TIERS[tierID] then return end

        if p:GetNWInt("dr_quest_kills", -1) ~= -1 then
            net.Start("DR_Quest_Warning")
                net.WriteString("Теневой Контракт")
                net.WriteString("У тебя уже есть активный заказ! Сначала заверши или отмени его в меню.")
                net.WriteUInt(1, 4)
            net.Send(p)
            return
        end

        p:SetNWInt("dr_quest_tier", tierID)
        p:SetNWInt("dr_quest_kills", 0)

        local liveRwd = GetLiveDarkroomReward(tierID)
        net.Start("DR_Quest_Warning")
            net.WriteString("Теневой Контракт")
            net.WriteString(string.format("Заказ принят: %s | Награда: %s PTS", QUEST_TIERS[tierID].desc, string.Comma(liveRwd)))
            net.WriteUInt(3, 4)
        net.Send(p)
    end)

    net.Receive("DR_Quest_Cancel", function(len, p)
        if not IsValid(p) then return end
        if not CheckRateLimit(p, "CancelQuest", 0.8) then return end

        if p:GetNWInt("dr_quest_kills", -1) == -1 then return end
        p:SetNWInt("dr_quest_kills", -1)
        p:SetNWInt("dr_quest_tier", 0)

        net.Start("DR_Quest_Warning")
            net.WriteString("Теневой Контракт")
            net.WriteString("Текущий заказ аннулирован. Можно выбрать новый контракт.")
            net.WriteUInt(2, 4)
        net.Send(p)
    end)

    -- Запрещенные классы (только взрывчатка, турели, дроны, техника и проп-килл — без ложных срабатываний на TFA!)
    local EXPLOSIVE_BLACKLIST = {
        "rpg", "grenade", "rocket", "explosive", "launcher", "bomb",
        "missile", "slam", "satchel", "tripmine", "c4", "nuke",
        "turret", "drone", "physgun", "prop_physics", "glide",
        "m203", "smg1_grenade", "npc_turret", "env_explosion"
    }

    hook.Add("OnNPCKilled", "DR_Trk_Kills", function(npc, attacker, inflictor)
        if not IsValid(npc) or not IsValid(attacker) or not attacker:IsPlayer() then return end

        local kills = attacker:GetNWInt("dr_quest_kills", -1)
        if kills == -1 then return end

        local cls = string.lower(tostring(npc:GetClass() or ""))
        if cls == "" or IGNORED_NPCS[cls] then return end

        local tierID = attacker:GetNWInt("dr_quest_tier", 1)
        local tData = QUEST_TIERS[tierID]
        if not tData then return end

        local w = attacker:GetActiveWeapon()
        local wc = IsValid(w) and string.lower(w:GetClass()) or ""
        local ic = IsValid(inflictor) and string.lower(inflictor:GetClass()) or ""

        for i = 1, #EXPLOSIVE_BLACKLIST do
            local bad = EXPLOSIVE_BLACKLIST[i]
            if string.find(wc, bad, 1, true) or string.find(ic, bad, 1, true) then
                if CheckRateLimit(attacker, "ExplosiveWarn", 3) then
                    net.Start("DR_Quest_Warning")
                        net.WriteString("СИСТЕМА БЕЗОПАСНОСТИ")
                        net.WriteString("Использование взрывчатки, турелей, дронов и пропов в контракте запрещено!")
                        net.WriteUInt(1, 4)
                    net.Send(attacker)
                end
                return
            end
        end

        kills = kills + 1
        attacker:SetNWInt("dr_quest_kills", kills)

        -- Мгновенное подтверждение на 1-м убийстве и каждые 10 целей
        if (kills == 1 or kills % 10 == 0) and kills < tData.kills then
            net.Start("DR_Quest_Update")
                net.WriteUInt(kills, 16)
                net.WriteUInt(tierID, 4)
            net.Send(attacker)
        end

        if kills >= tData.kills then
            attacker:SetNWInt("dr_quest_kills", -1)
            attacker:SetNWInt("dr_quest_tier", 0)

            local finalReward = GetLiveDarkroomReward(tierID)
            if attacker.PS_GivePoints then
                pcall(attacker.PS_GivePoints, attacker, finalReward)
            elseif attacker.PS2_AddStandardPoints then
                pcall(attacker.PS2_AddStandardPoints, attacker, finalReward)
            end

            net.Start("DR_Quest_Complete")
                net.WriteString(attacker:Nick())
                net.WriteUInt(finalReward, 32)
            net.Broadcast()
        end
    end)

    function ENT:OnRemove()
        if IsValid(self.WeaponProp) then
            self.WeaponProp:Remove()
        end
    end
end

if CLIENT then
    surface.CreateFont("DR_Neon_Title", {font = "Roboto", size = 72, weight = 800, antialias = true, shadow = true, extended = true})
    surface.CreateFont("DR_Neon_Sub",   {font = "Roboto", size = 32, weight = 600, antialias = true, extended = true})
    surface.CreateFont("DR_UI_Header",  {font = "Roboto", size = 24, weight = 700, antialias = true, extended = true})
    surface.CreateFont("DR_UI_Text",    {font = "Roboto", size = 17, weight = 500, antialias = true, extended = true})
    surface.CreateFont("DR_UI_Btn",     {font = "Roboto", size = 20, weight = 800, antialias = true, extended = true})

    local glowMat    = Material("sprites/glow04_noz")
    local blurMat    = Material("pp/blurscreen")
    local neonCyan   = Color(0, 255, 255)
    local neonRed    = Color(255, 65, 85)
    local neonYellow = Color(255, 200, 0)
    local neonPurple = Color(180, 50, 255)
    local neonGreen  = Color(40, 225, 130)
    local VEC_TAG_UP = Vector(0, 0, 82)

    function ENT:Draw()
        self:DrawModel()

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local distSqr = ply:GetPos():DistToSqr(self:GetPos())
        if distSqr > 160000 then return end

        local p = self:GetPos() + VEC_TAG_UP
        local a = ply:EyeAngles()
        a:RotateAroundAxis(a:Forward(), 90)
        a:RotateAroundAxis(a:Right(), 90)

        local alpha = math.Clamp(255 - (distSqr / 620), 0, 255)
        local pulse = math.abs(math.sin(CurTime() * 3))

        cam.Start3D2D(p, a, 0.07)
            surface.SetDrawColor(0, 150, 255, 100 * pulse * (alpha / 255))
            surface.SetMaterial(glowMat)
            surface.DrawTexturedRect(-200, -50, 400, 150)

            draw.SimpleTextOutlined("ТЕНЕВОЙ РЫНОК", "DR_Neon_Title", 0, -10, Color(0, 255, 255, alpha), 1, 1, 2, Color(0, 0, 0, alpha))
            draw.SimpleTextOutlined("Нажмите [E] для взаимодействия", "DR_Neon_Sub", 0, 55, Color(255, 255, 255, alpha * (0.5 + pulse * 0.5)), 1, 1, 1, Color(0, 0, 0, alpha))
        cam.End3D2D()
    end

    local function CreateNeonFrame(w, h, titleStr)
        if IsValid(DR_Quest_Frame) then DR_Quest_Frame:Remove() end

        local frame = vgui.Create("DFrame")
        DR_Quest_Frame = frame
        frame:SetSize(w, h)
        frame:SetTitle("")
        frame:ShowCloseButton(false)
        frame:Center()
        frame:MakePopup()
        frame:SetAlpha(0)
        frame:AlphaTo(255, 0.18, 0)

        frame.Paint = function(s, fw, fh)
            local x, y = s:LocalToScreen(0, 0)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(blurMat)
            for i = 1, 3 do
                blurMat:SetFloat("$blur", (i / 3) * 4)
                blurMat:Recompute()
                render.UpdateScreenEffectTexture()
                surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
            end

            draw.RoundedBox(8, 0, 0, fw, fh, Color(14, 16, 24, 244))
            draw.RoundedBoxEx(8, 0, 0, fw, 42, Color(10, 12, 18, 252), true, true, false, false)

            surface.SetDrawColor(0, 255, 255, 175)
            surface.DrawRect(0, 40, fw, 2)

            draw.SimpleText(titleStr, "DR_UI_Header", 16, 21, neonCyan, 0, 1)
        end

        local closeBtn = vgui.Create("DButton", frame)
        closeBtn:SetSize(42, 42)
        closeBtn:SetPos(w - 42, 0)
        closeBtn:SetText("X")
        closeBtn:SetFont("DR_UI_Header")
        closeBtn:SetTextColor(Color(255, 255, 255, 140))
        closeBtn.Paint = function(s, bw, bh)
            if s:IsHovered() then
                draw.RoundedBoxEx(8, 0, 0, bw, bh, Color(255, 50, 50, 170), false, true, false, false)
                s:SetTextColor(Color(255, 255, 255, 255))
            else
                s:SetTextColor(Color(255, 255, 255, 140))
            end
        end
        closeBtn.DoClick = function()
            frame:AlphaTo(0, 0.12, 0, function()
                if IsValid(frame) then frame:Remove() end
            end)
        end

        return frame
    end

    net.Receive("DR_SetModel", function()
        local ent = net.ReadEntity()
        local f = CreateNeonFrame(460, 185, "НАСТРОЙКА ДИЛЕРА")

        local txt = vgui.Create("DTextEntry", f)
        txt:Dock(TOP)
        txt:DockMargin(20, 48, 20, 10)
        txt:SetHeight(36)
        txt:SetFont("DR_UI_Text")
        txt:SetPlaceholderText("Например: models/player/gman_high.mdl")
        txt.Paint = function(s, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(28, 32, 42, 255))
            s:DrawTextEntryText(Color(255, 255, 255), Color(0, 150, 255), Color(255, 255, 255))
        end

        local btn = vgui.Create("DButton", f)
        btn:SetText("ПРИМЕНИТЬ МОДЕЛЬ")
        btn:SetFont("DR_UI_Btn")
        btn:Dock(BOTTOM)
        btn:SetHeight(44)
        btn:DockMargin(20, 0, 20, 18)
        btn:SetTextColor(Color(255, 255, 255))
        btn.Paint = function(s, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(0, 150, 255, s:IsHovered() and 215 or 130))
        end
        btn.DoClick = function()
            if string.Trim(txt:GetValue()) ~= "" then
                net.Start("DR_SetModel")
                    net.WriteEntity(ent)
                    net.WriteString(txt:GetValue())
                net.SendToServer()
                f:Close()
            end
        end
    end)

    local function OpenQuestMenu(curKills, curTier)
        local hasActive = (curKills ~= nil and curKills >= 0 and QUEST_TIERS[curTier] ~= nil)
        local frame = CreateNeonFrame(660, hasActive and 590 or 545, "ТЕНЕВОЙ РЫНОК: АКТИВНЫЕ ЗАКАЗЫ")

        local desc = vgui.Create("DLabel", frame)
        desc:Dock(TOP)
        desc:DockMargin(22, 48, 22, 8)
        desc:SetWrap(true)
        desc:SetFont("DR_UI_Text")
        desc:SetTextColor(Color(215, 222, 235))
        desc:SetText("Внимание, боец. Сектор переполнен враждебными NPC. Зачисти периметр и забери награду по актуальной экономике.\nУсловия: разрешено стрелковое оружие и ножи. Взрывчатка, турели, дроны и проп-килл запрещены.")
        desc:SetAutoStretchVertical(true)

        if hasActive then
            local tActive = QUEST_TIERS[curTier]
            local actPnl = vgui.Create("DPanel", frame)
            actPnl:Dock(TOP)
            actPnl:SetTall(82)
            actPnl:DockMargin(20, 4, 20, 8)
            actPnl.Paint = function(_, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Color(22, 34, 48, 230))
                surface.SetDrawColor(neonYellow)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw.SimpleText("АКТИВНЫЙ КОНТРАКТ: " .. tActive.desc, "DR_UI_Text", 14, 12, neonYellow, 0, 0)
                draw.SimpleText(string.format("Прогресс: %d / %d целей  |  Выплата: %s PTS", curKills, tActive.kills, string.Comma(tActive.reward)), "DR_UI_Text", 14, 36, Color(255, 255, 255), 0, 0)
                local frac = math.Clamp(curKills / math.max(1, tActive.kills), 0, 1)
                draw.RoundedBox(3, 14, 62, w - 188, 10, Color(10, 14, 22, 220))
                draw.RoundedBox(3, 14, 62, math.floor((w - 188) * frac), 10, neonGreen)
            end

            local cancelBtn = vgui.Create("DButton", actPnl)
            cancelBtn:Dock(RIGHT)
            cancelBtn:SetWide(156)
            cancelBtn:DockMargin(8, 16, 12, 16)
            cancelBtn:SetText("ОТМЕНИТЬ")
            cancelBtn:SetFont("DR_UI_Btn")
            cancelBtn:SetTextColor(Color(255, 255, 255))
            cancelBtn.Paint = function(s, w, h)
                draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and Color(220, 50, 65, 230) or Color(165, 38, 52, 200))
            end
            cancelBtn.DoClick = function()
                net.Start("DR_Quest_Cancel")
                net.SendToServer()
                frame:Close()
            end
        end

        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:Dock(FILL)
        scroll:DockMargin(20, 6, 20, 16)

        local vbar = scroll:GetVBar()
        vbar:SetWide(6)
        vbar.Paint = function() end
        vbar.btnUp.Paint = function() end
        vbar.btnDown.Paint = function() end
        vbar.btnGrip.Paint = function(s, w, h) draw.RoundedBox(3, 0, 0, w, h, Color(0, 150, 255, 160)) end

        for k, v in ipairs(QUEST_TIERS) do
            local pnl = scroll:Add("DPanel")
            pnl:Dock(TOP)
            pnl:SetHeight(76)
            pnl:DockMargin(0, 0, 4, 8)
            pnl.Paint = function(_, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Color(24, 28, 40, 215))
                surface.SetDrawColor(0, 180, 255, 70)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw.SimpleText(v.desc, "DR_UI_Header", 15, 12, Color(255, 255, 255), 0, 0)
                draw.SimpleText("Выплата: " .. string.Comma(v.reward) .. " PTS", "DR_UI_Text", 15, 44, neonYellow, 0, 0)
            end

            local btn = vgui.Create("DButton", pnl)
            btn:Dock(RIGHT)
            btn:SetWidth(150)
            btn:DockMargin(10, 12, 12, 12)
            btn:SetText(hasActive and (curTier == k and "АКТИВЕН" or "ЗАНЯТ") or "ПРИНЯТЬ")
            btn:SetFont("DR_UI_Btn")
            btn:SetTextColor(Color(255, 255, 255))
            btn:SetEnabled(not hasActive)
            btn.Paint = function(s, w, h)
                if hasActive then
                    draw.RoundedBox(4, 0, 0, w, h, curTier == k and Color(200, 155, 30, 180) or Color(55, 62, 78, 150))
                else
                    draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and Color(0, 230, 110, 220) or Color(0, 155, 70, 180))
                end
            end
            btn.DoClick = function()
                if hasActive then return end
                net.Start("DR_Quest_Accept")
                    net.WriteUInt(k, 4)
                net.SendToServer()
                frame:Close()
            end
        end
    end

    net.Receive("DR_Quest_OpenMenu", function()
        local curKills = net.ReadInt(16)
        local curTier  = net.ReadUInt(4)
        for i = 1, #QUEST_TIERS do
            local rwd = net.ReadUInt(32)
            if rwd and rwd > 0 then QUEST_TIERS[i].reward = rwd end
        end
        OpenQuestMenu(curKills, curTier)
    end)

    net.Receive("DR_Quest_Update", function()
        local kills = net.ReadUInt(16)
        local tier  = net.ReadUInt(4)
        local maxK  = QUEST_TIERS[tier] and QUEST_TIERS[tier].kills or 0

        chat.AddText(neonCyan, "| ", neonYellow, "[Теневой Контракт] ", Color(255, 255, 255), "Прогресс зачистки: ", neonRed, tostring(kills), Color(255, 255, 255), " / ", neonRed, tostring(maxK), Color(255, 255, 255), " целей.")
        surface.PlaySound("buttons/blip1.wav")
    end)

    net.Receive("DR_Quest_Warning", function()
        local title = net.ReadString()
        local text  = net.ReadString()
        local tType = net.ReadUInt(4)

        local col = neonCyan
        if tType == 1 then
            col = neonRed
            surface.PlaySound("buttons/weapon_cant_buy.wav")
        elseif tType == 3 then
            col = neonGreen
            surface.PlaySound("friends/message.wav")
        end

        chat.AddText(col, "| [" .. title .. "] ", Color(225, 232, 245), text)
    end)

    net.Receive("DR_Quest_Complete", function()
        local name   = net.ReadString()
        local reward = net.ReadUInt(32)

        chat.AddText(neonGreen, "==========================================")
        chat.AddText(neonGreen, "| ", neonYellow, "[УСПЕХ] ", Color(255, 255, 255), "Боец ", neonPurple, name)
        chat.AddText(neonGreen, "| ", Color(255, 255, 255), "успешно выполнил контракт Теневого Рынка!")
        chat.AddText(neonGreen, "| ", Color(255, 255, 255), "На счет переведено: ", neonYellow, string.Comma(reward) .. " PTS")
        chat.AddText(neonGreen, "==========================================")

        surface.PlaySound("garrysmod/save_load1.wav")
    end)
end

