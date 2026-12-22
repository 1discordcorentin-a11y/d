-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_hud.lua
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.HUD.DamageHits = PP.HUD.DamageHits or {}

local T = PP.HUD.Theme
local GetPlayerRPName

local function CoreIntegrationEnabled()
    local cfg = PP.HUD.Config.CoreIntegration or {}
    local currency = PP.HUD.Config.Currency or {}
    return cfg.Enabled ~= false and currency.UsePPCore ~= false
end

local function SafeCall(fn, ...)
    if not isfunction(fn) then return nil end
    local ok, result = pcall(fn, ...)
    if ok then return result end
    return nil
end

local function IsProjectHUDOptionEnabled(key)
    if PPChar and isfunction(PPChar.IsHUDOptionEnabled) then
        return PPChar.IsHUDOptionEnabled(key)
    end
    return true
end

local function CleanDisplayText(value, maxLength)
    value = string.Trim(string.gsub(tostring(value or ""), "%c", " "))
    return string.sub(value, 1, math.max(1, tonumber(maxLength) or 192))
end

local function GetCoreEconomyConfig()
    if PP_Core and PP_Core.Config and PP_Core.Config.Economy then
        return PP_Core.Config.Economy
    end
    return nil
end

local function GetPlayerPR(ply)
    PP.HUD.State = PP.HUD.State or table.Copy(PP.HUD.Config.DefaultIdentity or {})

    if CoreIntegrationEnabled() and IsValid(ply) then
        if ply==LocalPlayer() then
            local synced=PP.HUD.GetRequisitionPoints()
            if synced~=nil then return synced end
        end
        local nw = tonumber(ply:GetNWInt("PP_PR", -1)) or -1
        if nw >= 0 then
            PP.HUD.State.requisition_points = nw
            return nw
        end
    end

    return tonumber(PP.HUD.State.requisition_points) or 0
end

local function IsPlayerVIPFromCore(ply)
    PP.HUD.State = PP.HUD.State or table.Copy(PP.HUD.Config.DefaultIdentity or {})

    if CoreIntegrationEnabled() and IsValid(ply) then
        if ply == LocalPlayer() and PP.HUD.GetRequisitionPoints() ~= nil then return PP.HUD.State.vip == true end
        local fromCore = SafeCall(PP_Core and PP_Core.IsVIP, ply)
        if fromCore ~= nil then
            PP.HUD.State.vip = fromCore == true
            return PP.HUD.State.vip
        end

        local nwVip = ply:GetNWBool("PP_IsVIP", false)
        if nwVip == true then
            PP.HUD.State.vip = true
            return true
        end
    end

    return PP.HUD.State.vip == true
end

local function GetSalaryData(ply)
    PP.HUD.State = PP.HUD.State or table.Copy(PP.HUD.Config.DefaultIdentity or {})

    local currency = PP.HUD.Config.Currency or {}
    local amount = tonumber(PP.HUD.State.salary_amount) or tonumber(currency.PassiveGain) or 1000
    local interval = tonumber(PP.HUD.State.salary_interval) or tonumber(currency.PassiveGainDelay) or 600

    if CoreIntegrationEnabled() and ply == LocalPlayer() and PP.HUD.GetRequisitionPoints() ~= nil then
        return math.max(0, math.floor(amount)), math.max(1, interval), tonumber(PP.HUD.State.last_pr_tick) or CurTime()
    end
    local econ = GetCoreEconomyConfig()
    if CoreIntegrationEnabled() and econ then
        amount = tonumber(econ.SalaryAmount) or amount
        interval = tonumber(econ.SalaryInterval) or interval
    end

    if CoreIntegrationEnabled() and IsValid(ply) then

        local charBase = tonumber(ply:GetNWInt("PPChar_BaseSalary", 0)) or 0

        if charBase > 0 then
            amount = charBase
            if econ and econ.UseVIPBonus and IsPlayerVIPFromCore(ply) then
                amount = math.floor(amount * (tonumber(econ.VIPSalaryMultiplier) or 1))
            end
        end

        local coreSalary = SafeCall(PP_Core and PP_Core.GetSalary, ply)
        if tonumber(coreSalary) and tonumber(coreSalary) > 0 then amount = tonumber(coreSalary) end
    end

    local lastTick = tonumber(PP.HUD.State.last_pr_tick) or 0
    if lastTick <= 0 then
        lastTick = CurTime()
        PP.HUD.State.last_pr_tick = lastTick
    end

    return math.max(0, math.floor(amount)), math.max(1, interval), lastTick
end

local function ColorFromTable(tbl, fallback)
    fallback = fallback or T.Color("White")
    if not istable(tbl) then return fallback end
    return Color(
        math.Clamp(math.floor(tonumber(tbl.r or tbl[1] or fallback.r) or fallback.r), 0, 255),
        math.Clamp(math.floor(tonumber(tbl.g or tbl[2] or fallback.g) or fallback.g), 0, 255),
        math.Clamp(math.floor(tonumber(tbl.b or tbl[3] or fallback.b) or fallback.b), 0, 255),
        math.Clamp(math.floor(tonumber(tbl.a or tbl[4] or fallback.a or 255) or fallback.a or 255), 0, 255)
    )
end

