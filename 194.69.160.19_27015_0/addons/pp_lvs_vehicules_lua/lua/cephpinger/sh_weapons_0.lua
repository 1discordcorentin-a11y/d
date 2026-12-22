-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/sh_weapons.lua
local P = CEPHPINGER

P.Plasma = {
	vel = 5200, hull = 6, dmg = 91, splash = 18, radius = 96, force = 7200, sforce = 2800, spread = 0.012,
}

P.HeavyPlasma = {
	vel = 3800, hull = 16, dmg = 1330, splash = 127, radius = 175, force = 29400, sforce = 8200, spread = 0,
}

P.ChargeTime = 1.6
P.ChargeMin = 0.25

P.Ping = {
	radius = 1400, charge = 0.9, wave = 0.7, cooldown = 14,
	dmgVehicle = 395, dmgSoft = 58, empMin = 4, empMax = 9,
}

P.PingCenter = Vector( -17.5, 0, 103.5 )

function P.PingCooldown()
	return P.Get and P.Get( "ping_cooldown" ) or P.Ping.cooldown
end

function P.PingRadius()
	return P.Get and P.Get( "ping_radius" ) * P.UnitsPerMetre or P.Ping.radius
end

P.Roar = { cooldown = 8, length = 3.2 }

function ENT:PG_RoarK()
	local T = self:GetRoarT()

	if T <= 0 then return 0 end

	local t = CurTime() - T

	if t < 0 or t > P.Roar.length then return 0 end
	if t < 0.35 then return math.sin( t / 0.35 * math.pi * 0.5 ) end
	if t > 2.5 then return 1 - ( t - 2.5 ) / ( P.Roar.length - 2.5 ) end

	return 1
end

local IconPlasma = Material( "cephpinger/icons/plasma.png", "smooth mips" )
local IconHeavy = Material( "cephpinger/icons/plasma_heavy.png", "smooth mips" )
local IconPing = Material( "cephpinger/icons/ping.png", "smooth mips" )
local IconRoar = Material( "cephpinger/icons/roar.png", "smooth mips" )

function ENT:PG_PingCenter()
	return self:LocalToWorld( P.PingCenter )
end

function ENT:PG_PingCharge()
	local T = self:GetPingT()

	if T <= 0 then return 0 end

	return math.Clamp( ( CurTime() - T ) / P.Ping.charge, 0, 1 )
end

local SND_FIRE = "cephpinger/plasma_fire_medium.wav"
local SND_CHARGE = "cephpinger/plasma_charge_up.wav"

function ENT:PG_EyePos()
	local HPos, HAng = self:PG_HeadFrame()

	return LocalToWorld( self.ViewDriver, Angle( 0, 0, 0 ), HPos, HAng )
end

function ENT:PG_AimDir( Pos, Fwd )
	local ply = self:GetDriver()
	local Dir

	if IsValid( ply ) then
		local Eye = self:PG_EyePos()
		local tr = util.TraceLine( {
			start = Eye,
			endpos = Eye + ply:GetAimVector() * 30000,
			filter = self:PG_TraceFilter(),
			mask = MASK_SHOT,
		} )

		Dir = ( tr.HitPos - Pos ):GetNormalized()
	elseif self.PG_AITargetPos then
		local Target = self:PG_AITargetPos()

		if Target then Dir = ( Target - Pos ):GetNormalized() end
	end

	if not Dir or Dir:Dot( Fwd ) < 0.97 then return Fwd end

	return Dir
end

function ENT:PG_FirePlasma( Right, Heavy, Charge )
	local Pos, Fwd = self:PG_Muzzle( Right )
	local Dir = self:PG_AimDir( Pos, Fwd )
	local B = Heavy and P.HeavyPlasma or P.Plasma
	local k = Heavy and Charge or 1

	local Driver = self:GetDriver()
	local Spread = Vector( B.spread, B.spread, B.spread )

	local bullet = {}
	bullet.Src = Pos
	bullet.Dir = Dir
	bullet.Spread = Spread
	bullet.TracerName = "cephpinger_plasma_tracer"
	bullet.Force = B.force * k
	bullet.HullSize = math.Round( B.hull * ( Heavy and ( 0.5 + 0.5 * k ) or 1 ) )
	bullet.Velocity = B.vel
	local Mul = P.Get and P.Get( "damage_mul" ) or 1

	bullet.Damage = B.dmg * k * Mul
	bullet.SplashDamage = B.splash * k * Mul
	bullet.SplashDamageRadius = B.radius * ( Heavy and ( 0.55 + 0.45 * k ) or 1 )
	bullet.SplashDamageForce = B.sforce * k
	bullet.SplashDamageType = DMG_BLAST
	bullet.SplashDamageEffect = "cephpinger_plasma_impact"
	bullet.Attacker = IsValid( Driver ) and Driver or self
	bullet.Entity = self
	bullet.SrcEntity = self:WorldToLocal( Pos )
	bullet.Callback = function( att, tr, dmginfo )
		dmginfo:SetDamageType(DMG_AIRBOAT + DMG_SNIPER)
		if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
			dmginfo:SetDamage((Heavy and 146 or 65) * k * Mul)
		end
	end

	LVS:FireBullet( bullet )

	local fx = EffectData()
	fx:SetOrigin( Pos )
	fx:SetNormal( Dir )
	fx:SetEntity( self )
	fx:SetScale( Heavy and ( 1 + k ) or 1 )
	fx:SetFlags( Right and 1 or 0 )
	util.Effect( "cephpinger_plasma_muzzle", fx )

	if Right then
		self:SetShotR( CurTime() )
	else
		self:SetShotL( CurTime() )
	end

	if Heavy then self:SetHeavyT( CurTime() ) end

	local Phys = self:GetPhysicsObject()

	if IsValid( Phys ) then
		Phys:ApplyForceOffset( -Dir * Phys:GetMass() * ( Heavy and 60 * k or 6 ), Pos )
	end
