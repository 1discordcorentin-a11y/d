-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/camouflage/sh_runtime.lua
return function(WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon,CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState)
local function ShouldCancelCloakFromAttack(ply)
    if not SERVER or not IsValid(ply) or not ply:GetNWBool(NET_ACTIVE, false) then return false end
    if not (ply:KeyDown(IN_ATTACK) or ply:KeyDown(IN_ATTACK2)) then return false end

    local activeWeapon = ply:GetActiveWeapon()
    return IsValid(activeWeapon) and activeWeapon:GetClass() ~= WEAPON_CLASS
end

local function ClearBotExposure(ply)
    ply.PP_CamoBotObservedSince = nil
    ply.PP_CamoBotExposed = false
    if ply:GetNWBool(NET_BOT_EXPOSED, false) then
        ply:SetNWBool(NET_BOT_EXPOSED, false)
    end
end

local function IsBotLookingAtPlayer(bot, ply)
    if not IsValid(bot) or bot == ply then return false end
    local isNextBot = isfunction(bot.IsNextBot) and bot:IsNextBot()
    if not bot:IsNPC() and not isNextBot then return false end
    if bot:Health() <= 0 or bot:GetNoDraw() then return false end

    local origin = bot:EyePos()
    local offset = ply:WorldSpaceCenter() - origin
    local distanceSqr = offset:LengthSqr()
    if distanceSqr <= 1 or distanceSqr > BOT_VIEW_DISTANCE * BOT_VIEW_DISTANCE then return false end

    local aim = bot:GetAimVector()
    if not isvector(aim) or aim:Dot(offset:GetNormalized()) < BOT_VIEW_DOT then return false end
    if isfunction(bot.Visible) and not bot:Visible(ply) then return false end
    return true
end

local function IsObservedByBot(ply)
    for _, bot in ipairs(ents.FindInSphere(ply:WorldSpaceCenter(), BOT_VIEW_DISTANCE)) do
        if IsBotLookingAtPlayer(bot, ply) then return true end
    end
    return false
end

local function ApplyCamoNoTarget(ply, exposed)
    local protectedByAnotherState = ply.PP_CamoOriginalNoTarget == true
        or ply:GetNWBool("PP_StaffNoTarget", false)
        or ply:GetMoveType() == MOVETYPE_NOCLIP
    local shouldNoTarget = protectedByAnotherState or not exposed
    if ply.PP_CamoAppliedNoTarget ~= shouldNoTarget then
        local before=ply:IsFlagSet(FL_NOTARGET)
        ply:SetNoTarget(shouldNoTarget)
        if before~=ply:IsFlagSet(FL_NOTARGET) then hook.Run("PPNPCBalance.PlayerEligibilityChanged",ply,"camouflage_exposure") end
        ply.PP_CamoAppliedNoTarget = shouldNoTarget
    end
end

local function UpdateBotExposure(ply, unstable)
    if not unstable or ply.PP_CamoOriginalNoTarget == true or ply:GetMoveType() == MOVETYPE_NOCLIP then
        ClearBotExposure(ply)
        ApplyCamoNoTarget(ply, false)
        return false
    end

    local now = CurTime()
    if (ply.PP_CamoNextBotViewCheck or 0) <= now then
        ply.PP_CamoNextBotViewCheck = now + BOT_VIEW_CHECK_INTERVAL
        if IsObservedByBot(ply) then
            ply.PP_CamoBotObservedSince = ply.PP_CamoBotObservedSince or now
            local exposed = now - ply.PP_CamoBotObservedSince >= BOT_REVEAL_DELAY
            if exposed ~= (ply.PP_CamoBotExposed == true) then
                ply.PP_CamoBotExposed = exposed
                ply:SetNWBool(NET_BOT_EXPOSED, exposed)
            end
        else
            ClearBotExposure(ply)
        end
    end

    local exposed = ply.PP_CamoBotExposed == true
    ApplyCamoNoTarget(ply, exposed)
    return exposed
end
hook.Add("EntityTakeDamage", "PP.Camouflage.CancelOnDamage", function(target, damage)
    if not SERVER or not IsValid(target) or not target:IsPlayer() then return end
    if not target:GetNWBool(NET_ACTIVE, false) then return end
    if PPLimbo and PPLimbo.IsBlockedHit(target, damage) then return end

    local camoWeapon = GetCamoWeapon(target)
    if IsValid(camoWeapon) then
        camoWeapon:ForceDisableCloak(target)
    else
        ResetPlayerCloakState(target, false)
    end
end)