local function GetPPCharInfo(ply)
    if not IsValid(ply) then return {} end

    local info = nil
    if PPChar and isfunction(PPChar.GetPlayerCharacterInfo) then
        local ok, result = pcall(PPChar.GetPlayerCharacterInfo, ply)
        if ok and istable(result) then info = result end
    end

    -- Les champs vides du profil confirmé sont significatifs, en particulier
    -- quand le nouveau métier n'a plus de grade.
    if info and PPChar.ClientIdentityCache and info == PPChar.ClientIdentityCache[ply] then return info end
    info = table.Copy(info or {})

    local function readNWString(key, fallback)
        local value = ""
        if ply.GetNW2String then value = tostring(ply:GetNW2String(key, "") or "") end
        if value == "" then value = tostring(ply:GetNWString(key, "") or "") end
        if value ~= "" then return value end
        return fallback or ""
    end

    local function firstText(value, fallback)
        value = tostring(value or "")
        if value ~= "" then return value end
        return tostring(fallback or "")
    end

    info.display_name = firstText(info.display_name, readNWString("PPChar_DisplayName", ""))
    info.branch_id = firstText(info.branch_id, readNWString("PPChar_Branch", ""))
    info.branch_name = firstText(info.branch_name, readNWString("PPChar_BranchName", ""))
    info.branch_code = firstText(info.branch_code, readNWString("PPChar_BranchCode", ""))
    info.branch_force = firstText(info.branch_force, readNWString("PPChar_Force", ""))
    info.grade_id = firstText(info.grade_id, readNWString("PPChar_Grade", ""))
    info.grade_name = firstText(info.grade_name, readNWString("PPChar_GradeName", ""))
    info.specialization_id = firstText(info.specialization_id, firstText(info.spec_id, readNWString("PPChar_Specialization", "")))
    info.specialization_name = firstText(info.specialization_name, readNWString("PPChar_SpecializationName", ""))
    info.service_number = firstText(info.service_number, readNWString("PPChar_ServiceNumber", ""))
    info.description = firstText(info.description, readNWString("PPChar_Description", ""))

    return info
end

local function GetPPCharBranchColor(ply, info)
    if IsValid(ply) and PPChar and isfunction(PPChar.GetPlayerBranchColor) then
        local ok, col = pcall(PPChar.GetPlayerBranchColor, ply)
        if ok and istable(col) and col.r and col.g and col.b then
            return ColorFromTable(col, T.Color("White"))
        end
    end

    if istable(info) and istable(info.branch_color) then
        return ColorFromTable(info.branch_color, T.Color("White"))
    end

    if IsValid(ply) and ply == LocalPlayer() and PP.HUD.State and istable(PP.HUD.State.branch_color) then
        return ColorFromTable(PP.HUD.State.branch_color, T.Color("White"))
    end

    if IsValid(ply) then
        return Color(
            PPChar.ReadPlayerState(ply,"PPChar_BranchColorR", 245),
            PPChar.ReadPlayerState(ply,"PPChar_BranchColorG", 248),
            PPChar.ReadPlayerState(ply,"PPChar_BranchColorB", 250),
            PPChar.ReadPlayerState(ply,"PPChar_BranchColorA", 255)
        )
    end

    return T.Color("White")
end

local function GetPPCharIdentityDisplay(ply, projected)
    local info = projected or GetPPCharInfo(ply)
    local branch = CleanDisplayText(info.branch_name, 128)
    local grade = CleanDisplayText(info.grade_name, 128)
    local spec = CleanDisplayText(info.specialization_name, 128)
    local display = CleanDisplayText(info.display_name, 192)

    if branch == "" and info.branch_id ~= "" then branch = CleanDisplayText(info.branch_id, 64) end
    if grade == "" and info.grade_id ~= "" then grade = CleanDisplayText(info.grade_id, 64) end
    if spec == "" and info.specialization_id ~= "" then spec = CleanDisplayText(info.specialization_id, 64) end

    return {
        display_name = display,
        branch = branch,
        grade = grade,
        specialization = spec,
        color = projected and projected.branch_color or GetPPCharBranchColor(ply, info),
        raw = info
    }
end

local function Normalize360(angle)
    angle = tonumber(angle) or 0
    angle = angle % 360
    if angle < 0 then angle = angle + 360 end
    return angle
end

PP.HUD.LastViewAngles = PP.HUD.LastViewAngles or nil

local function CacheViewAngles(angles)
    if not angles then return end
    PP.HUD.LastViewAngles = Angle(angles.p or 0, angles.y or 0, angles.r or 0)
end

hook.Add("CalcView", "PP.HUD.CacheCompassViewAngles", function(ply, origin, angles)
    if IsValid(ply) and ply == LocalPlayer() then
        CacheViewAngles(angles)
    end
end)

hook.Add("RenderScene", "PP.HUD.CacheCompassRenderAngles", function(origin, angles)
    if PP_SquadView and PP_SquadView.Rendering then return end
    CacheViewAngles(angles)
end)

local function GetCompassViewYaw(ply)
    if IsValid(ply) and ply:InVehicle() and PP.HUD.LastViewAngles then
        return PP.HUD.LastViewAngles.y or 0
    end

    local eye = EyeAngles and EyeAngles() or nil
    if eye then return eye.y or 0 end

    if IsValid(ply) then
        local ang = ply:EyeAngles()
        if ang then return ang.y or 0 end
    end

    return 0
end

local localSpeaking

local function IsCustomVoiceEnabled()
    return PP.HUD.IsCustomEnabled("VoiceStatus") or PP.HUD.IsCustomEnabled("VoiceSelfStatus")
end

