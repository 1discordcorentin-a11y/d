-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_countermeasures.lua
local P = PP_ARC9

function P.CountermeasureProtected(ent)
    local now = CurTime()
    -- La profondeur est bornée, même pour des liens de base cycliques.
    for _ = 1, 6 do
        if not isentity(ent) or not IsValid(ent) then break end
        if ent:GetNWFloat("PP_ARC9.FlareUntil", 0) > now then return true end
        local parent = ent:GetParent()
        if not IsValid(parent) and ent.GetBase then parent = ent:GetBase() end
        if parent == ent then break end
        ent = parent
    end
    return false
end

if CLIENT then return end
local id = "PP_ARC9.Countermeasures"
local missiles = setmetatable({}, {__mode = "k"})
local flares = setmetatable({}, {__mode = "k"})
local awake = false

function P.BreakMissileLock(ent)
    if not IsValid(ent) then return false end
    local data = ent.ShootEntData
    local target = istable(data) and data.Target or nil
    if not isentity(target) or not IsValid(target) then target = ent.TargetEntity or ent.Target end
    if (not isentity(target) or not IsValid(target)) and isfunction(ent.GetTarget) then target = ent:GetTarget() end
    if ent.PPArc9LostTarget then
        if not (isentity(target) and IsValid(target)) and not ent.FireAndForget and not ent.SemiActive and ent.NoReacquire then return true end
    elseif not P.CountermeasureProtected(target) then
        return false
    end
    ent.PPArc9LostTarget = true
    if istable(data) and data.Target ~= nil then
        ent.ShootEntData = table.Copy(data)
        ent.ShootEntData.Target = nil
    end
    ent.TargetEntity, ent.Target = nil, nil
    if ent.SetTarget then ent:SetTarget(NULL) end
    if ent.SetLockOnTarget then ent:SetLockOnTarget(NULL) end
    ent.FireAndForget, ent.SemiActive, ent.NoReacquire = false, false, true
    return true
end

local function checkLocks()
    local now = CurTime()
    for flare in pairs(flares) do
        if not IsValid(flare) then flares[flare] = nil
        else
            local vehicle = flare.GetVehicle and flare:GetVehicle() or flare:GetOwner()
            if IsValid(vehicle) then
                local untilTime = flare.GetDieTime and flare:GetDieTime() or now + 3
                if untilTime > now and vehicle:GetNWFloat("PP_ARC9.FlareUntil", 0) < untilTime then
                    vehicle:SetNWFloat("PP_ARC9.FlareUntil", untilTime)
                end
            end
        end
    end
    for missile in pairs(missiles) do
        if not IsValid(missile) then missiles[missile] = nil else P.BreakMissileLock(missile) end
    end
    if not next(missiles) and not next(flares) then
        awake = false
        timer.Pause(id)
    end
end

timer.Create(id, .05, 0, checkLocks)
timer.Pause(id)

local function remember(ent)
    if not IsValid(ent) then return end
    local class = ent:GetClass()
    local flare = class == "lvs_missile_countermeasure" or ent.lvsFlare
    local missile = class:StartWith("arc9_") and (ent.IsProjectile or class:find("proj_", 1, true))
    if not flare and not missile then return end
    if flare then flares[ent] = true end
    if missile then missiles[ent] = true end
    if not awake then
        awake = true
        timer.Start(id)
    end
end

-- Le type de projectile ou de leurre n’est pas encore connu dans OnEntityCreated.
-- Une seule tâche différée suffit, même lors d’une création en masse.
local pending = {}
local function classify()
    local batch = pending
    pending = {}
    for i = 1, #batch do remember(batch[i]) end
end

hook.Add("OnEntityCreated", id, function(ent)
    pending[#pending + 1] = ent
    if #pending == 1 then timer.Simple(0, classify) end
end)
local function rescan()
    for _, ent in ents.Iterator() do remember(ent) end
end
hook.Add("InitPostEntity", id, rescan)
hook.Add("OnReloaded", id, rescan)

