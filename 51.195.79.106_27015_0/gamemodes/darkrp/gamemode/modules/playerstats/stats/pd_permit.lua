-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/pd_permit.lua
AddCSLuaFile()

pd_permit_value = {
	[0] = 40,
	[1] = 360,
	[2] = 2400,
}

C.Name = "pd_permit"
C.PrintName = "PD Permit"
C.Base = "base_timed"
C.Isolatable = false
C.max_value = pd_permit_value[#pd_permit_value]
C.min_value = 0

C.b_replicate = true
C.b_replicate_others = true
C.debug_barcolor = Color(255,32,32)
C.remove_on_zero = true

C.HUDLetter = ""

if CLIENT then
	function C:IsVisible()
		local match = DarkRP.Minigames and DarkRP.Minigames.GetActive()
		if match and match.state == "running" then return false end

		return self.always_visible or self:Get() > 0
	end

	function C:GetText()
		return DarkRP.getPhrase("pd_permit_timeleft", string.FormattedTime(math.ceil(math.max(self:Get(), 0)), "%02i:%02i"))
	end

	function C:GetColor()
		return self:ColorLerp(self:Get() > pd_permit_value[0] and 1 or 0, 0, 1)
	end
else
	util.AddNetworkString("pd_permit")
	net.Receive("pd_permit", function(_, pl)
		if not pl:isCP() then return end

		local tar = net.ReadEntity()
		if not IsValid(tar) or not tar:IsPlayer() or tar:isCP() then return end

		local value = net.ReadUInt(2)
		if not pd_permit_value[value] then return end

		if not DarkRP.KnowsFaceName(tar, pl) then
			darkrp.notify(pl, NOTIFY_ERROR, 8, DarkRP.getPhrase("identify_player_first"))
			return
		end

		if value == 0 then
			local stat = tar:FindStat("pd_permit")
			if stat and stat:Get() > pd_permit_value[0] then
				stat:Set(pd_permit_value[0])

				ray.Monitoring("PDPermitRevoke", "DarkRP", "monitoring", pl, " → ", tar)

				darkrp.notify(pl, NOTIFY_GENERIC, 8, darkrp.getPhrase("pd_permit_revoked_actor", tar:Name()))
				darkrp.notify(tar, NOTIFY_GENERIC, 8, darkrp.getPhrase("pd_permit_revoked_target"))
			end
		else
			local stat = tar:GetStat("pd_permit")
			stat:Set(pd_permit_value[value])

			ray.Monitoring("PDPermitGive", "DarkRP", "monitoring", pl, " → ", tar, ": " .. math.ceil(pd_permit_value[value] / 60) .. "min")

			darkrp.notify(pl, NOTIFY_GENERIC, 8, darkrp.getPhrase("pd_permit_issued_actor", tar:Name()))
			darkrp.notify(tar, NOTIFY_GENERIC, 8, darkrp.getPhrase("pd_permit_issued_target", math.ceil(pd_permit_value[value] / 60)))
		end
	end)

	function C:Think()
		if not self.player:WasCuffed(4) and self:Add(-1) == 0 and self.remove_on_zero then
			self:Remove()
		end
		return CurTime() + 1
	end

	hook.Add("playerArrested", "pd_permit", function(pl)
		pl:RemoveStat("pd_permit")
	end)

	hook.Add("OnPlayerChangedTeam", "pd_permit", function(pl, from, to)
		if GAMEMODE.CivilProtection[to] then
			pl:RemoveStat("pd_permit")
		elseif GAMEMODE.CivilProtection[from] then
			local stat = pl:GetStat("pd_permit")
			stat:Set(pd_permit_value[0])
		end
	end)
end

function C:Expiring()
	return self:Get() <= pd_permit_value[0]
end

