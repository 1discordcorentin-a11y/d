-- oink.industries
-- lua source: addons/gmodrp_guard/lua/autorun/guardslvl.lua
if SERVER then
    util.AddNetworkString("GLA_Open")
    util.AddNetworkString("GLA_Claim")

    local function GLA_GetLevel(ply)
        local lvl = isfunction(ply.GetLevel) and (tonumber(ply:GetLevel()) or 0) or 0
        return lvl
    end

    local function GLA_GetModelCount(ply)
        return 0
    end

    local function GLA_GetOwnership(ply)
        local has_def, has_agr = false, false
        local d = ply.guardData or {}
        has_def = has_def or (tonumber(d.has_defensive) == 1) or d.has_defensive == true
        has_agr = has_agr or (tonumber(d.has_aggressive) == 1) or d.has_aggressive == true
        if ply.gla_level_reward then
            has_def = has_def or ply.gla_level_reward.has_defensive == true
            has_agr = has_agr or ply.gla_level_reward.has_aggressive == true
        end
        if ply.gla_model_reward then
            has_def = has_def or ply.gla_model_reward.has_defensive == true
            has_agr = has_agr or ply.gla_model_reward.has_aggressive == true
        end
        return has_def, has_agr
    end

    local function GLA_SetLevelReward(ply, t)
        ply.gla_level_reward = ply.gla_level_reward or {}
        if t == "defensive" then
            ply.gla_level_reward.has_defensive = true
        elseif t == "aggressive" then
            ply.gla_level_reward.has_aggressive = true
        end
    end

    local function GLA_SetModelReward(ply, t)
        ply.gla_model_reward = ply.gla_model_reward or {}
        if t == "defensive" then
            ply.gla_model_reward.has_defensive = true
        elseif t == "aggressive" then
            ply.gla_model_reward.has_aggressive = true
        end
    end

    local function GLA_ApplyToGuardData(ply, t)
        ply.guardData = ply.guardData or {}
        if t == "defensive" then
            ply.guardData.has_defensive = 1
        elseif t == "aggressive" then
            ply.guardData.has_aggressive = 1
        end
    end

    local function GLA_RemoveModelReward(ply)
        if not ply.gla_model_reward then return end
        if ply.gla_model_reward.has_defensive and ply.guardData then
            ply.guardData.has_defensive = 0
        end
        if ply.gla_model_reward.has_aggressive and ply.guardData then
            ply.guardData.has_aggressive = 0
        end
        ply.gla_model_reward = nil
    end

    -- сохранение уровень
    local function GLA_PersistLevel(ply, t)
        if not IsValid(ply) then return end
        ply:SetPData("gla_level_claimed", 1)
        if t then ply:SetPData("gla_level_type", t) end
    end

    local function GLA_LoadLevel(ply)
        local claimed = tonumber(ply:GetPData("gla_level_claimed") or "0") == 1
        local t = ply:GetPData("gla_level_type")
        if claimed and (t == "defensive" or t == "aggressive") then
            GLA_SetLevelReward(ply, t)
            GLA_ApplyToGuardData(ply, t)
        end
        return claimed, t
    end

    -- сохранение выбора за модели
    local function GLA_GetSavedModelChoice(ply)
        local t = ply:GetPData("gla_model_choice")
        if t == "defensive" or t == "aggressive" then return t end
    end

    local function GLA_SaveModelChoiceOnce(ply, t)
        if t ~= "defensive" and t ~= "aggressive" then return end
        local old = ply:GetPData("gla_model_choice")
        if old ~= "defensive" and old ~= "aggressive" then
            ply:SetPData("gla_model_choice", t)
        end
    end

    local function GLA_ApplySavedModelChoiceIfEligible(ply)
        local t = GLA_GetSavedModelChoice(ply)
        if not t then return end
        local cnt = GLA_GetModelCount(ply)
        if cnt < 9 then return end
        local has_def, has_agr = GLA_GetOwnership(ply)
        if has_def and has_agr then return end
        GLA_SetModelReward(ply, t)
        GLA_ApplyToGuardData(ply, t)
        ply.gla_had9models = true
    end

    -- условия показа
    local function GLA_CanOpen_Level(ply)
        if not IsValid(ply) then return false, "invalid" end
        local lvl = GLA_GetLevel(ply)
        if lvl < 100 then return false, "level" end
        local has_def, has_agr = GLA_GetOwnership(ply)
        if has_def and has_agr then return false, "already_both" end
        local claimed = tonumber(ply:GetPData("gla_level_claimed") or "0") == 1
        if claimed then return false, "claimed" end
        return true
    end

    local function GLA_CanOpen_Models(ply)
        if not IsValid(ply) then return false, "invalid" end
        if GLA_GetSavedModelChoice(ply) then return false, "already_chosen" end
        local cnt = GLA_GetModelCount(ply)
        if cnt < 9 then return false, "few_models" end
        local has_def, has_agr = GLA_GetOwnership(ply)
        if has_def and has_agr then return false, "already_both" end
        return true
    end

    local function GLA_OpenMenu(ply, reason)
        local ok = (reason == "level") and GLA_CanOpen_Level(ply) or GLA_CanOpen_Models(ply)
        if not ok then return end
        local has_def, has_agr = GLA_GetOwnership(ply)
        net.Start("GLA_Open")
            net.WriteBool(has_def)
            net.WriteBool(has_agr)
            net.WriteString(reason or "")
        net.Send(ply)
    end

    hook.Add("PlayerInitialSpawn", "GLA_Award_LoadAndMaybeOpen", function(ply)
        timer.Simple(2, function()
            if not IsValid(ply) then return end

            GLA_LoadLevel(ply)

            if GLA_CanOpen_Level(ply) then
                GLA_OpenMenu(ply, "level")
                return
            end

            local cnt = GLA_GetModelCount(ply)
            if cnt >= 9 then
                if GLA_GetSavedModelChoice(ply) then
                    GLA_ApplySavedModelChoiceIfEligible(ply)
                elseif GLA_CanOpen_Models(ply) then
                    GLA_OpenMenu(ply, "models")
                end
            else
                GLA_RemoveModelReward(ply)
                ply.gla_had9models = false
            end
        end)
    end)

    timer.Create("GLA_CheckModels_Repeat", 3, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) then continue end
            local cnt = GLA_GetModelCount(ply)
            local had9 = ply.gla_had9models or false

            if cnt >= 9 then
                if not had9 then
                    if GLA_GetSavedModelChoice(ply) then
                        GLA_ApplySavedModelChoiceIfEligible(ply)
                    elseif GLA_CanOpen_Models(ply) then
                        GLA_OpenMenu(ply, "models")
                    end
                end
                ply.gla_had9models = true
            else
                if had9 then
                    GLA_RemoveModelReward(ply)
                end
                ply.gla_had9models = false
            end
        end
    end)

    net.Receive("GLA_Claim", function(_, ply)
        local choice = net.ReadString() -- "defensive" / "aggressive"
        local reason = net.ReadString() or "" -- "level" / "models"
        if choice ~= "defensive" and choice ~= "aggressive" then return end

        if reason == "level" then
            local ok = GLA_CanOpen_Level(ply)
            if not ok then return end
            local has_def, has_agr = GLA_GetOwnership(ply)
            if choice == "defensive" and has_def then return end
            if choice == "aggressive" and has_agr then return end
            GLA_SetLevelReward(ply, choice)
            GLA_ApplyToGuardData(ply, choice)
            GLA_PersistLevel(ply, choice)
            return
        end

        if reason == "models" then
            if GLA_GetSavedModelChoice(ply) then return end
            local ok = GLA_CanOpen_Models(ply)
            if not ok then return end
            local has_def, has_agr = GLA_GetOwnership(ply)
            if choice == "defensive" and has_def then return end
            if choice == "aggressive" and has_agr then return end
            GLA_SaveModelChoiceOnce(ply, choice)
            GLA_SetModelReward(ply, choice)
            GLA_ApplyToGuardData(ply, choice)
            return
        end

        if GLA_CanOpen_Level(ply) then
            GLA_SetLevelReward(ply, choice)
            GLA_ApplyToGuardData(ply, choice)
            GLA_PersistLevel(ply, choice)
        elseif GLA_CanOpen_Models(ply) then
            if not GLA_GetSavedModelChoice(ply) then
                GLA_SaveModelChoiceOnce(ply, choice)
                GLA_SetModelReward(ply, choice)
                GLA_ApplyToGuardData(ply, choice)
            end
        end
    end)
