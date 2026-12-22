-- oink.industries
-- lua source: lua/autorun/client/snow_cl.lua
local map = game.GetMap()
if map ~= "rp_bangclaw_micvol" and map ~= "rp_bangclaw_bonus" then return end

require "cvar"

local cvarName = "enable_snow"
cvar.Register( cvarName )
	:SetDefault(true, true)
	:AddMetadata('Menu', 'Снег')
	:ConCommand(function(self, pl, args)
		if (not args[1]) then
			self:SetValue(not self:GetValue())
		else
			self:SetValue(args[1] == "1")
		end
	end)

local snow = Material("particle/snow")
local speed = 250
local radius = 1200
local count = 200
local farSqr = (radius * 2) ^ 2

local px, py, pz, floor, seed = {}, {}, {}, {}, {}
for i = 1, count do
	px[i], py[i], pz[i] = 0, 0, 0
	floor[i] = false
	seed[i] = 0.6 + math.random() * 0.4
end

local snowing = false
local function updateSnowing()
	snowing = (cvar.GetValue(cvarName) and GetGlobalBool("DarkRP.Snowfall")) and true or false
end
timer.Create("DarkRP.Snow", 0.5, 0, updateSnowing)
updateSnowing()

local math_cos, math_sin, math_random, math_min = math.cos, math.sin, math.random, math.min

local spritePos = Vector()
hook.Add("PostDrawOpaqueRenderables", "DarkRP.Snow", function(depth, _, sky3D)
	if depth or sky3D or not snowing then return end

	local ex, ey, ez = EyePos():Unpack()
	local fx, fy, fz = EyeAngles():Forward():Unpack()

	render.SetMaterial(snow)
	for i = 1, count do
		if floor[i] then
			local x, y, z = px[i], py[i], pz[i]
			if (x - ex) * fx + (y - ey) * fy + (z - ez) * fz > -4 then
				spritePos:SetUnpacked(x, y, z)
				render.DrawSprite(spritePos, 4, 4, color_white)
			end
		end
	end
end)

local attempts = 0
local ceiling = 0
local nextRoof = 0

local roofOut, downOut = {}, {}
local roof = {output = roofOut, mask = MASK_SOLID_BRUSHONLY, start = Vector(), endpos = Vector()}
local down = {output = downOut, mask = MASK_SOLID_BRUSHONLY, start = Vector(), endpos = Vector()}

hook.Add("Think", "DarkRP.Snow", function()
	if not snowing then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local ex, ey, ez = ply:EyePos():Unpack()
	local now = RealTime()

	if now >= nextRoof then
		nextRoof = now + 0.25
		roof.start:SetUnpacked(ex, ey, ez)
		roof.endpos:SetUnpacked(ex, ey, ez + 32768)
		util.TraceLine(roof)
		if roofOut.HitSky then ceiling = roofOut.HitPos.z - 1 end
	end
	if ceiling == 0 then return end

	local dt = FrameTime()
	attempts = math_min(8, attempts + dt * 80)
	local height = math_min(ez + 600, ceiling)
	local sway = dt * 32
	local fall = dt * speed

	for i = 1, count do
		local f = floor[i]
		if f then
			local x = px[i] + sway * math_cos(now + i)
			local y = py[i] + sway * math_sin(now + i)
			local z = pz[i] - fall * seed[i]
			px[i], py[i], pz[i] = x, y, z

			local dx, dy, dz = x - ex, y - ey, z - ez
			if z <= f or dx * dx + dy * dy + dz * dz > farSqr then floor[i] = false end
		elseif attempts >= 1 then
			attempts = attempts - 1

			local x = ex + (math_random() * 2 - 1) * radius
			local y = ey + (math_random() * 2 - 1) * radius
			down.start:SetUnpacked(x, y, ceiling)
			down.endpos:SetUnpacked(x, y, ez - radius)
			util.TraceLine(down)

			if not downOut.StartSolid then
				local hitZ = downOut.HitPos.z
				if hitZ < height then
					px[i], py[i], pz[i] = x, y, height
					floor[i] = hitZ
				end
			end
		end
	end
end)

