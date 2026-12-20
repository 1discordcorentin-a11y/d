-- oink.industries
-- lua source: lua/autorun/airdrop_system.lua
AddCSLuaFile()
local REW, TIME, IVAL = 10000, 600, 1800 

-- Новые переменные для динамической зоны сброса
local dropRadius = 3000 -- Тот самый радиус в 3000 юнитов
local centerX, centerY, dropZ = 0, 0, 1000 -- Стартовые координаты (до ввода !drop)

if SERVER then
    util.AddNetworkString("AD_Effect")
    util.AddNetworkString("AD_ChatNotify")

    local function IsR(p) return p:GetMoveType()==MOVETYPE_NOCLIP or p:HasGodMode() or p:GetNWBool("BuildMode",false) or p:GetNWBool("InBuildMode",false) or p:GetNWBool("IsBuilding",false) end

    local function Spw()
        for _, old in ipairs(ents.GetAll()) do
            if old:GetNWBool("IsAD") then old:Remove() end
        end

        local c = ents.Create("prop_physics") 
        if not IsValid(c) then return end
        c:SetModel("models/props_junk/wood_crate001a.mdl")
        
        -- Сброс в пределах заданного радиуса от текущего центра
        local spawnX = centerX + math.random(-dropRadius, dropRadius)
        local spawnY = centerY + math.random(-dropRadius, dropRadius)
        c:SetPos(Vector(spawnX, spawnY, dropZ))
        
        c:SetNWBool("IsAD", true) 
        c:SetNWFloat("UnlT", CurTime() + TIME) 
        c:Spawn()
        
        local p = c:GetPhysicsObject() 
        if IsValid(p) then 
            p:SetMass(5000) 
            p:Wake() 
            p:EnableMotion(true)
        end

        util.SpriteTrail(c, 0, Color(0,150,255), false, 40, 1, 3, 0.05, "trails/laser.vmt")
        local l = ents.Create("light_dynamic") 
        l:SetPos(c:GetPos()) 
        l:SetKeyValue("_light","0 150 255 200") 
        l:SetKeyValue("brightness","5") 
        l:SetKeyValue("distance","400") 
        l:SetParent(c) 
        l:Spawn()
        
        net.Start("AD_ChatNotify")
        net.WriteUInt(0, 2) 
        net.Broadcast()
    end

    timer.Create("AD_T", IVAL, 0, Spw)
    
    hook.Add("EntityTakeDamage", "AD_NoDamage", function(target)
        if IsValid(target) and target:GetNWBool("IsAD") then return true end
    end)

    hook.Add("PhysgunPickup", "AD_NoPhys", function(pl, ent) if ent:GetNWBool("IsAD") then return false end end)
    hook.Add("CanTool", "AD_NoTool", function(pl, tr) if IsValid(tr.Entity) and tr.Entity:GetNWBool("IsAD") then return false end end)

    hook.Add("PlayerUse", "AD_U", function(pl, e)
        if IsValid(e) and e:GetNWBool("IsAD") and not e.Opnd then
            if CurTime() < e:GetNWFloat("UnlT", 0) then return false end
            if IsR(pl) then return false end
            if pl.PS_GivePoints then
                e.Opnd = true 
                pl:PS_GivePoints(REW) 
                
                net.Start("AD_ChatNotify")
                net.WriteUInt(1, 2) 
                net.WriteEntity(pl) 
                net.Broadcast()

                e:Remove()
                local ed = EffectData() ed:SetOrigin(e:GetPos()) util.Effect("Explosion", ed)
            end
            return false
        end
    end)
    
    -- Обновленный хук для чат-команды
    hook.Add("PlayerSay", "AD_C", function(pl, t) 
        if t:lower() == "!drop" and pl:IsSuperAdmin() then -- Заменил IsAdmin на IsSuperAdmin
            local pos = pl:GetPos()
            
            -- Устанавливаем новый центр для текущего и будущих аирдропов
            centerX = pos.x
            centerY = pos.y
            dropZ = pos.z + 1000 -- Аирдроп появится на 1000 юнитов выше твоей текущей позиции
            
            Spw() 
            
            -- Уведомляем админа о смене зоны
            pl:ChatPrint("[Система] Установлен новый центр сброса аирдропов! Радиус: " .. dropRadius .. " юнитов.")
            
            return "" 
        end 
    end)
end

if CLIENT then
    surface.CreateFont("AD_F", {font = "Roboto", size = 70, weight = 900})
    hook.Add("PostDrawTranslucentRenderables", "AD_Draw", function()
        for _, e in ipairs(ents.GetAll()) do
            if IsValid(e) and e:GetNWBool("IsAD") then
                local t = e:GetNWFloat("UnlT", 0) - CurTime()
                local ang = EyeAngles()
                ang:RotateAroundAxis(ang:Forward(), 90)
                ang:RotateAroundAxis(ang:Right(), 90)
                cam.Start3D2D(e:GetPos() + Vector(0, 0, 50), Angle(0, ang.y, 90), 0.1)
                    local txt = t > 0 and string.format("%02d:%02d", math.max(0, t / 60), math.max(0, t % 60)) or "ГОТОВ"
                    draw.SimpleText("AIRDROP", "AD_F", 0, -40, Color(0, 150, 255), 1, 1)
                    draw.SimpleText(txt, "AD_F", 0, 40, t > 0 and Color(255, 255, 255) or Color(0, 255, 0), 1, 1)
                cam.End3D2D()
            end
        end
    end)

    net.Receive("AD_ChatNotify", function()
        local msgType = net.ReadUInt(2)
        
        if msgType == 0 then
            local mins = math.floor(TIME / 60)
            chat.AddText(
                Color(0, 150, 255), "📦 [AIRDROP] ", 
                Color(255, 255, 255), "Сброшен! Откроется через ", 
                Color(255, 200, 0), tostring(mins) .. " минут", 
                Color(255, 255, 255), "."
            )
        elseif msgType == 1 then
            local ply = net.ReadEntity()
            if IsValid(ply) then
                chat.AddText(
                    Color(0, 150, 255), "📢 [AIRDROP] ", 
                    ply, 
                    Color(255, 255, 255), " захватил груз и получил ", 
                    Color(0, 255, 0), string.Comma(REW) .. " поинтов!"
                )
            end
        end
    end)
end
