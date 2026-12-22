-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/cl_thermal_compat.lua
local P=PP_ARC9
P.ThermalAdapters=P.ThermalAdapters or {}
local A=P.ThermalAdapters
-- Le filtre des cibles est exécuté directement dans le rendu ARC9.
-- Il n’y a plus de substitution temporaire des fonctions globales de ents.
function P.InstallThermalAdapters()
    local base = weapons.GetStored("arc9_base")
    if not base or not base.DoFLIR or not P.RunScopePass then return false end
    if base.DoFLIR ~= A.DoFLIR then
        local original = base.DoFLIR
        A.originalFLIR = original
        A.DoFLIR = function(self, atttbl, cheap, force, scope)
            if cheap or PPGM.EMP.LocalActive() or not force and (self:GetSight() or {}).Disassociate then return end
            return P.RunScopePass(original, self, atttbl, false, force, scope)
        end
    end
    P.PropagateARC9Method(base, "DoFLIR", A.originalFLIR, A.DoFLIR)
    return true
end

function P.HybridThermalActive(weapon)
    local sight=weapon:GetSight() or {}
    return sight.atttbl and sight.atttbl.Model=="models/weapons/cod2019/attachs/sights/attachment_vm_hybrid_west02.mdl"
        and not sight.Disassociate or false
end

function P.DrawHybridThermal(weapon,model,world)
    if not IsValid(model) then return end
    local active=P.HybridThermalActive(weapon)
    local previous=model.PPHybridThermalActive
    local changed=previous~=nil and previous~=active
    model.PPHybridThermalActive=active
    if changed then model.PPHybridThermalTransition=CurTime() end
    local transitioning=model.PPHybridThermalTransition~=nil
    local name=transitioning and (active and "hybrid_on" or "hybrid_off") or (active and "idle" or "idle_off")
    local sequence=model:LookupSequence(name)
    if not sequence or sequence<0 then return end
    if model:GetSequence()~=sequence then model:ResetSequence(sequence) end
    if transitioning then
        local cycle=(CurTime()-model.PPHybridThermalTransition)/.65
        local owner=weapon:GetOwner()
        local vm=IsValid(owner) and isfunction(owner.GetViewModel) and owner:GetViewModel()
        if not world and IsValid(vm) and vm:GetSequenceName(vm:GetSequence())==name then cycle=vm:GetCycle() end
        model.PPHybridThermalTransition=cycle<1 and model.PPHybridThermalTransition or nil
        model:SetCycle(math.min(cycle,1))
    else model:SetCycle(0) end
    if not world then weapon.MWHybridSwitching=nil end
end

local function hybrid()
    if not ARC9 or not ARC9.GetAttTable then return end
    for _,id in ipairs({"cod2019_optic_hybrid_west02_thermal","cod2019_optic_hybrid_west02"}) do
        local att=ARC9.GetAttTable(id)
        if att then att.DrawFunc=P.DrawHybridThermal end
    end
end
hook.Add("ARC9_LoadAttachment","PP.ARC9.HybridThermal",function(att,id)
    if id=="cod2019_optic_hybrid_west02_thermal" or id=="cod2019_optic_hybrid_west02" then att.DrawFunc=P.DrawHybridThermal end
end)
local function install()
    hybrid()
    if P.InstallThermalAdapters() then return end
    timer.Create("PP_ARC9.ThermalAdaptersInit",.5,30,function()
        if P.InstallThermalAdapters() then timer.Remove("PP_ARC9.ThermalAdaptersInit") end
    end)
end
hook.Add("InitPostEntity","PP.ARC9.ThermalVisibility",install)
hook.Add("OnReloaded","PP.ARC9.ThermalVisibilityReload",install)

