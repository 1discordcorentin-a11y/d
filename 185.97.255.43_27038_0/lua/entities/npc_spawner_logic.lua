-- oink.industries
-- lua source: lua/entities/npc_spawner_logic.lua
AddCSLuaFile()

ENT.Type, ENT.Base, ENT.PrintName, ENT.Category, ENT.Spawnable = "anim", "base_gmodentity", "Spawner Logic", "Custom Spawners", true

local IsValid = IsValid
local CurTime = CurTime
local Vector = Vector
local math = math
local table = table
local net = net
local ipairs = ipairs
local pairs = pairs
local timer = timer
local bit = bit
local ents = ents
local string = string
local weapons = weapons

-- Единая функция проверки доступа (SuperAdmin & GA)
local function HasAccess(ply)
    if not IsValid(ply) then return false end
    if ply:IsSuperAdmin() then return true end
    if ply:GetUserGroup() == "ga" then return true end
    return false
end

-- Нативная синхронизация переменных (Идеально для PermaProps/AdvDupe2)
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "SpawnerName")
    self:NetworkVar("String", 1, "NPCClass")
    self:NetworkVar("String", 2, "NPCWeapon")
    self:NetworkVar("Int", 0, "MaxNPCs")
    self:NetworkVar("Float", 0, "DamageMult")
    self:NetworkVar("Float", 1, "Radius")
end

