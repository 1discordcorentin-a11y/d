-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/cl_event_sound.lua
net.Receive("Gangs.EventStartSound", function()
	local eventSound = GetConVar("cg_gang_event_sound")
	if eventSound and not eventSound:GetBool() then return end

	LocalPlayer():EmitSound("ambient/alarms/warningbell1.wav", 75, 100, 0.5)
end)