local thinkHook = "PP.Camouflage.MainThink"
if SERVER then
    local tracked = {}

    -- Le retour à l’état visible est immédiat, y compris au milieu de l’animation.
    -- Le délai de 30 s est réservé à la révélation par combat.
    hook.Add("PP_EMPStarted", "PP.Camouflage.EMP", function(ply)
        if not ply:IsPlayer() or not (ply:GetNWBool(NET_ACTIVE, false)
            or ply.PP_CamoTransitioning or ply.PP_CamoVisualsApplied) then return end
        ResetPlayerCloakState(ply, false)
        tracked[ply] = nil
        if not next(tracked) then hook.Remove("Think", thinkHook) end
    end)

    -- Couvre aussi une commande très brève entre deux Think et les tirs différés.
    local function revealOnAttack(ply)
        if not tracked[ply] or not IsValid(ply) or not ply:GetNWBool(NET_ACTIVE, false) then return end
        local device = GetCamoWeapon(ply)
        if IsValid(device) then device:ForceDisableCloak(ply) end
    end

    hook.Add("PP.Takedown.Committed", "PP.Camouflage.Takedown", revealOnAttack)
    hook.Add("KeyPress", "PP.Camouflage.Attack", function(ply, key)
        if (key ~= IN_ATTACK and key ~= IN_ATTACK2) or not tracked[ply] then return end
        local held = ply:GetActiveWeapon()
        if IsValid(held) and not IsCamoWeapon(held) then revealOnAttack(ply) end
    end)

    hook.Add("PostEntityFireBullets", "PP.Camouflage.Fired", function(source)
        if not next(tracked) or not IsValid(source) then return end
        if source:IsPlayer() then revealOnAttack(source)
        elseif source:IsWeapon() then revealOnAttack(source:GetOwner()) end
    end)

    local function updatePlayer(ply)
        if not IsValid(ply) then return end

        local isCloaked = ply:GetNWBool(NET_ACTIVE, false)
        local transitionStart = ply:GetNWFloat(NET_TRANSITION_START, 0)
        if not ply:Alive() then
            if isCloaked or transitionStart > 0 then ResetPlayerCloakState(ply, true) end
            return
        end

        if not isCloaked and transitionStart <= 0 then
            if ply.PP_CamoVisualsApplied then ResetPlayerVisuals(ply) end
            return
        end

        local camoWeapon = GetCamoWeapon(ply)
        if isCloaked and not IsValid(camoWeapon) then
            ResetPlayerCloakState(ply, false)
            return
        end

        if isCloaked and ShouldCancelCloakFromAttack(ply) then
            camoWeapon:ForceDisableCloak(ply)
            return true
        end

        if transitionStart > 0 then
            local progress = math.Clamp((CurTime() - transitionStart) / GetTransitionDuration(camoWeapon), 0, 1)
            local alpha = isCloaked and Lerp(progress, ALPHA_VISIBLE, ALPHA_CLOAKED) or Lerp(progress, ALPHA_CLOAKED, ALPHA_VISIBLE)
            SetPlayerCloakAlpha(ply, alpha)
            if progress >= 1 then
                ply.PP_CamoTransitioning = false
                ply:SetNWFloat(NET_TRANSITION_START, 0)
                if not isCloaked then
                    ResetPlayerVisuals(ply)
                    return
                end
            end
        else
            local unstable = ply:GetVelocity():LengthSqr() > MOVE_REVEAL_SPEED_SQR
            UpdateBotExposure(ply, unstable)
            SetPlayerCloakAlpha(ply, unstable and ALPHA_MOVING or ALPHA_CLOAKED)
        end
        return true
    end

    local function updateTrackedPlayers()
        for ply in pairs(tracked) do
            if not updatePlayer(ply) then tracked[ply] = nil end
        end
        if next(tracked) == nil then hook.Remove("Think", thinkHook) end
    end

    function PP_Camouflage.TrackPlayer(ply)
        if next(tracked) == nil then hook.Add("Think", thinkHook, updateTrackedPlayers) end
        tracked[ply] = true
    end

    hook.Remove("Think", thinkHook)
    local iteratePlayers = player.Iterator or function() return ipairs(player.GetAll()) end
    for _, ply in iteratePlayers() do
        if IsValid(ply) and (ply:GetNWBool(NET_ACTIVE, false) or ply:GetNWFloat(NET_TRANSITION_START, 0) > 0 or ply.PP_CamoVisualsApplied) then
            PP_Camouflage.TrackPlayer(ply)
        end
    end
else
    hook.Add("Think", thinkHook, function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        local isCloaked = ply:GetNWBool(NET_ACTIVE, false)
        local transitionStart = ply:GetNWFloat(NET_TRANSITION_START, 0)
        if not isCloaked and transitionStart <= 0 then return end

        local now = CurTime()
        if transitionStart > 0 and now - transitionStart >= GetTransitionDuration(GetCamoWeapon(ply)) then
            ply.PP_CamoTransitioning = false
        end
        if not isCloaked or ply:GetVelocity():LengthSqr() <= MOVE_REVEAL_SPEED_SQR
            or (PPLimbo and PPLimbo.InDimension(ply)) or (ply.PP_CamoNextHeatWave or 0) > now then return end

        ply.PP_CamoNextHeatWave = now + 0.15
        local effectData = EffectData()
        effectData:SetOrigin(ply:GetPos() + Vector(0, 0, 40))
        effectData:SetScale(1)
        util.Effect("HeatWave", effectData, true, true)
    end)
end

hook.Add("PlayerSwitchWeapon", "PP.Camouflage.WeaponSwitch", function(ply, oldWeapon, newWeapon)
    if not SERVER or not IsValid(ply) or not ply:GetNWBool(NET_ACTIVE, false) then return end

    local alpha = ply:GetColor().a or ALPHA_CLOAKED

    if IsValid(newWeapon) then
        SetEntityAlpha(newWeapon, alpha)
    end

end)

if SERVER then
	hook.Add("PlayerDroppedWeapon", "pp/camouflage/restore-drop", function(_, weapon)
		RestoreEntityVisuals(weapon)
	end)
end

hook.Add("PlayerDeath", "PP.Camouflage.ResetOnDeath", function(ply)
    ResetPlayerCloakState(ply, true)
end)

hook.Add("PlayerDisconnected", "PP.Camouflage.ResetOnDisconnect", function(ply)
    ResetPlayerCloakState(ply, true)
end)

hook.Add("PlayerFootstep", "PP.Camouflage.SilenceFootsteps", function(ply)
    if IsValid(ply) and ply:GetNWBool(NET_ACTIVE, false) then
        return true
    end
end)


end

