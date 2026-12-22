-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/compat/flamethrower/sh_stream.lua
-- Une impulsion de carburant conserve sa position et sa direction de départ.
local STREAM = "pp_m2_stream"
local LENGTH, SPEED, INTERVAL = 1040, 1300, 0.08
local function radius(distance)
	return math.min(44, 7 + distance * 0.07)
end

local launch
if CLIENT then
	local effect = {}
	local PARTICLES = 9
	local shotDuration = math.ceil(INTERVAL / engine.TickInterval()) * engine.TickInterval()
	local material = "particles/firebom21sanic"
	local fallback = Material(material):IsError()
	if fallback then material = "effects/fire_cloud1" end
	-- Le cœur à la sortie de la buse couvre le premier pas des particules rapides.
	-- Il reste court, même quand le jet atteint sa portée maximale.
	local function nozzle(self, velocity, age)
		local speed = 360
		local life = math.min(.15, self.length / speed)
		if age >= life then return end
		local part = self.emitter:Add("effects/fire_cloud1", self.origin + velocity * (speed * age))
		if not part then return end
		part:SetVelocity(velocity * speed)
		part:SetDieTime(life - age)
		part:SetStartSize(6)
		part:SetEndSize(14)
		part:SetColor(255, 164, 74)
		part:SetStartAlpha(145)
		part:SetEndAlpha(0)
		part:SetRoll(math.Rand(-3, 3))
		part:SetLighting(false)
		part:SetCollide(true)
		part:SetBounce(0)
	end

	local function emit(self, now)
		local elapsed = now - self.started
		while self.index < PARTICLES do
			local t = self.index / PARTICLES
			local age = elapsed - t * shotDuration
			if age < 0 then return true end
			self.index = self.index + 1
			-- Une image lente ne doit pas rassembler les flammes au même point.
			local travel = self.length / SPEED
			local velocity = self.direction
			if self.previous then
				velocity = LerpVector(t, self.previous, velocity):GetNormalized()
			end
			if self.index % 3 == 1 then nozzle(self, velocity, age) end
			if age >= travel then continue end
			local pos = self.origin + velocity * (age * SPEED)
			local part = self.emitter:Add(material, pos)
			if not part then continue end
			part:SetVelocity(velocity * SPEED)
			part:SetLighting(false)
			part:SetDieTime(travel - age)
			-- Le matériau Source de secours est additif et sature vite vu de face.
			if fallback then part:SetColor(255, 142, 60) end
			part:SetStartAlpha(fallback and 72 or 220)
			part:SetEndAlpha(0)
			part:SetStartSize(radius(age * SPEED))
			part:SetEndSize(radius(self.length) * 1.25)
			part:SetRoll(math.Rand(-3, 3))
			part:SetRollDelta(math.Rand(-5, 5))
			part:SetCollide(true)
			part:SetBounce(0)
		end
		-- Finish libère l'émetteur mais laisse vivre les particules déjà en vol.
		self.emitter:Finish()
		self.emitter = nil

		return false
	end

	function effect:Init(data)
		local gun = data:GetEntity()
		if not IsValid(gun) then return end
		local owner = gun:GetOwner()
		if PPLimbo and IsValid(owner) and PPLimbo.IsSeparated(LocalPlayer(), owner) then return end
		local origin, finish = data:GetStart(), data:GetOrigin()
		local muzzle = self:GetTracerShootPos(origin, gun, data:GetAttachment())
		if isvector(muzzle) and muzzle:DistToSqr(origin) < 96 * 96 and (finish - muzzle):Dot(finish - origin) > 0 then
			origin = muzzle
		end
		-- Un attachement momentanément absent renvoie parfois l'œil du tireur.
		if owner == LocalPlayer() and origin:DistToSqr(owner:EyePos()) < 8 * 8 then
			local offset = finish - origin
			origin = origin + offset:GetNormalized() * math.min(18, offset:Length() * .5)
		end
		local delta = finish - origin
		local length = delta:Length()
		if length < 1 then return end
		local now = CurTime()
		local direction = delta / length
		local last = gun.PPFlameHeading
		-- Raccorder les particules des jets successifs pendant un balayage.
		-- Les flammes déjà émises gardent leur vitesse dans le monde.
		if last and last.owner == owner and now - last.time < INTERVAL * 1.8
			and last.origin:DistToSqr(origin) < 56 * 56 and last.dir:Dot(direction) > .92 then
			self.previous = last.dir
		end
		gun.PPFlameHeading = {owner = owner, time = now, origin = origin, dir = direction}
		self.emitter = ParticleEmitter(origin)
		if not IsValid(self.emitter) then return end
		self.emitter:SetNearClip(1, 8)
		self.origin, self.direction, self.length = origin, direction, length
		self.started, self.index = now, 0
		emit(self, now)
	end

	function effect:Think()
		return IsValid(self.emitter) and emit(self, CurTime())
	end
	function effect:Render() end
	effects.Register(effect, STREAM)
