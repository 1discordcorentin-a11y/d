-- oink.industries
-- lua source: lua/autorun/sh_init.lua
-- Client side codes
if CLIENT then

    -- client settings
    local cl_acdr_dly = 50
    local cl_acdr_txt = "Очистка карты: кровь, пули, мусор, дроны и брошенный транспорт."

    -- client auto clear decals function
    local function cl_acdr_func()

        RunConsoleCommand( "r_cleardecals" ) -- remove decals
        game.RemoveRagdolls() -- remove client ragdolls

        notification.AddLegacy( cl_acdr_txt, NOTIFY_GENERIC, 5 ) -- notify auto clear decals
        surface.PlaySound( "buttons/button14.wav" ) -- play sounds

    end
    timer.Create( "cl_acdr", cl_acdr_dly, 0, cl_acdr_func )

end

-- Server side codes
if SERVER then

    -- server settings
    local sv_acdr_dly = 50
    local sv_acdr_txt = "auto clear decals operated\n"

    -- server auto clear decals function
    local function sv_acdr_func()

        game.RemoveRagdolls() -- remove server ragdolls

        local all_ents = ents.GetAll()
        local all_players = player.GetAll()

        for i = 1, #all_ents do
            local ent = all_ents[i]
            
            -- Базовые проверки на валидность и исключения
            if not IsValid(ent) then continue end
            if ent:IsPlayer() then continue end
            if ent:CreatedByMap() then continue end -- Не трогаем карту
            if IsValid(ent:GetParent()) then continue end -- Пропускаем привязанные детали

            local class = string.lower(ent:GetClass())

            -- ЖЕСТКОЕ ИСКЛЮЧЕНИЕ: Не трогаем обычные пропы (постройки игроков)
            if class:find("prop_physics") or class:find("prop_dynamic") then continue end

            -- Исключение: Не трогаем оружие, которое сейчас в руках у игроков/NPC
            if ent:IsWeapon() and IsValid(ent:GetOwner()) and ent:GetOwner():IsPlayer() then continue end

            -- 1. Классификация энтити
            local isVehicle = ent:IsVehicle()
            local isSentVehicle = class:find("lfs_") or class:find("wac_") or class:find("simfphys") or class:find("gmod_sent_vehicle")
            
            -- Жесткая проверка на все виды дронов, включая энтити из Drones Rewrite
            local isDrone = class:find("drone") or class:find("dronesrewrite") or class:find("dr_") or class:find("uav") or class:find("quadcopter") or ent.IS_DRONE or ent.IsDrone
            
            local isDebris = ent:IsWeapon() or class:find("item_") or class:find("weapon_") or class:find("gib") or class == "prop_ragdoll"

            if isVehicle or isSentVehicle or isDrone or isDebris then
                
                -- 2. Защита от удаления: Заморожено физганом ИЛИ игрок держит это физганом прямо сейчас
                local isFrozen = false
                
                -- Проверяем все физические объекты (все кости рэгдолла или составных пропов)
                local physCount = ent:GetPhysicsObjectCount()
                for boneId = 0, physCount - 1 do
                    local phys = ent:GetPhysicsObjectNum(boneId)
                    if IsValid(phys) and not phys:IsMoveable() then
                        isFrozen = true
                        break
                    end
                end

                if isFrozen or ent:IsPlayerHolding() then continue end

                local isAbandoned = true

                -- 3. Проверка транспорта
                if isVehicle or isSentVehicle then
                    if ent.GetDriver and IsValid(ent:GetDriver()) then
                        isAbandoned = false
                    else
                        for p = 1, #all_players do
                            local plyVeh = all_players[p]:GetVehicle()
                            if IsValid(plyVeh) then
                                local rootVeh = plyVeh
                                while IsValid(rootVeh:GetParent()) do
                                    rootVeh = rootVeh:GetParent()
                                end
                                if rootVeh == ent then
                                    isAbandoned = false
                                    break
                                end
                            end
                        end
                    end
                end

                -- 4. Проверка дронов (Глубокий анализ на активного оператора)
                if isDrone and isAbandoned then
                    -- 4.1 Проверка по сетевым переменным и ключам энтити
                    local potentialUsers = {
                        ent:GetNWEntity("user"),
                        ent:GetNWEntity("User"),
                        ent:GetNWEntity("Controller"),
                        ent:GetNWEntity("dr_user"),
                        ent:GetNWEntity("dronesrewrite_user"),
                        ent.Controller,
                        ent.CurrentPlayer,
                        ent.User,
                        ent.USER,
                        ent.Pilot,
                        ent.driver
                    }
                    
                    for _, u in ipairs(potentialUsers) do
                        if IsValid(u) and u:IsPlayer() then
                            isAbandoned = false
                            break
                        end
                    end

                    -- 4.2 Проверка привязки камеры и пультов управления у всех игроков
                    if isAbandoned then
                        for p = 1, #all_players do
                            local ply = all_players[p]
                            
                            -- Проверка: переключена ли камера игрока на этот дрон?
                            local viewEnt = ply:GetViewEntity()
                            if IsValid(viewEnt) and (viewEnt == ent or viewEnt:GetParent() == ent) then
                                isAbandoned = false
                                break
                            end
                            
                            -- Проверка: держит ли игрок пульт, привязанный к этому дрону?
                            local wep = ply:GetActiveWeapon()
                            if IsValid(wep) then
                                if (wep.GetDrone and wep:GetDrone() == ent) or 
                                   (wep.GetNWEntity and wep:GetNWEntity("Drone") == ent) then
                                    isAbandoned = false
                                    break
                                end
                            end
                        end
                    end
                end

                -- 5. Уничтожение, если брошено
                if isAbandoned then
                    ent:Remove()
                end
            end
        end

        --MsgC( Color(255,255,255), sv_acdr_txt )

    end
    
    timer.Create( "sv_acdr", sv_acdr_dly, 0, sv_acdr_func )

end