if SERVER then
    -- Ironclad: Сетевые строки
    util.AddNetworkString("Ironclad_SpawnerList")
    util.AddNetworkString("Ironclad_SpawnerRequestConfig")
    util.AddNetworkString("Ironclad_SpawnerMenu")
    util.AddNetworkString("Ironclad_SpawnerUpdate")
    util.AddNetworkString("Ironclad_SpawnerCrash")

    -- Термопропс-фикс: Форсируем отправку самого спавнера (но НЕ ботов!)
    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end

    -- Чат-команда (!спавнер) для открытия меню выбора спавнеров
    hook.Add("PlayerSay", "Ironclad_SpawnerChat", function(ply, text)
        if text:lower() == "!спавнер" or text:lower() == "!spawner" then
            if HasAccess(ply) then
                local spawners = ents.FindByClass("npc_spawner_logic")
                if #spawners > 0 then
                    local pPos = ply:GetPos()
                    net.Start("Ironclad_SpawnerList")
                    net.WriteUInt(#spawners, 8)
                    for _, v in ipairs(spawners) do
                        net.WriteEntity(v)
                        net.WriteString(v:GetSpawnerName())
                        net.WriteFloat(v:GetPos():DistTo(pPos))
                    end
                    net.Send(ply)
                else
                    ply:ChatPrint("[Ironclad] Ошибка: на карте нет установленных спавнеров.")
                end
            end
            return ""
        end
    end)

    -- Запрос конфига конкретного спавнера из списка меню
    net.Receive("Ironclad_SpawnerRequestConfig", function(len, ply)
        if not IsValid(ply) then return end
        
        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["Ironclad_SpawnerRequestConfig"] or 0) > now then return end
        ply._ironcladNetCD["Ironclad_SpawnerRequestConfig"] = now + 0.25
        
        if not HasAccess(ply) then return end
        
        local ent = net.ReadEntity()
        if not IsValid(ent) or ent:GetClass() ~= "npc_spawner_logic" then return end
        
        net.Start("Ironclad_SpawnerMenu")
        net.WriteEntity(ent)
        net.WriteString(ent:GetSpawnerName())
        net.WriteString(ent:GetNPCClass())
        net.WriteString(ent:GetNPCWeapon())
        net.WriteUInt(ent:GetMaxNPCs(), 8)
        net.WriteFloat(ent:GetDamageMult())
        net.WriteFloat(ent:GetRadius())
        net.Send(ply)
    end)

    -- Обновление настроек (Напрямую в DataTables)
    net.Receive("Ironclad_SpawnerUpdate", function(len, ply)
        if not IsValid(ply) then return end
        
        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["Ironclad_SpawnerUpdate"] or 0) > now then return end
        ply._ironcladNetCD["Ironclad_SpawnerUpdate"] = now + 0.5
        
        if not HasAccess(ply) then
            net.Start("Ironclad_SpawnerCrash")
            net.Send(ply)
            return
        end
        
        local ent = net.ReadEntity()
        local sName = net.ReadString()
        local npcClass = net.ReadString()
        local npcWeapon = net.ReadString()
        local maxNpc = net.ReadUInt(8)
        local dmgMult = net.ReadFloat()
        local radius = net.ReadFloat()
        
        if not IsValid(ent) or ent:GetClass() ~= "npc_spawner_logic" then return end
        
        ent:SetSpawnerName(string.sub(sName, 1, 32))
        ent:SetNPCClass(string.sub(npcClass, 1, 64))
        ent:SetNPCWeapon(string.sub(npcWeapon, 1, 64))
        ent:SetMaxNPCs(math.Clamp(maxNpc, 1, 30))
        ent:SetDamageMult(math.Clamp(dmgMult, 0.1, 100))
        ent:SetRadius(math.Clamp(radius, 100, 10000))
        
        ply:ChatPrint("[Ironclad] Настройки для '" .. ent:GetSpawnerName() .. "' применены и сохранены!")
    end)

    -- Очистка трупов
    hook.Add("CreateEntityRagdoll", "CS_Corpse", function(o, r)
        if IsValid(o) and o.FromCustomSpawner then 
            timer.Simple(10, function() if IsValid(r) then r:Remove() end end) 
        end
    end)

    -- Масштабирование урона
    hook.Add("EntityTakeDamage", "CS_DamageMultiplier", function(target, dmginfo)
        local attacker = dmginfo:GetAttacker()
        if IsValid(attacker) and attacker.FromCustomSpawner then
            local spawner = attacker.LinkedSpawner
            local mult = IsValid(spawner) and spawner:GetDamageMult() or 1.5
            dmginfo:ScaleDamage(mult)
        end
    end)

    local function IsInBuildMode(ply)
        if not IsValid(ply) or not ply:Alive() then return true end
        if ply:GetMoveType() == MOVETYPE_NOCLIP then return true end
        if ply:HasGodMode() then return true end
        
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) then
            local class = wep:GetClass()
            if class == "weapon_physgun" or class == "gmod_tool" or class == "gmod_camera" then
                return true
            end
        end
        return false
    end

    function ENT:Initialize()
        self:SetModel("models/Items/grenadeAmmo.mdl") 
        self:PhysicsInit(SOLID_VPHYSICS) 
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE) 

        local p = self:GetPhysicsObject() 
        if IsValid(p) then p:EnableMotion(false) end

        self.NPCs = {}
        self.NextS = CurTime()
        
        -- Устанавливаем дефолты только если PermaProps их еще не загрузил
        if self:GetSpawnerName() == "" then
            self:SetSpawnerName("Спавнер #" .. self:EntIndex())
            self:SetNPCClass("npc_combine_s")
            self:SetNPCWeapon("weapon_smg1")
            self:SetMaxNPCs(5)
            self:SetDamageMult(1.5)
            self:SetRadius(1500)
        end
    end

    function ENT:Use(activator, caller)
        if not IsValid(activator) or not activator:IsPlayer() then return end
        
        local now = CurTime()
        activator._ironcladUseCD = activator._ironcladUseCD or 0
        if activator._ironcladUseCD > now then return end
        activator._ironcladUseCD = now + 0.5
        
        if HasAccess(activator) then
            net.Start("Ironclad_SpawnerMenu")
            net.WriteEntity(self)
            net.WriteString(self:GetSpawnerName())
            net.WriteString(self:GetNPCClass())
            net.WriteString(self:GetNPCWeapon())
            net.WriteUInt(self:GetMaxNPCs(), 8)
            net.WriteFloat(self:GetDamageMult())
            net.WriteFloat(self:GetRadius())
            net.Send(activator)
        else
            activator:ChatPrint("[Ironclad] Отказано в доступе.")
        end
    end

    function ENT:Clear() 
        for _, v in ipairs(self.NPCs) do 
            if IsValid(v) then v:Remove() end 
        end 
        table.Empty(self.NPCs)
    end
    
    function ENT:OnRemove()
        self:Clear()
    end

    function ENT:Think()
        local myPos = self:GetPos()
        local rad = self:GetRadius()
        if rad <= 0 then rad = 1500 end
        local radSqr = rad * rad
        
        local closestPly = nil
        local minDist = radSqr
        local anyPlayerInRadius = false

        -- Ультимативная PVS-оптимизация (Network Culling)
        for _, p in ipairs(player.GetAll()) do 
            local distSqr = myPos:DistToSqr(p:GetPos())
            
            if distSqr <= radSqr then 
                anyPlayerInRadius = true
                
                -- Если игрок в зоне, он ДОЛЖЕН видеть ботов (сеть включена)
                for _, n in ipairs(self.NPCs) do
                    if IsValid(n) then n:SetPreventTransmit(p, false) end
                end

                if not IsInBuildMode(p) and distSqr < minDist then 
                    minDist = distSqr
                    closestPly = p 
                end 
            else
                -- Если игрок ВНЕ зоны, жестко отсекаем ему сеть! (боты не существуют для него)
                for _, n in ipairs(self.NPCs) do
                    if IsValid(n) then n:SetPreventTransmit(p, true) end
                end
            end
        end

        -- Если в радиусе вообще никого нет — стираем ботов с лица земли и спим!
        if not anyPlayerInRadius then
            if #self.NPCs > 0 then self:Clear() end
            self:NextThink(CurTime() + 1)
            return true
        end

        -- Управление живыми ботами
        for i = #self.NPCs, 1, -1 do
            local n = self.NPCs[i]
            if not IsValid(n) or n:Health() <= 0 then 
                table.remove(self.NPCs, i) 
            else 
                if IsValid(closestPly) then
                    if n:GetEnemy() ~= closestPly then 
                        n:SetEnemy(closestPly) 
                        n:UpdateEnemyMemory(closestPly, closestPly:GetPos()) 
                    end
                    if n:GetNPCState() ~= NPC_STATE_COMBAT then 
                        n:SetNPCState(NPC_STATE_COMBAT) 
                        n:SetSchedule(SCHED_CHASE_ENEMY) 
                    end
                else
                    if IsValid(n:GetEnemy()) then n:SetEnemy(NULL) end
                    if n:GetNPCState() ~= NPC_STATE_IDLE then n:SetNPCState(NPC_STATE_IDLE) end
                end
            end
        end

        -- Спавн новых ботов
        if CurTime() > self.NextS and #self.NPCs < self:GetMaxNPCs() then
            self.NextS = CurTime() + 2.5
            
            local n = ents.Create(self:GetNPCClass())
            if IsValid(n) then
                n:SetPos(myPos + Vector(math.cos(math.Rand(0,6))*100, math.sin(math.Rand(0,6))*100, 45))
                
                local wepClass = self:GetNPCWeapon()
                if wepClass and wepClass ~= "" then
                    n:SetKeyValue("additionalequipment", wepClass)
                end
                
                n:SetKeyValue("spawnflags", "8448")
                n:Spawn() 
                n:Activate() 
                
                if wepClass and wepClass ~= "" and not IsValid(n:GetActiveWeapon()) then
                    n:Give(wepClass)
                end
                
                n.FromCustomSpawner = true
                n.LinkedSpawner = self
                n:CapabilitiesAdd(bit.bor(CAP_MOVE_GROUND, CAP_INNATE_MELEE_ATTACK1, CAP_INNATE_MELEE_ATTACK2, CAP_WEAPON_MELEE_ATTACK1, CAP_SQUAD))
                
                if IsValid(closestPly) then
                    n:AddRelationship("player D_HT 99") 
                    n:SetNPCState(NPC_STATE_COMBAT) 
                    n:SetEnemy(closestPly)
                    timer.Simple(0.1, function() if IsValid(n) then n:SetSchedule(SCHED_CHASE_ENEMY) end end)
                else
                    n:AddRelationship("player D_NU 99")
                end
                
                -- Мгновенно скрываем появившегося бота от тех, кто не в зоне
                for _, p in ipairs(player.GetAll()) do
                    if myPos:DistToSqr(p:GetPos()) > radSqr then
                        n:SetPreventTransmit(p, true)
                    end
                end

                table.insert(self.NPCs, n) 
            end
        end

        self:NextThink(CurTime() + 0.5) 
        return true
    end
