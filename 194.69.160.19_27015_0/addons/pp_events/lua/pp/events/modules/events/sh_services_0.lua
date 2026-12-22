-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/sh_services.lua
local service=PPMiniEvents
local definitions={
 {id=(service.Config.SAM or {}).ForcePermission or "pp_minievent_force",label="Forcer un mini-événement"},
 {id=(service.Config.SAM or {}).BlockPermission or "pp_minievent_block",label="Bloquer les mini-événements"},
 {id=(service.Config.SAM or {}).PathPermission or "pp_minievent_path",label="Configurer la trajectoire du drone"},
 {id=(service.Config.SAM or {}).FirePointPermission or "pp_minievent_fire_points",label="Configurer les points de feu"},
 {id=(service.Config.SAM or {}).GasPointPermission or "pp_minievent_gas_points",label="Configurer les points de gaz"}
}
local policies={}
local installed
local function setup(force)
    local P=PPGM and PPGM.Permissions
    if not P or not isfunction(P.Register) then return false end
    if installed==P and not force then return true end
    for _,row in ipairs(definitions) do
        local ok,reason=P.Register(row.id,{owner="pp_mini_events",label=row.label,default_role="superadmin"})
        if not ok then error("pp_mini_events: "..tostring(reason),0) end
        if SERVER and P.Provider=="native" then
            if not policies[row.id] then
                policies[row.id]=function(_,_,role,baseDefaultAllowed)
                    return baseDefaultAllowed==true
                end
            end
            ok,reason=P.RegisterPolicy(row.id,"pp_mini_events",policies[row.id])
            if not ok then error("pp_mini_events: "..tostring(reason),0) end
        end
    end
    installed=P
    return true
end
local function currentService(ply,P)
    return PPGM and PPGM.Permissions==P and P.IsReady(ply)==true
end
function service.IsDomainAdmin(ply,superOnly)
    if not IsValid(ply) or not isfunction(ply.IsPlayer) or not ply:IsPlayer() or not setup() then return false,"acl_subject_invalid" end
    local P=PPGM.Permissions
    local query
    if superOnly then query=P.IsSuperAdmin else query=P.IsAdmin end
    if not isfunction(query) then return false,"acl_role_contract_unavailable" end
    if not currentService(ply,P) then return false,"acl_unavailable" end
    local allowed,reason=query(ply)
    if not currentService(ply,P) then return false,"acl_unavailable" end
    return allowed==true,reason
end
function service.HasDomainPermission(ply,id)
    if not IsValid(ply) or not isfunction(ply.IsPlayer) or not ply:IsPlayer() or not setup() then return false end
    local owned=false
    for _,row in ipairs(definitions) do if row.id==id then owned=true break end end
    if not owned then return false end
    local P=PPGM.Permissions
    if CLIENT and isfunction(P.RequestCapabilities) then P.RequestCapabilities({id}) end
    if not currentService(ply,P) then return false end
    local allowed
    if P.Provider=="sam" then
        local reason
        allowed,reason=P.IsSuperAdmin(ply)
        if not allowed and reason~="acl_role_denied" then return false end
        if not allowed then
            allowed,reason=P.Has(ply,id)
            if not allowed and reason~="acl_provider_denied" then return false end
        end
    else
        allowed=P.Has(ply,id)==true
    end
    return allowed==true and currentService(ply,P)
end
hook.Add("PPGM.PermissionsChanged","pp_mini_events.Permissions",function() setup(true) end)
setup()

