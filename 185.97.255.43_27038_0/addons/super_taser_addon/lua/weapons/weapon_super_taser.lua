-- oink.industries
-- lua source: addons/super_taser_addon/lua/weapons/weapon_super_taser.lua
AddCSLuaFile()

SWEP.PrintName = "Тайзер Администратора"
SWEP.Category = "Admin Weapons"
SWEP.Author = "Dedjo"
SWEP.Instructions = "ЛКМ: Выстрелить электрическим лучом (стан на 5 сек).\nСупер-админ может написать в чат: !тайзер выдача <минуты> смотря на игрока."

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/v_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Primary.Delay = 1.5

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("pistol")
end

-- Удаляем оружие, если его выкидывают (защита от дюпа/передачи)
function SWEP:OnDrop()
    self:Remove()
end

-- Проверка при подборе: если не супер-админ и не имеет активного временного доступа
function SWEP:Equip(newOwner)
    if IsValid(newOwner) and not newOwner:IsSuperAdmin() then
        local isTempUser = newOwner.HasTempTaser and newOwner.TempTaserExpiry and newOwner.TempTaserExpiry > CurTime()
        if not isTempUser then
            SafeRemoveEntity(self)
        end
    end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    -- Проверка на права (Супер-админ или временно выданный доступ)
    local isTempUser = owner.HasTempTaser and owner.TempTaserExpiry and owner.TempTaserExpiry > CurTime()
    if not owner:IsSuperAdmin() and not isTempUser then return end

    self:ShootEffects() -- Анимация отдачи оружия

    -- Проигрываем звуки выстрела
    self:EmitSound("ambient/energy/zap4.wav", 75, 100, 1, CHAN_WEAPON)
    self:EmitSound("weapons/physcannon/superphys_small_zap1.wav", 75, 100, 1, CHAN_ITEM)

    -- Включаем лагокомпенсацию для точного попадания по движущимся целям
    if SERVER then owner:LagCompensation(true) end

    -- Используем TraceHull (объемный луч), чтобы попадать даже "краешком"
    local tr = util.TraceHull({
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + (owner:GetAimVector() * 10000),
        filter = owner,
        mins = Vector(-15, -15, -15),
        maxs = Vector(15, 15, 15),
        mask = MASK_SHOT_HULL
    })

    -- Выключаем лагокомпенсацию
    if SERVER then owner:LagCompensation(false) end

    -- Визуальные эффекты луча
    if IsFirstTimePredicted() then
        local effectdata = EffectData()
        effectdata:SetOrigin(tr.HitPos)
        effectdata:SetStart(owner:GetShootPos())
        effectdata:SetAttachment(1)
        effectdata:SetEntity(self)
        util.Effect("ToolTracer", effectdata)

        local impact = EffectData()
        impact:SetOrigin(tr.HitPos)
        impact:SetNormal(tr.HitNormal)
        util.Effect("StunstickImpact", impact)
    end

    if CLIENT then return end

    local target = tr.Entity
    local targetsToStun = {}

    if IsValid(target) then
        -- Если попали напрямую в игрока
        if target:IsPlayer() then
            table.insert(targetsToStun, target)
        else
            -- Если попали в транспорт или его проп (вертолеты, машины)
            for _, ply in ipairs(player.GetAll()) do
                if ply:InVehicle() then
                    local veh = ply:GetVehicle()
                    if IsValid(veh) then
                        -- Проверяем связь пропов (сама машина, родительский каркас или дочерние объекты)
                        local parent = veh:GetParent()
                        local targetParent = target:GetParent()
                        
                        if target == veh or target == parent or (parent and target == parent:GetParent()) or targetParent == veh or (targetParent and targetParent == parent) then
                            table.insert(targetsToStun, ply)
                        end
                    end
                end
            end
        end

        -- Применяем эффекты ко всем найденным целям
        for _, ply in ipairs(targetsToStun) do
            if IsValid(ply) and ply:IsPlayer() then
                
                -- Выкидываем из транспорта, если игрок внутри
                if ply:InVehicle() then
                    ply:ExitVehicle()
                end
                
                ply:Freeze(true)
                ply:EmitSound("ambient/energy/zap1.wav")

                local timerBaseName = "TaserEffect_" .. ply:EntIndex()

                -- Удаляем старые таймеры, чтобы избежать бага с ранней разморозкой при повторном выстреле
                timer.Remove(timerBaseName .. "_sparks")
                timer.Remove(timerBaseName .. "_unfreeze")

                -- Искры и молнии по телу 5 секунд
                timer.Create(timerBaseName .. "_sparks", 0.5, 10, function()
                    if IsValid(ply) then
                        local ed = EffectData()
                        ed:SetEntity(ply)
                        ed:SetMagnitude(5)
                        ed:SetScale(1.5)
                        ed:SetRadius(3)
                        util.Effect("TeslaHitBoxes", ed)
                        ply:EmitSound("ambient/energy/zap" .. math.random(1, 3) .. ".wav", 75, math.random(90, 110))
                    end
                end)

                -- Разморозка через 5 секунд
                timer.Create(timerBaseName .. "_unfreeze", 5, 1, function()
                    if IsValid(ply) then
                        ply:Freeze(false)
                    end
                end)
            end
        end
    end