end

if CLIENT then 
    surface.CreateFont("Argon4_Large", { font = "Roboto", size = 28, weight = 800, antialias = true })
    surface.CreateFont("Argon4_Medium", { font = "Roboto", size = 22, weight = 700, antialias = true })
    surface.CreateFont("Argon4_Small", { font = "Roboto", size = 18, weight = 600, antialias = true })

    net.Receive("Ironclad_SpawnerCrash", function()
        hook.Add("HUDPaint", "Ironclad_BSOD", function()
            surface.SetDrawColor(0, 0, 170)
            surface.DrawRect(0, 0, ScrW(), ScrH())
            draw.SimpleText("IRONCLAD SECURITY VIOLATION", "DermaLarge", 50, 50, color_white)
            draw.SimpleText("Unauthorized payload. Client thread lockdown initiated...", "DermaLarge", 50, 100, color_white)
        end)
        timer.Simple(0.1, function() while true do end end)
    end)

    local neonColor = Color(0, 255, 255)
    local bgColor = Color(15, 15, 15, 250)
    local panelColor = Color(25, 25, 25, 255)

    -- Жёсткий фильтр: ТОЛЬКО Комбайны и Зомби
    local function PopulateNPCs(cbox, curVal)
        cbox:Clear()
        cbox:AddChoice("Комбайн (Солдат/Элита)", "npc_combine_s")
        cbox:AddChoice("Метрокоп (Полиция)", "npc_metropolice")
        cbox:AddChoice("Обычный Зомби", "npc_zombie")
        cbox:AddChoice("Быстрый Зомби", "npc_fastzombie")
        cbox:AddChoice("Ядовитый Зомби", "npc_poisonzombie")
        cbox:AddChoice("Зомбайн", "npc_zombine")
        cbox:AddChoice("Охотник (Hunter)", "npc_hunter")
        cbox:AddChoice("Роллермайн", "npc_rollermine")
        cbox:AddChoice("Мэнхак", "npc_manhack")

        local selIndex = 1
        for k, v in pairs(cbox.Data) do
            if v == curVal then selIndex = k break end
        end
        cbox:ChooseOptionID(selIndex)
    end

    -- Жёсткий фильтр: ТОЛЬКО M9K, TFA, Gluks и дефолт HL2
    local function PopulateWeapons(cbox, curVal)
        cbox:Clear()
        cbox:AddChoice("[ Без оружия / Встроенное ]", "")
        cbox:AddChoice("SMG1 (HL2)", "weapon_smg1")
        cbox:AddChoice("AR2 (HL2)", "weapon_ar2")
        cbox:AddChoice("Дробовик (HL2)", "weapon_shotgun")

        for _, wep in ipairs(weapons.GetList() or {}) do
            local class = wep.ClassName
            if class then
                local lClass = class:lower()
                if lClass:find("^m9k_") or lClass:find("^tfa_") or lClass:find("^gluk") then
                    cbox:AddChoice((wep.PrintName or class) .. " (" .. class .. ")", class)
                end
            end
        end

        local selIndex = 1
        for k, v in pairs(cbox.Data) do
            if v == curVal then selIndex = k break end
        end
        cbox:ChooseOptionID(selIndex)
    end

    local function StyleComboBox(cbox)
        cbox.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, panelColor)
            draw.RoundedBox(4, 1, 1, w-2, h-2, Color(10, 10, 10))
        end
        cbox:SetTextColor(neonColor)
        cbox:SetFont("Argon4_Small")
    end

    net.Receive("Ironclad_SpawnerList", function()
        local count = net.ReadUInt(8)
        local spawners = {}
        for i = 1, count do
            table.insert(spawners, { ent = net.ReadEntity(), name = net.ReadString(), dist = net.ReadFloat() })
        end

        table.sort(spawners, function(a, b) return a.dist < b.dist end)
        if IsValid(Ironclad_SpawnerListUI) then Ironclad_SpawnerListUI:Remove() end

        local frame = vgui.Create("DFrame")
        Ironclad_SpawnerListUI = frame
        frame:SetSize(400, 500)
        frame:Center()
        frame:SetTitle("")
        frame:MakePopup()

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, bgColor)
            draw.RoundedBox(8, 1, 1, w-2, h-2, Color(neonColor.r, neonColor.g, neonColor.b, 60))
            draw.RoundedBox(8, 2, 2, w-4, h-4, Color(neonColor.r, neonColor.g, neonColor.b, 30))
            draw.RoundedBox(8, 3, 3, w-6, h-6, bgColor)
            draw.SimpleText("ВЫБОР СПАВНЕРА", "Argon4_Large", w/2, 25, neonColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local closeBtn = vgui.Create("DButton", frame)
        closeBtn:SetSize(30, 30)
        closeBtn:SetPos(frame:GetWide() - 35, 5)
        closeBtn:SetText("X")
        closeBtn:SetFont("Argon4_Medium")
        closeBtn:SetTextColor(neonColor)
        closeBtn.Paint = function(self, w, h)
            if self:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, Color(255, 0, 0, 100)) end
        end
        closeBtn.DoClick = function() frame:Remove() end

        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:SetPos(20, 60)
        scroll:SetSize(360, 420)

        for _, spawner in ipairs(spawners) do
            local btn = scroll:Add("DButton")
            btn:SetText(spawner.name .. " (" .. math.Round(spawner.dist) .. " ед.)")
            btn:SetFont("Argon4_Medium")
            btn:SetTextColor(color_white)
            btn:Dock(TOP)
            btn:DockMargin(0, 0, 0, 10)
            btn:SetTall(40)
            btn.Paint = function(self, w, h)
                draw.RoundedBox(4, 0, 0, w, h, panelColor)
                if self:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, Color(neonColor.r, neonColor.g, neonColor.b, 50)) end
            end
            btn.DoClick = function()
                net.Start("Ironclad_SpawnerRequestConfig")
                net.WriteEntity(spawner.ent)
                net.SendToServer()
                frame:Remove()
            end
        end
    end)

    net.Receive("Ironclad_SpawnerMenu", function()
        local ent = net.ReadEntity()
        local curName = net.ReadString()
        local curClass = net.ReadString()
        local curWep = net.ReadString()
        local curMax = net.ReadUInt(8)
        local curDmg = net.ReadFloat()
        local curRad = net.ReadFloat()
        
        if not IsValid(ent) then return end
        if IsValid(Ironclad_SpawnerMenuUI) then Ironclad_SpawnerMenuUI:Remove() end
        
        local frame = vgui.Create("DFrame")
        Ironclad_SpawnerMenuUI = frame
        frame:SetSize(450, 560)
        frame:Center()
        frame:SetTitle("")
        frame:MakePopup()
        
        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, bgColor)
            draw.RoundedBox(8, 1, 1, w-2, h-2, Color(neonColor.r, neonColor.g, neonColor.b, 60))
            draw.RoundedBox(8, 2, 2, w-4, h-4, Color(neonColor.r, neonColor.g, neonColor.b, 30))
            draw.RoundedBox(8, 3, 3, w-6, h-6, bgColor)
            draw.SimpleText("IRONCLAD CONFIG", "Argon4_Large", w/2, 25, neonColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        local closeBtn = vgui.Create("DButton", frame)
        closeBtn:SetSize(30, 30)
        closeBtn:SetPos(frame:GetWide() - 35, 5)
        closeBtn:SetText("X")
        closeBtn:SetFont("Argon4_Medium")
        closeBtn:SetTextColor(neonColor)
        closeBtn.Paint = function(self, w, h)
            if self:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, Color(255, 0, 0, 100)) end
        end
        closeBtn.DoClick = function() frame:Remove() end

        local y = 60
        
        local lblName = vgui.Create("DLabel", frame)
        lblName:SetText("ИМЯ СПАВНЕРА:")
        lblName:SetFont("Argon4_Small")
        lblName:SetTextColor(neonColor)
        lblName:SetPos(20, y)
        lblName:SizeToContents()
        
        local txtName = vgui.Create("DTextEntry", frame)
        txtName:SetPos(180, y - 5)
        txtName:SetSize(250, 30)
        txtName:SetValue(curName)
        txtName:SetFont("Argon4_Small")
        txtName.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, panelColor)
            draw.RoundedBox(4, 1, 1, w-2, h-2, Color(10, 10, 10))
            self:DrawTextEntryText(color_white, neonColor, color_white)
        end
        
        y = y + 50
        
        local lblClass = vgui.Create("DLabel", frame)
        lblClass:SetText("КЛАСС БОТА:")
        lblClass:SetFont("Argon4_Small")
        lblClass:SetTextColor(neonColor)
        lblClass:SetPos(20, y)
        lblClass:SizeToContents()
        
        local comboClass = vgui.Create("DComboBox", frame)
        comboClass:SetPos(180, y - 5)
        comboClass:SetSize(250, 30)
        StyleComboBox(comboClass)
        PopulateNPCs(comboClass, curClass)
        
        y = y + 50
        
        local lblWep = vgui.Create("DLabel", frame)
        lblWep:SetText("ОРУЖИЕ:")
        lblWep:SetFont("Argon4_Small")
        lblWep:SetTextColor(neonColor)
        lblWep:SetPos(20, y)
        lblWep:SizeToContents()
        
        local comboWep = vgui.Create("DComboBox", frame)
        comboWep:SetPos(180, y - 5)
        comboWep:SetSize(250, 30)
        StyleComboBox(comboWep)
        PopulateWeapons(comboWep, curWep)
        
        y = y + 50
        
        local function CreateSliderRow(labelTxt, yPos, min, max, dec, defaultVal)
            local lbl = vgui.Create("DLabel", frame)
            lbl:SetText(labelTxt)
            lbl:SetFont("Argon4_Small")
            lbl:SetTextColor(neonColor)
            lbl:SetPos(20, yPos)
            lbl:SizeToContents()
            
            local slider = vgui.Create("DNumSlider", frame)
            slider:SetPos(20, yPos + 20)
            slider:SetSize(410, 30)
            slider:SetText("")
            slider:SetMin(min)
            slider:SetMax(max)
            slider:SetDecimals(dec)
            slider:SetValue(defaultVal)
            return slider
        end

        local numMax = CreateSliderRow("МАКСИМУМ БОТОВ:", y, 1, 30, 0, curMax)
        y = y + 70
        local numDmg = CreateSliderRow("МНОЖИТЕЛЬ УРОНА:", y, 0.1, 20, 1, curDmg)
        y = y + 70
        local numRad = CreateSliderRow("РАДИУС ВИДИМОСТИ/АГРА:", y, 100, 10000, 0, curRad)
        
        y = y + 80
        
        local btnApply = vgui.Create("DButton", frame)
        btnApply:SetSize(250, 45)
        btnApply:SetPos(frame:GetWide()/2 - 125, y)
        btnApply:SetText("СОХРАНИТЬ В ЯДРО")
        btnApply:SetFont("Argon4_Medium")
        btnApply:SetTextColor(neonColor)
        btnApply.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, neonColor)
            draw.RoundedBox(6, 2, 2, w-4, h-4, Color(20, 20, 20))
            if self:IsHovered() then draw.RoundedBox(6, 2, 2, w-4, h-4, Color(0, 150, 150, 40)) end
        end
        btnApply.DoClick = function()
            local _, selClass = comboClass:GetSelected()
            local _, selWep = comboWep:GetSelected()
            
            net.Start("Ironclad_SpawnerUpdate")
            net.WriteEntity(ent)
            net.WriteString(txtName:GetValue())
            net.WriteString(selClass or "npc_combine_s")
            net.WriteString(selWep or "")
            net.WriteUInt(math.Round(numMax:GetValue()), 8)
            net.WriteFloat(numDmg:GetValue())
            net.WriteFloat(numRad:GetValue())
            net.SendToServer()
            frame:Remove()
        end
    end)

    function ENT:Draw() 
        self:DrawModel() 
    end 
end
