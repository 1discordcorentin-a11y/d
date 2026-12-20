-- oink.industries
-- lua source: addons/pulse_dooranimationopenkey/lua/autorun/client/cl_keys_vmanip.lua
if not CLIENT then return end

local holdUntil = 0

local function AnimActive()
    if CurTime() < holdUntil then return true end
    if VManip and VManip.GetCurrentAnim then
        local a = VManip:GetCurrentAnim()
        return a ~= nil and a ~= false and a ~= ""
    end
    return false
end

local function HoldingKeys(ply)
    local wep = ply:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == "keys"
end

local function LookingAtDoor(ply)
    local tr = ply:GetEyeTrace()
    local ent = tr.Entity
    if not IsValid(ent) or not ent.isKeysOwnable or not ent:isKeysOwnable() then return false end
    return ply:GetPos():DistToSqr(tr.HitPos) <= 120 * 120
end

hook.Add("KeyPress", "pulse_keys_vmanip", function(ply, key)
    if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if not HoldingKeys(ply) or not LookingAtDoor(ply) then return end

    if key == IN_ATTACK or key == IN_ATTACK2 then
        if VManip then VManip:PlayAnim("interactslower") end
        holdUntil = CurTime() + 1.6
    elseif key == IN_USE then
        holdUntil = CurTime() + 1.6
    end
end)

hook.Add("InitPostEntity", "pulse_keys_vmanip_fix", function()
    local k = weapons.GetStored("keys")
    if k then k.PreDrawViewModel = nil end
end)

local vmHidden = false

local function HideVM(vm)
    vm:SetRenderMode(RENDERMODE_TRANSCOLOR)
    vm:SetColor(Color(255, 255, 255, 0))
    vm:SetMaterial("Models/effects/vol_light001")
    for i = 0, vm:GetBoneCount() - 1 do
        vm:ManipulateBoneScale(i, Vector(0, 0, 0))
        vm:ManipulateBonePosition(i, Vector(0, -100, 0))
    end
end

local function ShowVM(vm)
    vm:SetRenderMode(RENDERMODE_NORMAL)
    vm:SetColor(Color(255, 255, 255, 255))
    vm:SetMaterial("")
    for i = 0, vm:GetBoneCount() - 1 do
        vm:ManipulateBoneScale(i, Vector(1, 1, 1))
        vm:ManipulateBonePosition(i, Vector(0, 0, 0))
    end
end

hook.Add("PreDrawViewModel", "pulse_keys_hidevm", function(vm, ply, wep)
    if not IsValid(vm) then return end

    if IsValid(wep) and wep:GetClass() == "keys" then
        if not AnimActive() then
            return true
        end
        HideVM(vm)
        vmHidden = true
    elseif vmHidden then
        ShowVM(vm)
        vmHidden = false
    end
end)

-- Main du joueur cachée avec les keys, sauf pendant l'animation (sinon VManip n'a plus de main)
hook.Add("PreDrawPlayerHands", "pulse_keys_hidehands", function(hands, vm, ply, wep)
    if IsValid(wep) and wep:GetClass() == "keys" and not AnimActive() then
        return true
    end
end)
