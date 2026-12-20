-- oink.industries
-- lua source: lua/autorun/client/playerstats.lua
if CLIENT then
    -- Возвращаем клиентскую команду. 
    -- 4-й аргумент (true) включает FCVAR_USERINFO, чтобы сервер мог читать её у каждого игрока.
    CreateClientConVar("hack_playerstats", "0", true, true, "Enable or disable player names display")

    hook.Add("HUDPaint", "DrawPlayerNames", function()
        local lp = LocalPlayer()
        
        -- Защита от ошибок при загрузке (решает проблему с nil value)
        if not IsValid(lp) then return end
        
        -- Проверка прав
        if not (
            lp:IsUserGroup("superadmin")
            or lp:IsUserGroup("manager")
            or lp:IsUserGroup("useг") -- Твоя группа с русской "г"
        ) then return end

        local cvar = GetConVar("hack_playerstats")
        -- Проверка включена ли функция через Хак-меню
        if cvar and cvar:GetBool() then
            for _, ply in ipairs(player.GetAll()) do
                -- Убрано not ply:IsDormant(). Теперь ники рисуются всегда, пока игрок жив.
                if ply ~= lp and ply:Alive() then
                    
                    local headPos = ply:GetPos() + Vector(0, 0, 80)
                    local screenPos = headPos:ToScreen()

                    -- Если точка в поле зрения экрана камеры
                    if screenPos.visible then
                        draw.SimpleTextOutlined(
                            ply:Nick(), 
                            "DermaDefault", 
                            screenPos.x, 
                            screenPos.y, 
                            Color(255, 255, 255), 
                            TEXT_ALIGN_CENTER, 
                            TEXT_ALIGN_BOTTOM, 
                            1, 
                            Color(0, 0, 0)
                        )
                    end
                end
            end
        end
    end)
end

if SERVER then
    -- Этот хук прогружает игроков за стенами (обход PVS)
    hook.Add("SetupPlayerVisibility", "AdminESPVisibility", function(ply, viewEnt)
        
        -- Сервер проверяет значение клиентской переменной конкретного игрока (админа).
        -- Если у админа в меню выключено (0), сервер не делает лишних вычислений.
        if ply:GetInfoNum("hack_playerstats", 0) <= 0 then return end
        
        -- Если включено, проверяем права
        if ply:IsUserGroup("superadmin") or ply:IsUserGroup("manager") or ply:IsUserGroup("useг") then
            for _, target in ipairs(player.GetAll()) do
                if target ~= ply and target:Alive() then
                    -- Добавляем позицию игрока в зону видимости админа сквозь стены
                    AddOriginToPVS(target:GetPos())
                end
            end
        end
    end)
end
