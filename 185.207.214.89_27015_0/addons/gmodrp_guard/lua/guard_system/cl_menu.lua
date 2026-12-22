-- oink.industries
-- lua source: addons/gmodrp_guard/lua/guard_system/cl_menu.lua
net.Receive("GuardSystem_UpdateData", function()
    print(LocalPlayer, LocalPlayer())
    LocalPlayer().guardData = net.ReadTable()
end)


function GuardSystem.OpenMenu()
    local ply = LocalPlayer()
    local data = ply.guardData or {}
    local botUrl = mb.GetSocialURL('telegram')

    local frame = vgui.Create("ui_frame")
    frame:SetSize(480, 240)
    frame:Center()
    frame:SetTitle("Меню Охранников")
    frame:MakePopup()

    local btn_def = vgui.Create("DButton", frame)
    btn_def:SetSize(440, 80)
    btn_def:SetPos(20, 40)
    btn_def:SetFont("DermaLarge")
    btn_def:SetText((tonumber(data.has_defensive) == 1 and "Меню защитного охранника") or (botUrl and "Купить защитного охранника" or "Покупка скоро"))
    btn_def:SetEnabled(tonumber(data.has_defensive) == 1 or botUrl ~= nil)
    btn_def.DoClick = function()
        if tonumber(data.has_defensive) == 1 then
            frame:Close()
            GuardSystem.OpenGuardMenu("defensive")
        elseif botUrl then
            gui.OpenURL(botUrl)
        end
    end

    local btn_agr = vgui.Create("DButton", frame)
    btn_agr:SetSize(440, 80)
    btn_agr:SetPos(20, 130)
    btn_agr:SetFont("DermaLarge")
    btn_agr:SetText((tonumber(data.has_aggressive) == 1 and "Меню атакующего охранника") or
        (botUrl and "Купить атакующего охранника" or "Покупка скоро"))
    btn_agr:SetEnabled(tonumber(data.has_aggressive) == 1 or botUrl ~= nil)
    btn_agr.DoClick = function()
        if tonumber(data.has_aggressive) == 1 then
            frame:Close()
            GuardSystem.OpenGuardMenu("aggressive")
        elseif botUrl then
            gui.OpenURL(botUrl)
        end
    end

    -- Таймер на обновление (если нужно)
    timer.Create("GuardSystemMenuRefresh", 1, 0, function()
        local d = ply.guardData or {}
        if not IsValid(frame) then
            timer.Remove("GuardSystemMenuRefresh")
            return
        end
        if tonumber(d.has_defensive) == 1 then
            btn_def:SetText("Меню защитного охранника")
        else
            btn_def:SetText(botUrl and "Купить защитного охранника" or "Покупка скоро")
        end
        if tonumber(d.has_aggressive) == 1 then
            btn_agr:SetText("Меню атакующего охранника")
        else
            btn_agr:SetText(botUrl and "Купить атакующего охранника" or "Покупка скоро")
        end
        btn_def:SetEnabled(tonumber(d.has_defensive) == 1 or botUrl ~= nil)
        btn_agr:SetEnabled(tonumber(d.has_aggressive) == 1 or botUrl ~= nil)
    end)
end

