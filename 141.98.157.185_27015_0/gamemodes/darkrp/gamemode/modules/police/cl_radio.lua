-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/cl_radio.lua
local next_use = CurTime()

hook.Add("PlayerButtonDown", "Radio.On", function(ply, key)
	if ply == LocalPlayer() && ply:isCP() && (key == KEY_E && input.IsButtonDown(KEY_LALT) || key == KEY_LALT && input.IsButtonDown(KEY_E)) then
		if next_use < CurTime() then
			next_use = CurTime() + 2
			RunConsoleCommand("say", "!toggleradio")
			if ply.Radio then
				LocalPlayer().Radio = nil
				LocalPlayer():EmitSound("ambient/levels/prison/radio_random12.wav")
			else
				LocalPlayer().Radio = true
				LocalPlayer():EmitSound("ambient/levels/prison/radio_random11.wav")
			end
		end
	end
end)
