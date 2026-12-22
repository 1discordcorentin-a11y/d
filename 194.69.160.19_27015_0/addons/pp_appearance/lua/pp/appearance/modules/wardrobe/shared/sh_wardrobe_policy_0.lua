-- oink.industries
-- lua source: addons/pp_appearance/lua/pp/appearance/modules/wardrobe/shared/sh_wardrobe_policy.lua
PPChar.WardrobePolicy=PPChar.WardrobePolicy or {}
local P=PPChar.WardrobePolicy
P.Permission="pp_wardrobe_bodygroups"
P.WireCVar="pp_wardrobe_policy_wire"
P.Rules=P.Rules or {}
P.Revision=P.Revision or 0

function P.Normalize(rules)
    local out={}
    for id,values in pairs(istable(rules) and rules or {}) do
        if istable(values) then
            out[tostring(id)]={}
            for value,rule in pairs(values) do
                if istable(rule) then out[tostring(id)][tostring(value)]=rule end
            end
        end
    end
    return out
end
for model,rules in pairs(P.Rules) do P.Rules[model]=P.Normalize(rules) end
function P.CompileRules(stored)
    local out,current={},{}
    for model,payload in pairs(stored or {}) do
        if tonumber(payload.uniform_revision) and tonumber(payload.uniform_revision)>=PPChar.Uniform.Revision then
            local key=PPChar.Uniform.CanonicalModel(model)
            out[key]=P.Normalize(payload.rules) current[key]=true
        end
    end
    for model,payload in pairs(stored or {}) do
        local key,groups,role=PPChar.Uniform.PolicyGroups(model,P.Normalize(payload.rules or payload),payload.uniform_revision)
        if not current[key] then
            out[key]=out[key] or {}
            for id,values in pairs(groups) do
                out[key][id]=out[key][id] or {}
                for value,rule in pairs(values) do
                    local previous=out[key][id][value]
                    if role or previous then
                        local inherited=previous and previous.mode=="inherited" and previous or {mode="inherited",conditions={}}
                        if previous and previous~=inherited then inherited.conditions[#inherited.conditions+1]={rule=previous} end
                        inherited.conditions[#inherited.conditions+1]={role=role,rule=rule}
                        out[key][id][value]=inherited
                    else out[key][id][value]=rule end
                end
            end
        end
    end
    return out
end
local function permission()
    if sam and sam.permissions and sam.permissions.add then
        sam.permissions.add(P.Permission,"Projet Patate - Tenues","superadmin")
        if sam.permissions.set_name then sam.permissions.set_name(P.Permission,"Administrer les bodygroups de l'armoire") end
        timer.Remove("PP.Wardrobe.RegisterPermission")
    end
end

timer.Create("PP.Wardrobe.RegisterPermission",1,30,permission)
hook.Add("InitPostEntity","PP.Wardrobe.RegisterPermission",permission)
hook.Add("SAM.Loaded","PP.Wardrobe.RegisterPermission",permission)
function P.Identity(ply,character)
    if character then
        local job=Aden_DC:GetJob(character.cJobID or character.cJob) or {}
        return {branch_id=job.branch_id, job_id=job.id, specialization_id=PPChar.Hierarchy.EquipmentSpecialization(job,character.info),
            is_medic=PPChar.Hierarchy.Clinician(job,character.info)}
    end
    return PPChar.GetPlayerCharacterInfo(ply) or {}
end
function P.RuleAllows(rule,info)
    if not rule then return true end
    info=info or {}
    if rule.mode=="inherited" then
        local role=PPChar.OutfitAppearance.Role(info)
        for _,condition in ipairs(rule.conditions or {}) do
            if (not condition.role or condition.role==role) and not P.RuleAllows(condition.rule,info) then return false end
        end
        return true
    end
    local match=(rule.branches or {})[info.branch_id or ""]==true
        or (rule.specializations or {})[info.specialization_id or ""]==true
        or (rule.specializations or {}).spectre_leader and PPChar.Hierarchy.IsLeader(info)
        or info.is_medic and ((rule.specializations or {}).fonction_medecin==true
            or (rule.specializations or {})[(info.branch_id or "").."_medecin"]==true) or false
    if rule.mode=="whitelist" then return match end
    if rule.mode=="blacklist" then return not match end
    return true
end
function P.Allows(model,id,value,info)
    local groups=P.Rules[string.lower(model or "")] or {}
    return P.RuleAllows((groups[tostring(id)] or {})[tostring(value)],info)
end
function P.SanitizeBodygroups(model,definitions,groups,info)
    local out={}
    groups=groups or {}
    for _,bg in ipairs(definitions or {}) do
        if bg.num>1 then
            local value=math.Clamp(math.floor(tonumber(groups[bg.id] or groups[tostring(bg.id)]) or 0),0,bg.num-1)
            value=PPChar.OutfitEquipment.WardrobeValue(model,bg.id,value)
            if not P.Allows(model,bg.id,value,info) then
                value=nil
                for candidate=0,bg.num-1 do
                    if PPChar.OutfitEquipment.WardrobeValue(model,bg.id,candidate)==candidate
                        and P.Allows(model,bg.id,candidate,info) then value=candidate break end
                end
                if value==nil then return nil,"Aucune variante autorisée pour « "..bg.name.." ». Contactez le staff." end
            end
            out[bg.id]=value
        end
    end
    return out
end
function P.Sanitize(ent,groups,info)
    return P.SanitizeBodygroups(ent:GetModel(),ent:GetBodyGroups(),groups,info)
end
if CLIENT then
    CreateClientConVar(P.WireCVar,"1",false,true)

    function P.Visible(model,id,value)
        local groups=(P.VisibleValues or {})[string.lower(model or "")] or {}
        local values=groups[tostring(id)]
        if isnumber(values) then
            local index=tonumber(value)
            return index~=nil and index>=0 and index<=31 and index==math.floor(index)
                and tostring(index)==tostring(value) and bit.band(values,bit.lshift(1,index))==0
        end
        return not values or values[tostring(value)]==true
    end
end

