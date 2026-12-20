-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/reflect_shield.lua
-- Инициализация предмета PointShop
ITEM.Name = 'Отражающий Щит'
ITEM.Price = 0 -- Цена установлена на 0 для безопасности
ITEM.Model = 'models/effects/combineball.mdl' 
ITEM.SingleUse = false 

-- Запрещаем покупку через магазин
function ITEM:CanPlayerBuy(ply)
    ply:ChatPrint("Этот предмет выдается только администрацией!")
    return false
end

-- Запрещаем продажу, чтобы игроки не получали деньги
function ITEM:CanPlayerSell(ply)
    return false
end

if SERVER then
    util.AddNetworkString("ReflectShield_OpenMenu")
    util.AddNetworkString("ReflectShield_UpdateSettings")

    local DEFAULT_DURATION = 10
    local REFLECT_COOLDOWN = 90

    hook.Add("PlayerInitialSpawn", "ReflectShield_LoadData", function(ply)
        local savedDur = ply:GetPData("ReflectShield_Dur", DEFAULT_DURATION)
        local savedHideFP = ply:GetPData("ReflectShield_HideFP", "0")
        
        ply:SetNW2Float("ReflectCustomDuration", tonumber(savedDur))
        ply:SetNW2Bool("ReflectHideFP", savedHideFP == "1")
    end)

    hook.Add("PlayerSay", "ReflectShieldCommands", function(ply, text)
        local cmd = string.lower(text)
        -- Команда !щит для всех владельцев
        if cmd == "!щит" then
            if ply:GetNW2Bool("HasReflectShield") then
                net.Start("ReflectShield_OpenMenu")
                net.Send(ply)
            else
                ply:ChatPrint("У вас нет Отражающего Щита!")
            end
            return ""
        end

        -- Команда !отражатель только для админов (настройка системы)
        if cmd == "!отражатель" then
            if ply:IsSuperAdmin() then
                net.Start("ReflectShield_OpenMenu")
                net.Send(ply)
            end
            return ""
        end
    end)

    net.Receive("ReflectShield_UpdateSettings", function(len, ply)
        local hideFP = net.ReadBool()
        
        ply:SetNW2Bool("ReflectHideFP", hideFP)
        ply:SetPData("ReflectShield_HideFP", hideFP and "1" or "0")

        -- Обновление длительности только если игрок админ
        if ply:IsSuperAdmin() then
            local dur = net.ReadFloat()
            if dur then
                ply:SetNW2Float("ReflectCustomDuration", dur)
                ply:SetPData("ReflectShield_Dur", dur)
            end
        end
        ply:ChatPrint("Настройки щита сохранены.")
    end)

    concommand.Add("use_reflect_shield", function(ply)
        if not IsValid(ply) or not ply:Alive() or not ply:GetNW2Bool("HasReflectShield") then return end

        local customDur = ply:GetNW2Float("ReflectCustomDuration", DEFAULT_DURATION)
        
        if customDur == 0 and ply:IsSuperAdmin() then
            ply:SetNW2Bool("ReflectIsInfinite", not ply:GetNW2Bool("ReflectIsInfinite"))
            ply:EmitSound("buttons/combine_button1.wav", 70, 120)
            return
        end

        local nextUse = ply:GetNW2Float("ReflectNextUse", 0)
        if CurTime() >= nextUse then
            ply:SetNW2Float("ReflectActiveUntil", CurTime() + customDur)
            ply:SetNW2Float("ReflectNextUse", CurTime() + REFLECT_COOLDOWN)
            ply:EmitSound("npc/turret_floor/active.wav", 70, 100)
        end
    end)

    hook.Add("EntityTakeDamage", "ReflectShieldLogic", function(ent, dmginfo)
        if not IsValid(ent) or not ent:IsPlayer() or not ent:GetNW2Bool("HasReflectShield") then return end
        local isActive = (CurTime() < ent:GetNW2Float("ReflectActiveUntil", 0)) or ent:GetNW2Bool("ReflectIsInfinite")

        if isActive then
            local attacker = dmginfo:GetAttacker()
            local damage = dmginfo:GetDamage()

            if damage > 0 then
                ent:EmitSound("ambient/levels/citadel/zapper_hit.wav", 65, 110)
                local effectData = EffectData()
                local impactPos = dmginfo:GetDamagePosition()
                if impactPos == vector_origin then impactPos = ent:LocalToWorld(ent:OBBCenter()) end
                effectData:SetOrigin(impactPos)
                effectData:SetNormal((impactPos - ent:GetPos()):GetNormalized())
                util.Effect("StunstickImpact", effectData)
            end

            if IsValid(attacker) and attacker != ent and damage > 0 then
                local reflectDmg = DamageInfo()
                reflectDmg:SetDamage(damage)
                reflectDmg:SetAttacker(ent)
                reflectDmg:SetInflictor(ent)
                reflectDmg:SetDamageType(dmginfo:GetDamageType())
                attacker:TakeDamageInfo(reflectDmg)
            end

            dmginfo:ScaleDamage(0)
            dmginfo:SetDamage(0)
            return true 
        end
    end)
