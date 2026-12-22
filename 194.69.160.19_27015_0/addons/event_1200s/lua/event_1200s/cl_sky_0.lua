-- oink.industries
-- lua source: addons/event_1200s/lua/event_1200s/cl_sky.lua
local E = PPEvent1200
local sin, cos = math.sin, math.cos
local gradient = Material("vgui/gradient-d")
local light = Material("sprites/light_glow02_add")
local trail = Material("trails/laser")
local white = Color(255, 255, 255)
local center = Vector(0.82, -0.36, 0.44)
center:Normalize()
local normal = -center
center:Mul(230)
local basis = center:Angle()
local cx, cy, cz = center:Unpack()
local ax, ay = basis:Right():Unpack()
local dx, dy, dz = basis:Up():Unpack()
local nx, ny, nz = normal:Unpack()
local spark, flare = Vector(), Color(255, 255, 255)

local function drawSky(s)
	local w, h = ScrW(), ScrH()
	local warm = s.warm
	local reduced = s.reduced and 0.62 or 1
	local strength = (s.sky * 111 + s.open * 56) * reduced
	surface.SetDrawColor(17 + 51 * warm, 25 + 9 * warm, 75 - 32 * warm, strength)
	surface.DrawRect(0, 0, w, h)
	surface.SetMaterial(gradient)
	surface.SetDrawColor(85 + 158 * warm, 139, 247 - 170 * warm, (s.sky * 81 + s.pulse * 34) * reduced)
	surface.DrawTexturedRect(0, 0, w, h)
end

local function drawTear(s)
	local width = 64 + 270 * s.open + 137 * s.tear
	white.a = 255 * s.open * (s.reduced and 0.65 or 1)
	render.SetMaterial(s.plasma or E.Images.faille)
	render.DrawQuadEasy(center, normal, width, width * 0.5, white, 0)
	if s.reduced or light:IsError() then return end

	-- Des étincelles passent devant et derrière les deux lèvres de la faille.
	-- La phase dépend de l'horloge du serveur, sans émetteur persistant.
	render.SetMaterial(light)
	flare.r, flare.g, flare.b = 148 + s.warm * 107, 206, 255 - s.warm * 108
	local t = s.flow
	for i = 1, 21 do
		local q = (i * 0.618034 + t * (0.089 + 0.007 * (i % 5))) % 1
		local side = (i % 2 == 0) and 1 or -1
		local angle = i * 2.4 + t * 1.07 + q * 4.2
		local arc = q * (1 - q) * 4
		local radius = (0.05 + 0.012 * (i % 5)) * width * arc
		local x = (0.5 - q) * width * 0.9 * side
		local y = 0.213 * x + sin(angle) * radius
		local z = cos(angle) * radius
		spark:SetUnpacked(cx + ax * x + dx * y + nx * z, cy + ay * x + dy * y + ny * z, cz + dz * y + nz * z)
		flare.a = 236 * s.open * arc
		local size = (1.4 + i % 4) * arc * (1 + s.pulse)
		render.DrawSprite(spark, size, size, flare)
	end
end

-- Ne pas teinter les entités de la carte. La faille reste au même azimut pour tous les observateurs.
function E.Sky()
	local s = E.Session
	if not s or s.t >= E.TITLE or s.frozen or render.GetRenderTarget() then return end
	cam.Start2D()
	local ok, err = xpcall(drawSky, debug.traceback, s)
	cam.End2D()
	if not ok then ErrorNoHalt(err .. "\n") end
	if not E.Images.faille or s.open <= 0 then return end
	local angles = EyeAngles()
	render.OverrideDepthEnable(true, false)
	cam.Start3D(vector_origin, angles)
	ok, err = xpcall(drawTear, debug.traceback, s)
	cam.End3D()
	render.OverrideDepthEnable(false, false)
	if not ok then ErrorNoHalt(err .. "\n") end
end

local points = {}
local MAX_POINTS = 72
local tint = Color(0, 0, 0)
local point, tail = Vector(), Vector()
local drawSprite, drawBeam = render.DrawSprite, render.DrawBeam
local min = math.min

-- Trajectoires analytiques. Une arrivée tardive donne le même essaim sans rejouer les émissions.
for i = 1, MAX_POINTS do
	points[i] = {
		seed = (i * 0.618034) % 1,
		angle = i * 2.399963,
		speed = 0.096 + (i % 7) * 0.013,
		size = 0.24 + (i % 5) * 0.084,
		radius = 0.33 + (i * 0.75488) % 1,
	}
end

function E.Dust(depth, _, sky3D)
	if depth or sky3D or render.GetRenderTarget() then return end
	local s = E.Session
	if not s or s.frozen or s.reduced or s.t >= E.TITLE or s.dust <= 0 or light:IsError() then return end
	local frame = FrameNumber()
	if s.pointFrame == frame then return end
	s.pointFrame = frame
	local angles = EyeAngles()
	local ox, oy, oz = EyePos():Unpack()
	local fx, fy, fz = angles:Forward():Unpack()
	local rx, ry, rz = angles:Right():Unpack()
	local ux, uy, uz = angles:Up():Unpack()
	local speed = s.drag
	local streaks = speed > 0.24 and not trail:IsError()
	local spin = s.flow * (0.18 + 0.009 * math.max(0, math.abs(s.flow) - 76))
	local travel = math.abs(s.flow) + 0.065 * math.max(0, math.abs(s.flow) - 87) ^ 2
	local visible = s.dust * MAX_POINTS
	local count = math.ceil(visible)
	local opacity = 66 + 166 * s.dust
	local stretch = speed * (1 - s.brake)
	tint.r, tint.g, tint.b = 128 + 127 * s.warm, 205, 255 - 125 * s.warm
	render.SetMaterial(streaks and trail or light)
	for i = 1, count do
		local particle = points[i]
		local q = (particle.seed + travel * particle.speed) % 1
		local z = 18 + (1 - q) * 115
		local radius = (23 + 31 * (1 - q)) * particle.radius
		local theta = particle.angle + spin * (0.65 + particle.speed) + speed * q * 1.48
		local x, y = cos(theta) * radius * 1.38, sin(theta) * radius * 0.81
		local fade = min(1, q * 5, (1 - q) / 0.24)
		tint.a = opacity * fade * fade * (3 - 2 * fade) * min(1, visible + 1 - i)
		local px = ox + fx * z + rx * x + ux * y
		local py = oy + fy * z + ry * x + uy * y
		local pz = oz + fz * z + rz * x + uz * y
		point:SetUnpacked(px, py, pz)
		if streaks then
			local length, dx, dy = stretch * (8 + 22 * q), y * 0.07, x * 0.04
			tail:SetUnpacked(
				px + fx * length + rx * dx - ux * dy,
				py + fy * length + ry * dx - uy * dy,
				pz + fz * length + rz * dx - uz * dy
			)
			drawBeam(point, tail, particle.size * 0.44, 0, 1, tint)
		else
			local size = particle.size * (1.1 + 1.3 * q)
			drawSprite(point, size, size, tint)
		end
	end
end

