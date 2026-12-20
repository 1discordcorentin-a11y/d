-- oink.industries
-- lua source: addons/handcuffs_swep_dedjo/lua/autorun/sh_sa_handcuffs.lua
AddCSLuaFile()

local plyMeta = FindMetaTable("Player")

-- Проверка прав (Супер-админ или временно выданные)
function SA_HasHandcuffsAccess(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    if SERVER then
        return ply.SA_HandcuffsExpireTime and CurTime() < ply.SA_HandcuffsExpireTime
    else
        return ply:GetNW2Bool("SA_HasTempCuffs")
    end
end

if SERVER then
    -- Команда выдачи: !наручники выдача [минуты]
    hook.Add("PlayerSay", "SA_HC_Command", function(ply, text)
        local textLower = string.lower(text)
        if string.StartWith(textLower, "!наручники выдача") then
            if not ply:IsSuperAdmin() then return "" end
            
            local target = ply:GetEyeTrace().Entity
            if not IsValid(target) or not target:IsPlayer() then return "" end
            
            local minStr = string.match(textLower, "!наручники выдача (%d+)")
            local minutes = tonumber(minStr)

            if minutes and minutes > 0 then
                target.SA_HandcuffsExpireTime = CurTime() + (minutes * 60)
                target:SetNW2Bool("SA_HasTempCuffs", true)
                target:Give("weapon_sa_handcuffs")
                target:Give("weapon_sa_key")
                ply:ChatPrint("[Наручники] Доступ выдан " .. target:Nick() .. " на " .. minutes .. " мин.")
            else
                target.SA_HandcuffsExpireTime = nil
                target:SetNW2Bool("SA_HasTempCuffs", false)
                target:StripWeapon("weapon_sa_handcuffs")
                target:StripWeapon("weapon_sa_key")
                ply:ChatPrint("[Наручники] Доступ у " .. target:Nick() .. " изъят.")
            end
            return ""
        end
    end)

    -- ОПТИМИЗАЦИЯ: Легковесный таймер вместо нагрузочного Think
    timer.Create("SA_HC_TimerCheck", 1, 0, function()
        local ct = CurTime()
        for _, ply in ipairs(player.GetAll()) do
            if ply.SA_HandcuffsExpireTime and ct >= ply.SA_HandcuffsExpireTime then
                ply.SA_HandcuffsExpireTime = nil
                ply:SetNW2Bool("SA_HasTempCuffs", false)
                ply:StripWeapon("weapon_sa_handcuffs")
                ply:StripWeapon("weapon_sa_key")
                ply:ChatPrint("[Наручники] Время доступа истекло.")
            end
        end
    end)

    -- Функции ареста
    function plyMeta:SA_Cuff(admin)
        if not IsValid(self) or not self:IsPlayer() then return end
        
        self.SA_OldWeapons = {}
        for _, wep in ipairs(self:GetWeapons()) do
            table.insert(self.SA_OldWeapons, wep:GetClass())
        end
        self:StripWeapons()
        self:Give("weapon_sa_cuffed")
        self:SelectWeapon("weapon_sa_cuffed")
        
        self:SetNW2Bool("SA_IsCuffed", true)
        self.SA_BeforeRun = self:GetRunSpeed()
        self.SA_BeforeWalk = self:GetWalkSpeed()
        self:SetRunSpeed(100) -- Дополнительно замедлен для минимизации багов рассинхрона
        self:SetWalkSpeed(100)
    end

    function plyMeta:SA_Uncuff()
        if not IsValid(self) then return end
        
        self:SetNW2Bool("SA_IsCuffed", false)
        self:SetNW2Entity("SA_DragBy", NULL)
        self:StripWeapon("weapon_sa_cuffed")
        self:SetMoveType(MOVETYPE_WALK)
        
        if self.SA_OldWeapons then
            for _, wepClass in ipairs(self.SA_OldWeapons) do 
                self:Give(wepClass) 
            end
            self.SA_OldWeapons = nil
        end
        
        if self.SA_BeforeRun then self:SetRunSpeed(self.SA_BeforeRun) end
        if self.SA_BeforeWalk then self:SetWalkSpeed(self.SA_BeforeWalk) end
    end
    
    -- АНТИ-АБУЗ: Смерть и возрождение
    hook.Add("PlayerDeath", "SA_HC_Death", function(ply)
        -- Если умирает конвоир: отпускаем задержанных, привязывая их к миру на их текущем месте
        for _, p in ipairs(player.GetAll()) do
            if p:GetNW2Entity("SA_DragBy") == ply then 
                p:SetNW2Entity("SA_DragBy", game.GetWorld())
                p:SetNW2Vector("SA_TiePos", p:GetPos())
            end
        end
        -- Если умирает сам задержанный, он остается в наручниках
    end)

    hook.Add("PlayerSpawn", "SA_HC_Respawn", function(ply)
        if ply:GetNW2Bool("SA_IsCuffed") then
            -- Моментальный возврат статуса и телепортация обратно к конвоиру при возрождении
            timer.Simple(0.1, function()
                if not IsValid(ply) then return end
                ply:StripWeapons()
                ply:Give("weapon_sa_cuffed")
                ply:SelectWeapon("weapon_sa_cuffed")
                ply:SetRunSpeed(100)
                ply:SetWalkSpeed(100)

                local anchor = ply:GetNW2Entity("SA_DragBy")
                local targetPos = nil

                if IsValid(anchor) and anchor:IsPlayer() and anchor:Alive() then
                    targetPos = anchor:GetPos() + anchor:GetForward() * -45
                elseif anchor == game.GetWorld() then
                    targetPos = ply:GetNW2Vector("SA_TiePos")
                end

                if targetPos then
                    ply:SetPos(targetPos)
                end
            end)
        end
    end)

    -- Транспорт: Поиск свободного пассажирского места (поддерживает дочерние энтити сидений)
    local function SA_FindEmptySeat(veh)
        if not IsValid(veh) then return nil end
        if veh:IsVehicle() and not IsValid(veh:GetDriver()) then return veh end
        
        for _, ent in ipairs(veh:GetChildren()) do
            if ent:IsVehicle() and not IsValid(ent:GetDriver()) then return ent end
        end
        
        local parent = veh:GetParent()
        if IsValid(parent) then
            if parent:IsVehicle() and not IsValid(parent:GetDriver()) then return parent end
            for _, ent in ipairs(parent:GetChildren()) do
                if ent:IsVehicle() and not IsValid(ent:GetDriver()) then return ent end
            end
        end
        return nil
    end

    -- Транспорт: Принудительная посадка арестанта, если конвоир сел в машину
    hook.Add("PlayerEnteredVehicle", "SA_HC_VehicleEnter", function(guard, veh, role)
        for _, prisoner in ipairs(player.GetAll()) do
            if prisoner:GetNW2Bool("SA_IsCuffed") and prisoner:GetNW2Entity("SA_DragBy") == guard then
                local seat = SA_FindEmptySeat(veh)
                if IsValid(seat) then
                    prisoner.SA_ForcedVehicleEnter = true
                    prisoner:EnterVehicle(seat)
                    prisoner.SA_ForcedVehicleEnter = false
                end
            end
        end
    end)

    -- АНТИ-АБУЗ: Жесткий контроль физики, Noclip и дистанции
    hook.Add("Think", "SA_HC_HardConstraint", function()
        for _, ply in ipairs(player.GetAll()) do
            if ply:GetNW2Bool("SA_IsCuffed") then
                -- 1. Полная блокировка полета/Noclip через любые админки
                if ply:GetMoveType() == MOVETYPE_NOCLIP then
                    ply:SetMoveType(MOVETYPE_WALK)
                end

                -- 2. Принудительный выброс из транспорта
                if ply:InVehicle() then
                    local anchor = ply:GetNW2Entity("SA_DragBy")
                    -- Выкидываем арестанта, если конвоир вышел из транспорта, умер или пропал
                    if not (IsValid(anchor) and anchor:IsPlayer() and anchor:InVehicle()) then
                        ply:ExitVehicle()
                    end
                    -- Если арестант легально сидит в машине за конвоиром, пропускаем расчет телепортации
                    continue
                end

                -- 3. Жесткая телепортация при попытке побега, отбросе или телепортации
                local anchor = ply:GetNW2Entity("SA_DragBy")
                local targetPos = nil

                if IsValid(anchor) and anchor:IsPlayer() then
                    if anchor:Alive() then
                        targetPos = anchor:GetPos() + anchor:GetForward() * -45
                    else
                        ply:SetNW2Entity("SA_DragBy", game.GetWorld())
                        ply:SetNW2Vector("SA_TiePos", ply:GetPos())
                    end
                elseif anchor == game.GetWorld() then
                    targetPos = ply:GetNW2Vector("SA_TiePos")
                end

                if targetPos then
                    local distSqr = ply:GetPos():DistToSqr(targetPos)
                    -- Если дистанция превышает 150 юнитов (150^2 = 22500)
                    if distSqr > 22500 then
                        ply:SetPos(targetPos)
                        ply:SetVelocity(Vector(0, 0, 0)) -- Обнуление инерции
                    end
                end
            end
        end
    end)

    -- АНТИ-АБУЗ: Запрет на консольную команду суицида
    hook.Add("CanPlayerSuicide", "SA_HC_NoSuicide", function(ply)
        if ply:GetNW2Bool("SA_IsCuffed") then return false end
    end)

    -- АНТИ-АБУЗ: Запрет выдачи оружия при смене профессии в DarkRP
    hook.Add("PlayerLoadout", "SA_HC_Loadout", function(ply)
        if ply:GetNW2Bool("SA_IsCuffed") then return true end
    end)
    
    -- АНТИ-АБУЗ: Блокировка подбора оружия с пола
    hook.Add("PlayerCanPickupWeapon", "SA_HC_NoPickup", function(ply, wep)
        if ply:GetNW2Bool("SA_IsCuffed") and wep:GetClass() ~= "weapon_sa_cuffed" then
            return false
        end
    end)

    -- АНТИ-АБУЗ: Блокировка переключения на любое оружие кроме наручников
    hook.Add("PlayerSwitchWeapon", "SA_HC_NoSwitch", function(ply, oldWep, newWep)
        if ply:GetNW2Bool("SA_IsCuffed") and newWep:GetClass() ~= "weapon_sa_cuffed" then
            return true -- Возврат true блокирует смену
        end
    end)
end

-- Блокировка действий (Билд-мод, спавн, тулган, транспорт, взаимодействие)
local function BlockCuffed(ply)
    if IsValid(ply) and ply:GetNW2Bool("SA_IsCuffed") then return false end
end
hook.Add("PlayerSpawnProp", "SA_HC_B1", BlockCuffed)
hook.Add("PlayerSpawnVehicle", "SA_HC_B2", BlockCuffed)
hook.Add("PlayerSpawnNPC", "SA_HC_B3", BlockCuffed)
hook.Add("PlayerSpawnSWEP", "SA_HC_B4", BlockCuffed)
hook.Add("PlayerSpawnSENT", "SA_HC_B5", BlockCuffed)
hook.Add("CanTool", "SA_HC_B6", BlockCuffed)
hook.Add("PlayerNoClip", "SA_HC_B7", BlockCuffed)

-- Запрет самостоятельной посадки в транспорт, но разрешение для скриптовой привязки
hook.Add("CanPlayerEnterVehicle", "SA_HC_B8", function(ply, veh, role)
    if ply:GetNW2Bool("SA_IsCuffed") then
        if ply.SA_ForcedVehicleEnter then return true end
        return false 
    end
end)

hook.Add("PlayerUse", "SA_HC_B9", BlockCuffed)

-- Движение (Плавное следование и привязка)
hook.Add("SetupMove", "SA_HC_Move", function(ply, mvd, cmd)
    if not ply:GetNW2Bool("SA_IsCuffed") then return end
    
    -- Блокировка управления
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_DUCK)
    cmd:RemoveKey(IN_USE)
    
    -- Если арестант сидит в машине, отключаем притягивание
    if ply:InVehicle() then return end
    
    local anchor = ply:GetNW2Entity("SA_DragBy")
    local targetPos = nil

    if IsValid(anchor) and anchor:IsPlayer() then
        targetPos = anchor:GetPos() + anchor:GetForward() * -45
    elseif anchor == game.GetWorld() then
        targetPos = ply:GetNW2Vector("SA_TiePos")
    end

    if targetPos then
        local maxDist = (anchor == game.GetWorld()) and 50 or 70
        local dist = mvd:GetOrigin():Distance(targetPos)
        if dist > maxDist then
            local dir = (targetPos - mvd:GetOrigin()):GetNormalized()
            mvd:SetVelocity(dir * math.Clamp(dist * 6, 100, 400))
        end
    end
end)
