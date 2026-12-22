-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/sh_incidents.lua
local ME=PPMiniEvents
function ME.CanEditPoints(p,kind)
    if not IsValid(p) or not p:IsPlayer() then return false end
    local cfg=ME.Config.SAM or {}
    local permission=kind=="gas" and (cfg.GasPointPermission or "pp_minievent_gas_points")
        or (cfg.FirePointPermission or "pp_minievent_fire_points")
    return ME.HasDomainPermission(p,permission)
end
function ME.InWorld(p)
    local dream=p.GetDreamID and p:GetDreamID()
    return (not dream or dream==0) and not p:GetNWBool("PPRaven_InDimension",false)
end
function ME.IncidentPlayerReady(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and ME.InWorld(p)
        and not PPChar.ReadPlayerState(p, "PPChar_NoActiveCharacter", false)
        and not p:GetNWBool("PP_CoreStaffNoClipActive",false)
        and not p.PP_CoreStaffNoClipActive
        and not p:GetNWBool("WZM_IsSleeping",false)
        and not p:GetNW2Bool("CH_AdvMedic_IsUnconscious",false)
        and not (PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(p))
end
function ME.PlayerHasExtinguisher(ply)
    return IsValid(ply) and ply:IsPlayer()
        and (ply:HasWeapon("weapon_extinguisher") or ply:HasWeapon("weapon_extinguisher_infinite"))
end
function ME.HasGasMask(p)
    if not IsValid(p) or not (p:IsPlayer() or p:IsNPC() or p:IsNextBot()) then return false end
    local cfg=ME.Config.RespiratoryProtection or {}
    local model=string.lower(string.Replace(p:GetModel() or "","\\","/"))
    if cfg.CanineModels and cfg.CanineModels[model] then
        local helmet=p:FindBodygroupByName("Casques")
        return isnumber(helmet) and helmet>=0 and p:GetBodygroupCount(helmet)==4 and p:GetBodygroup(helmet)==3
    end
    local value=(cfg.Models or {})[model]
    if not isnumber(value) and not istable(value) then return false end

    local id=p:FindBodygroupByName(cfg.Bodygroup or "Lunettes et Masques")
    if id<0 then return false end
    local selected=p:GetBodygroup(id)
    local count=p:GetBodygroupCount(id)
    if not isnumber(selected) or selected<0 or selected>=count then return false end
    local runtime=PPChar and PPChar.Uniform and PPChar.Uniform.Data()
    if runtime and runtime.human.models[model] then
        local helmet=p:FindBodygroupByName("Casque et Chapeaux")
        if count~=8 or helmet<0 or p:GetBodygroupCount(helmet)~=13 or p:GetBodygroup(helmet)==12 then return false end
    end
    if istable(value) then return value[selected]==true end
    return count>value and selected==value
end
function ME.GasProtected(p)
    return ME.HasGasMask(p)
end
local function incidentRole(p, job)
    if job.id == "spectre_leader" then return PPChar.Hierarchy.FieldJobID(PPChar.GetPlayerCharacterInfo(p)) end
    return tostring(job.id or job.specialization_id or "")
end
function ME.IsGasSpecialist(p)
    if not IsValid(p) or not p:IsPlayer() then return false end
    local job = Aden_DC and Aden_DC.GetJob and Aden_DC:GetJob(p:Team())
    return job ~= nil and ME.Config.GasLeak.SpecialistJobs[incidentRole(p, job)] == true
end
function ME.IsIncidentStaff(p)
    return IsValid(p) and (p.PP_CoreStaffNoClipActive == true or p:GetNWBool("PP_CoreStaffNoClipActive", false))
end
function ME.IsGeneratorSpecialist(p)
    if not IsValid(p) or not p:IsPlayer() then return false end
    local job = Aden_DC and Aden_DC.GetJob and Aden_DC:GetJob(p:Team())
    return job ~= nil and (ME.Config.PowerOutage.RepairJobs or {})[incidentRole(p, job)] == true
end
function ME.PointInGas(point,source,radius)
    return point:DistToSqr(source)<=radius*radius
end
function ME.SegmentInGas(start,finish,source,radius)
    local delta=finish-start
    local length=delta:LengthSqr()
    local fraction=length>0 and math.Clamp((source-start):Dot(delta)/length,0,1) or 0
    return ME.PointInGas(start+delta*fraction,source,radius)
end
function ME.GetGasHUDStrength()
    if not CLIENT then return 0 end
    local p=LocalPlayer()
    local exposure = IsValid(p) and p:GetNWFloat("PPME_GasExposure", 0) or 0
    if exposure <= 0 or not ME.IncidentPlayerReady(p) or ME.GasProtected(p) then return 0 end
    return math.Clamp(exposure / math.max(1, ME.Config.GasLeak.LethalExposure), 0, 1)
end

