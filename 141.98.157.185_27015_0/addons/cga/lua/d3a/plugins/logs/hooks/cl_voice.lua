-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/logs/hooks/cl_voice.lua
local next_send = CurTime()

hook.Add("PlayerStartVoice", "Logs.StartVoice", function(ply)
	if ply == LocalPlayer() && next_send < CurTime() then
		net.Start("Log.Voice")
			net.WriteBit(1)
		net.SendToServer()
		next_send = CurTime() + 2
	end
end)

local next_send2 = CurTime()
hook.Add("PlayerEndVoice", "Logs.StartVoice", function(ply)
	if ply == LocalPlayer() && next_send2 < CurTime() then
		net.Start("Log.Voice")
			net.WriteBit(0)
		net.SendToServer()
		next_send2 = CurTime() + 2
	end
end)
