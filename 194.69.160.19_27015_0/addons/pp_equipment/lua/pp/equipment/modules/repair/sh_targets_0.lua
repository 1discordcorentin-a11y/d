-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/repair/sh_targets.lua
return function(TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS)

local function SafeNumber(value, fallback)
    value = tonumber(value)
    if value == nil then return fallback or 0 end
    return value
end

local function SafeCall(ent, methodName, fallback, ...)
    if not IsValid(ent) then return fallback end

    local method = ent[methodName]
    if not isfunction(method) then return fallback end

    local ok, result = pcall(method, ent, ...)
    if not ok then return fallback end

    return result
end

local function SafeSet(ent, methodName, ...)
    if not IsValid(ent) then return false end

    local method = ent[methodName]
    if not isfunction(method) then return false end

    local ok = pcall(method, ent, ...)
    return ok == true
end

local function IsGlideVehicle(ent)
    if not IsValid(ent) then return false end

    if ent.IsGlideVehicle == true then return true end
    if isfunction(ent.IsGlideVehicle) then
        local ok, result = pcall(ent.IsGlideVehicle, ent)
        return ok and result == true
    end

    return false
end

local function IsLVSEntity(ent)
    if not IsValid(ent) then return false end
    return ent.LVS ~= nil and ent.LVS ~= false
end

local function GetBaseLVSEntity(ent)
    local base = SafeCall(ent, "GetBase", NULL)
    if IsValid(base) and IsLVSEntity(base) then return base end
    return NULL
end

local function GetPlayerMaxArmor(ply)
    local hookValue = hook.Run("PP_GetPlayerMaxArmor", ply)
    if isnumber(hookValue) and hookValue > 0 then return hookValue end

    hookValue = hook.Run("SCO_GetPlayerMaxArmor", ply)
    if isnumber(hookValue) and hookValue > 0 then return hookValue end

    local maxArmor = SafeNumber(SafeCall(ply, "GetMaxArmor", 0), 0)
    if maxArmor > 0 then return maxArmor end

    return 100
end

local function GetGlideMaxChassis(ent)
    local directMax = SafeNumber(ent.MaxChassisHealth, -1)
    if directMax > 0 then return directMax end

    local apiMax = SafeNumber(SafeCall(ent, "GetMaxChassisHealth", -1), -1)
    if apiMax > 0 then return apiMax end

    return 0
end

local function GetTargetKind(ent)
    if not IsValid(ent) then return TARGET_NONE end
    if ent:GetClass() == "pp_radio_relay" then return "relay" end
    if ent:IsPlayer() then return ent:Alive() and TARGET_PLAYER or TARGET_NONE end
    if IsGlideVehicle(ent) then return TARGET_GLIDE end
    if IsLVSEntity(ent) then return TARGET_LVS end

    return TARGET_NONE
end

local function GetEntityNiceName(ent)
    if not IsValid(ent) then return "Entité inconnue" end

    local name = ent.PrintName
    if isfunction(name) then
        local ok, result = pcall(name, ent)
        name = ok and result or nil
    end

    if not isstring(name) or name == "" then
        name = "Véhicule"
    end

    return tostring(name)
end

local function ReadNWStringSafe(ent, key)
    if not IsValid(ent) then return "" end

    local value = ""
    if isfunction(ent.GetNW2String) then
        value = tostring(ent:GetNW2String(key, "") or "")
    end

    if value == "" and isfunction(ent.GetNWString) then
        value = tostring(ent:GetNWString(key, "") or "")
    end

    return value
end

local function GetPlayerDisplayName(ply)
    if not IsValid(ply) then return "Opérateur inconnu" end

    if PPChar and isfunction(PPChar.GetPlayerCharacterInfo) then
        local ok, info = pcall(PPChar.GetPlayerCharacterInfo, ply)
        if ok and istable(info) then
            local displayName = string.Trim(tostring(info.display_name or info.name or ""))
            if displayName ~= "" then return displayName end
        end
    end

    local nwName = string.Trim(ReadNWStringSafe(ply, "PPChar_DisplayName"))
    if nwName ~= "" then return nwName end

    return ply:Nick()
end

local function GetTargetDisplayName(ent)
    local kind = GetTargetKind(ent)

    if kind == TARGET_PLAYER then
        return GetPlayerDisplayName(ent)
	elseif kind == "relay" then
		return ent:GetCompromised() and "Relais radio compromis" or "Relais radio"
    end

    return GetEntityNiceName(ent)
end

local function GetTargetProgress(ent)
	if IsValid(ent) and ent:GetClass() == "pp_radio_relay" then
		return ent:GetIntegrity() / math.max(1, ent:GetCapacity()), "hp", true
	end
    local kind = GetTargetKind(ent)

    if kind == TARGET_PLAYER then
        local armor = SafeNumber(SafeCall(ent, "Armor", 0), 0)
        local maxArmor = GetPlayerMaxArmor(ent)
        local percent = maxArmor > 0 and armor / maxArmor or 0

        percent = math.Clamp(percent, 0, 1)
    return percent, "armor", maxArmor > 0
    end

    if kind == TARGET_GLIDE then
        local chassis = SafeNumber(SafeCall(ent, "GetChassisHealth", 0), 0)
        local maxChassis = GetGlideMaxChassis(ent)
        local percent = maxChassis > 0 and chassis / maxChassis or 0

        percent = math.Clamp(percent, 0, 1)
    return percent, "chassis", maxChassis > 0
    end

    if kind == TARGET_LVS then
        local hp = SafeNumber(SafeCall(ent, "GetHP", 0), 0)
        local maxHP = SafeNumber(SafeCall(ent, "GetMaxHP", 0), 0)
        local percent = maxHP > 0 and hp / maxHP or 0

        percent = math.Clamp(percent, 0, 1)
    return percent, "chassis", maxHP > 0
    end

    return 0, "chassis", false
end


return SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress
end

