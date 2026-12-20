-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_stun_charge.lua
local disorientEnd = 0
local disorientStart = 0

net.Receive("StunCharge.Disorient", function()
	local duration = math.Clamp(net.ReadFloat(), 0, 10)
	disorientStart = CurTime()
	disorientEnd = math.max(disorientEnd, CurTime() + duration)
end)

hook.Add("RenderScreenspaceEffects", "StunCharge.Effect", function()
	if CurTime() >= disorientEnd then return end

	local elapsed = CurTime() - disorientStart
	local total = disorientEnd - disorientStart
	local progress = elapsed / total
	local alpha = (1 - progress)

	DrawMotionBlur(0.1, alpha * 0.6, 0.01)

	DrawColorModify({
		["$pp_colour_addr"] = alpha * 0.3,
		["$pp_colour_addg"] = alpha * 0.3,
		["$pp_colour_addb"] = alpha * 0.3,
		["$pp_colour_brightness"] = alpha * 0.5,
		["$pp_colour_contrast"] = 1,
		["$pp_colour_colour"] = 1 - (alpha * 0.3),
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0
	})
end)

