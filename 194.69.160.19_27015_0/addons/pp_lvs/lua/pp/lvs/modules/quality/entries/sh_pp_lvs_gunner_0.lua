-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/quality/entries/sh_pp_lvs_gunner.lua
if SERVER then AddCSLuaFile("pp/lvs/modules/quality/entries/sh_pp_lvs_gunner.lua") end

PPLVSGunnerSafety = PPLVSGunnerSafety or {}
local G = PPLVSGunnerSafety
G.Wrapped = G.Wrapped or setmetatable({}, {__mode="k"})
G.Recovery = G.Recovery or setmetatable({}, {__mode="k"})

local function slots(vehicle, pod)
    return istable(vehicle.WEAPONS) and vehicle.WEAPONS[pod] or nil
end

local function recover(vehicle, pod)
    local current = slots(vehicle,pod)
    if not CLIENT or pod~=3 or vehicle:GetClass()~="sw_m1151" or istable(current) and next(current) then return end
    if not istable(vehicle.WEAPONS) or not isfunction(vehicle.IsInitialized) or not vehicle:IsInitialized()
        or not isfunction(vehicle.OnFrame) then return end
    local loadout = vehicle:GetNWInt("Loadout",0)
    if loadout<1 or loadout>5 then return end
    local state = G.Recovery[vehicle]
    if not state or state.loadout~=loadout then
        state = {loadout=loadout,attempts=0,due=0}
        G.Recovery[vehicle] = state
    end
    if state.attempts>=3 or state.due>CurTime() then return end
    state.attempts,state.due = state.attempts+1,CurTime()+.5
    local old = vehicle.OldLoadout
    vehicle.OldLoadout = nil
    local ok, err = pcall(vehicle.OnFrame,vehicle)
    if not ok then
        vehicle.OldLoadout = old
        if not state.reported then
            state.reported = true
            ErrorNoHalt("[PP LVS] Initialisation du poste M1151 impossible : "..tostring(err).."\n")
        end
    end
end

local function available(self)
    local vehicle = self:GetVehicle()
    if not IsValid(vehicle) then return nil end
    local pod = self:GetPodIndex()
    recover(vehicle,pod)
    return slots(vehicle,pod)
end

local function installDefinition(definition)
    if not istable(definition) then return end
    for _, name in ipairs({"GetActiveWeapon","HasWeapon","AIHasWeapon"}) do
        local original = definition[name]
        if isfunction(original) and not G.Wrapped[original] then
            local wrapper
            if name=="GetActiveWeapon" then
                wrapper = function(self,...)
                    if not istable(available(self)) then return nil,self:GetSelectedWeapon() end
                    return original(self,...)
                end
            else
                wrapper = function(self,...)
                    if not istable(available(self)) then return false end
                    return original(self,...)
                end
            end
            G.Wrapped[wrapper] = true
            definition[name] = wrapper
        end
    end
end

local function installEntity(ent)
    if IsValid(ent) and ent:GetClass()=="lvs_base_gunner" then installDefinition(ent:GetTable()) end
end

function G.Install()
    local stored = scripted_ents.GetStored("lvs_base_gunner")
    if not stored or not stored.t or not isfunction(stored.t.GetActiveWeapon) then return false end
    installDefinition(stored.t)
    for _, ent in ipairs(ents.FindByClass("lvs_base_gunner")) do installEntity(ent) end
    return true
end

local function ensure()
    if G.Install() then timer.Remove("PPLVS.GunnerSafetyReady") return end
    timer.Create("PPLVS.GunnerSafetyReady",1,30,function()
        if G.Install() then timer.Remove("PPLVS.GunnerSafetyReady") end
    end)
end

hook.Add("OnEntityCreated","PPLVS.GunnerSafety",function(ent)
    if not IsValid(ent) or ent:GetClass()~="lvs_base_gunner" then return end
    timer.Simple(0,function() installEntity(ent) end)
end)
hook.Add("InitPostEntity","PPLVS.GunnerSafety",ensure)
hook.Add("OnReloaded","PPLVS.GunnerSafety",function() ensure() timer.Simple(0,ensure) end)
ensure()

return true

