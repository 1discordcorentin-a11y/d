-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/camouflage/sh_visuals.lua
return function(WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon)
local ORIGINAL_VISUALS = setmetatable({}, { __mode = "k" })

local function CaptureEntityVisuals(ent)
    if not IsValid(ent) or ORIGINAL_VISUALS[ent] then return end

    local color = ent:GetColor() or color_white
    ORIGINAL_VISUALS[ent] = {
        color = Color(color.r or 255, color.g or 255, color.b or 255, color.a or 255),
        renderMode = ent:GetRenderMode(),
        noDraw = ent:GetNoDraw()
    }
end

local function RestoreEntityVisuals(ent)
    if not IsValid(ent) then return end

    local original = ORIGINAL_VISUALS[ent]
    if not original then return end

    ent:SetRenderMode(original.renderMode or RENDERMODE_NORMAL)
    ent:SetColor(original.color or color_white)
	if not ent:IsPlayer() then ent:SetNoDraw(original.noDraw == true) end
    ORIGINAL_VISUALS[ent] = nil
end

local function SetEntityAlpha(ent, alpha)
    if not IsValid(ent) then return end

    alpha = math.Clamp(math.floor(tonumber(alpha) or ALPHA_VISIBLE), 0, 255)
    if alpha >= ALPHA_VISIBLE then
        RestoreEntityVisuals(ent)
        return
    end

    CaptureEntityVisuals(ent)
    local original = ORIGINAL_VISUALS[ent]
    local color = original and original.color or color_white
    local effectiveAlpha = math.floor((color.a or 255) * (alpha / ALPHA_VISIBLE))

	-- L'alpha masque le joueur au repos sans interrompre sa transmission au démarrage du mouvement.
	if not ent:IsPlayer() then
		local hidden = original.noDraw or alpha <= ALPHA_CLOAKED
		if ent:GetNoDraw() ~= hidden then ent:SetNoDraw(hidden) end
	end
	if ent:GetRenderMode() ~= RENDERMODE_TRANSALPHA then ent:SetRenderMode(RENDERMODE_TRANSALPHA) end
	if ent:GetColor().a ~= effectiveAlpha then
		ent:SetColor(Color(color.r, color.g, color.b, effectiveAlpha))
	end
end

local function ResetWeaponVisuals(ply)
    if not IsValid(ply) then return end

    for _, weapon in ipairs(ply:GetWeapons()) do
        RestoreEntityVisuals(weapon)
    end
end

local function SetPlayerCloakAlpha(ply, alpha)
    if not IsValid(ply) then return end

    ply.PP_CamoVisualsApplied = true
    SetEntityAlpha(ply, alpha)

    for _, weapon in ipairs(ply:GetWeapons()) do
        SetEntityAlpha(weapon, alpha)
    end
end

local function ResetPlayerVisuals(ply)
    if not IsValid(ply) then return end

    RestoreEntityVisuals(ply)
    ResetWeaponVisuals(ply)
    ply.PP_CamoVisualsApplied = false
end

local function ResetPlayerCloakState(ply, clearCooldown)
    if not IsValid(ply) then return end

    ply.PP_CamoTransitioning = false
    ResetPlayerVisuals(ply)

    if SERVER then
        local originalNoTarget = ply.PP_CamoOriginalNoTarget
        ply.PP_CamoBotObservedSince = nil
        ply.PP_CamoNextBotViewCheck = nil
        ply.PP_CamoBotExposed = nil
        ply:SetNWBool(NET_BOT_EXPOSED, false)
        local before=ply:IsFlagSet(FL_NOTARGET)
        ply:SetNoTarget(originalNoTarget == true or ply:GetNWBool("PP_StaffNoTarget", false))
        if before~=ply:IsFlagSet(FL_NOTARGET) then hook.Run("PPNPCBalance.PlayerEligibilityChanged",ply,"camouflage_reset") end
        ply.PP_CamoAppliedNoTarget = nil
        ply.PP_CamoOriginalNoTarget = nil
        ply:SetNWBool(NET_ACTIVE, false)
        ply:SetNWFloat(NET_TRANSITION_START, 0)

        if clearCooldown then
            ply:SetNWFloat(NET_COOLDOWN_END, 0)
        end
    end
end


return CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState
end