local function DisableNativeVoiceIcons()
    if not IsCustomVoiceEnabled() and not PP.HUD.IsCustomEnabled("OverheadNames") then return end
    local cv = GetConVar and GetConVar("mp_show_voice_icons") or nil
    if cv and cv:GetInt() ~= 0 then
        RunConsoleCommand("mp_show_voice_icons", "0")
    end
end

timer.Simple(0, DisableNativeVoiceIcons)
timer.Simple(2, DisableNativeVoiceIcons)

hook.Add("InitPostEntity", "PP.HUD.DisableNativeVoiceIcons", DisableNativeVoiceIcons)

local function HideNativeVoicePanelsOnce()
    if not IsCustomVoiceEnabled() then return end

    if IsValid(g_VoicePanelList) then
        g_VoicePanelList:SetVisible(false)
        g_VoicePanelList:SetAlpha(0)
    end

    if GAMEMODE and IsValid(GAMEMODE.VoicePanelList) then
        GAMEMODE.VoicePanelList:SetVisible(false)
        GAMEMODE.VoicePanelList:SetAlpha(0)
    end
end

hook.Add("PlayerStartVoice", "PP.HUD.TrackVoiceStart", function(ply)
    if IsValid(ply) and ply == LocalPlayer() then localSpeaking = true end

    DisableNativeVoiceIcons()
    if IsCustomVoiceEnabled() then
        timer.Simple(0, HideNativeVoicePanelsOnce)
    end
end)

hook.Add("PlayerEndVoice", "PP.HUD.TrackVoiceEnd", function(ply)
    if IsValid(ply) and ply == LocalPlayer() then localSpeaking = false end
end)

hook.Add("ShutDown", "PP.HUD.ClearVoiceSpeakers", function()
    localSpeaking = nil
end)

local function GetConfiguredMaxHealth(ply)
    local cfg = PP.HUD.Config.Resources or {}
    local fallback = tonumber(cfg.DefaultMaxHealth) or 100
    local maxHealth = nil
    if IsValid(ply) and ply.GetMaxHealth then
        local ok, value = pcall(ply.GetMaxHealth, ply)
        if ok and tonumber(value) and tonumber(value) > 0 then maxHealth = tonumber(value) end
    end
    return math.max(1, maxHealth or fallback)
end

local function GetConfiguredMaxArmor(ply)
    local cfg = PP.HUD.Config.Resources or {}
    local fallback = tonumber(cfg.DefaultMaxArmor) or 100
    local maxArmor = fallback

    if IsValid(ply) then
        if ply.GetMaxArmor then
            local ok, value = pcall(ply.GetMaxArmor, ply)
            if ok and tonumber(value) and tonumber(value) > 0 then
                maxArmor = tonumber(value)
            end
        end

        local nwMax = tonumber(PPChar.ReadPlayerState(ply,"PP_MaxArmor", 0)) or 0
        if nwMax <= 0 and ply.GetNW2Int then nwMax = tonumber(ply:GetNW2Int("PP_MaxArmor", 0)) or 0 end
        if nwMax <= 0 then nwMax = tonumber(ply:GetNWInt("MaxArmor", 0)) or 0 end
        if nwMax > 0 then maxArmor = nwMax end
    end

    return math.max(1, maxArmor)
end

PP.HUD.ResourceSurplusRefs = PP.HUD.ResourceSurplusRefs or {}

local function GetSurplusReference(resourceKey, surplus, maximum)
    surplus = math.max(0, tonumber(surplus) or 0)
    maximum = math.max(1, tonumber(maximum) or 100)

    if not resourceKey then
        return maximum * math.max(0.01, tonumber((PP.HUD.Config.Resources or {}).SurplusBarReferenceMultiplier) or 1)
    end

    PP.HUD.ResourceSurplusRefs[resourceKey] = PP.HUD.ResourceSurplusRefs[resourceKey] or { reference = 0, last = 0 }
    local data = PP.HUD.ResourceSurplusRefs[resourceKey]
    local multiplier = math.max(0.01, tonumber((PP.HUD.Config.Resources or {}).SurplusBarReferenceMultiplier) or 1)

    if surplus <= 0 then
        data.reference = 0
        data.last = 0
        return maximum
    end

    if surplus > (data.last or 0) then
        data.reference = surplus * multiplier
    end

    data.last = surplus
    return math.max(1, data.reference or surplus, surplus)
end

local function GetResourceState(current, maximum, resourceKey)
    current = math.floor(tonumber(current) or 0)
    maximum = math.max(1, math.floor(tonumber(maximum) or 100))
    local baseValue = math.Clamp(current, 0, maximum)
    local surplus = math.max(0, current - maximum)
    local surplusReference = GetSurplusReference(resourceKey, surplus, maximum)
    return {
        current = current,
        maximum = maximum,
        baseValue = baseValue,
        baseFraction = baseValue / maximum,
        surplus = surplus,
        surplusFraction = surplus > 0 and math.Clamp(surplus / surplusReference, 0, 1) or 0,
        surplusReference = surplusReference
    }
end

local function DrawStatusCluster(ply)
    if not PP.HUD.IsCustomEnabled("Health") and not PP.HUD.IsCustomEnabled("Armor") then return end
    local actor=PP_Core.Critical.OwnActor
    local armor=ply:Armor()
    PP.UI.HUD.Vitals({
        health=PP.HUD.IsCustomEnabled("Health") and GetResourceState(ply:Health(),GetConfiguredMaxHealth(ply),"health") or nil,
        armor=PP.HUD.IsCustomEnabled("Armor") and GetResourceState(armor,GetConfiguredMaxArmor(ply),"armor") or nil,
        equipment=PP.UI.HUD.VitalsEquipment(ply,armor),
        character=actor and actor.character_id
    })
