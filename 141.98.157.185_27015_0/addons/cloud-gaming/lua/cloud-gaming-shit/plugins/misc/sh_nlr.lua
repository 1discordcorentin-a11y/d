-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/sh_nlr.lua
NLR = NLR or {}

if SERVER then
	util.AddNetworkString("NLRTimer.Client")
	
	hook.Add("PlayerDeath", "NLRTimer.Death", function(ply, inflictor, attacker)
		if ply:Team() == TEAM_MUTANT then return end
		if hook.Run("NLRTimer.ShouldSuppress", ply, inflictor, attacker) then return end
		net.Start("NLRTimer.Client")
		net.Send(ply)
	end)
end

if CLIENT then
	NLR.Time = 0
	
	hook.Add("HUDPaint", "NLRTimer.Paint", function()
		if (NLR.Time - CurTime()) <= 0 then return end
		if Turfs && Turfs.IsTurfNLRCountdownVisible && Turfs.IsTurfNLRCountdownVisible() then return end
		draw.SimpleText("NLR: " .. math.Round(NLR.Time - CurTime()), "ChatFont", ScrW()/2, 10, Color( 255, 0, 0 ), TEXT_ALIGN_CENTER, false)
	end)

	net.Receive("NLRTimer.Client", function()
		NLR.Time = CurTime() + 180
	end)
end
