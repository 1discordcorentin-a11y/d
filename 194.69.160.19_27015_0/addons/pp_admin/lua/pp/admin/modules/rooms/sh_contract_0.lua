-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/rooms/sh_contract.lua
do
PPAdminRooms=PPAdminRooms or {}
local R=PPAdminRooms
R.Points=R.Points or {}
R.Reserved=R.Reserved or {}
function R.CanManage(ply)
    return R.HasDomainPermission(ply,"pp_admin_rooms_manage")
end
function R.HoldingTool(ply)
    local w=IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass()=="gmod_tool" and ply:GetInfo("gmod_toolmode")=="pp_admin_rooms"
end

end

do
local service=PPAdminRooms
local definitions={{id="pp_admin_rooms_manage",label="Configurer les salles admin"}}
local policies={}
local installed
local function setup(force)
    local P=PPGM and PPGM.Permissions
    if not P or not isfunction(P.Register) then return false end
    if installed==P and not force then return true end
    for _,row in ipairs(definitions) do
        local ok,reason=P.Register(row.id,{owner="pp_admin_rooms",label=row.label,default_role="superadmin"})
        if not ok then error("pp_admin_rooms: "..tostring(reason),0) end
        if SERVER and P.Provider=="native" then
            if not policies[row.id] then
                policies[row.id]=function(_,_,role,baseDefaultAllowed)
                    return baseDefaultAllowed==true
                end
            end
            ok,reason=P.RegisterPolicy(row.id,"pp_admin_rooms",policies[row.id])
            if not ok then error("pp_admin_rooms: "..tostring(reason),0) end
        end
    end
    installed=P
    return true
end
local function currentService(ply,P)
    return PPGM and PPGM.Permissions==P and P.IsReady(ply)==true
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
hook.Add("PPGM.PermissionsChanged","pp_admin_rooms.Permissions",function() setup(true) end)
setup()

end

