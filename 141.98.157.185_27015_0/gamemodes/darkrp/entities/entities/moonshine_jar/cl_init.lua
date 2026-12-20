-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/moonshine_jar/cl_init.lua
include("shared.lua")

local DRUNK_FADE_IN, DRUNK_FULL = 3, 60
local drunk = {start = 0, finish = 0}
local colour = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
}

function ENT:Draw(flags)
	self:DrawModel(flags)
end

function ENT:DrawTranslucent(flags)
	self:DrawModel(flags)
end

local function drunkLevel(now)
	if now >= drunk.finish then return 0 end
	return math.min(1, (now - drunk.start) / DRUNK_FADE_IN, (drunk.finish - now) / DRUNK_FULL)
end

local function drawDrunk()
	local now = CurTime()
	local level = drunkLevel(now)
	if level <= 0 or not LocalPlayer():Alive() then
		drunk.finish = 0
		hook.Remove("RenderScreenspaceEffects", "MoonshineJar.Drunk")
		return
	end
	colour["$pp_colour_addr"] = 0.05 * level
	colour["$pp_colour_addg"] = 0.02 * level
	colour["$pp_colour_colour"] = 1 + 0.6 * level
	DrawColorModify(colour)
	DrawMotionBlur(0.08, 0.85 * level, 0.01)
	DrawSharpen(1.5 * level, 1.2 + math.sin(now * 2.3) * 1.2 * level)
	DrawToyTown(2, ScrH() * 0.35 * level)
end

net.Receive("MoonshineJar.Drink", function()
	local now = CurTime()
	if now >= drunk.finish then
		drunk.start, drunk.finish = now, now
	end
	drunk.finish = math.min(drunk.finish + MoonshineJar.DrinkTime, now + MoonshineJar.MaxDrunkTime)
	hook.Add("RenderScreenspaceEffects", "MoonshineJar.Drunk", drawDrunk)
end)

