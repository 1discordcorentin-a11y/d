-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shields/sh_bs_blocking.lua
bshields.Blocking = bshields.Blocking or {}
local B = bshields.Blocking
B.Entities = B.Entities or setmetatable({}, {__mode = "k"})
B.Wrapped = B.Wrapped or setmetatable({}, {__mode = "k"})
local SHIELDS = {bs_rshield = "riot", bs_dshield = "deployable", bs_shield = "deployable", bs_hshield = "heavy"}
local DEFAULT_DISTANCE = 56756
local checkedAfterShot = setmetatable({}, {__mode = "k"})

local function shieldKind(ent)
	return IsValid(ent) and SHIELDS[ent:GetClass()] or nil
end

function B.IsShield(ent)
	return shieldKind(ent) ~= nil
end

-- La base TFA expose ce point d’arrêt avant sa pénétration. La règle du serveur
-- n’a pas besoin de remplacer le module de balistique de toutes les armes.
hook.Add("TFA_Bullet_Penetrate", "BShields.TFA", function(_, _, trace)
    local kind = trace and shieldKind(trace.Entity)
    if kind and (kind ~= "riot" or bshields.config.rshieldbp) then return false end
end)

local appliedImpact

local function permittedDamage(class, kind)
	if not class or not PPArmory or not PPArmory.GetShieldPassThrough then return 0 end
	return PPArmory.GetShieldPassThrough(class, kind)
end

function B.Intersection(start, finish, ignoredOwner, class, subject)
	if not isvector(start) or not isvector(finish) or start:DistToSqr(finish) < 0.01 then return end
	local closest, fraction, permitted
	local ray = finish - start
	for ent in pairs(B.Entities) do
		if PPLimbo and PPLimbo.IsSeparated(subject or ignoredOwner, ent) then continue end
		local kind = shieldKind(ent)
		if kind and (not IsValid(ignoredOwner) or ent:GetParent() ~= ignoredOwner and ent:GetOwner() ~= ignoredOwner) then
			local _, _, hit = util.IntersectRayWithOBB(start, ray, ent:GetPos(), ent:GetAngles(), ent:OBBMins(), ent:OBBMaxs())
			if hit and hit >= 0 and hit <= 1 then
				if not fraction or hit < fraction then closest, fraction = ent, hit end
				local limit = permittedDamage(class, kind)
				permitted = permitted and math.min(permitted, limit) or limit
			end
		end
	end
	return closest, fraction, permitted
end

local canonicalIntersection, canonicalIsShield = B.Intersection, B.IsShield

local function discover()
	for class in pairs(SHIELDS) do
		for _, ent in ipairs(ents.FindByClass(class)) do B.Entities[ent] = true end
	end
end

hook.Add("OnEntityCreated", "BShields.Blocking", function(ent)
	if not B.IsShield(ent) then return end
	timer.Simple(0, function() if B.IsShield(ent) then B.Entities[ent] = true end end)
end)
hook.Add("InitPostEntity", "BShields.Blocking", discover)
hook.Add("OnReloaded", "BShields.Blocking", discover)

local function clearDamage(damage)
	damage:SetDamage(0)
	damage:SetDamageForce(vector_origin)
end

local function combatTarget(ent)
	return IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot())
end

local function firingWeapon(damage)
	local weapon = damage:GetWeapon()
	if IsValid(weapon) and weapon:IsWeapon() then return weapon end
	local inflictor = damage:GetInflictor()
	if IsValid(inflictor) and inflictor:IsWeapon() then return inflictor end
end

function B.BlockDamage(target, damage)
	if B.IsShield(target) then clearDamage(damage) return true end
	if not combatTarget(target) then return end
	-- TakeDamageInfo repasse par EntityTakeDamage pour cet impact déjà traité.
	if appliedImpact and appliedImpact.target == target
		and appliedImpact.attacker == damage:GetAttacker() and appliedImpact.inflictor == damage:GetInflictor()
		and appliedImpact.position == damage:GetDamagePosition() then return end
	local bullet, explosion = damage:IsBulletDamage(), damage:IsExplosionDamage()
	if not bullet and not explosion and not damage:IsDamageType(bit.bor(DMG_CLUB, DMG_SLASH, DMG_CRUSH)) then return end
	local attacker, inflictor = damage:GetAttacker(), damage:GetInflictor()
	if attacker == target and not explosion then return end
	local source
	if explosion and IsValid(inflictor) and not inflictor:IsWeapon() then
		source = inflictor:GetPos()
	elseif IsValid(attacker) then
		source = isfunction(attacker.GetShootPos) and attacker:GetShootPos() or attacker:WorldSpaceCenter()
	end
	if not source then return end
	local finish = damage:GetDamagePosition()
	if not isvector(finish) or finish:DistToSqr(target:WorldSpaceCenter()) > 200 ^ 2 or finish == vector_origin then
		finish = target:WorldSpaceCenter()
	end
	local weapon = bullet and not explosion and firingWeapon(damage)
	local class = IsValid(weapon) and weapon:GetClass() or nil
	local hit, _, permitted = B.Intersection(source, finish, not explosion and attacker or nil, class, target)
	if not hit then return end
	if permitted <= 0 then clearDamage(damage) return true end
	damage:ScaleDamage(permitted / 100)
	damage:SetDamageForce(damage:GetDamageForce() * (permitted / 100))