end

if CLIENT then
    net.Receive("ReflectShield_OpenMenu", function()
        local isSA = LocalPlayer():IsSuperAdmin()
        local frame = vgui.Create("DFrame")
        
        -- Подбираем размер окна: админам больше (с вводом времени), игрокам меньше
        frame:SetSize(350, isSA and 200 or 140)
        frame:SetTitle("")
        frame:Center()
        frame:MakePopup()
        frame.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(25, 25, 25, 250))
            draw.RoundedBoxEx(8, 0, 0, w, 32, Color(180, 0, 0, 220), true, true, false, false)
            draw.SimpleText("НАСТРОЙКИ ЩИТА", "DermaDefaultBold", w/2, 16, color_white, 1, 1)
        end

        local scroll = vgui.Create("DPanel", frame)
        scroll:Dock(FILL)
        scroll:DockMargin(10, 40, 10, 10)
        scroll.Paint = nil

        local checkFP = vgui.Create("DCheckBoxLabel", scroll)
        checkFP:Dock(TOP)
        checkFP:DockMargin(5, 5, 0, 15)
        checkFP:SetText("Скрыть сферу от первого лица")
        checkFP:SetFont("DermaDefaultBold")
        checkFP:SetTextColor(color_white)
        checkFP:SetValue(LocalPlayer():GetNW2Bool("ReflectHideFP", false))

        local txtDur
        if isSA then
            local lbl = vgui.Create("DLabel", scroll)
            lbl:SetText("ДЛИТЕЛЬНОСТЬ (0 = БЕСКОНЕЧНО):")
            lbl:SetFont("DermaDefaultBold")
            lbl:SetTextColor(color_white)
            lbl:Dock(TOP)
            
            txtDur = vgui.Create("DTextEntry", scroll)
            txtDur:Dock(TOP)
            txtDur:SetNumeric(true)
            txtDur:SetText(LocalPlayer():GetNW2Float("ReflectCustomDuration", 10))
        end

        local btn = vgui.Create("DButton", frame)
        btn:SetText("СОХРАНИТЬ")
        btn:Dock(BOTTOM)
        btn:SetTall(35)
        btn:SetTextColor(color_white)
        btn:SetFont("DermaDefaultBold")
        btn.Paint = function(s, w, h)
            local col = s:IsHovered() and Color(220, 0, 0) or Color(130, 0, 0)
            draw.RoundedBox(6, 5, 5, w - 10, h - 10, col)
        end
        btn.DoClick = function()
            net.Start("ReflectShield_UpdateSettings")
            net.WriteBool(checkFP:GetChecked())
            if isSA and txtDur then 
                net.WriteFloat(tonumber(txtDur:GetValue()) or 10) 
            end
            net.SendToServer()
            frame:Close()
        end
    end)

    -- Всё остальное визуальное оформление (сфера, полоска HUD) осталось без изменений
    hook.Add("PlayerButtonDown", "ReflectShieldKeyActivate", function(ply, button)
        if IsFirstTimePredicted() and button == MOUSE_MIDDLE and ply:GetNW2Bool("HasReflectShield") then
            RunConsoleCommand("use_reflect_shield")
        end
    end)

    local SHIELD_MAT = Material("models/effects/comball_tape")

    hook.Add("PostDrawTranslucentRenderables", "DrawReflectShields", function(bDepth, bSkybox)
        if bSkybox then return end

        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) or not ply:Alive() or not ply:GetNW2Bool("HasReflectShield", false) then continue end
            
            local activeUntil = ply:GetNW2Float("ReflectActiveUntil", 0)
            local isInf = ply:GetNW2Bool("ReflectIsInfinite", false)
            local isActive = (CurTime() < activeUntil) or isInf

            if isActive then
                if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() and ply:GetNW2Bool("ReflectHideFP", false) then 
                    continue 
                end

                local center = ply:LocalToWorld(ply:OBBCenter())
                render.SetColorModulation(1, 0, 0)
                render.SetBlend(0.1)
                render.SetMaterial(SHIELD_MAT)
                render.CullMode(MATERIAL_CULLMODE_CCW)
                render.DrawSphere(center, 60, 50, 50) 
                render.CullMode(MATERIAL_CULLMODE_CW)
                render.DrawSphere(center, 60, 50, 50)
                render.CullMode(MATERIAL_CULLMODE_CCW)
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)
            end
        end
    end)

    hook.Add("HUDPaint", "ReflectShieldHUD", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:GetNW2Bool("HasReflectShield") then return end

        local nextUse = ply:GetNW2Float("ReflectNextUse", 0)
        local activeUntil = ply:GetNW2Float("ReflectActiveUntil", 0)
        local isInf = ply:GetNW2Bool("ReflectIsInfinite")
        local curT = CurTime()

        local barW, barH = 260, 24
        local x, y = (ScrW() - barW) / 2, ScrH() - 85
        
        draw.RoundedBox(6, x - 3, y - 3, barW + 6, barH + 6, Color(0, 0, 0, 230))

        if isInf then
            draw.RoundedBox(4, x, y, barW, barH, Color(220, 0, 0, 200))
            draw.SimpleText("ЩИТ: БЕСКОНЕЧНО", "DermaDefaultBold", x + barW/2, y + barH/2, color_white, 1, 1)
        elseif curT < activeUntil then
            local maxDur = ply:GetNW2Float("ReflectCustomDuration", 10)
            if maxDur <= 0 then maxDur = 10 end
            local timeLeft = math.Clamp((activeUntil - curT) / maxDur, 0, 1)
            draw.RoundedBox(4, x, y, barW * timeLeft, barH, Color(255, 40, 40, 200))
            draw.SimpleText("ОТРАЖАТЕЛЬ АКТИВЕН", "DermaDefaultBold", x + barW/2, y + barH/2, color_white, 1, 1)
        elseif curT < nextUse then
            local cooldownLeft = 1 - ((nextUse - curT) / 90)
            draw.RoundedBox(4, x, y, barW * cooldownLeft, barH, Color(80, 0, 0, 180))
            draw.SimpleText("ЗАРЯДКА: " .. math.ceil(nextUse - curT) .. "с", "DermaDefaultBold", x + barW/2, y + barH/2, color_white, 1, 1)
        else
            draw.RoundedBox(4, x, y, barW, barH, Color(40, 0, 0, 180))
            draw.SimpleText("ОТРАЖАТЕЛЬ ГОТОВ (MOUSE3)", "DermaDefaultBold", x + barW/2, y + barH/2, Color(200, 200, 200), 1, 1)
        end
    end)
end

function ITEM:OnEquip(ply)
    ply:SetNW2Bool("HasReflectShield", true)
end

function ITEM:OnHolster(ply)
    ply:SetNW2Bool("HasReflectShield", false)
    ply:SetNW2Bool("ReflectIsInfinite", false)
    ply:SetNW2Float("ReflectActiveUntil", 0)
end
