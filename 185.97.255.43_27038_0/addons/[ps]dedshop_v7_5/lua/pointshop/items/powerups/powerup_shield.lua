-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/powerup_shield.lua
ITEM.Name = 'Энергетический Щит'
ITEM.Price = 5000000 
ITEM.Model = 'models/hunter/misc/sphere1x1.mdl'
ITEM.SingleUse = false 

-- Конфигурация
local SHIELD_DURATION = 15
local SHIELD_COOLDOWN = 70 

if SERVER then
    -- Логика активации
    concommand.Add("use_shield", function(ply)
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply:GetNW2Bool("HasEnergyShield") then return end

        local nextUse = ply:GetNW2Float("ShieldNextUse", 0)
        if CurTime() >= nextUse then
            ply:SetNW2Float("ShieldActiveUntil", CurTime() + SHIELD_DURATION)
            ply:SetNW2Float("ShieldNextUse", CurTime() + SHIELD_COOLDOWN)
            
            ply:EmitSound("buttons/combine_button1.wav", 70, 150)
        end
    end)

    hook.Add("EntityTakeDamage", "ShieldLogic", function(ent, dmginfo)
        if not IsValid(ent) or not ent:IsPlayer() then return end
        if not ent:GetNW2Bool("HasEnergyShield") then return end

        if CurTime() < ent:GetNW2Float("ShieldActiveUntil", 0) then
            dmginfo:ScaleDamage(0)
            dmginfo:SetDamage(0)
            return true 
        end
    end)
end

if CLIENT then
    -- Активация по нажатию клавиши I (английская) / Ш (русская)
    hook.Add("PlayerButtonDown", "ShieldKeyActivate", function(ply, button)
        if IsFirstTimePredicted() and button == KEY_I then
            if ply:GetNW2Bool("HasEnergyShield") then
                RunConsoleCommand("use_shield")
            end
        end
    end)

    local SHIELD_MAT = Material("models/props_combine/stasisshield_sheet")

    hook.Add("PostDrawTranslucentRenderables", "DrawEnergyShields", function(bDepth, bSkybox)
        if bSkybox then return end

        local curT = CurTime()

        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) or not ply:Alive() then continue end
            if not ply:GetNW2Bool("HasEnergyShield") then continue end

            if curT < ply:GetNW2Float("ShieldActiveUntil", 0) then
                local center = ply:LocalToWorld(ply:OBBCenter())

                -- Очень тусклый цвет, чтобы не отвлекал
                render.SetColorModulation(0.1, 0.4, 0.8)
                
                -- Почти полная прозрачность (0.02)
                render.SetBlend(0.02) 
                render.SetMaterial(SHIELD_MAT)

                -- Внешняя часть
                render.CullMode(MATERIAL_CULLMODE_CCW)
                render.DrawSphere(center, 55, 30, 30)

                -- Внутренняя часть (для владельца)
                render.CullMode(MATERIAL_CULLMODE_CW)
                render.DrawSphere(center, 55, 30, 30)

                render.CullMode(MATERIAL_CULLMODE_CCW)
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)
            end
        end
    end)

    hook.Add("HUDPaint", "ShieldPowerupHUD", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:GetNW2Bool("HasEnergyShield") then return end

        local nextUse = ply:GetNW2Float("ShieldNextUse", 0)
        local activeUntil = ply:GetNW2Float("ShieldActiveUntil", 0)
        local curT = CurTime()

        local barW, barH = 250, 15
        local x, y = (ScrW() - barW) / 2, ScrH() - 100
        
        draw.RoundedBox(0, x, y, barW, barH, Color(0, 0, 0, 200))

        if curT < activeUntil then
            local timeLeft = (activeUntil - curT) / SHIELD_DURATION
            draw.RoundedBox(0, x, y, barW * timeLeft, barH, Color(0, 150, 255, 120))
            draw.SimpleText("ЩИТ АКТИВЕН", "DermaDefaultBold", x + barW/2, y + barH/2, color_white, 1, 1)
        elseif curT < nextUse then
            local cooldownLeft = 1 - ((nextUse - curT) / SHIELD_COOLDOWN)
            draw.RoundedBox(0, x, y, barW * cooldownLeft, barH, Color(200, 50, 50, 120))
            draw.SimpleText("ЗАРЯДКА: " .. math.ceil(nextUse - curT) .. "с", "DermaDefaultBold", x + barW/2, y + barH/2, color_white, 1, 1)
        else
            draw.RoundedBox(0, x, y, barW, barH, Color(50, 200, 50, 120))
            draw.SimpleText("ЩИТ ГОТОВ (Нажми I)", "DermaDefaultBold", x + barW/2, y + barH/2, color_white, 1, 1)
        end
    end)
end

function ITEM:OnEquip(ply)
    ply:SetNW2Bool("HasEnergyShield", true)
    ply:SetNW2Float("ShieldNextUse", 0)
    ply:SetNW2Float("ShieldActiveUntil", 0)
end

function ITEM:OnHolster(ply)
    ply:SetNW2Bool("HasEnergyShield", false)
    ply:SetNW2Float("ShieldActiveUntil", 0)
end
