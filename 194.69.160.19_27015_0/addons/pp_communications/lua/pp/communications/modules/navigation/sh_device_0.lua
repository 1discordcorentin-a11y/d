-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/sh_device.lua
return function(context)
local PF, SafeCall, StartsWith = context.PF, context.SafeCall, context.StartsWith
local GetCharacterInfo, SafeTrim, SanitizeWaypointName = context.GetCharacterInfo, context.SafeTrim, context.SanitizeWaypointName
function PF.StepBattery(charge,cooldown,active,elapsed)
    charge=math.Clamp(tonumber(charge) or 100,0,100)
    cooldown=cooldown==true
    elapsed=math.max(0,tonumber(elapsed) or 0)
    local previousCooldown=cooldown
    local depleted=false
    if active and not cooldown then
        charge=math.max(0,charge-100/math.max(1,PF.Config.Battery.MaxDuration)*elapsed)

        if charge<=0.000001 then charge=0 cooldown=true depleted=true end
    else
        charge=math.min(100,charge+100/math.max(1,PF.Config.Battery.RechargeTime)*elapsed)
        if cooldown and charge+0.000001>=PF.Config.Battery.CooldownResumeAt then cooldown=false end
    end
    return charge,cooldown,depleted,previousCooldown and not cooldown
end
function PF.GetPlayerSpecialization(ply)
    local info = GetCharacterInfo(ply)
    if not info then return "" end
    return tostring(info.specialization_id or info.spec_id or "")
end

local canonicalPlayerSpecialization = PF.GetPlayerSpecialization
function PF.HasSpecializationAccess(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if PF.GetPlayerSpecialization == canonicalPlayerSpecialization and PF.ReadCanonicalSpecialization then
        local spec = PF.ReadCanonicalSpecialization(ply, GetCharacterInfo)
        if spec ~= nil then return not not PF.Config.Access[spec] end
    end
    if ply.GetPPCharacterSpecialization then
        local spec = SafeCall(function(p) return p:GetPPCharacterSpecialization() end, ply)
        if PF.Config.Access[tostring(spec or "")] then return true end
    end
    return PF.Config.Access[PF.GetPlayerSpecialization(ply)] == true
end

local specializationAccess = PF.HasSpecializationAccess
function PF.IsAuthorized(ply)
    if PPGM and PPGM.EMP and PPGM.EMP.Active(ply) then return false end
    -- La méthode de la clinique appelle elle-même la politique officielle.
    -- Un adaptateur remplacé doit toujours passer les deux validations.
    local a = PP_Augmentations
    if a and a.UsesPathfinderPolicy and a.UsesPathfinderPolicy(PF)
        and PF.HasSpecializationAccess == specializationAccess
        and PF.GetPlayerSpecialization == canonicalPlayerSpecialization then
        return a.HasPathfinder(ply)
    end
    if not PF.HasSpecializationAccess(ply) then return false end
    if PP_Augmentations and PP_Augmentations.HasPathfinder then return PP_Augmentations.HasPathfinder(ply) end
    return true
end

end

