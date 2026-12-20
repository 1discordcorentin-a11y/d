-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/farming/cl_effects.lua
local TRANSITION_TIME = 6 
local HIGH_INTENSITY = 1

local function Red()
	DrawMotionBlur( 0.03, .5*HIGH_INTENSITY, 0);	
	DrawBloom(0.65, (.5^2)*0.1, 9, 9, 4, 7.7,255,255,255)
end

local function Wave()
	local tab = {}
	tab[ "$pp_colour_addr" ] = 0
	tab[ "$pp_colour_addg" ] = 0
	tab[ "$pp_colour_addb" ] = 0
	tab[ "$pp_colour_brightness" ] = 0
	tab[ "$pp_colour_contrast" ] = 2
	tab[ "$pp_colour_mulr" ] = 0
	tab[ "$pp_colour_mulg" ] = 0
	tab[ "$pp_colour_mulb" ] = 0
	tab[ "$pp_colour_colour" ] = 1
	DrawColorModify( tab )
	DrawBloom(0.65, 0.5, 9, 9, 4, 7.7,255,255,255)
end

local screen_effects = {
	[1] = {func=Red, time=30},
	[2] = {func=Wave, time=30}
}

local function AddHook(id, effect)
	hook.Add("RenderScreenspaceEffects", "ScreenEffect."..id, function()
		if !LocalPlayer():Alive() then
			hook.Remove('RenderScreenspaceEffects', 'ScreenEffect.'..id)
			return
		end
		effect.func()
	end)
end

net.Receive('Brew.ScreenEffect', function()
	local id = net.ReadUInt(4)
	local effect = screen_effects[id]
	AddHook(id, effect)
	timer.Simple(effect.time, function()
		hook.Remove('RenderScreenspaceEffects', 'ScreenEffect.'..id)
	end)
end)
