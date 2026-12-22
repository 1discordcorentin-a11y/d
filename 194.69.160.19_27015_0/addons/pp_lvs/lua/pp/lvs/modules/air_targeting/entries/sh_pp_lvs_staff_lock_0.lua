-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/air_targeting/entries/sh_pp_lvs_staff_lock.lua
if SERVER then AddCSLuaFile("pp/lvs/modules/air_targeting/entries/sh_pp_lvs_staff_lock.lua") end
PPLVSStaffLock=PPLVSStaffLock or {}
local S=PPLVSStaffLock
S.Wrapped=S.Wrapped or setmetatable({},{__mode="k"})

local function hidden(ent,depth)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() then

        return (ent:GetMoveType()==MOVETYPE_NOCLIP and not ent:InVehicle())
            or ent.PP_CoreStaffNoClipActive==true
            or ent:GetNWBool("PP_CoreStaffNoClipActive",false)
            or ent:GetNWBool("sam_cloaked",false)
    end

    if ent.LVS or ent:IsVehicle() or depth>=6 then return false end
    local owner,parent=ent:GetOwner(),ent:GetParent()
    if owner~=ent and IsValid(owner) and hidden(owner,depth+1) then return true end
    return parent~=ent and parent~=owner and IsValid(parent) and hidden(parent,depth+1) or false
end
function S.Hidden(ent) return hidden(ent,0) end

function S.FilterLists(lists)
    if not istable(lists) then return lists end
    local filtered={}
    for key,targets in pairs(lists) do
        if istable(targets) then
            local copy={}
            for _,target in pairs(targets) do
                if not S.Hidden(target) then copy[#copy+1]=target end
            end
            filtered[key]=copy
        else
            filtered[key]=targets
        end
    end
    return filtered
end

function S.ProtectMissile(ent)
    if not IsValid(ent) then return end
    local get,set=ent.GetNWTarget,ent.SetNWTarget
    if not isfunction(get) or not isfunction(set) then return end
    local tab=ent:GetTable()
    if not S.Wrapped[set] then
        local fn=function(self,target,...)
            if S.Hidden(target) then target=NULL end
            return set(self,target,...)
        end
        S.Wrapped[fn]=true tab.SetNWTarget=fn
    end
    if not S.Wrapped[get] then
        local fn=function(self,...)
            local target=get(self,...)
            if S.Hidden(target) then

                if SERVER then self:SetNWTarget(NULL) end
                return NULL
            end
            return target
        end
        S.Wrapped[fn]=true tab.GetNWTarget=fn
    end
end

function S.PatchDefinition(tab)
    if not istable(tab) then return end
    local setup=tab.SetupDataTables
    if isfunction(setup) and not S.Wrapped[setup] then
        local fn=function(self,...)
            setup(self,...)
            S.ProtectMissile(self)
        end
        S.Wrapped[fn]=true tab.SetupDataTables=fn
    end
    local available=tab.GetAvailableTargets
    if isfunction(available) and not S.Wrapped[available] then
        local fn=function(self,...) return S.FilterLists(available(self,...)) end
        S.Wrapped[fn]=true tab.GetAvailableTargets=fn
    end
end
local function isMissile(class)
    return class=="lvs_missile" or scripted_ents.IsBasedOn(class,"lvs_missile")
end
function S.Install()
    for class,stored in pairs(scripted_ents.GetList()) do
        if isMissile(class) then S.PatchDefinition(stored.t) end
    end
    for _,ent in ipairs(ents.GetAll()) do
        if isMissile(ent:GetClass()) then S.ProtectMissile(ent) end
    end
end
hook.Add("OnEntityCreated","PP.LVS.StaffLock",function(ent)
    if not IsValid(ent) or not isMissile(ent:GetClass()) then return end
    S.ProtectMissile(ent)
    timer.Simple(0,function() S.ProtectMissile(ent) end)
end)
hook.Add("InitPostEntity","PP.LVS.StaffLock",S.Install)
hook.Add("OnReloaded","PP.LVS.StaffLock",S.Install)
hook.Add("LVS:Initialize","PP.LVS.StaffLock",S.Install)
timer.Simple(0,S.Install)

return true