end

local function DrawAmmoCluster(ply)
    PP.HUD.DrawTacticalAmmo(ply)
end

local function DrawCompass(ply)
    if not PP.HUD.IsCustomEnabled("Compass") then return end

    local characterMenu = Aden_DC and Aden_DC.ClientSideMenu or nil
    if characterMenu and (IsValid(characterMenu.frame) or IsValid(characterMenu.playerRagdoll)) then return end

    local cfg = PP.HUD.Config.Compass or {}
    local mapNorth = tonumber(cfg.MapNorthYaw) or 0

    local heading = Normalize360(mapNorth - GetCompassViewYaw(ply))

    PP.UI.HUD.Compass({heading=heading,directions=cfg.Directions,visible=cfg.VisibleDegrees,
        step=cfg.TickStep,major=cfg.MajorStep,edgeFade=cfg.EdgeFadeDegrees,activeTolerance=cfg.CardinalActiveTolerance})
end

local function GetPassiveIncomeProgress(ply)
    local salaryAmount, cycle, lastTick = GetSalaryData(ply)
    local elapsed = (CurTime() - lastTick) % cycle
    local remain = math.max(0, cycle - elapsed)
    return elapsed, cycle, math.floor(remain / 60), math.floor(remain % 60), salaryAmount
end

local function IsHoldingToolgun(ply)
    if not IsValid(ply) then return false end
    local cfg = PP.HUD.Config.IdentityPanel or {}
    if cfg.HideWhenHoldingToolgun ~= true then return false end

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return false end

    local class = string.lower(wep:GetClass() or "")
    local toolgunClasses = cfg.ToolgunClasses or { gmod_tool = true }
    if toolgunClasses[class] == true then return true end

    return class == "gmod_tool" or class == "toolgun" or string.find(class, "toolgun", 1, true) ~= nil
end

