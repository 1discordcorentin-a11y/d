-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/drug_lab/cl_init.lua
include("shared.lua")

net.Receive("Drug", function()
	if timer.Exists("Drugged") then
		timer.Remove("Drugged")
	else
		hook.Add("RenderScreenspaceEffects", "drugged", function()
			if !LocalPlayer():Alive() then
				hook.Remove("RenderScreenspaceEffects", "drugged")
				timer.Remove("Drugged")
			end
			DrawSharpen(-1, 2)
			DrawMaterialOverlay("models/props_lab/Tank_Glass001", 0)
			DrawMotionBlur(0.13, 1, 0.00)
		end)
	end
	timer.Create("Drugged", net.ReadUInt(6), 1, function()
		hook.Remove("RenderScreenspaceEffects", "drugged")
	end)
end)
