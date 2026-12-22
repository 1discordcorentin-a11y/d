-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/pills/sh_pills.lua
PP=PP or {}
PP.Pills=PP.Pills or {}
local P=PP.Pills
P.Permissions={use="pp_pills_use",apply="pp_pills_apply",remove="pp_pills_remove"}
function P.Ready()
    return pk_pills and isfunction(pk_pills.getPillTable) and isfunction(pk_pills.getMappedEnt)
        and (not SERVER or isfunction(pk_pills.apply) and isfunction(pk_pills.restore)) or false
end
function P.SAMReady()
    if not sam or not sam.ranks then return false end
    if SERVER then
        return PPGM and PPGM.Permissions and PPGM.Permissions.Provider=="sam"
            and isfunction(sam.ranks.ranks_loaded) and sam.ranks.ranks_loaded()==true or false
    end
    return true
end
function P.Has(ply,permission)
    if not P.SAMReady() or not IsValid(ply) or not ply:IsPlayer() or not isfunction(ply.HasPermission) then return false end
    local ok,allowed=pcall(ply.HasPermission,ply,permission)
    return ok and allowed==true
end
function P.CanUse(ply)
    return P.Ready() and (P.Has(ply,P.Permissions.use) or P.Has(ply,P.Permissions.apply)) or false
end
if SERVER then include("pp/integrations/modules/pills/sv_pills.lua")
else include("pp/integrations/modules/pills/cl_pills.lua") end
return P