end

if SERVER then
    -- Хук выдачи тайзера при спавне
    hook.Add("PlayerLoadout", "GiveSuperAdminTaser", function(ply)
        -- Выдаем супер-админам или тем, у кого ещё не истекло время временного пользования
        local isTempUser = ply.HasTempTaser and ply.TempTaserExpiry and ply.TempTaserExpiry > CurTime()
        
        if ply:IsSuperAdmin() or isTempUser then
            timer.Simple(0.1, function()
                if IsValid(ply) then
                    if ply:HasWeapon("weapon_pistol") then
                        ply:StripWeapon("weapon_pistol")
                    end
                    ply:Give("weapon_super_taser")
                end
            end)
        end
    end)

    -- Чат-команда для временной выдачи тайзера
    hook.Add("PlayerSay", "TaserGiveCommand", function(ply, text)
        local args = string.Explode(" ", text)
        local cmd1 = string.lower(args[1] or "")
        local cmd2 = string.lower(args[2] or "")

        -- Проверяем команду "!тайзер выдача"
        if cmd1 == "!тайзер" and cmd2 == "выдача" then
            if not ply:IsSuperAdmin() then
                ply:ChatPrint("У вас нет прав для использования этой команды.")
                return ""
            end

            local mins = tonumber(args[3])
            if not mins or mins <= 0 then
                ply:ChatPrint("Ошибка. Правильное использование: !тайзер выдача <минуты>")
                return ""
            end

            -- Используем объемный луч и для выдачи прав, чтобы легче было попасть в цель
            local tr = util.TraceHull({
                start = ply:GetShootPos(),
                endpos = ply:GetShootPos() + (ply:GetAimVector() * 10000),
                filter = ply,
                mins = Vector(-15, -15, -15),
                maxs = Vector(15, 15, 15),
                mask = MASK_SHOT_HULL
            })
            
            local target = tr.Entity

            if IsValid(target) and target:IsPlayer() then
                local steamID = target:SteamID64() or ("BOT_" .. target:EntIndex())
                
                -- Записываем временные данные игроку
                target.HasTempTaser = true
                target.TempTaserExpiry = CurTime() + (mins * 60)
                
                -- Выдаем оружие сразу
                target:Give("weapon_super_taser")
                
                ply:ChatPrint("Вы выдали тайзер игроку " .. target:Nick() .. " на " .. mins .. " мин.")
                target:ChatPrint("Вам выдан тайзер на " .. mins .. " мин. По истечении времени он исчезнет.")

                -- Запускаем таймер на автоматическое изъятие
                timer.Create("RevokeTaser_" .. steamID, mins * 60, 1, function()
                    if IsValid(target) then
                        target.HasTempTaser = false
                        if target:HasWeapon("weapon_super_taser") then
                            target:StripWeapon("weapon_super_taser")
                            target:ChatPrint("Время использования тайзера истекло. Оружие изъято.")
                        end
                    end
                end)
            else
                ply:ChatPrint("Вы должны смотреть на игрока, которому хотите выдать тайзер.")
            end
            
            return "" -- Скрываем команду из общего чата
        end
    end)
end
