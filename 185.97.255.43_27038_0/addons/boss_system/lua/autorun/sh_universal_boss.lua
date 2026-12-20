-- oink.industries
-- lua source: addons/boss_system/lua/autorun/sh_universal_boss.lua
-- ==============================================================================
-- UNIVERSAL BOSS MANAGER v19 (OPTIMIZED AI, PARKOUR, WALL-CLIMB & SECURITY)
-- Путь: addons/boss_system/lua/autorun/sh_universal_boss.lua
-- Единый файл (Shared)
-- ==============================================================================

local function IsPlayerInBuildMode(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:HasGodMode() then return true end
    if ply:GetMoveType() == MOVETYPE_NOCLIP then return true end
    if ply:GetNW2Bool("BuildMode", false) or ply:GetNWBool("BuildMode") or ply:GetNWBool("buildmode") then return true end
    return false
end

-- Быстрая проверка запрещенных пропов/гарпунов с кэшированием результата на самой энтити
local function IsForbiddenPropCached(ent)
    if not IsValid(ent) then return false end
    if ent._ubossForbiddenCached ~= nil then
        return ent._ubossForbiddenCached
    end

    local cls = string.lower(ent:GetClass() or "")
    local mdl = string.lower(ent:GetModel() or "")

    local isForbidden = false
    if string.find(cls, "prop_", 1, true) or string.find(cls, "harpoon", 1, true) or string.find(cls, "spear", 1, true) then
        isForbidden = true
    elseif string.find(mdl, "harpoon", 1, true) or string.find(mdl, "spear", 1, true) then
        isForbidden = true
    end

    ent._ubossForbiddenCached = isForbidden
    return isForbidden
end

-- Оптимизированное отключение коллизий (без нагрузки на физический движок)
hook.Add("ShouldCollide", "UBoss_IgnoreProps", function(ent1, ent2)
    if not IsValid(ent1) or not IsValid(ent2) then return end

    local b1 = ent1.IsUBoss or ent1:GetNW2Bool("IsUBoss", false)
    local b2 = ent2.IsUBoss or ent2:GetNW2Bool("IsUBoss", false)

    if not b1 and not b2 then return end

    if (b1 and IsForbiddenPropCached(ent2)) or (b2 and IsForbiddenPropCached(ent1)) then
        return false
    end
end)

if SERVER then
    -- Защита от дублей при перезагрузке скрипта
    for _, oldEnt in ipairs(ents.GetAll()) do
        if oldEnt.IsUBoss or oldEnt:GetNW2Bool("IsUBoss", false) or oldEnt:GetNWBool("IsUBoss") then
            oldEnt:Remove()
        end
    end

    util.AddNetworkString("UBoss_OpenMenu")
    util.AddNetworkString("UBoss_Add")
    util.AddNetworkString("UBoss_Remove")
    util.AddNetworkString("UBoss_NotifySpawn")
    util.AddNetworkString("UBoss_NotifyKill")
    util.AddNetworkString("UBoss_NotifyAlive")
    util.AddNetworkString("UBoss_DrawLightning")

    local BossDataFile = "universal_bosses.json"
    UBoss_List = UBoss_List or {}
    local BossIDCounter = 0

    local function SanitizeData(data)
        if not data then return end
        data.Name     = string.sub(tostring(data.Name or "Неизвестный Босс"), 1, 64)
        data.Class    = string.sub(tostring(data.Class or "npc_zombie"), 1, 64)
        data.HP       = math.Clamp(math.floor(tonumber(data.HP) or 50000), 1, 10000000)
        data.Damage   = math.Clamp(math.floor(tonumber(data.Damage) or 50), 1, 1000000)
        data.Speed    = math.Clamp(math.floor(tonumber(data.Speed) or 150), 50, 1000)
        data.Reward   = math.Clamp(math.floor(tonumber(data.Reward) or 500), 0, 100000000)
        data.Interval = math.Clamp(math.floor(tonumber(data.Interval) or 30), 1, 1440)
        data.LRadius  = math.Clamp(math.floor(tonumber(data.LRadius) or 700), 0, 5000)
        data.LDamage  = math.Clamp(math.floor(tonumber(data.LDamage) or 15), 0, 100000)
        if not isvector(data.Pos) then
            data.Pos = Vector(0, 0, 0)
        end
    end

    local function LoadBosses()
        if file.Exists(BossDataFile, "DATA") then
            local rawData = file.Read(BossDataFile, "DATA")
            local decoded = util.JSONToTable(rawData or "")
            if istable(decoded) then
                UBoss_List = decoded
                for _, data in pairs(UBoss_List) do
                    SanitizeData(data)
                    data.Entity = nil
                    data.IsSpawning = false
                end
            end
        end
    end
    LoadBosses()

    local function SaveBosses()
        local saveTbl = {}
        for id, data in pairs(UBoss_List) do
            saveTbl[id] = {
                Name     = data.Name,
                Class    = data.Class,
                HP       = data.HP,
                Damage   = data.Damage,
                Speed    = data.Speed,
                Reward   = data.Reward,
                Interval = data.Interval,
                LRadius  = data.LRadius,
                LDamage  = data.LDamage,
                Pos      = data.Pos
            }
        end
        file.Write(BossDataFile, util.TableToJSON(saveTbl, true))
    end

    -- ==========================================================================
    -- ИНТЕЛЛЕКТУАЛЬНАЯ СИСТЕМА ДВИЖЕНИЯ: ПРЫЖКИ, ЛАЗАНИЕ ПО СТЕНАМ, АНТИ-СТАК
    -- ==========================================================================
    local function ApplyBossVelocity(ent, vel)
        if ent.loco then
            -- Поддержка NextBot
            if vel.z > 0 and ent.loco.IsOnGround and ent.loco:IsOnGround() then
                ent.loco:Jump()
            end
            if ent.loco.SetVelocity then
                ent.loco:SetVelocity(vel)
            end
        else
            -- Поддержка стандартных NPC и VJ Base
            ent:SetGroundEntity(NULL)
            if ent.SetLocalVelocity then
                ent:SetLocalVelocity(vel)
            end
            ent:SetVelocity(vel)
        end
    end

    local function IsSpaceFreeForBoss(ent, pos)
        local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
        local tr = util.TraceHull({
            start = pos,
            endpos = pos,
            mins = mins * 0.85,
            maxs = maxs * 0.85,
            filter = function(hitEnt)
                if hitEnt == ent or hitEnt:IsPlayer() or IsForbiddenPropCached(hitEnt) then return false end
                return true
            end,
            mask = MASK_NPCSOLID_BRUSHONLY
        })
        return not tr.Hit
    end

    local function PerformBossParkourAndMovement(ent, target, data)
        if not IsValid(ent) or not IsValid(target) then return end

        local now = CurTime()
        local bossPos = ent:GetPos()
        local targetPos = target:GetPos()
        local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
        local height = math.max(maxs.z - mins.z, 72)
        local radius = math.max(maxs.x - mins.x, 36) * 0.6

        local dirToTarget = (targetPos - bossPos)
        local dist2D = dirToTarget:Length2D()
        local heightDiff = targetPos.z - bossPos.z
        local flatDir = Vector(dirToTarget.x, dirToTarget.y, 0):GetNormalized()

        local speedMult = math.Clamp((data.Speed or 150) / 100, 0.5, 5)
        local moveSpeed = 240 * speedMult

        -- Поворот лицом к цели
        if dist2D > 10 then
            local targetYaw = flatDir:Angle().y
            local curAng = ent:GetAngles()
            ent:SetAngles(Angle(0, math.ApproachAngle(curAng.y, targetYaw, 25), 0))
        end

        -- 1. ПРОВЕРКА ПРЕПЯТСТВИЯ ПЕРЕД БОССОМ (Трассировка корпуса)
        local traceDist = radius + 48
        local hullTrace = util.TraceHull({
            start = bossPos + Vector(0, 0, 18),
            endpos = bossPos + Vector(0, 0, 18) + flatDir * traceDist,
            mins = Vector(-radius * 0.5, -radius * 0.5, 0),
            maxs = Vector(radius * 0.5, radius * 0.5, height * 0.7),
            filter = function(hitEnt)
                if hitEnt == ent or hitEnt:IsPlayer() or IsForbiddenPropCached(hitEnt) then return false end
                return true
            end,
            mask = MASK_NPCSOLID
        })

        -- 2. МЕХАНИКА ЛАЗАНИЯ ПО СТЕНАМ (WALL CLIMB)
        -- Если перед боссом стена, а цель находится выше (на крыше/уступе) или босс уперся в высокую преграду
        if hullTrace.Hit and (heightDiff > 45 or hullTrace.HitNormal.z < 0.3) then
            -- Проверяем, свободна ли точка чуть выше над уступом (достиг ли босс края крыши)
            local ledgeCheckPos = bossPos + Vector(0, 0, height * 0.65) + flatDir * (radius + 35)
            local topTrace = util.TraceHull({
                start = bossPos + Vector(0, 0, height * 0.8),
                endpos = ledgeCheckPos,
                mins = Vector(-16, -16, 0),
                maxs = Vector(16, 16, 32),
                filter = ent,
                mask = MASK_NPCSOLID_BRUSHONLY
            })

            if not topTrace.Hit and heightDiff <= 90 then
                -- Босс добрался до кромки стены/уступа -> закидываем его наверх
                if (ent.UBoss_NextVault or 0) <= now then
                    ent.UBoss_NextVault = now + 0.6
                    local vaultVel = flatDir * math.max(moveSpeed * 1.3, 280) + Vector(0, 0, 380)
                    ApplyBossVelocity(ent, vaultVel)
                    ent:EmitSound("npc/fast_zombie/foot" .. math.random(1, 4) .. ".wav", 75, 90)
                end
                return
            elseif heightDiff > 45 and heightDiff < 1200 then
                -- Активное карабканье вверх по вертикальной стене
                ent.UBoss_IsClimbing = true
                local climbSpeed = math.Clamp(280 * speedMult, 240, 550)
                local climbVel = flatDir * 90 + Vector(0, 0, climbSpeed)
                ApplyBossVelocity(ent, climbVel)

                -- Если движок блокирует вертикальный импульс у некоторых NPC, плавно смещаем позицию вверх
                local stepUpPos = bossPos + Vector(0, 0, 26) + flatDir * 4
                if IsSpaceFreeForBoss(ent, stepUpPos) then
                    ent:SetPos(stepUpPos)
                end

                if (ent.UBoss_NextClimbSnd or 0) <= now then
                    ent.UBoss_NextClimbSnd = now + 0.35
                    ent:EmitSound("physics/concrete/rock_impact_hard" .. math.random(1, 3) .. ".wav", 75, math.random(95, 110))
                end
                return
            end
        end
        ent.UBoss_IsClimbing = false

        -- 3. ОБЫЧНЫЙ ПРЫЖОК ЧЕРЕЗ ПРЕПЯТСТВИЯ (Заборы, бочки, ступеньки)
        if hullTrace.Hit and (ent.UBoss_NextJump or 0) <= now then
            ent.UBoss_NextJump = now + 0.9
            local jumpVel = flatDir * math.max(moveSpeed * 1.2, 260) + Vector(0, 0, 420)
            ApplyBossVelocity(ent, jumpVel)
            ent:EmitSound("npc/zombie/foot_slide" .. math.random(1, 3) .. ".wav", 75, 90)
            return
        end

        -- 4. СУПЕР-ПРЫЖОК (APEX LEAP) К ВЫСОКО СИДЯЩЕЙ ИЛИ ДАЛЕКОЙ ЦЕЛИ
        if (heightDiff > 130 or (dist2D > 350 and dist2D < 1100)) and (ent.UBoss_NextLeap or 0) <= now then
            if ent:Visible(target) then
                ent.UBoss_NextLeap = now + 4.5
                local flightTime = math.Clamp(dist2D / 650, 0.45, 1.2)
                local gravity = GetConVar("sv_gravity"):GetFloat()
                local vx = (targetPos.x - bossPos.x) / flightTime
                local vy = (targetPos.y - bossPos.y) / flightTime
                local vz = ((targetPos.z - bossPos.z) + 0.5 * gravity * (flightTime ^ 2)) / flightTime
                vz = math.Clamp(vz, 320, 850)

                ApplyBossVelocity(ent, Vector(vx, vy, vz))
                ent:EmitSound("npc/fast_zombie/leap1.wav", 85, 85)
                return
            end
        end

        -- 5. ДЕТЕКТОР ЗАСТРЕВАНИЯ И ПРИНУДИТЕЛЬНАЯ НАВИГАЦИЯ (ANTI-STUCK)
        local lastPos = ent.UBoss_LastMovePos or bossPos
        local movedDistSqr = bossPos:DistToSqr(lastPos)
        ent.UBoss_LastMovePos = bossPos

        -- Если цель дальше дистанции удара, а босс почти не двигается
        if dist2D > 95 then
            if movedDistSqr < 400 then -- Сдвинулся менее чем на 20 юнитов за тик ИИ
                ent.UBoss_StuckTicks = (ent.UBoss_StuckTicks or 0) + 1
            else
                ent.UBoss_StuckTicks = 0
            end

            -- Принудительное назначение пути движку Source
            if ent.SetLastPosition then
                ent:SetLastPosition(targetPos)
            end
            if ent.SetSchedule and (ent.UBoss_StuckTicks >= 1 or not ent:IsCurrentSchedule(SCHED_FORCED_GO_RUN)) then
                if not ent.IsVJBaseSNPC then
                    ent:SetSchedule(SCHED_FORCED_GO_RUN)
                end
            end

            -- Если на карте нет AI-нодов или босс застрял > 2 тиков: толкаем физически с обходом угла
            if ent.UBoss_StuckTicks >= 2 then
                local sideSign = (ent.UBoss_StuckTicks % 2 == 0) and 1 or -1
                local rightDir = flatDir:Cross(Vector(0, 0, 1)) * sideSign
                localunstuckDir = (flatDir + rightDir * 0.65):GetNormalized()
                ApplyBossVelocity(ent, localunstuckDir * moveSpeed + Vector(0, 0, 260))
            end

            -- Если босс наглухо застрял в геометрии (> 8 тиков = ~2.4 сек) — безопасный рывок/блинк ближе к цели
            if ent.UBoss_StuckTicks >= 8 then
                ent.UBoss_StuckTicks = 0
                local stepPos = bossPos + flatDir * 140 + Vector(0, 0, 35)
                if IsSpaceFreeForBoss(ent, stepPos) then
                    ent:SetPos(stepPos)
                elseif dist2D < 1500 and IsSpaceFreeForBoss(ent, targetPos + Vector(0, 0, 20)) then
                    ent:SetPos(targetPos + Vector(0, 0, 20))
                    ent:EmitSound("ambient/machines/teleport4.wav", 85, 100)
                end
            end
        else
            ent.UBoss_StuckTicks = 0
        end
    end

    -- ==========================================================================
    -- СПАВН И ИИ БОССА
    -- ==========================================================================
    local function SpawnBoss(id, data)
        if IsValid(data.Entity) or data.IsSpawning then return end
        data.IsSpawning = true

        SanitizeData(data)

        local ent = ents.Create(data.Class)
        if not IsValid(ent) then
            data.IsSpawning = false
            return
        end

        ent:SetPos(data.Pos)
        ent:Spawn()
        ent:Activate()
        ent:SetCustomCollisionCheck(true)
        ent:CollisionRulesChanged()

        ent.IsUBoss = true
        ent:SetNW2Bool("IsUBoss", true)
        ent:SetNW2String("UBossName", data.Name)

        -- Блокировка создания трупов у кастомных баз (VJ Base, DrGBase и др.)
        ent.CreateRagdoll = function() return end
        ent.HasDeathRagdoll = false
        ent.HasDeathCorpse = false
        ent.DropWeaponOnDie = false

        -- Расширение возможностей навигации для стандартных NPC
        if ent.CapabilitiesAdd then
            ent:CapabilitiesAdd(bit.bor(CAP_MOVE_GROUND, CAP_MOVE_JUMP, CAP_MOVE_CLIMB))
        end

        ent.UBossID = id
        ent.UBossData = data
        ent.UBoss_RelCache = {}
        data.Entity = ent
        data.NextSpawnTime = nil
        data.IsSpawning = false
        data.NextAnnounce = CurTime() + 150

        local eIdx = ent:EntIndex()

        -- Принудительная фиксация ХП и урона после инициализации сторонних баз
        timer.Create("UBoss_ForceHP_" .. eIdx, 0.2, 10, function()
            if IsValid(ent) then
                ent:SetMaxHealth(data.HP)
                ent:SetHealth(data.HP)
                ent.MeleeAttackDamage = data.Damage
                ent.MeleeDamage = data.Damage
                ent.Damage = data.Damage
            end
        end)

        net.Start("UBoss_NotifySpawn")
            net.WriteString(data.Name)
            net.WriteUInt(data.HP, 32)
            net.WriteUInt(data.Reward, 32)
        net.Broadcast()

        -- Оптимизированный цикл ИИ, поиска цели, паркура и атаки молнией (интервал 0.3 сек)
        timer.Create("UBoss_AI_" .. eIdx, 0.3, 0, function()
            if not IsValid(ent) then
                timer.Remove("UBoss_AI_" .. eIdx)
                return
            end

            local now = CurTime()
            local bossPos = ent:GetPos()
            local lRadiusSqr = data.LRadius * data.LRadius
            local closestTarget = nil
            local minDistSqr = math.huge
            local hasRelMethod = (ent.AddEntityRelationship ~= nil)
            local curEnemy = ent.GetEnemy and ent:GetEnemy() or nil

            for _, ply in ipairs(player.GetAll()) do
                if not ply:Alive() or IsPlayerInBuildMode(ply) then
                    if hasRelMethod and ent.UBoss_RelCache[ply] ~= D_NU then
                        ent:AddEntityRelationship(ply, D_NU, 99)
                        ent.UBoss_RelCache[ply] = D_NU
                    end
                    if curEnemy == ply and ent.SetEnemy then
                        ent:SetEnemy(NULL)
                    end
                else
                    if hasRelMethod and ent.UBoss_RelCache[ply] ~= D_HT then
                        ent:AddEntityRelationship(ply, D_HT, 99)
                        ent.UBoss_RelCache[ply] = D_HT
                    end

                    local distSqr = bossPos:DistToSqr(ply:GetPos())
                    if distSqr < minDistSqr then
                        minDistSqr = distSqr
                        closestTarget = ply
                    end

                    -- Сначала проверяем дистанцию и кулдаун (дешево), и ТОЛЬКО потом вызываем трассировку Visible (дорого)
                    if data.LRadius > 0 and distSqr <= lRadiusSqr then
                        if now - (ply.UBoss_LastLightning or 0) >= 1.5 then
                            if ent:Visible(ply) then
                                ply.UBoss_LastLightning = now

                                net.Start("UBoss_DrawLightning")
                                    net.WriteEntity(ent)
                                    net.WriteEntity(ply)
                                net.Broadcast()

                                ent:EmitSound("ambient/energy/zap" .. math.random(1, 3) .. ".wav", 85, 100, 1.0)

                                ply.UBoss_TakingLightning = true
                                ply:TakeDamage(data.LDamage, ent, ent)
                                ply.UBoss_TakingLightning = false
                            end
                        end
                    end
                end
            end

            if IsValid(closestTarget) then
                if ent.SetEnemy and curEnemy ~= closestTarget then
                    ent:SetEnemy(closestTarget)
                end
                if ent.UpdateEnemyMemory then
                    ent:UpdateEnemyMemory(closestTarget, closestTarget:GetPos())
                end

                -- Выполнение логики преодоления препятствий, лазания по стенам и анти-стака
                PerformBossParkourAndMovement(ent, closestTarget, data)
            end
        end)
    end

    -- Центральный менеджер респавнов и оповещений (раз в 1 секунду по таймеру вместо проверки в каждом кадре Think)
    timer.Create("UBoss_CentralManager", 1.0, 0, function()
        local now = CurTime()
        for id, data in pairs(UBoss_List) do
            if not IsValid(data.Entity) then
                if data.NextSpawnTime and now >= data.NextSpawnTime then
                    SpawnBoss(id, data)
                end
            else
                local ent = data.Entity
                local targetSpeedMult = (data.Speed or 150) / 100

                if ent.loco then
                    ent.loco:SetDesiredSpeed(150 * targetSpeedMult)
                    ent.loco:SetAcceleration(400 * targetSpeedMult)
                    if ent.loco.SetJumpHeight then
                        ent.loco:SetJumpHeight(280)
                    end
                else
                    ent.MoveSpeedMult = targetSpeedMult
                end

                if data.NextAnnounce and now >= data.NextAnnounce then
                    data.NextAnnounce = now + 150
                    net.Start("UBoss_NotifyAlive")
                        net.WriteString(data.Name)
                        net.WriteUInt(math.max(0, ent:Health()), 32)
                        net.WriteUInt(data.Reward, 32)
                    net.Broadcast()
                end
            end
        end
    end)

    hook.Add("InitPostEntity", "UBoss_InitSpawns", function()
        timer.Simple(5, function()
            for id, data in pairs(UBoss_List) do
                SpawnBoss(id, data)
            end
        end)
    end)

    hook.Add("PostCleanupMap", "UBoss_RestoreAfterCleanup", function()
        for _, data in pairs(UBoss_List) do
            data.Entity = nil
            data.IsSpawning = false
            data.NextSpawnTime = CurTime() + 3
        end
    end)

    -- Блокировка создания серверных рэгдоллов босса
    hook.Add("CreateEntityRagdoll", "UBoss_BlockRagdolls", function(owner, ragdoll)
        if IsValid(owner) and owner.IsUBoss then
            if IsValid(ragdoll) then ragdoll:Remove() end
            return false
        end
    end)

    -- Перехват энергетических шаров AR2 и клиентских/серверных рэгдоллов в момент спавна (без перебора всей карты)
    hook.Add("OnEntityCreated", "UBoss_EntityInterceptor", function(ent)
        timer.Simple(0, function()
            if not IsValid(ent) then return end
            local cls = ent:GetClass()

            -- Удаление шаров Combine рядом с боссами
            if cls == "prop_combine_ball" then
                local bPos = ent:GetPos()
                for _, bData in pairs(UBoss_List) do
                    if IsValid(bData.Entity) and bPos:DistToSqr(bData.Entity:GetPos()) <= 360000 then
                        ent:Remove()
                        return
                    end
                end
            elseif cls == "prop_ragdoll" or cls == "hl2mp_ragdoll" then
                local rPos = ent:GetPos()
                local now = CurTime()
                for _, bData in pairs(UBoss_List) do
                    if bData.DeathTime and bData.DeathPos and (now - bData.DeathTime) < 3 then
                        if rPos:DistToSqr(bData.DeathPos) < 250000 then
                            ent:Remove()
                            return
                        end
                    end
                end
            end
        end)
    end)

    -- Обработка смерти босса (поддержка NPC и NextBot)
    local function HandleBossDeath(npc, attacker)
        if not IsValid(npc) or not npc.IsUBoss or npc.UBoss_IsDead then return end
        npc.UBoss_IsDead = true

        local id = npc.UBossID
        local data = UBoss_List[id]
        if not id or not data or data.Entity ~= npc then return end

        data.Entity = nil

        local pos = npc:GetPos() + Vector(0, 0, 40)
        data.DeathPos = pos
        data.DeathTime = CurTime()

        local eIdx = npc:EntIndex()
        timer.Remove("UBoss_AI_" .. eIdx)
        timer.Remove("UBoss_ForceHP_" .. eIdx)

        if IsValid(attacker) and attacker:IsPlayer() then
            if attacker.PS_GivePoints and data.Reward > 0 then
                attacker:PS_GivePoints(data.Reward)
            end
            net.Start("UBoss_NotifyKill")
                net.WriteString(attacker:Nick())
                net.WriteString(data.Name)
                net.WriteUInt(data.Reward, 32)
            net.Broadcast()
        end

        local rawMinutes = math.max(1, data.Interval or 30)
        data.NextSpawnTime = CurTime() + (rawMinutes * 60)

        MsgC(Color(0, 255, 0), "[Система Боссов] Босс '" .. data.Name .. "' убит. Респавн через " .. rawMinutes .. " мин.\n")

        local effectdata = EffectData()
        effectdata:SetOrigin(pos)
        util.Effect("Explosion", effectdata, true, true)

        npc:AddFlags(FL_DISSOLVING)
        npc:SetNoDraw(true)
        npc:SetSolid(SOLID_NONE)
        if npc.RemoveAllDecals then npc:RemoveAllDecals() end

        if IsValid(npc.DeathCorpse) then npc.DeathCorpse:Remove() end
        if IsValid(npc.Corpse) then npc.Corpse:Remove() end

        timer.Simple(0, function()
            if IsValid(npc) then
                if npc.GetRagdollEntity then
                    local ragdoll = npc:GetRagdollEntity()
                    if IsValid(ragdoll) then ragdoll:Remove() end
                end
                npc:Remove()
            end

            for _, ent in ipairs(ents.FindInSphere(pos, 400)) do
                if IsValid(ent) then
                    local cls = ent:GetClass()
                    if cls == "prop_ragdoll" or cls == "hl2mp_ragdoll" then
                        ent:Remove()
                    end
                end
            end
        end)
    end

    hook.Add("OnNPCKilled", "UBoss_DeathLogic", function(npc, attacker, inflictor)
        if npc.IsUBoss then
            HandleBossDeath(npc, attacker)
        end
    end)

    hook.Add("EntityRemoved", "UBoss_CleanupLogic", function(ent)
        if ent.IsUBoss then
            local eIdx = ent:EntIndex()
            timer.Remove("UBoss_AI_" .. eIdx)
            timer.Remove("UBoss_ForceHP_" .. eIdx)

            local id = ent.UBossID
            local data = UBoss_List[id]
            if data and data.Entity == ent then
                data.Entity = nil
                local rawMinutes = math.max(1, data.Interval or 30)
                data.NextSpawnTime = CurTime() + (rawMinutes * 60)
            end
        end
    end)

    hook.Add("AcceptInput", "UBoss_BlockEngineKills", function(ent, input)
        if ent.IsUBoss then
            local inp = string.lower(input or "")
            if inp == "dissolve" or inp == "kill" or inp == "killhierarchy" then
                return true
            end
        end
    end)

    hook.Add("EntityTakeDamage", "UBoss_DamageScale", function(target, dmginfo)
        if not IsValid(target) then return end
        local attacker = dmginfo:GetAttacker()
        local inflictor = dmginfo:GetInflictor()

        if target.IsUBoss then
            -- 1. Защита от физики, давки, падений и гравипушки
            if dmginfo:IsDamageType(DMG_CRUSH) or dmginfo:IsDamageType(DMG_PHYSGUN) or dmginfo:IsDamageType(DMG_VEHICLE) or dmginfo:IsDamageType(DMG_FALL) or dmginfo:IsDamageType(DMG_DISSOLVE) then
                dmginfo:SetDamage(0)
                return true
            end

            -- 2. Жесткая фильтрация пропов и гарпунов (с кэшированием)
            if IsForbiddenPropCached(inflictor) or IsForbiddenPropCached(attacker) then
                dmginfo:SetDamage(0)
                return true
            end

            -- 3. Разрешаем урон только от живых игроков вне Build-мода
            if not IsValid(attacker) or not attacker:IsPlayer() or IsPlayerInBuildMode(attacker) then
                dmginfo:SetDamage(0)
                return true
            end

            -- 4. Анти-Ваншот (не более 3% от максимального ХП за один удар)
            local maxAllowedDamage = math.max(1, target:GetMaxHealth() * 0.03)
            if dmginfo:GetDamage() > maxAllowedDamage then
                dmginfo:SetDamage(maxAllowedDamage)
            end

            -- 5. Предотвращение застывания трупа при добивании (включая NextBot)
            if dmginfo:GetDamage() >= target:Health() then
                HandleBossDeath(target, attacker)
                dmginfo:SetDamage(0)
                return true
            end
        end

        -- Масштабирование урона от самого босса по игрокам
        if IsValid(attacker) and attacker.IsUBoss and target:IsPlayer() then
            if IsPlayerInBuildMode(target) then
                dmginfo:SetDamage(0)
                return true
            end
            if not target.UBoss_TakingLightning and attacker.UBossData and attacker.UBossData.Damage then
                dmginfo:SetDamage(attacker.UBossData.Damage)
            end
        end
    end)

    -- Безопасная отправка списка боссов клиенту (без net.WriteTable)
    local function SendBossMenuToPlayer(ply)
        net.Start("UBoss_OpenMenu")
        local count = table.Count(UBoss_List)
        net.WriteUInt(count, 16)
        for id, data in pairs(UBoss_List) do
            net.WriteString(tostring(id))
            net.WriteString(tostring(data.Name or "Босс"))
            net.WriteUInt(math.Clamp(data.HP or 50000, 1, 10000000), 32)
            net.WriteUInt(math.Clamp(data.Interval or 30, 1, 1440), 16)
        end
        net.Send(ply)
    end

    hook.Add("PlayerSay", "UBoss_ChatCommand", function(ply, text)
        local cmd = string.Trim(string.lower(text or ""))
        if cmd == "!boss" or cmd == "!босс" then
            if ply:IsSuperAdmin() then
                SendBossMenuToPlayer(ply)
            else
                ply:ChatPrint("У вас нет доступа к управлению боссами.")
            end
            return ""
        end
    end)

    net.Receive("UBoss_Add", function(len, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        if (ply.UBoss_NextNetAction or 0) > CurTime() then return end
        ply.UBoss_NextNetAction = CurTime() + 0.5

        local data = {
            Name     = net.ReadString(),
            Class    = net.ReadString(),
            HP       = tonumber(net.ReadString()) or 50000,
            Damage   = tonumber(net.ReadString()) or 50,
            Speed    = tonumber(net.ReadString()) or 150,
            Reward   = tonumber(net.ReadString()) or 500,
            Interval = tonumber(net.ReadString()) or 30,
            LRadius  = tonumber(net.ReadString()) or 700,
            LDamage  = tonumber(net.ReadString()) or 15,
            Pos      = ply:GetPos()
        }

        SanitizeData(data)

        BossIDCounter = BossIDCounter + 1
        local id = "boss_" .. tostring(os.time()) .. "_" .. tostring(BossIDCounter)
        UBoss_List[id] = data
        SaveBosses()
        SpawnBoss(id, data)
        ply:ChatPrint("[Система Боссов] Точка спавна успешно создана!")
    end)

    net.Receive("UBoss_Remove", function(len, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        if (ply.UBoss_NextNetAction or 0) > CurTime() then return end
        ply.UBoss_NextNetAction = CurTime() + 0.5

        local id = net.ReadString()
        if UBoss_List[id] then
            local ent = UBoss_List[id].Entity
            UBoss_List[id] = nil
            SaveBosses()

            if IsValid(ent) then
                ent:Remove()
            end
            ply:ChatPrint("[Система Боссов] Точка спавна полностью удалена!")
        end
    end)
end

-- ==============================================================================
-- КЛИЕНТСКАЯ ЧАСТЬ (Кэшированный 3D-рендер без просадок FPS и VGUI)
-- ==============================================================================
if CLIENT then
    surface.CreateFont("UBoss_Title", { font = "Trebuchet24", size = 24, weight = 800 })
    surface.CreateFont("UBoss_Text", { font = "Trebuchet24", size = 18, weight = 500 })
    surface.CreateFont("UBoss_Bold", { font = "Trebuchet24", size = 18, weight = 800 })
    surface.CreateFont("UBoss_3D", { font = "Trebuchet24", size = 60, weight = 1000 })
    surface.CreateFont("UBoss_3DName", { font = "Trebuchet24", size = 35, weight = 800 })

    local ActiveBeams = {}
    local ClientBossCache = {}
    local matBeam = Material("cable/blue_elec")

    -- Обновление кэша боссов раз в 0.5 сек (вместо тяжелого ents.GetAll() в каждом кадре рендера)
    timer.Create("UBoss_ClientCacheUpdate", 0.5, 0, function()
        table.Empty(ClientBossCache)
        for _, ent in ipairs(ents.GetAll()) do
            if IsValid(ent) and (ent:GetNW2Bool("IsUBoss", false) or ent:GetNWBool("IsUBoss")) then
                ent.IsUBoss = true
                ClientBossCache[#ClientBossCache + 1] = ent
            end
        end
    end)

    net.Receive("UBoss_DrawLightning", function()
        local boss = net.ReadEntity()
        local ply = net.ReadEntity()
        if IsValid(boss) and IsValid(ply) then
            ActiveBeams[#ActiveBeams + 1] = { boss = boss, ply = ply, dieTime = CurTime() + 0.3 }
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "UBoss_DrawFloatingTextAndBeams", function(bDepth, bSkybox)
        if bSkybox then return end
        if #ClientBossCache == 0 and #ActiveBeams == 0 then return end

        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local pPos = ply:GetPos()
        local now = CurTime()

        for i = 1, #ClientBossCache do
            local ent = ClientBossCache[i]
            if IsValid(ent) then
                local bossPos = ent:GetPos()
                if bossPos:DistToSqr(pPos) <= 360000 then
                    local ang = ply:EyeAngles()
                    ang:RotateAroundAxis(ang:Forward(), 90)
                    ang:RotateAroundAxis(ang:Right(), 90)

                    local headPos = bossPos + Vector(0, 0, ent:OBBMaxs().z + 15 + math.sin(now * 3) * 5)

                    cam.Start3D2D(headPos, ang, 0.15)
                        draw.SimpleTextOutlined("БОСС", "UBoss_3D", 0, 0, Color(255, 30, 30), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
                        local bName = ent:GetNW2String("UBossName", ent:GetNWString("UBossName", "Неизвестный"))
                        draw.SimpleTextOutlined(bName, "UBoss_3DName", 0, 45, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.5, color_black)
                    cam.End3D2D()
                end
            end
        end

        if #ActiveBeams > 0 then
            render.SetMaterial(matBeam)
            for i = #ActiveBeams, 1, -1 do
                local beam = ActiveBeams[i]
                if now > beam.dieTime or not IsValid(beam.boss) or not IsValid(beam.ply) then
                    table.remove(ActiveBeams, i)
                else
                    local startPos = beam.boss:GetPos() + Vector(0, 0, beam.boss:OBBMaxs().z * 0.7)
                    local endPos = beam.ply:GetPos() + Vector(0, 0, beam.ply:OBBMaxs().z * 0.6)

                    local scroll = now * -10
                    local distScale = startPos:Distance(endPos) / 50

                    render.DrawBeam(startPos, endPos, 15, scroll, distScale + scroll, color_white)
                    render.DrawBeam(startPos, endPos, 30, scroll * 0.8, distScale + (scroll * 0.8), Color(100, 150, 255, 150))
                end
            end
        end
    end)

    net.Receive("UBoss_NotifySpawn", function()
        local name = net.ReadString()
        local hp = net.ReadUInt(32)
        local reward = net.ReadUInt(32)

        chat.AddText(
            Color(255, 50, 50), "[ВНИМАНИЕ] ",
            color_white, "На сервере появился босс: ",
            Color(255, 50, 50), name,
            color_white, "!\n",
            Color(100, 255, 100), "Здоровье: ", tostring(hp), " ХП. ",
            Color(255, 215, 0), "Награда: ", tostring(reward), " поинтов!"
        )
        surface.PlaySound("ambient/alarms/warningbell1.wav")
    end)

    net.Receive("UBoss_NotifyAlive", function()
        local name = net.ReadString()
        local hp = net.ReadUInt(32)
        local reward = net.ReadUInt(32)

        chat.AddText(
            Color(200, 100, 255), "[РАЗВЕДКА] ",
            color_white, "На карте всё ещё бродит ",
            Color(255, 50, 50), name,
            color_white, "!\n",
            Color(100, 255, 100), "У него осталось: ", tostring(hp), " ХП. ",
            Color(255, 215, 0), "Куш за голову: ", tostring(reward), " поинтов!"
        )
    end)

    net.Receive("UBoss_NotifyKill", function()
        local killerName = net.ReadString()
        local bossName = net.ReadString()
        local reward = net.ReadUInt(32)

        chat.AddText(
            Color(50, 200, 255), "[ИВЕНТ] ",
            Color(255, 255, 0), killerName,
            color_white, " нанес смертельный удар по ",
            Color(255, 50, 50), bossName,
            color_white, " и забрал ",
            Color(255, 215, 0), tostring(reward), " поинтов!"
        )
        surface.PlaySound("ui/achievement_earned.wav")
    end)

    local COLOR_BG = Color(30, 30, 35, 250)
    local COLOR_HEADER = Color(20, 20, 25, 255)
    local COLOR_ACCENT = Color(220, 40, 40)
    local COLOR_PANEL = Color(45, 45, 50, 255)

    net.Receive("UBoss_OpenMenu", function()
        local count = net.ReadUInt(16)
        local bossesList = {}
        for i = 1, count do
            local id = net.ReadString()
            bossesList[id] = {
                Name = net.ReadString(),
                HP = net.ReadUInt(32),
                Interval = net.ReadUInt(16)
            }
        end

        local frame = vgui.Create("DFrame")
        frame:SetSize(700, 550)
        frame:Center()
        frame:SetTitle("")
        frame:MakePopup()
        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, COLOR_BG)
            draw.RoundedBoxEx(8, 0, 0, w, 40, COLOR_HEADER, true, true, false, false)
            draw.SimpleText("УПРАВЛЕНИЕ БОССАМИ (v19 PRO AI)", "UBoss_Title", 15, 8, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local btnClose = vgui.Create("DButton", frame)
        btnClose:SetPos(frame:GetWide() - 40, 5)
        btnClose:SetSize(30, 30)
        btnClose:SetText("X")
        btnClose:SetFont("UBoss_Title")
        btnClose:SetTextColor(color_white)
        btnClose.Paint = function(self, w, h)
            if self:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, Color(255, 50, 50)) end
        end
        btnClose.DoClick = function() frame:Close() end

        local navPanel = vgui.Create("DPanel", frame)
        navPanel:SetPos(10, 50)
        navPanel:SetSize(180, frame:GetTall() - 60)
        navPanel.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, COLOR_PANEL) end

        local contentPanel = vgui.Create("DPanel", frame)
        contentPanel:SetPos(200, 50)
        contentPanel:SetSize(frame:GetWide() - 210, frame:GetTall() - 60)
        contentPanel.Paint = function() end

        local pnlList = vgui.Create("DScrollPanel", contentPanel)
        pnlList:Dock(FILL)

        local pnlAdd = vgui.Create("DPanel", contentPanel)
        pnlAdd:Dock(FILL)
        pnlAdd.Paint = function() end
        pnlAdd:Hide()

        local function CreateNavButton(y, text, pnlToShow, pnlToHide)
            local btn = vgui.Create("DButton", navPanel)
            btn:SetPos(10, y)
            btn:SetSize(160, 40)
            btn:SetText(text)
            btn:SetFont("UBoss_Bold")
            btn:SetTextColor(color_white)
            btn.Paint = function(self, w, h)
                local color = self:IsHovered() and COLOR_ACCENT or Color(60, 60, 65)
                draw.RoundedBox(6, 0, 0, w, h, color)
            end
            btn.DoClick = function()
                pnlToHide:Hide()
                pnlToShow:Show()
            end
        end

        CreateNavButton(10, "Список Боссов", pnlList, pnlAdd)
        CreateNavButton(60, "Создать Босса", pnlAdd, pnlList)

        if count == 0 then
            local emptyLbl = vgui.Create("DLabel", pnlList)
            emptyLbl:Dock(TOP)
            emptyLbl:SetTall(50)
            emptyLbl:SetText("Активных точек спавна нет.")
            emptyLbl:SetFont("UBoss_Title")
            emptyLbl:SetTextColor(Color(150, 150, 150))
            emptyLbl:SetContentAlignment(5)
        end

        for id, data in pairs(bossesList) do
            local row = vgui.Create("DPanel", pnlList)
            row:Dock(TOP)
            row:DockMargin(0, 0, 0, 10)
            row:SetTall(60)
            row.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, COLOR_PANEL) end

            local lblName = vgui.Create("DLabel", row)
            lblName:SetPos(15, 10)
            lblName:SetSize(300, 20)
            lblName:SetFont("UBoss_Bold")
            lblName:SetTextColor(color_white)
            lblName:SetText(data.Name or "Босс")

            local lblInfo = vgui.Create("DLabel", row)
            lblInfo:SetPos(15, 30)
            lblInfo:SetSize(350, 20)
            lblInfo:SetFont("UBoss_Text")
            lblInfo:SetTextColor(Color(200, 200, 200))
            lblInfo:SetText("ХП: " .. (data.HP or 50000) .. " | Респавн: " .. (data.Interval or 30) .. "м")

            local btnDel = vgui.Create("DButton", row)
            btnDel:SetPos(380, 12)
            btnDel:SetSize(100, 36)
            btnDel:SetText("УДАЛИТЬ")
            btnDel:SetFont("UBoss_Bold")
            btnDel:SetTextColor(color_white)
            btnDel.Paint = function(self, w, h)
                local clr = self:IsHovered() and Color(255, 50, 50) or Color(150, 40, 40)
                draw.RoundedBox(4, 0, 0, w, h, clr)
            end
            btnDel.DoClick = function()
                net.Start("UBoss_Remove")
                net.WriteString(id)
                net.SendToServer()
                frame:Close()
            end
        end

        local function CreateStylishInput(y, labelTxt, defaultVal)
            local lbl = vgui.Create("DLabel", pnlAdd)
            lbl:SetPos(5, y)
            lbl:SetText(labelTxt)
            lbl:SetSize(220, 30)
            lbl:SetFont("UBoss_Text")
            lbl:SetTextColor(color_white)

            local entryPnl = vgui.Create("DPanel", pnlAdd)
            entryPnl:SetPos(230, y)
            entryPnl:SetSize(250, 30)
            entryPnl.Paint = function(self, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(20, 20, 25)) end

            local entry = vgui.Create("DTextEntry", entryPnl)
            entry:Dock(FILL)
            entry:DockMargin(5, 2, 5, 2)
            entry:SetValue(tostring(defaultVal))
            entry:SetFont("UBoss_Text")
            entry:SetTextColor(color_white)
            entry:SetCursorColor(color_white)
            entry:SetPaintBackground(false)

            return entry
        end

        local eName     = CreateStylishInput(10, "Имя в чате/над головой:", "Танк-Мутант")
        local eClass    = CreateStylishInput(50, "Класс (ID):", "npc_xdetk")
        local eHP       = CreateStylishInput(90, "Здоровье (До 10 млн):", "50000")
        local eDamage   = CreateStylishInput(130, "Урон с руки:", "50")
        local eSpeed    = CreateStylishInput(170, "Множитель Скорости (%):", "150")
        local eReward   = CreateStylishInput(210, "Награда (Поинты):", "500")
        local eInterval = CreateStylishInput(250, "Респавн (минуты):", "30")
        local eLRadius  = CreateStylishInput(290, "Радиус Молнии (юниты):", "700")
        local eLDamage  = CreateStylishInput(330, "Урон Молнии:", "15")

        local lblWarn = vgui.Create("DLabel", pnlAdd)
        lblWarn:SetPos(5, 380)
        lblWarn:SetSize(480, 30)
        lblWarn:SetFont("UBoss_Text")
        lblWarn:SetTextColor(Color(255, 100, 100))
        lblWarn:SetText("Точка спавна будет создана ровно там, где вы стоите!")
        lblWarn:SetContentAlignment(5)

        local btnCreate = vgui.Create("DButton", pnlAdd)
        btnCreate:SetPos(5, 420)
        btnCreate:SetSize(475, 45)
        btnCreate:SetText("СОЗДАТЬ БЕССМЕРТНУЮ ТОЧКУ")
        btnCreate:SetFont("UBoss_Bold")
        btnCreate:SetTextColor(color_white)
        btnCreate.Paint = function(self, w, h)
            local clr = self:IsHovered() and Color(255, 60, 60) or COLOR_ACCENT
            draw.RoundedBox(6, 0, 0, w, h, clr)
        end
        btnCreate.DoClick = function()
            net.Start("UBoss_Add")
            net.WriteString(string.Trim(eName:GetValue()))
            net.WriteString(string.Trim(eClass:GetValue()))
            net.WriteString(tostring(eHP:GetValue()))
            net.WriteString(tostring(eDamage:GetValue()))
            net.WriteString(tostring(eSpeed:GetValue()))
            net.WriteString(tostring(eReward:GetValue()))
            net.WriteString(tostring(eInterval:GetValue()))
            net.WriteString(tostring(eLRadius:GetValue()))
            net.WriteString(tostring(eLDamage:GetValue()))
            net.SendToServer()
            frame:Close()
        end
    end)
end
