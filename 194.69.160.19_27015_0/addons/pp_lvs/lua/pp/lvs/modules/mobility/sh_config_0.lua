-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/mobility/sh_config.lua
local M=PPAirMobility
M.Config={
    HoldTime=1, PassengerButton=IN_RELOAD, PassengerBind="+reload",
    RopeMaxHeight=8000, RopeMinHeight=90, RopeSpeed=180,
    RopeDescendSpeed=540,
    RopeDepartureCooldown=1,
    PersonalDescendMultiplier=3,
    RopeUseDistance=100, DeploymentMaxSpeed=400,
    StabilizationDuration=3,

    Anchors={},
	-- Seuls ces transports proposent la corde collective au pilote.
	-- Indices LVS du premier et dernier siège de troupe. Le point latéral
	-- sert de repli si les ouvertures de la coque ne renvoient pas de trace.
	Transports = {
		lvs_c2_vtol_cargo = {first = 3, last = 22, mount = Vector(-230, 68, -65)},
		lvs_c3_vtol_mp_agl = {first = 5, last = 14, mount = Vector(-138, 68, -20)},
		lvs_crysis_wz19 = {first = 3, last = 8, mount = Vector(25, 54, 46)},
	},

    RestrictedSeats={},
    ParachuteFallSpeed=220, ParachuteOpenSpeed=300,
}
function M.PlayerReady(p)
    return IsValid(p) and p:IsPlayer() and p:Alive()
        and not p:GetNWBool("PPChar_NoActiveCharacter",false)
        and not p:GetNWBool("PP_CoreStaffNoClipActive",false)
        and not p.PP_CoreStaffNoClipActive
        and not p:GetNWBool("WZM_IsSleeping",false)
        and not p:GetNW2Bool("CH_AdvMedic_IsUnconscious",false)
        and not p:GetNWBool("PPRaven_InDimension",false)
        and not (PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(p))

        and (p:InVehicle() or p:GetMoveType()~=MOVETYPE_NOCLIP) and not p:IsFrozen()
        and not (ProjetPatatePolice and ProjetPatatePolice.IsImmobilized and ProjetPatatePolice.IsImmobilized(p))
end

