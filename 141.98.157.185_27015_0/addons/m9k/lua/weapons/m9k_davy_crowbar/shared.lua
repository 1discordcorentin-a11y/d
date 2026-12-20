-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_davy_crowbar/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_davy_crowbar") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Specialties"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ("Left click to slash".."\n".."Hold right mouse to put up guard.")
SWEP.PrintName				= "Davy Crowbar"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 0				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= false		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "melee"		-- how others view you carrying the weapon
SWEP.Melee = true
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_RL7.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_RL7.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= true
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.RPM			= 500-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= 60		-- Bullets you start with
SWEP.Primary.KickUp				= 0.4		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= ""			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 0		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.Damage		= 65	-- Base damage per bullet
SWEP.Primary.Spread		= .02	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .01 -- Ironsight accuracy, should be the same for shotguns

//Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(-1.267, -15.895, -7.205)
SWEP.IronSightsAng = Vector(70, -27.234, 70)
SWEP.SightsPos = Vector(-1.267, -15.895, -7.205)
SWEP.SightsAng = Vector(70, -27.234, 70)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-25.577, 0, 0)

SWEP.Primary.Delay = 0.5
SWEP.Primary.DelayHit = 0.5

SWEP.PrimaryHitSounds = {
	Sound("hl1/weapons/cbar_hit1.wav"),
	Sound("hl1/weapons/cbar_hit2.wav")	
}

SWEP.MissSound				= Sound("hl1/weapons/cbar_miss1.wav")

SWEP.Primary.DamageCVar		= "hl1_sk_plr_dmg_crowbar"
SWEP.Primary.Delay			= 0.5
SWEP.Primary.DelayHit		= 0.25
SWEP.Primary.ClipSize 		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "none"

function SWEP:SpecialHolster()
	self.nextSwing = nil
end

function SWEP:PrimaryAttack()
	if IsFirstTimePredicted() then
		self:Swing()
	end
	self:SetNextPrimaryFire(CurTime() + 0.5)
end

function SWEP:SecondaryAttack()

end

function SWEP:Swing()
	local fDidHit = false
	if SERVER then self.Owner:LagCompensation(true) end

	local pos = self.Owner:GetShootPos()
	local ang = self.Owner:GetAimVector()

	local slash = {}
	slash.start = pos
	slash.endpos = pos + (ang * 52)
	slash.filter = self.Owner
	slash.mins = Vector(-15, -5, 0)
	slash.maxs = Vector(15, 5, 5)
	self.tr = util.TraceHull(slash)

	if SERVER then self.Owner:LagCompensation(false) end

	local tr = self.tr
	self:EmitSound(self.MissSound)
	if self.tr.Fraction >= 1 then	
		self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
		self:SendWeaponAnim(ACT_VM_DRAW)
		self.Owner:SetAnimation(PLAYER_ATTACK1)
	else
		local tr = self.tr
		self:SendWeaponAnim(ACT_VM_HITCENTER)
		self.Owner:SetAnimation(PLAYER_ATTACK1)
		// hit
		fDidHit = true
		local pEntity = tr.Entity
		
		if pEntity then
			self:EmitSound(self.PrimaryHitSounds[math.random(1,2)], 65, 98 + math.random(0,3), 1, CHAN_ITEM)
			self:ImpactEffect(tr)
			local phys = pEntity:GetPhysicsObject()
			if IsValid(phys) then
				phys:ApplyForceOffset(tr.Normal * 500, tr.HitPos)
			end
		
			if IsValid(pEntity) then
				local hitDmg = math.random(self.Primary.Damage - 10, self.Primary.Damage + 10)
				local dmginfo = DamageInfo()
				dmginfo:SetAttacker(self.Owner)
				dmginfo:SetInflictor(self)
				dmginfo:SetDamageType(DMG_CLUB)
				dmginfo:SetDamage(hitDmg)
				dmginfo:SetDamagePosition(tr.HitPos)
				dmginfo:SetDamageForce(tr.Normal * hitDmg * 900)
				pEntity:DispatchTraceAttack(dmginfo, tr)
			end
		end

		self:SetNextPrimaryFire(CurTime() + self.Primary.DelayHit)
	end
end

function SWEP:ImpactEffect(tr)
	if !IsFirstTimePredicted() then return end
	local e = EffectData()
	e:SetOrigin(tr.HitPos)
	e:SetStart(tr.StartPos)
	e:SetSurfaceProp(tr.SurfaceProps)
	e:SetDamageType(DMG_BULLET)
	e:SetHitBox(tr.HitBox)
	if CLIENT then
		e:SetEntity(tr.Entity)
	else
		e:SetEntIndex(tr.Entity:EntIndex())
	end
	util.Effect("Impact", e)
end

SWEP.VElements = {
	["bomb"] = { type = "Model", model = "models/Failure/MK6/m62.mdl", bone = "Rocket", rel = "", pos = Vector(-0.093, 7.412, -0.005), angle = Angle(-45, 0, 90), size = Vector(0.449, 0.449, 0.449), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["nuke"] = { type = "Model", model = "models/failure/mk6/m62.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(28.054, 0.268, -5.1), angle = Angle(-90, 0, 0), size = Vector(0.504, 0.504, 0.504), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
