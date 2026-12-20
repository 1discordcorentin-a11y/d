-- oink.industries
-- lua source: lua/autorun/killer_deathcam.lua
-- ============================================================================
-- Killer DeathCam (Задержка 3 сек + плавный перевод камеры на убийцу)
-- ============================================================================

local CAM_DURATION = 3.0 -- Общая длительность показа и задержки спавна (в секундах)
local FLY_TIME = 1.2     -- Время, за которое камера перелетает от трупа к убийце

if SERVER then
    util.AddNetworkString("DeathCam_Trigger")

    -- Фиксация смерти игрока и отправка данных на клиент
    hook.Add("PlayerDeath", "DeathCam_PlayerDeath", function(ply, inflictor, attacker)
        if IsValid(attacker) and attacker ~= ply and (attacker:IsPlayer() or attacker:IsNPC()) then
            ply.DeathCamEndTime = CurTime() + CAM_DURATION

            net.Start("DeathCam_Trigger")
                net.WriteEntity(attacker)
                net.WriteFloat(CAM_DURATION)
            net.Send(ply)
        else
            ply.DeathCamEndTime = 0
        end
    end)

    -- Блокировка респавна на время работы камеры
    hook.Add("PlayerDeathThink", "DeathCam_PreventRespawn", function(ply)
        if ply.DeathCamEndTime and CurTime() < ply.DeathCamEndTime then
            return false
        end
    end)
end

if CLIENT then
    local isCamActive = false
    local camStartTime = 0
    local camDuration = CAM_DURATION
    local killerEnt = nil
    local startPos = Vector(0, 0, 0)

    -- Получение сигнала о смерти от сервера
    net.Receive("DeathCam_Trigger", function()
        local killer = net.ReadEntity()
        local duration = net.ReadFloat()

        if IsValid(killer) then
            killerEnt = killer
            camDuration = duration
            camStartTime = CurTime()
            isCamActive = true

            local ply = LocalPlayer()
            local ragdoll = ply:GetRagdollEntity()
            
            if IsValid(ragdoll) then
                startPos = ragdoll:GetPos() + Vector(0, 0, 20)
            else
                startPos = ply:EyePos()
            end
        end
    end)

    -- Сброс состояния при возрождении
    hook.Add("PlayerSpawn", "DeathCam_ResetOnSpawn", function(ply)
        if ply == LocalPlayer() then
            isCamActive = false
        end
    end)

    -- Управление камерой смерти
    hook.Add("CalcView", "DeathCam_CalcView", function(ply, pos, angles, fov)
        if not isCamActive then return end

        local elapsed = CurTime() - camStartTime

        -- Если время вышло или убийца вышел с сервера — отключаем камеру
        if elapsed > camDuration or not IsValid(killerEnt) then
            isCamActive = false
            return
        end

        -- Обновляем стартовую точку, пока рэгдолл игрока еще падает/движется
        local ragdoll = ply:GetRagdollEntity()
        if IsValid(ragdoll) then
            startPos = ragdoll:GetPos() + Vector(0, 0, 20)
        end

        -- Вычисляем целевую позицию камеры (впереди убийцы, смотря на него)
        local targetEyePos = killerEnt:EyePos()
        local targetForward = killerEnt:GetAngles():Forward()
        local idealCamPos = targetEyePos + (targetForward * 75) + Vector(0, 0, 10)

        -- Плавная интерполяция движения
        local progress = math.Clamp(elapsed / FLY_TIME, 0, 1)
        local easeProgress = math.ease.InOutSine(progress)
        local currentPos = LerpVector(easeProgress, startPos, idealCamPos)

        -- Проверка столкновения камеры со стенами и потолком
        local tr = util.TraceHull({
            start = targetEyePos,
            endpos = currentPos,
            mins = Vector(-6, -6, -6),
            maxs = Vector(6, 6, 6),
            filter = {ply, killerEnt, ragdoll},
            mask = MASK_SOLID
        })

        if tr.Hit then
            currentPos = tr.HitPos
        end

        -- Направление взгляда камеры строго на убийцу
        local targetAngle = (targetEyePos - currentPos):Angle()

        return {
            origin = currentPos,
            angles = targetAngle,
            fov = fov,
            drawviewer = true
        }
    end)
end
