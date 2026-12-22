-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/posture/sit/ground_sit.lua
SitAnywhere = SitAnywhere or {}
SitAnywhere.GroundSit = true
local TAG = "SitAnyG_"

local sitting = {}
local function setupMove(ply, mv, cmd)
	if SERVER and not sitting[ply] or not ply:GetNWBool(TAG) then return end
	local buttons = mv:GetButtons()
	local getUp = bit.band(buttons, IN_JUMP) ~= 0 or ply:GetMoveType() ~= MOVETYPE_WALK
		or ply:InVehicle() or not ply:Alive()
	if getUp then
		if SERVER then SitAnywhere.StopGround(ply) end

		return
	end

	local moving = bit.band(buttons, IN_DUCK) ~= 0
	buttons = bit.band(bit.bor(buttons, IN_DUCK), bit.bnot(IN_SPEED))
	if moving then
		buttons = bit.bor(buttons, IN_WALK)
	else
		mv:SetSideSpeed(0)
		mv:SetForwardSpeed(0)
		mv:SetUpSpeed(0)
	end
	mv:SetButtons(buttons)
end

local function activity(ply, vel)
	if SERVER and not sitting[ply] or not ply:GetNWBool(TAG) or vel:Length2DSqr() > 25 then return end
	local compatibility=PPAnimationSafety
	if compatibility and isfunction(compatibility.IsK9Model) and compatibility.IsK9Model(ply) then
		if isfunction(compatibility.CanAnimateK9) and compatibility.CanAnimateK9(ply)
			and ply:OnGround() and ply:WaterLevel()<2 then
			local sequence=ply:LookupSequence("sit")
			if isnumber(sequence) and sequence>=0 then return ACT_MP_CROUCH_IDLE,sequence end
		end
		if isfunction(compatibility.K9Activity) then
			local activity,sequence=compatibility.K9Activity(ply,vel)
			if isnumber(sequence) and sequence>=0 then return activity,sequence end
		end
		return
	end
	local seq = ply:LookupSequence("pose_ducking_02")
	if not seq or seq < 0 then seq = ply:LookupSequence("pose_ducking_01") end

	return ACT_MP_CROUCH_IDLE, seq or -1
end

local function bind(enabled)
    if enabled then
        hook.Add("SetupMove", TAG .. "SetupMove", setupMove)
        hook.Add("CalcMainActivity", TAG .. "CalcMainActivity", activity)
    else
        hook.Remove("SetupMove", TAG .. "SetupMove")
        hook.Remove("CalcMainActivity", TAG .. "CalcMainActivity")
    end
end

if SERVER then
    -- Le serveur connaît le premier joueur assis et le dernier à se relever.
    -- La prédiction client reste pilotée par la variable réseau d’origine.
    function SitAnywhere.TrackGround(ply, enabled)
        if enabled then
            if not next(sitting) then bind(true) end
            sitting[ply] = true
        elseif sitting[ply] then
            sitting[ply] = nil
            if not next(sitting) then bind(false) end
        end
    end
    for _, ply in player.Iterator() do
        if ply:GetNWBool(TAG) then sitting[ply] = true end
    end
    bind(next(sitting) ~= nil)
    hook.Add("PlayerDisconnected", TAG .. "Cleanup", function(ply) SitAnywhere.TrackGround(ply, false) end)
	local AllowGroundSit = CreateConVar("sitting_allow_ground_sit", "1", {FCVAR_ARCHIVE}, "Allows people to sit on the ground on your server", 0, 1)
	hook.Add("HandleSit", "GroundSit", function(ply, dists, EyeTrace,context)
		if #dists == 0 and ply:GetInfoNum("sitting_ground_sit", 1) == 1 and AllowGroundSit:GetBool() and ply:EyeAngles().p > 80 then
			if not ply:GetNWBool(TAG) and SitAnywhere.StartGround(ply,context,EyeTrace) then return true,true end
		end
	end)

	concommand.Add("ground_sit", function(ply)
		if AllowGroundSit:GetBool() then SitAnywhere.ToggleGround(ply) end
	end)
else
    bind(true)
	CreateClientConVar("sitting_ground_sit", "1.00", true, true, "Toggles the ability for you to sit on the ground", 0, 1)
end