else
	-- Le coup balistique des cartouches incendiaires reste inchangé.
	-- L'incendie consécutif est traité ici comme les feux de carte.
	hook.Add("EntityTakeDamage", "PP.Arsenal.Fire", function(target, damage)
		if not damage:IsDamageType(bit.bor(DMG_BURN, DMG_SLOWBURN)) or damage:IsBulletDamage() then return end
		if PPLimbo and PPLimbo.IsBlockedHit(target, damage) then return true end
		damage:ScaleDamage(1.5)
	end)
	local active = {}
	local STEP = .06
	local MIN_BOUNDS, MAX_BOUNDS = Vector(-44, -44, -44), Vector(44, 44, 44)
	local HOOK = "PP.Arsenal.M2Flight"
	local function burn(pulse, ent, point)
		if not IsValid(ent) or ent:IsWorld() or not pulse.filter(ent) or pulse.hit[ent] then return end
		local living = ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()
		local device = ent.PPTabletBurnable
		local health = device and ent:Health()
		if device then
			if not PPTabletDevices or not PPTabletDevices.CanBurn(ent) then return end
		elseif living then
			if ent:Health() <= 0 or (PPStaffSafety and PPStaffSafety.HasStatusImmunity(ent)) then return end
		elseif ent:GetMoveType() ~= MOVETYPE_VPHYSICS or ent:IsWeapon() or ent:GetSolid() == SOLID_NONE then
			return
		end
		-- Un corps large peut recouvrir plusieurs pas, mais ne reçoit qu'un impact.
		pulse.hit[ent] = true
		local damage = DamageInfo()
		damage:SetAttacker(pulse.owner)
		damage:SetInflictor(pulse.gun)
		damage:SetDamageType(DMG_BURN)
		damage:SetDamagePosition(point)
		damage:SetDamage(8)
		ent:TakeDamageInfo(damage)
		if device and (not IsValid(ent) or ent:IsMarkedForDeletion() or ent:Health() >= health) then return end
		if IsValid(ent) and (not living or ent:Health() > 0) and pulse.filter(ent) then
			ent:Ignite(ent:IsPlayer() and 1.5 or 12, 0)
		end
	end

	local function advance(pulse, now, previous)
		local owner, gun = pulse.owner, pulse.gun
		-- Partager la vérification d'identité seulement entre deux parcours
		-- vides consécutifs du même tireur dans ce rappel. Un impact l'annule.
		if not previous or previous.owner ~= owner or previous.gun ~= gun
			or previous.character ~= pulse.character or previous.plane ~= pulse.plane then
			if not IsValid(owner) or not IsValid(gun) or gun:GetOwner() ~= owner
				or owner:GetNWInt("PPChar_CharacterID", 0) ~= pulse.character
				or PPLimbo and PPLimbo.Plane(owner) ~= pulse.plane then return false end
		end

		local distance = math.min(pulse.reach, (now - pulse.started) * SPEED)
		local ray, direction = pulse.ray, pulse.dir
		local from = ray.start
		local to = pulse.origin + direction * distance
		-- Plusieurs impulsions d'un tir immobile traversent exactement le même
		-- couloir. Un seul contrôle du vide par tick suffit pour cette portion.
		-- Dès qu'il y a un obstacle, garder la détection fine de chaque impulsion.
		local lane = pulse.lane
		local empty = false
		if lane and lane.from and pulse.distance >= 128 and now >= lane.retry then
			if lane.checked ~= now then
				lane.checked = now
				if #ents.FindAlongRay(lane.from, lane.to, MIN_BOUNDS, MAX_BOUNDS) > 0 then lane.retry = now + .3 end
			end
			empty = now >= lane.retry
		end
		local nearby = not empty and ents.FindAlongRay(from, to, MIN_BOUNDS, MAX_BOUNDS)
		-- Le tracé initial a déjà vérifié le décor fixe. Un obstacle mobile
		-- ou une cible latérale impose en revanche une nouvelle trace précise.
		if empty or pulse.clear and #nearby == 0 then
			ray.start, pulse.distance = to, distance

			return distance < pulse.reach, pulse
		end
		ray.endpos = to
		local tr = util.TraceLine(ray)
		if tr.StartSolid or tr.AllSolid then
			burn(pulse, tr.Entity, from)
			return false
		end
		local finish = tr.HitPos
		local direct = tr.Entity
		local span = from:Distance(finish)
		-- Ne vérifier que le tronçon parcouru depuis le dernier pas, même en cas de retard.
		for _, ent in ipairs(nearby) do
			if ent == direct or pulse.hit[ent] or not IsValid(ent) or not pulse.filter(ent) then continue end
			local t = math.Clamp((ent:WorldSpaceCenter() - from):Dot(direction), 0, span)
			local axis = from + direction * t
			local point = ent:NearestPoint(axis)
			local projection = (point - from):Dot(direction)
			if projection < 0 or projection > span or point:DistToSqr(axis) > radius(pulse.distance + t) ^ 2 then continue end
			ray.endpos = point
			local check = util.TraceLine(ray)
			if not check.StartSolid and (not check.Hit or check.Entity == ent) then burn(pulse, ent, point) end
		end
		if tr.Hit then
			burn(pulse, direct, finish)
			return false
		end
		ray.start, pulse.distance = finish, distance

		return distance < pulse.reach
	end

	local function flight()
		local now = CurTime()
		local keep, previous
		for i = #active, 1, -1 do
			local pulse = active[i]
			if now < pulse.nextStep then continue end
			keep, previous = advance(pulse, now, previous)
			if keep then
				pulse.nextStep = math.min(now + STEP, pulse.started + pulse.reach / SPEED)
			else
				active[i] = active[#active]
				active[#active] = nil
			end
		end
		if #active == 0 then hook.Remove("Think", HOOK) end
	end

	launch = function(gun, owner, ray, tr, dir)
		local start = ray.start
		local now = CurTime()
		if #active == 0 then hook.Add("Think", HOOK, flight) end
		local clear = not tr.Hit or tr.HitWorld
		local reach = tr.HitWorld and start:Distance(tr.HitPos) or LENGTH
		local lane
		if clear and reach > 256 then
			local prior = gun.PPFlamePath
			if prior and prior.start == start and prior.dir == dir and prior.reach == reach then
				lane = prior
				if not lane.from then
					lane.from, lane.to = start + dir * 128, start + dir * reach
				end
			else
				lane = {start = start, dir = dir, reach = reach, retry = 0}
			end
		end
		gun.PPFlamePath = lane
		active[#active + 1] = {
			owner = owner, gun = gun, character = owner:GetNWInt("PPChar_CharacterID", 0),
			plane = PPLimbo and PPLimbo.Plane(owner) or 0, ray = ray, filter = ray.filter,
			origin = start, dir = dir, started = now, nextStep = now + STEP, distance = 0, hit = {},
			clear = clear, reach = reach, lane = lane,
		}
	end
end

-- Réponse amortie de la colonne de carburant. Le calcul est partagé par
-- la prédiction, les effets pour les autres joueurs et la balistique serveur.
local function streamDirection(gun, owner, start)
	local aim, now = owner:GetAimVector(), CurTime()
	local last = gun.PPFlameAim
	if not last then
		last = {}
		gun.PPFlameAim = last
	elseif last.owner == owner and last.dir ~= aim then
		local dt = now - last.time
		if dt > 0 and dt <= INTERVAL * 2 and last.origin:DistToSqr(start) < 96 ^ 2 then
			local dot = last.dir:Dot(aim)
			if dot > .5 and dot < .99999 then
				-- Le retard reste court lors d'un balayage rapide. Un demi-tour,
				-- une téléportation ou une nouvelle rafale repartent dans l'axe.
				local inertia = math.min(math.exp(-dt / .115), .2 / math.sqrt(2 - 2 * dot))
				aim = LerpVector(inertia, aim, last.dir):GetNormalized()
			end
		end
	end
	last.owner, last.origin, last.dir, last.time = owner, start, aim, now
	return aim
end

local function stream(gun, owner)
	local start = owner:GetShootPos()
	local dir = streamDirection(gun, owner, start)
	local function blocks(ent)
		return ent ~= owner and ent ~= gun and not (PPLimbo and PPLimbo.IsSeparated(owner, ent))
	end
	local ray = {start = start, endpos = start + dir * LENGTH, mask = MASK_SHOT, filter = blocks}
	local tr = util.TraceLine(ray)
	if tr.StartSolid or tr.AllSolid then return end
	local fx = EffectData()
	fx:SetStart(start)
	fx:SetOrigin(tr.HitPos)
	fx:SetAttachment(1)
	fx:SetEntity(gun)
	-- Le tireur voit chaque impulsion dès la prédiction, sans attendre ni
	-- rejouer les effets réseau. Seul le serveur fait avancer les impacts.
	if CLIENT then
		util.Effect(STREAM, fx, true, true)
		return
	end
	launch(gun, owner, ray, tr, dir)
	local recipients = RecipientFilter()
	recipients:AddPVS(start)
	recipients:AddPVS(tr.HitPos)
	if not game.SinglePlayer() then recipients:RemovePlayer(owner) end
	util.Effect(STREAM, fx, true, recipients)
end

local function primary(self)
	local owner = self:GetOwner()
	if not IsValid(owner) or (self.ReloadDelay or 0) ~= 0 then return end
	if owner:GetAmmoCount("ar2") <= 0 then
		if SERVER then self:RunoutReload() end
		return
	end

	self:SetNextPrimaryFire(CurTime() + INTERVAL)
	if CLIENT then
		if owner == LocalPlayer() and IsFirstTimePredicted() then stream(self, owner) end
		return
	end
	owner:RemoveAmmo(1, self:GetSecondaryAmmoType())
	owner:MuzzleFlash()
	owner:EmitSound("ambient/fire/mtov_flame2.wav", 35, math.random(80, 110))
	stream(self, owner)
end

local GRIP = "ar2"
local function think(self)
	-- Après une reprise d'arme, le type réseau et la table d'animations
	-- peuvent avoir été réinitialisés séparément.
	if self:GetHoldType() ~= GRIP then self:SetHoldType(GRIP) end
	if not self.ActivityTranslate or self.ActivityTranslate[ACT_MP_STAND_IDLE] ~= ACT_HL2MP_IDLE_AR2 then
		self:SetWeaponHoldType(GRIP)
	end
	local owner = self:GetOwner()
	if not IsValid(owner) or self.ReloadDelay ~= 0 then return end
	if CLIENT then
		if owner == LocalPlayer() and owner:KeyReleased(IN_ATTACK) then
			self.PPFlameAim, self.PPFlameHeading = nil, nil
		end
		return
	end
	if owner:KeyPressed(IN_ATTACK) and owner:GetAmmoCount("ar2") > 0 then
		owner:EmitSound("ambient/machines/thumper_dust.wav", 46, 100)
	elseif owner:KeyReleased(IN_ATTACK) then
		self.PPFlameAim, self.PPFlamePath = nil, nil
		owner:EmitSound("ambient/fire/mtov_flame2.wav", 24, 100)
	end
end

return function(swep)
	swep.HoldType = GRIP
	if not swep.PPM2GripInstalled then
		swep.PPM2GripInstalled = true
		local original = swep.Initialize
		swep.Initialize = function(self, ...)
			if original then original(self, ...) end
			self:SetHoldType(GRIP)
		end
	end
	swep.PrimaryAttack = primary
	swep.Think = think
end

