-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/camouflage/sh_weapon.lua
return function(SWEP,WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon,CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState)
function SWEP:SetupDataTables()

end

function SWEP:Deploy()
    self:SetHoldType("normal")

    local owner = self:GetOwner()
    if SERVER and IsValid(owner) and owner:GetNWBool(NET_ACTIVE, false) then
        SetPlayerCloakAlpha(owner, owner:GetColor().a or ALPHA_CLOAKED)
    end

    return true
end

function SWEP:Holster()
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + (tonumber(self.PrimaryDelay) or 0.25))

    if CLIENT then return end

    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:Alive() then return end
    if PPGM.EMP.Active(ply) or ply.PP_CamoTransitioning then return end

    if ply:GetNWBool(NET_ACTIVE, false) then
        self:DisableCloak(ply, false)
        return
    end

    local cooldownEnd = ply:GetNWFloat(NET_COOLDOWN_END, 0)
    if CurTime() < cooldownEnd then
        ply:EmitSound("buttons/button9.wav", 52, 100, 0.22)
        return
    end

    self:EnableCloak(ply)
end

function SWEP:EnableCloak(ply)
    if not SERVER then return end
    if not IsValid(ply) or not ply:Alive() or PPGM.EMP.Active(ply) or ply:GetNWBool(NET_ACTIVE, false) then return end

    ply.PP_CamoTransitioning = true
    if ply.PP_CamoOriginalNoTarget == nil then
        ply.PP_CamoOriginalNoTarget = ply.GetNoTarget and ply:GetNoTarget() == true or false
    end
    ply.PP_CamoBotObservedSince = nil
    ply.PP_CamoNextBotViewCheck = nil
    ply.PP_CamoBotExposed = false
    ply:SetNWBool(NET_BOT_EXPOSED, false)
    ply:SetNWFloat(NET_TRANSITION_START, CurTime())
    ply:SetNWBool(NET_ACTIVE, true)
    PP_Camouflage.TrackPlayer(ply)
    local before=ply:IsFlagSet(FL_NOTARGET)
    ply:SetNoTarget(true)
    if before~=ply:IsFlagSet(FL_NOTARGET) then hook.Run("PPNPCBalance.PlayerEligibilityChanged",ply,"camouflage_enable") end
    ply.PP_CamoAppliedNoTarget = true
    ply:EmitSound("camo_on.mp3", 58, 100, 0.3)
end

function SWEP:DisableCloak(ply, forced)
    if not SERVER then return end
    if not IsValid(ply) or not ply:GetNWBool(NET_ACTIVE, false) then return end

    if forced then
        ply:SetNWFloat(NET_COOLDOWN_END, CurTime() + GetCooldownDuration(self))
    end

    ply.PP_CamoTransitioning = true
    ply.PP_CamoBotObservedSince = nil
    ply.PP_CamoNextBotViewCheck = nil
    ply.PP_CamoBotExposed = nil
    ply:SetNWBool(NET_BOT_EXPOSED, false)
    ply:SetNWFloat(NET_TRANSITION_START, CurTime())
    ply:SetNWBool(NET_ACTIVE, false)
    PP_Camouflage.TrackPlayer(ply)
    local before=ply:IsFlagSet(FL_NOTARGET)
    ply:SetNoTarget(ply.PP_CamoOriginalNoTarget == true or ply:GetNWBool("PP_StaffNoTarget", false))
    if before~=ply:IsFlagSet(FL_NOTARGET) then hook.Run("PPNPCBalance.PlayerEligibilityChanged",ply,"camouflage_disable") end
    ply.PP_CamoAppliedNoTarget = nil
    ply.PP_CamoOriginalNoTarget = nil
    ply:EmitSound("camo_off.mp3", 58, 100, 0.3)
end

function SWEP:ForceDisableCloak(ply)
    self:DisableCloak(ply, true)
end

function SWEP:OnRemove()
    if not SERVER then return end

    local owner = self:GetOwner()
    if IsValid(owner) and (owner:GetNWBool(NET_ACTIVE, false) or owner:GetNWFloat(NET_TRANSITION_START, 0) > 0 or owner.PP_CamoVisualsApplied) then
        ResetPlayerCloakState(owner, false)
    end
end


end