end

local function behindShield(trace, start, owner, ignored, maximumDistance)
	local delta = trace.HitPos - start
	if delta:LengthSqr() < 0.01 or delta:Length() >= maximumDistance then return end
	local filter
	if PPLimbo and next(PPLimbo.Members) then
		filter = function(ent)
			return ent ~= trace.Entity and ent ~= owner and ent ~= ignored and not PPLimbo.IsSeparated(owner, ent)
		end
	else
		filter = {trace.Entity, owner}
		if IsValid(ignored) then filter[#filter + 1] = ignored end
	end
	return util.TraceLine({start = trace.HitPos, endpos = start + delta:GetNormalized() * maximumDistance,
		mask = MASK_SHOT, filter = filter})
end

local function shieldShot(owner, trace, damage, start, ignored, distance, arc9Weapon, inflictor, previous, validate)
	local direct = shieldKind(trace.Entity)
	if direct and PPLimbo and PPLimbo.IsSeparated(owner, trace.Entity) then return false end
	local weapon = IsValid(arc9Weapon) and arc9Weapon or firingWeapon(damage)
	if not IsValid(weapon) and IsValid(inflictor) and inflictor:IsWeapon() then weapon = inflictor end
	local class = IsValid(weapon) and weapon:GetClass() or nil
	local contact, fraction, allowed = B.Intersection(start, trace.HitPos, owner, class)
	if not direct and not contact then return false end
	local shieldRange = start:Distance(trace.HitPos) * (fraction or 1)
	if previous then allowed = 0 end
	if direct then
		local limit = permittedDamage(class, direct)
		allowed = allowed and math.min(allowed, limit) or limit
		if allowed > 0 then trace = behindShield(trace, start, owner, ignored, distance) end
	end
	if allowed > 0 and trace and combatTarget(trace.Entity) and (not validate or validate(trace.Entity)) then
		local _, _, obstruction = B.Intersection(start, trace.HitPos, owner, class)
		allowed = obstruction and math.min(allowed, obstruction) or allowed
		local original = damage:GetDamage()
		local damageType
		if IsValid(arc9Weapon) then
			original, damageType = 0, nil
			if isfunction(arc9Weapon.GetShieldImpactDamage) then
				original, damageType = arc9Weapon:GetShieldImpactDamage(trace, shieldRange, start:Distance(trace.HitPos))
			end
		end
		local amount = original * (allowed / 100)
		if amount > 0 then
			damage:SetDamage(amount)
			if damageType then damage:SetDamageType(damageType) end
			damage:SetDamagePosition(trace.HitPos)
			if IsValid(weapon) then damage:SetInflictor(weapon) end
			damage:SetDamageForce(damage:GetDamageForce() * (amount / original))
			local outer = appliedImpact
			appliedImpact = {
				target = trace.Entity, attacker = damage:GetAttacker(),
				inflictor = damage:GetInflictor(), position = damage:GetDamagePosition(),
			}
			local ok, err = pcall(trace.Entity.TakeDamageInfo, trace.Entity, damage)
			appliedImpact = outer
			if not ok then ErrorNoHalt("[PP] Impact non appliqué · " .. tostring(err) .. "\n") end
		end
	end
	clearDamage(damage)
	return true
end

if SERVER then
	local shotInProgress
	local arc9Callbacks = setmetatable({}, {__mode = "k"})
	local shieldAlreadyChecked = {}

	function B.RegisterARC9Impact(callback, weapon)
		arc9Callbacks[callback] = weapon
	end

	local function trackedShot(owner, bullet, weapon)
		local shot = shotInProgress
		if shot and shot.owner == owner and shot.weapon == weapon and shot.bullet == bullet then return shot end
	end

	function B.HandleARC9Shot(owner, trace, damage, bullet, weapon)
		local origin = trace.StartPos or bullet.Src
		if not isvector(origin) then return false end
		local shot = trackedShot(owner, bullet, weapon)
		if shot and B.IsShield(trace.Entity) then shot.handled = true end
		local handled = shieldShot(owner, trace, damage, origin, bullet.IgnoreEntity,
			bullet.Distance or DEFAULT_DISTANCE, weapon)
		if shot and handled then shot.handled = true end
		return handled
	end

	local canonicalHandleARC9Shot = B.HandleARC9Shot
	local getOwner = FindMetaTable("Entity").GetOwner
	local canonicalResolveARC9Impact
	if debug.getinfo(getOwner, "S").what == "C" then
		function B.ResolveARC9Impact(owner, trace, damage, bullet, weapon, checked)
			if checked ~= shieldAlreadyChecked or B.HandleARC9Shot ~= canonicalHandleARC9Shot then
				if B.HandleARC9Shot(owner, trace, damage, bullet, weapon) then return true end
			end
			if B.HandleARC9Shot ~= canonicalHandleARC9Shot or B.Intersection ~= canonicalIntersection
				or B.IsShield ~= canonicalIsShield then return false end
			local original = checkedAfterShot[weapon.AfterShotFunction]
			if original and isvector(trace.StartPos) and weapon.GetOwner == getOwner and getOwner(weapon) == owner then
				return false, original
			end
			return false
		end
	end

	canonicalResolveARC9Impact = B.ResolveARC9Impact

	local function captureDirectImpact(owner, fired)
		local shot = shotInProgress
		if not shot or shot.owner ~= owner or shot.handled or shot.trace or fired.Damage ~= shot.damage then return end
		if IsValid(fired.Attacker) and fired.Attacker ~= owner then return end
		local trace = fired.Trace
		if not trace or not trace.Hit or trace.StartSolid or trace.HitSky or not B.IsShield(trace.Entity) then return end
		if not isvector(trace.StartPos) or not isvector(trace.HitPos) then return end
		if trace.StartPos:DistToSqr(shot.start) > 0.01 then return end
		local ray = trace.HitPos - trace.StartPos
		if ray:LengthSqr() < 0.01 or ray:GetNormalized():Dot(shot.direction) < 0.999 then return end
		local fraction = trace.Fraction
		if not isnumber(fraction) or not (fraction > 0 and fraction <= 1) then return end
		shot.trace = {Entity = trace.Entity, HitPos = trace.HitPos}
		shot.distance = math.min(shot.distance, ray:Length() / fraction)
	end
	hook.Add("PostEntityFireBullets", "pp/shields/capture-direct-arc9-impact", captureDirectImpact)

	local function continueDirectImpact(shot)
		local owner, weapon, bullet = shot.owner, shot.weapon, shot.bullet
		if shot.handled or not shot.trace or not B.IsShield(shot.trace.Entity) or bullet.CoralShieldBlocked then return end
		if not IsValid(weapon) or not IsValid(owner) or weapon:GetOwner() ~= owner then return end
		if PPInfection and PPInfection.Active and PPInfection.Active(owner) then return end
		local function allowed(target)
			if target == owner or PPLimbo and PPLimbo.BlockDamage and PPLimbo.BlockDamage(target, owner, weapon) then
				return false
			end
			return not target:IsPlayer() or hook.Run("PlayerShouldTakeDamage", target, owner) ~= false
		end
		local damage = DamageInfo()
		damage:SetAttacker(owner)
		damage:SetInflictor(weapon)
		damage:SetDamageType(DMG_BULLET)
		damage:SetDamageForce(vector_origin)
		shieldShot(owner, shot.trace, damage, shot.start, shot.ignored,
			math.min(shot.distance, bullet.Distance or shot.distance), weapon, nil, nil, allowed)
	end

	function B.FireARC9Shot(owner, bullet, weapon)
		local class = weapon:GetClass()
		local track = bullet.PPArmoryWeapon == weapon and bullet.Num == 1 and weapon:GetOwner() == owner
			and isvector(bullet.Src) and isvector(bullet.Dir) and (permittedDamage(class, "riot") > 0
				or permittedDamage(class, "deployable") > 0 or permittedDamage(class, "heavy") > 0)
		local previousShot = shotInProgress
		if not track and not previousShot then return owner:FireBullets(bullet) end
		local shot
		if track then
			shot = {owner = owner, weapon = weapon, bullet = bullet, start = bullet.Src, damage = bullet.Damage,
				direction = bullet.Dir:GetNormalized(), ignored = bullet.IgnoreEntity, distance = bullet.Distance or DEFAULT_DISTANCE}
		end
		shotInProgress = shot
		local ok, result = pcall(owner.FireBullets, owner, bullet)
		shotInProgress = previousShot
		if not ok then error(result, 0) end
		if shot then continueDirectImpact(shot) end
		return result
	end

	hook.Add("EntityTakeDamage", "BShields.FullImpactBlock", B.BlockDamage)
	hook.Add("EntityFireBullets", "BShields.FullImpactBlock", function(_, bullet)
		if IsValid(bullet.PPArmoryWeapon) then return end
		local previous, start = bullet.Callback, bullet.Src
		local arc9 = arc9Callbacks[previous]
		local ignored, distance, arc9Weapon, inflictor = bullet.IgnoreEntity, bullet.Distance or DEFAULT_DISTANCE,
			bullet.PPArmoryWeapon, bullet.Inflictor
		bullet.Callback = function(owner, trace, damage)
			local origin = trace.StartPos or start
			if isvector(origin) and shieldShot(owner, trace, damage, origin, ignored, distance, arc9Weapon, inflictor, previous) then
				return {damage = false, effects = true}
			end
			local result
			if arc9 and IsValid(arc9) and arc9.GetOwner == getOwner and getOwner(arc9) == owner
				and isvector(trace.StartPos) and B.Intersection == canonicalIntersection
				and B.HandleARC9Shot == canonicalHandleARC9Shot
				and canonicalResolveARC9Impact and B.ResolveARC9Impact == canonicalResolveARC9Impact then
				result = previous(owner, trace, damage, shieldAlreadyChecked)
			elseif previous then
				result = previous(owner, trace, damage)
			end
			if PPWheelchairDamage and not bullet.PPWheelchairARC9 and not bullet.CoralShieldBlocked
				and (not istable(result) or result.damage ~= false) then
				PPWheelchairDamage.RouteBullet(trace, damage)
			end
			return result
		end
	end)
end

function B.PatchARC9(def)
	if not istable(def) then return end
	for _, name in ipairs({"AfterShotFunction", "Penetrate"}) do
		local original = def[name]
		if isfunction(original) and not B.Wrapped[original] then
			local wrapper = function(weapon, trace, ...)
				local owner = weapon.GetOwner and weapon:GetOwner() or NULL
				local start = trace and trace.StartPos or IsValid(owner) and owner:GetShootPos()
				if trace and (B.IsShield(trace.Entity) or B.Intersection(start, trace.HitPos, owner)) then
					if name == "AfterShotFunction" then local damage = ... if damage then clearDamage(damage) end end
					return
				end
				return original(weapon, trace, ...)
			end
			B.Wrapped[wrapper] = original
			if name == "AfterShotFunction" then checkedAfterShot[wrapper] = original end
			def[name] = wrapper
		end
	end
end

local function installARC9()
	B.PatchARC9(weapons.GetStored("arc9_base"))
	for _, weapon in ipairs(weapons.GetList()) do
		if weapon.ARC9 or weapon.Base == "arc9_base" then
			B.PatchARC9(weapon)
			B.PatchARC9(baseclass.Get(weapon.ClassName or ""))
		end
	end
	for _, ent in ents.Iterator() do
		if ent:IsWeapon() and ent.ARC9 then
			for _, name in ipairs({"AfterShotFunction", "Penetrate"}) do
				if not ent:GetTable()[name] then ent:GetTable()[name] = ent[name] end
			end
			B.PatchARC9(ent:GetTable())
		end
	end
end
hook.Add("InitPostEntity", "BShields.ARC9Blocking", installARC9)
hook.Add("OnReloaded", "BShields.ARC9Blocking", installARC9)
hook.Add("OnEntityCreated", "BShields.ARC9Blocking", function(ent)
	if not IsValid(ent) or not ent:IsWeapon() then return end
	timer.Simple(0, function()
		if IsValid(ent) and ent.ARC9 and ent:IsWeapon() then
			local tab = ent:GetTable()
			for _, name in ipairs({"AfterShotFunction", "Penetrate"}) do if not tab[name] then tab[name] = ent[name] end end
			B.PatchARC9(tab)
		end
	end)
end)

