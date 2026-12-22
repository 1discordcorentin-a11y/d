-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/reprinting/sh_core.lua
local R = PPReprint
function R.IsFoundation(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not PPChar or not PPChar.GetPlayerCharacterInfo then return false end
    local info = PPChar.GetPlayerCharacterInfo(ply)
    return (tonumber(info.id) or 0) > 0 and info.is_temp ~= true
        and R.Config.Forces[string.upper(tostring(info.branch_force or ""))] == true
end
function R.IsCapsule(ent)
    return IsValid(ent) and string.lower(ent:GetModel() or "") == R.Config.CapsuleModel
        and ({prop_physics=true, prop_dynamic=true, prop_dynamic_override=true,
            prop_physics_override=true, cyberpod=true})[ent:GetClass()] == true
end
function R.CapsuleForSeat(ent)
    if not IsValid(ent) or ent:GetClass() ~= "prop_vehicle_prisoner_pod" then return end
    local parent = ent:GetParent()
    for _ = 1, 4 do
        if R.IsCapsule(parent) then return parent end
        if not IsValid(parent) then return end
        parent = parent:GetParent()
    end
end
if SERVER then
	local override
	function R.SetDuration(seconds, minutes)
		if seconds == nil then
			override = nil

			return true
		end
		if not isnumber(seconds) or seconds % 1 ~= 0 or seconds < 1 or seconds > 3600 then return false end
		if not isnumber(minutes) or minutes % 1 ~= 0 or minutes < 0 or minutes > 1440 then return false end
		override = {duration = seconds, expires = minutes > 0 and os.time() + minutes * 60 or nil}

		return true
	end

	function R.NextDuration()
		if override and override.expires and os.time() >= override.expires then override = nil end

		return override and override.duration or R.Config.Duration
	end

    function R.IsPrinting(ply)
        local session = R.Sessions and R.Sessions[ply]
        return session ~= nil and (session.status == "starting" or session.status == "printing") and IsValid(ply)
    end
else
	local clock
	net.Receive("pp/reprint/clock", function()
		local critical, ply = PP_Core.Critical, LocalPlayer()
		local actor = critical.ReadActor()
		if not actor or not IsValid(ply) or actor.user_id ~= ply:UserID() or actor.steam_id ~= ply:SteamID64() then return end
		clock = {
			actor = actor, phase = net.ReadUInt(3), queue = net.ReadUInt(8),
			started = net.ReadFloat(), ending = net.ReadFloat(), recovery = net.ReadFloat(),
		}
		clock.expires = math.max(CurTime() + 5, clock.recovery + R.Config.ExitGrace)
	end)

	local function snapshot(ply)
		if not clock or ply ~= LocalPlayer() then return end
		if clock.expires < CurTime() then clock = nil return end
		if PP_Core.Critical.SameActor(clock.actor, PP_Core.Critical.OwnActor) then return clock end
	end

	function R.PrintPhase(ply)
		local state = snapshot(ply)

		return state and state.phase or ply:GetNW2Int("PPReprint_State", 0)
	end

	function R.PrintTime(ply, field, fallback)
		local state = snapshot(ply)
		if field == "queue" then return state and state.queue or ply:GetNW2Int("PPReprint_Queue", fallback) end
		local value = state and state[field]
		if value == nil then
			local key = field == "started" and "PPReprint_Start" or field == "ending" and "PPReprint_End" or "PPReprint_RecoveryEnd"
			value = ply:GetNW2Float(key, fallback)
		end
		local paused = ply:GetNW2Float("PPReprint_Pause", 0)
		if paused > 0 and value then return value + math.max(0, CurTime() - paused) end
		return value
	end

	function R.ActiveDuration(ply)
		local duration = R.PrintTime(ply, "ending", 0) - R.PrintTime(ply, "started", 0)

		return duration > 0 and duration or R.Config.Duration
	end

	function R.IsPrinting(ply)
		return IsValid(ply) and R.PrintPhase(ply) == 2
	end
end
function R.GetStage(elapsed, duration)
    if duration and duration > 0 then elapsed = elapsed * R.Config.Duration / duration end
    local index = 1
    for i, stage in ipairs(R.Config.Stages) do
        if elapsed >= stage.at then index = i end
    end
    return R.Config.Stages[index], index
end
function R.StasisCommand(ply, cmd)
    if not R.IsPrinting(ply) then return end
    cmd:ClearButtons()
    cmd:ClearMovement()
end
if CLIENT then hook.Add("StartCommand", "PPReprint.Stasis", R.StasisCommand) end