local function DrawIdentityPanel(ply)
    if not PP.HUD.IsCustomEnabled("IdentityPanel") or IsHoldingToolgun(ply) then return end
    local s=PP.HUD.State or PP.HUD.Config.DefaultIdentity
    local display=GetPPCharIdentityDisplay(ply)
    local fallback=tostring(s.matricule or "")
    if fallback=="" then fallback=ply:Nick() end
    local salary,salaryFraction
    if PP.HUD.IsCustomEnabled("PassiveIncomeTimer") then
        local elapsed,cycle,minutes,seconds,amount=GetPassiveIncomeProgress(ply)
        salary=string.format("+%d %s · %02d:%02d",amount,PP.HUD.Config.Currency.Short,minutes,seconds)
        salaryFraction=math.Clamp(elapsed/math.max(1,cycle),0,1)
    end
    local details={}
    for _,key in ipairs({"grade","specialization"}) do
        local value=display[key]~="" and display[key] or s[key]
        if value and value~="" and value~="N/A" then details[#details+1]=value end
    end
    PP.UI.HUD.Identity({name=display.display_name~="" and display.display_name or fallback,
        details=details,money=string.Comma(GetPlayerPR(ply)),currency=PP.HUD.Config.Currency.Short,
        vip=IsPlayerVIPFromCore(ply),salary=salary,salaryFraction=salaryFraction,
        branch=display.branch~="" and display.branch or s.branch,branchColor=display.color})
end

local function DrawPassiveIncomeTimer()
    if not PP.HUD.IsCustomEnabled("PassiveIncomeTimer") or PP.HUD.IsCustomEnabled("IdentityPanel") then return end
    local ply=LocalPlayer()
    if not IsValid(ply) then return end
    local minutes,seconds,amount=select(3,GetPassiveIncomeProgress(ply))
    PP.UI.HUD.Income(string.format("+%d %s · %02d:%02d",amount,PP.HUD.Config.Currency.Short,minutes,seconds))
end

local function DrawTargetId(ply)
    if not PP.HUD.IsCustomEnabled("TargetID") then return end
    local tr = ply:GetEyeTrace()
    if not tr or not IsValid(tr.Entity) then return end
    if tr.HitPos:DistToSqr(ply:EyePos()) > 250000 then return end
    local ent = tr.Entity
    if ent:IsPlayer() and PP.HUD.IsCustomEnabled("OverheadNames") then return end
    if ent:IsPlayer() and PPSensors and PPSensors.IdentityHidden(ent) then return end
    local name
    if ent:IsPlayer() then
        name = GetPlayerRPName and GetPlayerRPName(ent) or ""
        if name == "" then name = ent:Nick() end
    else
        name = isstring(ent.PrintName) and ent.PrintName or ent:GetClass()
        name = language.GetPhrase(name)
    end
    if not name or name == "" then return end
local health=ent:IsPlayer() and GetResourceState(ent:Health(),GetConfiguredMaxHealth(ent)) or nil
    PP.UI.HUD.Target({name=name,health=health and health.baseFraction})
end

local function DrawVoiceStatus(ply)
    if not PP.HUD.IsCustomEnabled("VoiceSelfStatus") then return end
    if localSpeaking ~= true and (localSpeaking ~= nil or not ply:IsSpeaking()) then return end
    if PPRaven and PPRaven.CommunicationBlocked and PPRaven.CommunicationBlocked(ply, ply) then return end
    PP.UI.HUD.VoiceSelf()
end

GetPlayerRPName = function(ply, clean)
    if not IsValid(ply) then return "" end
    local projected = PPChar.GetPresentationIdentity and PPChar.GetPresentationIdentity(ply, LocalPlayer())
    if projected then return projected.display_name end
    clean = clean or CleanDisplayText

    local keys = { "PPChar_DisplayName", "PP_RPName", "RPName", "rpname", "DarkRP_RPName" }
    for _, key in ipairs(keys) do
        local value = ""
        if ply.GetNW2String then value = ply:GetNW2String(key, "") or "" end
        if value == "" then value = ply:GetNWString(key, "") or "" end
        if value ~= "" then return clean(value) end
    end

    if ply.getDarkRPVar then
        local ok, value = pcall(ply.getDarkRPVar, ply, "rpname")
        if ok and value and value ~= "" then return clean(value) end
    end

    return ""
end

local function IsPlayerTyping(ply)
    if not IsValid(ply) then return false end

    if ply == LocalPlayer() and PP.HUD.Runtime and PP.HUD.Runtime.LocalTyping ~= nil then return PP.HUD.Runtime.LocalTyping end

    if ply.IsTyping then
        local ok, value = pcall(ply.IsTyping, ply)
        if ok and value == true then return true end
    end

    if ply.GetNW2Bool and ply:GetNW2Bool("PP_IsTyping", false) then return true end
    return ply:GetNWBool("IsTyping", false)
end

local function SendTypingState(isTyping)
    PP.HUD.Runtime = PP.HUD.Runtime or {}
    local previous = PP.HUD.Runtime.LocalTyping == true
    PP.HUD.Runtime.LocalTyping = isTyping
    if previous == isTyping then return end

    if net and util.NetworkStringToID and util.NetworkStringToID("PP.HUD.Typing") ~= 0 then
        net.Start("PP.HUD.Typing")
            net.WriteBool(isTyping == true)
        net.SendToServer()
    end
end

PP.HUD.SendTypingState = SendTypingState
hook.Add("StartChat", "PP.HUD.TypingStateStart", function()
    SendTypingState(true)
end)

hook.Add("FinishChat", "PP.HUD.TypingStateEnd", function()
    SendTypingState(false)
end)

hook.Add("ShutDown", "PP.HUD.TypingStateShutdown", function()
    if PP and PP.HUD and PP.HUD.Runtime and PP.HUD.Runtime.LocalTyping then
        SendTypingState(false)
    end
end)

local function CleanOverheadInlineText(text)
    text = tostring(text or "")
    text = string.gsub(text, "%c", " ")
    text = string.gsub(text, "%s+", " ")
    return string.Trim(text)
end

local extraConcealment = {
    "Cloaked", "IsCloaked", "Invisible", "IsInvisible", "cloaked", "invisible", "SAM_Cloaked", "sam_cloaked",
}
local allConcealment = {
    "CloakActive", "PP_IsCloaked", "PP_Cloaked", "PP_Invisible", "PP_VJ_Possessing", unpack(extraConcealment),
}

local function IsPlayerInvisibleForOverhead(ply, cfg)
    local sensors, staff = PPSensors, PPStaffSafety
    if sensors and sensors.IdentityHidden(ply) then return true end
    -- Le lecteur commun vient déjà de vérifier l'alpha, SAM et les clés PP.
    -- Un adaptateur ou une configuration spécifique garde tous ses contrôles.
    local common = sensors and sensors.IdentityHidden == sensors.DefaultIdentityHidden
        and sensors.Hidden == sensors.DefaultHidden and staff and staff.IsHidden == staff.DefaultIsHidden
    if not common then
        if ply:GetNWBool("PP_CoreStaffNoClipActive", false) then return true end
        if ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked", false) then return true end
    end
    local threshold = tonumber(cfg.InvisibleAlphaThreshold) or 20
    if (not common or threshold >= 50) and ply:GetColor().a <= threshold then return true end
    local keys = cfg.InvisibleNWBoolKeys or (common and extraConcealment or allConcealment)
    local read, read2 = ply.GetNWBool, ply.GetNW2Bool
    for i = 1, #keys do
        local key = keys[i]
        if cfg.InvisibleNWBoolKeys then key = tostring(key or "") end
        if key ~= "" and (read2 and read2(ply, key, false) or read(ply, key, false)) then return true end
    end
    return false
end

local function GetOverheadName(ply)
    local rpName = GetPlayerRPName(ply, CleanOverheadInlineText)
    if rpName ~= "" then return rpName end
    return ply:Nick() or "Opérateur"
end

local function GetOverheadPosition(ply, cfg)
    cfg = cfg or PP.HUD.Config.OverheadNames or {}
    local offset = tonumber(cfg.HeadOffset) or 7
    if PPRaven and PPRaven.InDimension(ply) then
        local _,maxs=PPRaven.RefugeHull(ply)
        return PPRaven.Position(ply)+Vector(0,0,maxs.z+offset)
    end

    local _, maxs = ply:GetCollisionBounds()
    if not maxs then maxs = ply:OBBMaxs() end
    if maxs then
        return ply:GetPos() + Vector(0, 0, maxs.z + offset)
    end

    return ply:EyePos() + Vector(0, 0, offset)
end

PP.HUD.GetOverheadPosition = GetOverheadPosition
PP.HUD.IsPlayerTyping = IsPlayerTyping

local overheadTraceMask = bit.bor(MASK_SHOT, CONTENTS_GRATE)
local overheadSamplePeriod = 0.08
local overheadConeCosSqr = math.cos(math.rad(3.25)) ^ 2
local overheadMaxConeTraces = 3
local overheadFadeIn, overheadFadeOut = 0.34, 0.54
local refugeHullAngle = Angle(0, 0, 0)
local nextOverheadSample = 0
local overhead

local function overheadView(localPly)
    if not IsValid(localPly) or not PP.HUD.IsCustomEnabled("OverheadNames") then return false end
    local ui = PP.UI
    if not ui or not ui.Ease or not ui.HUD or not ui.HUD.Overhead then return false end
    if PP.HUD.GetScenePresentation and PP.HUD.GetScenePresentation(localPly) then return false end
    if PPReprint and PPReprint.IsPrinting(localPly) then return false end
    if PPAngelReturn and PPAngelReturn.IsScouting and PPAngelReturn.IsScouting(localPly) then return false end
    if PP.HUD.IsStaffNoClipOverlayActive and PP.HUD.IsStaffNoClipOverlayActive() then return false end
    if PPRaven and PPRaven.InDimension(localPly) then
        local view = PPRaven.RefugeView
        if not view then return false end
        return true, view
    end
    return true
end

local function overheadDistance(cfg)
    local units = tonumber(PP_Core and PP_Core.Config and PP_Core.Config.UnitsPerMeter) or 52.4934
    return math.min(15 * units, tonumber(cfg.EnabledDistance) or math.huge)
end

local function overheadEligible(ply, localPly, cfg, view)
    if not IsValid(ply) or ply == localPly or not ply:IsPlayer() or not ply:Alive() then return false end
    if PPLimbo and PPLimbo.IsSeparated and PPLimbo.IsSeparated(localPly, ply) then return false end
    if PPRaven and (not not PPRaven.InDimension(ply)) ~= (view ~= nil) then return false end
    if PPChar.ReadPlayerState(ply, "PPChar_NoActiveCharacter", false) or ply:IsDormant() then return false end
    if PPStaffSafety and PPStaffSafety.CanSeeInRoster and not PPStaffSafety.CanSeeInRoster(localPly, ply) then return false end
    return not IsPlayerInvisibleForOverhead(ply, cfg)
end

local function overheadProjection(ply, localPly)
    local perceived = PPMiniEvents and PPMiniEvents.GetGasImpostor and PPMiniEvents.GetGasImpostor(ply) or ply
    return perceived, PPChar.GetPresentationIdentity and PPChar.GetPresentationIdentity(perceived, localPly)
end

local function overheadIdentity(perceived, projected)
    local charDisplay = GetPPCharIdentityDisplay(perceived, projected)
    local name = CleanOverheadInlineText(charDisplay.raw.display_name)
    if name == "" and not projected then name = CleanOverheadInlineText(GetOverheadName(perceived)) end
    if name == "" then name = "Opérateur" end
    local job = CleanOverheadInlineText(charDisplay.raw.job_name)
    if job == "" and not projected then job = CleanOverheadInlineText(PPChar.ReadPlayerState(perceived, "PPChar_JobName", "")) end
    if job == "" then job = charDisplay.branch end
    local jobColor = charDisplay.color
    if not projected then jobColor = team.GetColor(perceived:Team()) or jobColor end
    return {name = name, job = job, jobColor = jobColor}
end

local function overheadTrace(localPly, origin, destination)
    return util.TraceLine({start = origin, endpos = destination, filter = localPly, mask = overheadTraceMask})
end

local function visibleOverheadTarget(localPly, ply, origin, view)
    if view then
        local dream = ply:GetDream()
        if not dream then return false end
        local center = PPRaven.Position(ply) + Vector(0, 0, 36)
        local trace = PPRaven.SweepBox(origin, center - origin, vector_origin, vector_origin, dream.RefugeBoxes)
        return trace and not trace.Hit
    end
    local trace = overheadTrace(localPly, origin, ply:WorldSpaceCenter())
    if trace and (not trace.Hit or trace.Entity == ply) then return true end
    trace = overheadTrace(localPly, origin, ply:EyePos())
    return trace and (not trace.Hit or trace.Entity == ply)
end

local function coneOverheadTarget(localPly, cfg, origin, forward, distance, view)
    local candidates = {}
    local limit = distance * distance
    local horizontalSqr = forward.x * forward.x + forward.y * forward.y
    for _, ply in player.Iterator() do
        if ply == localPly or not IsValid(ply) or ply:IsDormant() then continue end
        local center, eyeZ
        if view then
            if not overheadEligible(ply, localPly, cfg, view) then continue end
            local mins, maxs = PPRaven.RefugeHull(ply)
            center = PPRaven.Position(ply) + (mins + maxs) * .5
            eyeZ = center.z + (maxs.z - mins.z) * .35
        else
            center = ply:WorldSpaceCenter()
        end
        local direction = center - origin
        -- Project the ray height onto the torso-to-eye segment before allowing a small angular margin.
        if horizontalSqr > .0001 then
            local dx, dy = direction.x, direction.y
            local horizontalDepth = forward.x * dx + forward.y * dy
            if horizontalDepth <= 0 then continue end
            -- La hauteur du rayon ne peut rapprocher un centre déjà hors de
            -- portée en XY. Une marge couvre les arrondis des vecteurs Source.
            if dx * dx + dy * dy > limit + 1 then continue end
            if not view then eyeZ = ply:EyePos().z end
            local rayZ = forward.z * horizontalDepth / horizontalSqr
            local eyes = eyeZ - origin.z
            direction.z = math.Clamp(rayZ, math.min(direction.z, eyes), math.max(direction.z, eyes))
        end
        local depth = forward:Dot(direction)
        if depth <= 0 then continue end
        local distSqr = direction:Dot(direction)
        if distSqr >= limit or depth * depth < distSqr * overheadConeCosSqr then continue end
        if not view and not overheadEligible(ply, localPly, cfg, view) then continue end
        if origin:DistToSqr(GetOverheadPosition(ply, cfg)) >= limit then continue end

        local score = depth * depth / distSqr
        for index = 1, overheadMaxConeTraces do
            local current = candidates[index]
            if not current or score > current.score or score == current.score and distSqr < current.distance then
                table.insert(candidates, index, {ply = ply, score = score, distance = distSqr})
                candidates[overheadMaxConeTraces + 1] = nil
                break
            end
        end
    end

    for _, candidate in ipairs(candidates) do
        if visibleOverheadTarget(localPly, candidate.ply, origin, view) then return candidate.ply end
    end
end

local function aimedOverheadTarget(localPly, cfg, origin, angles, distance, view)
    local forward = angles:Forward()
    local direction = forward * distance
    if not view then
        local trace = overheadTrace(localPly, origin, origin + direction)
        local ply = trace and trace.Entity
        if overheadEligible(ply, localPly, cfg, view)
            and origin:DistToSqr(GetOverheadPosition(ply, cfg)) < distance * distance then return ply end
    else
        local nearest, nearestFraction = nil, 1
        for _, ply in player.Iterator() do
            if overheadEligible(ply, localPly, cfg, view) then
                local mins, maxs = PPRaven.RefugeHull(ply)
                local _, _, fraction = util.IntersectRayWithOBB(origin, direction,
                    PPRaven.Position(ply), refugeHullAngle, mins, maxs)
                if fraction and fraction < nearestFraction and visibleOverheadTarget(localPly, ply, origin, view) then
                    nearest, nearestFraction = ply, fraction
                end
            end
        end
        if nearest then return nearest end
    end

    return coneOverheadTarget(localPly, cfg, origin, forward, distance, view)
end

local function overheadOpacity(state, now)
    local duration = state.aimed and overheadFadeIn or overheadFadeOut
    local fraction = PP.UI.Ease(math.Clamp((now - state.changed) / duration, 0, 1))
    return Lerp(fraction, state.alpha, state.aimed and 1 or 0)
end

local function isOverheadSpeaker(ply, localPly)
    if PPRaven and PPRaven.CommunicationBlocked and PPRaven.CommunicationBlocked(ply, localPly) then return false end
    return ply:IsSpeaking()
end

hook.Add("Think", "PP.HUD.SampleOverheadTarget", function()
    local now = SysTime()
    if now < nextOverheadSample then return end
    nextOverheadSample = now + overheadSamplePeriod
    local localPly = LocalPlayer()
    local allowed, view = overheadView(localPly)
    local cfg = PP.HUD.Config.OverheadNames or {}
    local distance = allowed and overheadDistance(cfg) or 0
    if distance <= 0 then
        overhead = nil
        return
    end

    local origin = view and view.origin or localPly:EyePos()
    local angles = view and view.angles or localPly:EyeAngles()
    local distanceSqr = distance * distance
    local ply = aimedOverheadTarget(localPly, cfg, origin, angles, distance, view)
    if overheadEligible(ply, localPly, cfg, view) and origin:DistToSqr(GetOverheadPosition(ply, cfg)) < distanceSqr then
        if not overhead or overhead.ply ~= ply or overhead.refuge ~= (view ~= nil) then
            overhead = {ply = ply, refuge = view ~= nil, changed = now, alpha = 0, aimed = true}
        elseif not overhead.aimed then
            overhead.alpha, overhead.changed, overhead.aimed = overheadOpacity(overhead, now), now, true
        end
        local perceived, projected = overheadProjection(ply, localPly)
        overhead.perceived, overhead.projected = perceived, projected
        overhead.data = overheadIdentity(perceived, projected)
        return
    end

    if not overhead then return end
    ply = overhead.ply
    if overhead.refuge ~= (view ~= nil) or not overheadEligible(ply, localPly, cfg, view)
        or origin:DistToSqr(GetOverheadPosition(ply, cfg)) >= distanceSqr
        or not visibleOverheadTarget(localPly, ply, origin, view) then
        overhead = nil
        return
    end
    if overhead.aimed then
        overhead.alpha, overhead.changed, overhead.aimed = overheadOpacity(overhead, now), now, false
    end
end)

hook.Remove("PostPlayerDraw", "PP.HUD.OverheadNames3D2D")
local function drawOverhead(pos, origin, identity, alpha, speaking, typing, fov)
    local delta = pos - origin
    local yaw = delta:Angle().y
    local scale = PP.UI.HUD.OverheadScale(delta:Length(), fov)
    local previousClipping = surface.DisableClipping(true)
    cam.Start3D2D(pos, Angle(0, yaw - 90, 90), scale)
    PP.UI.HUD.Overhead(identity, alpha, speaking, typing)
    cam.End3D2D()
    surface.DisableClipping(previousClipping)
end

local function drawOverheadPlayers(localPly, origin, view)
    local cfg = PP.HUD.Config.OverheadNames or {}
    local limit = overheadDistance(cfg)
    if limit <= 0 then return end
    local distanceSqr = limit * limit
    local refuge = view ~= nil
    local state = overhead
    if not state then return end
    local ply = state.ply
    if state.refuge ~= refuge or not overheadEligible(ply, localPly, cfg, view) then
        overhead = nil
        return
    end

    local pos = GetOverheadPosition(ply, cfg)
    local alpha = overheadOpacity(state, SysTime())
    if origin:DistToSqr(pos) >= distanceSqr or (alpha <= 0 and not state.aimed) then
        overhead = nil
        return
    end
    if alpha <= 0 then return end
    if not view and PPPathfinder and PPPathfinder.ShowsIdentity and PPPathfinder.ShowsIdentity(ply) then return end

    local perceived, projected = overheadProjection(ply, localPly)
    if perceived ~= state.perceived or projected ~= state.projected then
        state.perceived, state.projected = perceived, projected
        state.data = overheadIdentity(perceived, projected)
    end
    drawOverhead(pos, origin, state.data, alpha, isOverheadSpeaker(ply, localPly),
        state.aimed and IsPlayerTyping(ply), view and view.fov or localPly:GetFOV())
end

hook.Add("PostDrawTranslucentRenderables", "PP.HUD.OverheadNames3D2D", function(depth, skybox)
    if depth or skybox then return end
    local localPly = LocalPlayer()
    local allowed, view = overheadView(localPly)
    if allowed and not view then drawOverheadPlayers(localPly, EyePos()) end
end)

hook.Add("HUDPaint", "PP.HUD.OverheadNames3D2D", function()
    local localPly = LocalPlayer()
    local allowed, view = overheadView(localPly)
    if not allowed or not view then return end
    cam.Start3D(view.origin, view.angles, view.fov)
    drawOverheadPlayers(localPly, view.origin, view)
    cam.End3D()
end)

hook.Add("EntityTakeDamage", "PP.HUD.LocalDamageIndicator", function(ent, dmg)
    if ent ~= LocalPlayer() or not PP.HUD.IsCustomEnabled("DamageIndicator") then return end
    local src = dmg:GetDamagePosition()
    if not src or src == vector_origin then
        local attacker = dmg:GetAttacker()
        if IsValid(attacker) then src = attacker:WorldSpaceCenter() end
    end
    if not src or src == vector_origin then return end
    table.insert(PP.HUD.DamageHits, { pos = src, time = CurTime(), length = 1.35 })
end)

local function DrawDamageIndicator(ply)
    if not PP.HUD.IsCustomEnabled("DamageIndicator") then return end
    local hits = PP.HUD.DamageHits
    for i = #hits, 1, -1 do
        local hit = hits[i]
        local age = CurTime() - hit.time
        if age > hit.length then
            table.remove(hits, i)
        else
            local dir = (hit.pos - ply:EyePos()):Angle().y - ply:EyeAngles().y
PP.UI.HUD.Damage(dir,(1-age/hit.length)*220)
        end
    end
end

local function DrawIdentityCluster(ply)
    DrawIdentityPanel(ply)
    DrawPassiveIncomeTimer()
end

local function DrawPlainModule(_, drawModule, ...)
    drawModule(...)
end

local function DrawStatusHUD(ply, drawModule)
    if IsProjectHUDOptionEnabled("compass") then drawModule("compass", DrawCompass, ply) end
    if IsProjectHUDOptionEnabled("operator_file") then drawModule("identity", DrawIdentityCluster, ply) end
    if IsProjectHUDOptionEnabled("operator_biometrics") then drawModule("biometrics", DrawStatusCluster, ply) end
    drawModule("ammo", DrawAmmoCluster, ply)
end

local function DrawContextHUD(ply, drawModule, boot)
    local hud = PP.HUD
    drawModule("target", DrawTargetId, ply)
    drawModule("voice", DrawVoiceStatus, ply)
    drawModule("damage", DrawDamageIndicator, ply)
    if not boot and hud.DrawPickups then drawModule("pickups", hud.DrawPickups) end
    if hud.DrawNotifications then drawModule("notifications", hud.DrawNotifications) end
    if boot and hud.DrawWeaponSelector then drawModule("weapons", hud.DrawWeaponSelector) end
    if boot and hud.DrawPickups then drawModule("pickups", hud.DrawPickups) end
    if hud.DrawDeathNotices then drawModule("deathnotices", hud.DrawDeathNotices) end
    if not boot and hud.DrawWeaponSelector then drawModule("weapons", hud.DrawWeaponSelector) end
end

local function PP_HUD_CustomPaint()
    if not PP.HUD.IsCustomEnabled("Master") then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
	if PPGM.EMP and PPGM.EMP.LocalActive() then
		if PP.UI.DrawEMPModule then DrawStatusHUD(ply, PP.UI.DrawEMPModule) end

		return
	end
    local boot = PPReprint and PPReprint.IsHUDBootActive and PPReprint.IsHUDBootActive()
    local drawModule = boot and PPReprint.DrawHUDModule or DrawPlainModule
    PP.HUD.DrawWithBobbing(DrawStatusHUD, ply, drawModule)
    PP.HUD.DrawWithBobbing(DrawContextHUD, ply, drawModule, boot)
end
PP.HUD.RegisterCustomPresenter(PP_HUD_CustomPaint,function()
    local modules=PP.HUD.Config.CustomModules or {}
	return PP.HUD.CustomFilesLoaded == true and modules.Master == true
		and PP.HUD.GetRequisitionPoints() ~= nil and PP and PP.UI and PP.UI.Loaded == true
end)

return true

