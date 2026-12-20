-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/mining_drill_blast.lua
local DUST = "particle/particle_smokegrenade"
local FLECKS = {"effects/fleck_cement1", "effects/fleck_cement2"}
local CHUNKS = {"models/props_junk/rock001a.mdl", "models/props_debris/concrete_chunk03a.mdl", "models/props_debris/concrete_chunk04a.mdl",
	"models/props_debris/concrete_chunk05g.mdl", "models/props_debris/concrete_chunk09a.mdl"}

local function emitRing(emitter, pos, radius, isMainBlast)
	local count = isMainBlast and 48 or 10
	for i = 1, count do
		local dir = Angle(0, i * 360 / count, 0):Forward()
		local ring = emitter:Add(DUST, pos + dir * 8 + Vector(0, 0, 6))
		if ring then
			ring:SetVelocity(dir * math.Rand(radius * 1.2, radius * 2) + Vector(0, 0, math.Rand(10, 40)))
			ring:SetAirResistance(140)
			ring:SetDieTime(math.Rand(1.8, 2.8))
			ring:SetStartAlpha(170)
			ring:SetEndAlpha(0)
			ring:SetStartSize(isMainBlast and 24 or 8)
			ring:SetEndSize(isMainBlast and 90 or 30)
			ring:SetRoll(math.Rand(0, 360))
			ring:SetRollDelta(math.Rand(-0.6, 0.6))
			ring:SetColor(115, 105, 92)
		end
	end
end

local function emitPlume(emitter, pos)
	for _ = 1, 28 do
		local plume = emitter:Add(DUST, pos + VectorRand() * 14)
		if plume then
			plume:SetVelocity(VectorRand() * 90 + Vector(0, 0, math.Rand(200, 420)))
			plume:SetAirResistance(60)
			plume:SetDieTime(math.Rand(1.8, 3))
			plume:SetStartAlpha(210)
			plume:SetEndAlpha(0)
			plume:SetStartSize(20)
			plume:SetEndSize(80)
			plume:SetGravity(Vector(0, 0, -40))
			plume:SetColor(95, 88, 78)
		end
	end
end

local function emitFlecks(emitter, pos, isMainBlast)
	for _ = 1, isMainBlast and 70 or 14 do
		local fleck = emitter:Add(FLECKS[math.random(#FLECKS)], pos + VectorRand() * 6 + Vector(0, 0, 4))
		if fleck then
			local dir = VectorRand()
			dir.z = math.abs(dir.z) + 0.6
			fleck:SetVelocity(dir:GetNormalized() * (isMainBlast and math.Rand(240, 560) or math.Rand(120, 260)))
			fleck:SetDieTime(math.Rand(2, 3))
			fleck:SetStartAlpha(255)
			fleck:SetEndAlpha(255)
			fleck:SetStartSize(math.Rand(1.5, 3.5))
			fleck:SetEndSize(1)
			fleck:SetRoll(math.Rand(0, 360))
			fleck:SetRollDelta(math.Rand(-6, 6))
			fleck:SetGravity(Vector(0, 0, -700))
			fleck:SetCollide(true)
			fleck:SetBounce(0.35)
			fleck:SetColor(85, 80, 74)
		end
	end
end

local function throwChunks(pos, count, speed)
	for _ = 1, count do
		local rock = ents.CreateClientProp(CHUNKS[math.random(#CHUNKS)])
		if not IsValid(rock) then return end

		rock:SetPos(pos + VectorRand() * 8 + Vector(0, 0, 12))
		rock:SetAngles(AngleRand())
		rock:Spawn()
		rock:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		local phys = rock:GetPhysicsObject()
		if IsValid(phys) then
			local dir = VectorRand()
			dir.z = math.abs(dir.z) + 0.8
			phys:SetVelocity(dir:GetNormalized() * math.Rand(speed * 0.5, speed))
			phys:AddAngleVelocity(VectorRand() * 600)
		end
		SafeRemoveEntityDelayed(rock, math.Rand(3, 5))
	end
end

local function flash(pos, radius)
	local light = DynamicLight(0x6000 + math.random(1, 255))
	if not light then return end

	light.pos = pos + Vector(0, 0, 24)
	light.r, light.g, light.b = 255, 180, 110
	light.brightness = 6
	light.size = radius * 2
	light.decay = radius * 8
	light.dietime = CurTime() + 0.45
end

function EFFECT:Init(data)
	local pos = data:GetOrigin()
	local radius = data:GetScale()
	local isMainBlast = data:GetMagnitude() >= 1

	local emitter = ParticleEmitter(pos)
	emitRing(emitter, pos, radius, isMainBlast)
	if isMainBlast then
		emitPlume(emitter, pos)
	end
	emitFlecks(emitter, pos, isMainBlast)
	emitter:Finish()

	throwChunks(pos, isMainBlast and 10 or 2, isMainBlast and 520 or 260)
	if isMainBlast then
		flash(pos, radius)
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

