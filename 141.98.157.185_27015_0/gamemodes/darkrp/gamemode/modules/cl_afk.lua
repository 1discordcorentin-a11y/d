-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/cl_afk.lua
local afk_time = 0
local last_pos = Vector(0,0,0)
local threshold = 900
local LocalPlayer = LocalPlayer
local last_active = CurTime()

hook.Add("KeyPress", "Cloud.AFKCheck", function(ply)
	last_active = CurTime()
end)

timer.Create("Cloud.AFKCheck", 5, 0, function()
	if !IsValid(LocalPlayer()) then return end
	if (last_pos:DistToSqr(LocalPlayer():GetPos()) <= 25) || (CurTime() - last_active) >= 5 then
		afk_time = afk_time + 5
		if afk_time >= 450 && (LocalPlayer():isCP() || LocalPlayer():isTerrorist()) && !LocalPlayer():InEvent() then
			RunConsoleCommand("say", "/citizen")
			chat.AddText(Color(255,0,0), "AFK | ", color_white, "You were demoted due to being AFK.")
		end
		if afk_time >= 900 && Cloud.Zone.IsProtected(LocalPlayer()) && LocalPlayer():GetNetVar("cloaked") != true then
			RunConsoleCommand("kill")
		end
	else
		afk_time = 0
	end
	last_pos = LocalPlayer():GetPos()
end)