function GuardSystem.OpenGuardMenu(type)
    local ply = LocalPlayer()

    ---@type GuardData
    local data = ply.guardData or {}
    local transactions = data.transactions or {}

    local prefix = (type == "defensive") and "defensive" or "aggressive"
    local enabled = tonumber(data["enabled_" .. prefix] or 1) == 1

    if tonumber(data["has_" .. prefix]) ~= 1 then
        Derma_Message("Вы не купили этого охранника!", "Ошибка", "OK")
        return
    end

    local frame = vgui.Create("ui_frame")
    frame:SetSize(510, 250)
    frame:Center()
    frame:SetTitle("Меню " .. (type == "defensive" and "защитного" or "атакующего") .. " охранника")
    frame:MakePopup()

    local sheet = vgui.Create("DPropertySheet", frame)
    sheet:Dock(FILL)

    function sheet:Paint()

    end

    -- УЛУЧШЕНИЯ
    local upg_panel = vgui.Create("DPanel", sheet)
    upg_panel.Paint = nil

    local lvl_damage = tonumber(data["dmg_level_" .. prefix] or 0)
    local lvl_firerate = tonumber(data["firerate_level_" .. prefix] or 0)
    local max_lvl = 3

    local lbl1 = vgui.Create("DLabel", upg_panel)
    lbl1:SetFont("DermaLarge")
    lbl1:SetPos(10, 10)
    lbl1:SetText("Уровень урона: " .. lvl_damage .. (lvl_damage >= max_lvl and " (макс.)" or ""))
    lbl1:SizeToContents()

    local btn1 = vgui.Create("DButton", upg_panel)
    btn1:SetText("Улучшить урон (" .. GuardSystem.UpgradePrice .. " руб)")
    btn1:SetSize(465, 30)
    btn1:SetPos(10, 50)
    btn1:SetEnabled(lvl_damage < max_lvl)
    btn1.DoClick = function()
        net.Start("GuardSystem_Purchase")
        net.WriteString("upgrade_damage_" .. prefix)
        net.WriteString("")
        net.SendToServer()
        frame:Close()
        timer.Simple(0.3, function() GuardSystem.OpenGuardMenu(type) end)
    end

    if lvl_damage >= max_lvl then
        btn1:SetText("Улучшить урон (максимум)")
        btn1:SetEnabled(false)
    end

    local lbl2 = vgui.Create("DLabel", upg_panel)
    lbl2:SetFont("DermaLarge")
    lbl2:SetPos(10, 100)
    lbl2:SetText("Уровень скорострельности: " .. lvl_firerate .. (lvl_firerate >= max_lvl and " (макс.)" or ""))
    lbl2:SizeToContents()

    local btn2 = vgui.Create("DButton", upg_panel)
    btn2:SetText("Улучшить скорострельность (" .. GuardSystem.UpgradeFireratePrice .. " руб)")
    btn2:SetSize(465, 30)
    btn2:SetPos(10, 140)
    btn2:SetEnabled(lvl_firerate < max_lvl)
    btn2.DoClick = function()
        net.Start("GuardSystem_Purchase")
        net.WriteString("upgrade_firerate_" .. prefix)
        net.WriteString("")
        net.SendToServer()
        frame:Close()
        timer.Simple(0.3, function() GuardSystem.OpenGuardMenu(type) end)
    end

    if lvl_firerate >= max_lvl then
        btn2:SetText("Улучшить скорострельность (максимум)")
        btn2:SetEnabled(false)
    end

    sheet:AddSheet("Улучшения", upg_panel, "icon16/arrow_up.png").Tab.Paint = function(_, w, h)
        if _:IsActive() then
            RNDX.Draw(8, 3, 0, w - 3, h - 4, color_black:WithAlpha(0.4))
        end
    end


    -- модель

    local model_panel = vgui.Create('DPanel', sheet)
    model_panel.Paint = nil

    model_panel.scroll = model_panel:Add('DScrollPanel')
    model_panel.scroll:Dock(FILL)

    local color_red = Color(255, 0, 0)

    for uid, info in pairs(GuardSystem.Skins) do
        if not uid:StartsWith(type) then continue end
        local btn = ui.Create('ui_button')
        local is_owned = transactions[uid]
        local skinPrice = GuardSystem.SkinPrice or 1990
        btn:SetText(info.name .. (not is_owned and ' - ' .. skinPrice .. '₽' or ''))
        if not is_owned then
            btn:SetTextColor(color_red)
        end
        btn:Dock(TOP)

        btn.DoClick = function()
            if not is_owned then
                IGS.BoolRequest('Покупка', ('Вы хотите приобрести %s за %s₽?'):format(info.name, skinPrice),
                    function(bool)
                        if not bool then return end

                        net.Start('GuardSystem_Purchase')
                        net.WriteString('buy_model')
                        net.WriteString(uid)
                        net.SendToServer()
                        frame:Close()
                        timer.Simple(0.3, function() GuardSystem.OpenGuardMenu(type) end)
                    end)
                return
            end
            net.Start('GuardSystem_UpdateData')
            net.WriteUInt(1, 3)
            net.WriteString(prefix)
            net.WriteString(uid)

            net.SendToServer()
        end

        model_panel.scroll:AddItem(btn)
    end

    sheet:AddSheet("Модель", model_panel, "icon16/bricks.png").Tab.Paint = function(_, w, h)
        if _:IsActive() then
            RNDX.Draw(8, 3, 0, w - 3, h - 4, color_black:WithAlpha(0.4))
        end
    end

    -- Включение/выключение

    local enable_panel = vgui.Create("DPanel", sheet)
    enable_panel.Paint = nil

    local toggle_btn = vgui.Create("DButton", enable_panel)
    toggle_btn:SetText(enabled and "Выключить охранника" or "Включить охранника")
    toggle_btn:SetSize(460, 40)
    toggle_btn:SetPos(10, 10)
    toggle_btn.DoClick = function()
        net.Start("GuardSystem_Purchase")
        net.WriteString("set_enabled")
        net.WriteString(prefix)
        net.WriteBool(not enabled)
        net.SendToServer()
        frame:Close()
        timer.Simple(0.3, function() GuardSystem.OpenGuardMenu(type) end)
    end

    -- Смена имени
    local name_label = vgui.Create("DLabel", enable_panel)
    name_label:SetText("Имя охранника:")
    name_label:SetPos(10, 64)
    name_label:SizeToContents()

    local name_entry = vgui.Create("DTextEntry", enable_panel)
    name_entry:SetSize(230, 25)
    name_entry:SetPos(100, 58)
    name_entry:SetText(data["name_" .. prefix] or "")
    name_entry:SetPlaceholderText("до 15 символов")

    local save_name_btn = vgui.Create("DButton", enable_panel)
    save_name_btn:SetText("Сохранить имя")
    save_name_btn:SetSize(120, 25)
    save_name_btn:SetPos(340, 58)
    save_name_btn.DoClick = function()
        local str = name_entry:GetText():sub(1, 15)
        net.Start("GuardSystem_Purchase")
        net.WriteString("set_name")
        net.WriteString(prefix)
        net.WriteString(str)
        net.SendToServer()
        frame:Close()
        timer.Simple(0.3, function() GuardSystem.OpenGuardMenu(type) end)
    end

    sheet:AddSheet("Настройки", enable_panel, "icon16/cog.png").Tab.Paint = function(_, w, h)
        if _:IsActive() then
            RNDX.Draw(8, 3, 0, w - 3, h - 4, color_black:WithAlpha(0.4))
        end
    end
end

local disable = {
    npc_guard_defensive  = true,
    npc_guard_aggressive = true
}

hook.Add('EntityEmitSound', 'removeGuardSteps', function(t)
    local ent = t.Entity
    if ent and IsValid(ent) and disable[ent:GetClass()] then
        return false
    end
end)

