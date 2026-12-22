-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/sh_support_flight.lua
return function(items)
    local support = {}
    for _, item in ipairs(items) do support[item.class] = true end
    local F = {}
    PPArmoryFlight = F

    local clearMask = bit.bnot(bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_BULLRUSH))
    local key = "PP.Armory.SupportFlight"
    local airborne = {}
    local function release(ply)
        if not airborne[ply] then return end
        airborne[ply] = nil
        if not next(airborne) then hook.Remove("StartCommand", key) end
    end

    local function landed(ply)
        if not airborne[ply] and not ply.PP_SupportInFlight then return end
        ply.PP_SupportInFlight = nil
        release(ply)
    end

    local function flying(ply)
        if not ply.PP_SupportInFlight then return false end
        if ply:OnGround() or not ply:Alive() or ply:InVehicle()
            or ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() >= 2 then
            landed(ply)
            return false
        end
        return true
    end

    function F.Blocked(ply, weapon)
        return IsValid(ply) and flying(ply) and IsValid(weapon) and support[weapon:GetClass()] == true
    end

    local function interrupt(weapon)
        if weapon.ARC9 then
            if weapon:GetPrimedAttack() then weapon:SetPrimedAttack(false) end
            if weapon:GetTriggerDelay() ~= 0 then weapon:SetTriggerDelay(0) end
            if weapon:GetBurstCount() ~= 0 then weapon:SetBurstCount(0) end
            if weapon:GetInSights() then weapon:ExitSights() end
            if weapon:GetInMeleeAttack() then
                weapon:SetInMeleeAttack(false)
                weapon:SetLungeEntity(NULL)
            end
            if CLIENT and weapon.LoopingSound then weapon:EndLoop() end
        else
            -- Couvrir aussi la commande d'activation déjà lue par une arme externe.
            local untilNext = CurTime() + engine.TickInterval() * 2
            if weapon:GetNextPrimaryFire() < untilNext then weapon:SetNextPrimaryFire(untilNext) end
            if weapon:GetNextSecondaryFire() < untilNext then weapon:SetNextSecondaryFire(untilNext) end
        end
    end

    local function restrict(ply, cmd)
        if not airborne[ply] then return end
        if not ply.PP_SupportInFlight then return release(ply) end
        if not flying(ply) then return end
        local weapon = ply:GetActiveWeapon()
        if not IsValid(weapon) or not support[weapon:GetClass()] then return end
        local buttons = cmd:GetButtons()
        local allowed = bit.band(buttons, clearMask)
        if buttons ~= allowed then cmd:SetButtons(allowed) end
    end

    local function watch(ply)
        if not next(airborne) then hook.Add("StartCommand", key, restrict) end
        airborne[ply] = true
    end

    -- Ouverture ou première impulsion, prédite et validée par l'équipement.
    -- Le simple port du sac ne change rien aux sauts ordinaires.
    function F.Begin(ply, mv, cmd)
        ply.PP_SupportInFlight = true
        watch(ply)
        local weapon = ply:GetActiveWeapon()
        if not F.Blocked(ply, weapon) then return end
        mv:SetButtons(bit.band(mv:GetButtons(), clearMask))
        cmd:SetButtons(bit.band(cmd:GetButtons(), clearMask))
        interrupt(weapon)
    end

    -- La liaison ne reste active que pendant un vol. Reprendre aussi un vol après un rechargement.
    hook.Remove("StartCommand", key)
    for _, ply in player.Iterator() do
        if ply.PP_SupportInFlight then watch(ply) end
    end
    hook.Add("EntityRemoved", key, function(ent)
        if airborne[ent] and IsValid(ent) then ent.PP_SupportInFlight = nil end
        release(ent)
    end)
    hook.Add("PlayerSwitchWeapon", key, function(ply, _, nextWeapon)
        if F.Blocked(ply, nextWeapon) then return true end
    end)
    hook.Add("OnPlayerHitGround", key, landed)
    if SERVER then
        hook.Add("PlayerSpawn", key, landed)
        hook.Add("PlayerDeath", key, landed)
        hook.Add("PlayerDisconnected", key, release)
    end
end