end

function ENT:InitWeapons()
	local w = {}
	w.Icon = IconPlasma
	w.Ammo = -1
	w.Delay = 0.17
	w.HeatRateUp = 0.36
	w.HeatRateDown = 0.45
	w.Attack = function( ent )
		if CLIENT then return end

		local Right = ent._pgNextRight == true

		ent._pgNextRight = not Right
		ent:PG_FirePlasma( Right, false )
		ent:EmitSound( SND_FIRE, 105, math.random( 104, 114 ), 0.9, Right and CHAN_WEAPON or CHAN_STATIC )
	end
	self:AddWeapon( w )

	local h = {}
	h.Icon = IconHeavy
	h.Ammo = -1
	h.Delay = 0
	h.HeatRateUp = 0
	h.HeatRateDown = 0.38
	h.UseableByAI = false
	h.StartAttack = function( ent )
		if CLIENT then return end

		ent._pgChargeStart = CurTime()
		ent:SetChargeT( CurTime() )
		ent:EmitSound( SND_CHARGE, 90, 100, 1, CHAN_ITEM )
	end
	h.Attack = function( ent )
		return true
	end
	h.FinishAttack = function( ent )
		if CLIENT then return end

		local Start = ent._pgChargeStart

		ent._pgChargeStart = nil
		ent:SetChargeT( 0 )
		ent:StopSound( SND_CHARGE )

		if not Start or ent:PG_Dead() or not ent:GetEngineActive() then return end
		if not IsValid( ent:GetDriver() ) and not ent:GetAI() then return end

		local Held = CurTime() - Start

		if Held < P.ChargeMin then return end

		local k = math.Clamp( Held / P.ChargeTime, 0.3, 1 )

		ent:PG_FirePlasma( false, true, k )
		ent:PG_FirePlasma( true, true, k )
		ent:EmitSound( SND_FIRE, 120, math.random( 68, 74 ), 1, CHAN_WEAPON )
		ent:EmitSound( SND_FIRE, 110, math.random( 80, 86 ), 0.8, CHAN_STATIC )
		local W = ent:GetActiveWeapon()

		if W then W.HeatRateDown = 1 / ( 1 + 1.8 * k ) end

		ent:SetHeat( 1 )
	end
	h.OnSelect = function( ent )
		if CLIENT then return end

		ent._pgChargeStart = nil
		ent:SetChargeT( 0 )
		ent:StopSound( SND_CHARGE )
	end
	h.OnDeselect = h.OnSelect
	h.OnRemove = function( ent )
		ent:StopSound( SND_CHARGE )
	end
	self:AddWeapon( h )

	local p = {}
	p.Icon = IconPing
	p.Ammo = -1
	p.Delay = 0
	p.HeatRateUp = 0
	p.HeatRateDown = 1 / P.PingCooldown()
	p.UseableByAI = false
	p.StartAttack = function( ent )
		if CLIENT then return end

		if ent:PG_StartPing() then ent._pgPingHeat = true end
	end
	p.Attack = function( ent )
		if SERVER and ent._pgPingHeat then
			ent._pgPingHeat = nil
			ent:SetHeat( 1 )

			return
		end

		return true
	end
	self:AddWeapon( p )

	local r = {}
	r.Icon = IconRoar
	r.Ammo = -1
	r.Delay = 0
	r.HeatRateUp = 0
	r.HeatRateDown = 1 / P.Roar.cooldown
	r.UseableByAI = false
	r.StartAttack = function( ent )
		if CLIENT then return end

		if ent:PG_Roar() then ent._pgRoarHeat = true end
	end
	r.Attack = function( ent )
		if SERVER and ent._pgRoarHeat then
			ent._pgRoarHeat = nil
			ent:SetHeat( 1 )

			return
		end

		return true
	end
	self:AddWeapon( r )
end

function ENT:PG_Charge()
	local T = self:GetChargeT()

	if T <= 0 then return 0 end

	return math.Clamp( ( CurTime() - T ) / P.ChargeTime, 0, 1 )
end

