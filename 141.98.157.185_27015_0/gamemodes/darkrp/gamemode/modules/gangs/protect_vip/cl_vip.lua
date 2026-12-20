-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/protect_vip/cl_vip.lua
local player_GetAll = player.GetAll
local function AddESP(vip)
	hook.Add("HUDPaint", "Gang.VIP.ESP", function()
		for k, v in pairs(player_GetAll()) do	
			if v == vip && v != LocalPlayer() then
				Cloud.DrawESP(v, true, true, true)
			end
		end
	end)
end

net.Receive("Gangs.RemoveVIP", function()
	hook.Remove("HUDPaint", "Gang.VIP.ESP")
end)

net.Receive("Gangs.NewVIP", function()
	timer.Simple(Gangs.VIPEventTime, function()
		hook.Remove("HUDPaint", "Gang.VIP.ESP")
	end)
	AddESP(net.ReadPlayer())
end)
