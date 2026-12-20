-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/hud/cl_hud_hints.lua
Hints = Hints || {Registered={}}

function Hints.Register(class, message, func, bind, check)
	Hints.Registered[class] = {message=message, func=func, bind=bind, check=check} 
end

function Hints.AddEnt(ent)
	if !LocalPlayer().EntsInView then
		LocalPlayer().EntsInView = {}
	end
	if !LocalPlayer().EntsInView[ent] then
		LocalPlayer().EntsInView[ent] = true
	end
end

local EyePos = ENTITY.EyePos
local util_TraceLine = util.TraceLine

local trace = {
	mask 	= -1,
	filter 	= {},
}

local function InTrace(ply)
	trace.start 	= EyePos(LocalPlayer())
	trace.filter[1] = LocalPlayer()
	trace.endpos 	= trace.start + (LocalPlayer():GetAimVector() * 80)

	return util_TraceLine(trace).Entity == ply
end

hook.Add("HUDPaint", "HUD.EntsInView", function()
	if LocalPlayer().EntsInView then
		for k, v in pairs(LocalPlayer().EntsInView) do
			if !IsValid(k) then continue end
			if InTrace(k) then
				local hint = Hints.Registered[k:GetClass():lower()]
				if !hint then continue end
				if hint.check && !hint.check(k) then continue end
				if hint.func then
					local displayed = hint.func(k)
					if displayed then break end
				else
					if hint.bind then
						local key = input.LookupBinding(hint.bind) || hint.bind
						draw.SimpleTextOutlined("["..key:upper().."] " .. hint.message, "Trebuchet24", ScrW() / 2, ScrH() / 1.9, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
					else
						draw.SimpleTextOutlined(hint.message, "Trebuchet24", ScrW() / 2, ScrH() / 1.9, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
					end
				end
			end
		end
		table.Empty(LocalPlayer().EntsInView)
	end
end)