else
    -- CLIENT
    local function GLA_OpenMenuClient(has_def, has_agr, reason)
        if has_def and has_agr then return end

        local frame = vgui.Create("DFrame")
        frame:SetSize(480, 240)
        frame:Center()
        frame:SetTitle("Награда за охранника")
        frame:MakePopup()

        local isLevel = (reason == "level")
        local topText = isLevel and "Вы достигли 100 уровня — выберите охранника" or "У вас 9 моделек — выберите охранника (однократно)"
        local lbl = vgui.Create("DLabel", frame)
        lbl:SetPos(20, 30)
        lbl:SetSize(440, 20)
        lbl:SetText(topText)

        local btn_def = vgui.Create("DButton", frame)
        btn_def:SetSize(440, 70)
        btn_def:SetPos(20, 60)
        btn_def:SetFont("DermaLarge")
        btn_def:SetText(has_def and "Защитный уже получен" or "Получить защитного")
        btn_def:SetEnabled(not has_def)
        btn_def.DoClick = function()
            net.Start("GLA_Claim")
                net.WriteString("defensive")
                net.WriteString(reason or "")
            net.SendToServer()
            frame:Close()
        end

        local btn_agr = vgui.Create("DButton", frame)
        btn_agr:SetSize(440, 70)
        btn_agr:SetPos(20, 140)
        btn_agr:SetFont("DermaLarge")
        btn_agr:SetText(has_agr and "Атакующий уже получен" or "Получить атакующего")
        btn_agr:SetEnabled(not has_agr)
        btn_agr.DoClick = function()
            net.Start("GLA_Claim")
                net.WriteString("aggressive")
                net.WriteString(reason or "")
            net.SendToServer()
            frame:Close()
        end
    end

    net.Receive("GLA_Open", function()
        local has_def = net.ReadBool()
        local has_agr = net.ReadBool()
        local reason = net.ReadString() or ""
        GLA_OpenMenuClient(has_def, has_agr, reason)
    end)
end

