-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/terrorist/cl_terrorist.lua
net.Receive("Terrorist.NextRaid", function()
	Terrorist.NextRaid = net.ReadUInt(17)
end)

local red = table.Copy(DankUI.Red)
hook.Add("OnPlayerChangedTeam", "Terrorist.HUD", function(ply, old, new)
	if GAMEMODE.Terrorist && GAMEMODE.Terrorist[new] && !GAMEMODE.Terrorist[old] then
		hook.Add("HUDPaint", "Terrorist.HUD", function()
			if !LocalPlayer():isTerrorist() then
				hook.Remove("HUDPaint", "Terrorist.HUD")
			end
			if Terrorist.NextRaid && Terrorist.NextRaid > CurTime() then
				local time_left = math.Round(Terrorist.NextRaid - CurTime())
				local str = time_left <= 60 && time_left .. " seconds" || math.Round(time_left / 60) .. " minutes"
				draw.SimpleTextOutlined("Locker Cooldown: " .. str, "cg.font.20", 10, 115, red, nil, nil, 1, color_black)
			end
		end)
	end
end)
