-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/ground_sit_sh.lua
-- [FastRP] Сесть на землю: ALT+E (как на GMRP). Встать — прыжок или снова ALT+E.
local TAG = "GroundSit_"

hook.Add("SetupMove", TAG, function(ply, mv)
	if not ply:GetNWBool(TAG) then return end

	local buttons = mv:GetButtons()
	-- Наручники здесь же: надетые на уже сидящего поднимают его.
	if bit.band(buttons, IN_JUMP) == IN_JUMP or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or not ply:Alive() or ply:GetNWBool("isHandcuffed") then
		if SERVER then ply:SetNWBool(TAG, false) end
		return
	end

	buttons = bit.bxor(bit.bor(buttons, bit.bor(IN_JUMP, IN_DUCK)), IN_JUMP)
	mv:SetButtons(buttons)
	mv:SetSideSpeed(0)
	mv:SetForwardSpeed(0)
	mv:SetUpSpeed(0)
end)

hook.Add("CalcMainActivity", TAG, function(ply, vel)
	-- Флаг первым: хук зовётся на каждого игрока каждый кадр.
	if not ply:GetNWBool(TAG) then return end
	local seq = ply:LookupSequence("pose_ducking_02")
	if seq and seq > 0 and vel:Length2DSqr() < 1 then
		return ACT_MP_SWIM, seq
	end
end)

if SERVER then
	local enabled = CreateConVar("ground_sit_enabled", "1", FCVAR_ARCHIVE, "Allows players to sit on the ground", 0, 1)
	util.AddNetworkString("GroundSitToggle")

	net.Receive("GroundSitToggle", function(_, ply)
		if not IsValid(ply) or not ply:Alive() or not enabled:GetBool() then return end
		if ply.LastGroundSit and ply.LastGroundSit > CurTime() then return end
		ply.LastGroundSit = CurTime() + 1

		local sit = not ply:GetNWBool(TAG)
		if sit then
			if ply:GetNWBool("isHandcuffed") then
				return rp.Notify(ply, NOTIFY_ERROR, "В наручниках нельзя сесть на землю.")
			end
			if ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_WALK or not ply:OnGround() then return end
		end
		ply:SetNWBool(TAG, sit)
	end)
else
	hook.Add("KeyPress", TAG, function(ply, key)
		if not IsFirstTimePredicted() and not game.SinglePlayer() then return end
		if ply ~= LocalPlayer() or key ~= IN_USE or not ply:KeyDown(IN_WALK) then return end

		-- ALT+E на предмет вплотную — его собственное действие (мензурка медика и т.п.), не посадка.
		if not ply:GetNWBool(TAG) then
			local tr = ply:GetEyeTrace()
			local ent = tr.Entity
			if IsValid(ent) and not ent:IsPlayer() and tr.HitPos:DistToSqr(ply:EyePos()) < 90 * 90 then return end
		end

		net.Start("GroundSitToggle")
		net.SendToServer()
	end)
end

