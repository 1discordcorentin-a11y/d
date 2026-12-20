-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/mining_rock_crumble.lua
local DUST = "particle/particle_smokegrenade"
local FLECKS = {"effects/fleck_cement1", "effects/fleck_cement2"}
local CHUNKS = {"models/props_debris/concrete_chunk04a.mdl", "models/props_debris/concrete_chunk05g.mdl"}

local function surfacePoint(rock, origin, radius)
	local dir = VectorRand()
	dir.z = math.abs(dir.z) * 0.6 + 0.2
	dir:Normalize()
	if not IsValid(rock) then return origin + dir * radius * 0.6 end

	local tr = util.TraceLine({
		start = origin + dir * radius * 2,
		endpos = origin,
		filter = function(ent) return ent == rock end,
		ignoreworld = true,
	})
	return tr.Hit and tr.HitPos or origin + dir * radius * 0.6
end

local function emitDust(emitter, pos)
	for _ = 1, 6 do
		local dust = emitter:Add(DUST, pos + VectorRand() * 4)
		if dust then
			dust:SetVelocity(VectorRand() * 25 + Vector(0, 0, -10))
			dust:SetAirResistance(60)
			dust:SetGravity(Vector(0, 0, -30))
			dust:SetDieTime(math.Rand(1, 1.8))
			dust:SetStartAlpha(120)
			dust:SetEndAlpha(0)
			dust:SetStartSize(4)
			dust:SetEndSize(16)
			dust:SetRoll(math.Rand(0, 360))
			dust:SetColor(110, 104, 96)
		end
	end
end

local function emitFlecks(emitter, pos)
	for _ = 1, 10 do
		local fleck = emitter:Add(FLECKS[math.random(#FLECKS)], pos + VectorRand() * 3)
		if fleck then
			fleck:SetVelocity(VectorRand() * 50 + Vector(0, 0, 30))
			fleck:SetDieTime(1.5)
			fleck:SetStartAlpha(255)
			fleck:SetEndAlpha(255)
			fleck:SetStartSize(math.Rand(1, 2))
			fleck:SetEndSize(1)
			fleck:SetRoll(math.Rand(0, 360))
			fleck:SetRollDelta(math.Rand(-5, 5))
			fleck:SetGravity(Vector(0, 0, -600))
			fleck:SetCollide(true)
			fleck:SetBounce(0.3)
			fleck:SetColor(85, 80, 74)
		end
	end
end

local function dropChunk(pos)
	local chunk = ents.CreateClientProp(CHUNKS[math.random(#CHUNKS)])
	if not IsValid(chunk) then return end

	chunk:SetPos(pos)
	chunk:SetAngles(AngleRand())
	chunk:Spawn()
	chunk:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	local phys = chunk:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetVelocity(VectorRand() * 60 + Vector(0, 0, 40))
		phys:AddAngleVelocity(VectorRand() * 300)
	end
	SafeRemoveEntityDelayed(chunk, math.Rand(2.5, 4))
end

function EFFECT:Init(data)
	local pos = surfacePoint(data:GetEntity(), data:GetOrigin(), data:GetScale())
	local emitter = ParticleEmitter(pos)
	emitDust(emitter, pos)
	emitFlecks(emitter, pos)
	emitter:Finish()
	dropChunk(pos)
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

