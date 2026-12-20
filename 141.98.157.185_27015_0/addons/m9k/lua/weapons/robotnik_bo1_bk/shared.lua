-- oink.industries
-- lua source: addons/m9k/lua/weapons/robotnik_bo1_bk/shared.lua
SWEP.DisableChambering = true --Disable round-in-the-chamber
SWEP.BlowbackEnabled = false --Enable Blowback?
SWEP.BlowbackVector = Vector(0,-1,0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.BlowbackBoneMods = nil --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = false --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = true
SWEP.Blowback_Shell_Effect = nil-- ShotgunShellEject shotgun or ShellEject for a SMG    
SWEP.UseHands			= 	true
SWEP.LuaShellEject		= true
SWEP.DisableChambering = true
SWEP.SubCategory        = "Specials"
SWEP.FireModeName = "Spring-Powered"
SWEP.Type			= "Spring Powered Ballistic Knife"
SWEP.ProjectileEntity = "tfbow_arrow" --Entity to shoot
SWEP.ProjectileVelocity = 9999 --Entity to shoot's velocity
SWEP.ProjectileModel = "models/weapons/robotnik_balproj.mdl" --Entity to shoot's model"
SWEP.DrawCrosshair = true 
SWEP.DrawCrosshairIS = true 
SWEP.DamageType = bit.bor(DMG_NEVERGIB,DMG_SLASH)
SWEP.Category				= "Mac's CoD Black Ops SWEPs"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Ballistic Knife"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 0				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "knife"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.SelectiveFire		= false
SWEP.CanBeSilenced		= false
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/c_bo1_ballisticknife.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_bo1_ballisticknife.mdl"	-- Weapon world model
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.DoMuzzleFlash = false
SWEP.Primary.Sound			= Sound("robotnik_bo1_ballistic.Single")		-- Script that calls the primary fire sound
SWEP.Primary.RPM			= 30			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= -1		-- Size of a clip
SWEP.Primary.DefaultClip		= 6		-- Bullets you start with
SWEP.Primary.KickUp				= 0.3		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "AirboatGun"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.Secondary.BashDamage = 175
SWEP.Secondary.IronFOV			= 60		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1		-- How many bullets to shoot per trigger pull
SWEP.Primary.Damage		= 175	-- Base damage per bullet
SWEP.Primary.Spread		= .0001	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .0001 -- Ironsight accuracy, should be the same for shotguns

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(1.639, -4.2, -0.401)
SWEP.SightsAng = Vector(3.7, 46.599, 0)
SWEP.RunSightsPos = Vector (0, 0, 0)
SWEP.RunSightsAng = Vector (-24.4, 7.099, 0)
SWEP.InspectPos = Vector( )
SWEP.InspectAng = Vector( )

SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "sprint", --Number for act, String/Number for sequence
		["is_idle"] = true
	}
}


SWEP.Offset = {
        Pos = {
        Up = -12,
        Right = 0,
        Forward = 3,
        },
        Ang = {
        Up = 0,
        Right = 90,
        Forward = 180,
        },
		Scale = 1.0
}



SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(-2, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(2, 0, 0), angle = Angle(0, 0, 0) }
}

-- Override base behavior:
-- PrimaryAttack = knife melee
-- SecondaryAttack = fire harpoon projectile

SWEP.KnifeDamage = 50
SWEP.KnifeRange = 72
SWEP.KnifeHull = 12
SWEP.KnifeDelay = 0.05
SWEP.KnifeCooldown = 0.45

SWEP.HarpoonEntity = "robotnik_bo1_harpoon"
SWEP.HarpoonDamage = 100
SWEP.HarpoonForce = 4500
SWEP.HarpoonCooldown = 1.25
SWEP.HarpoonVelocity = 2600

local function canAttack(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:Alive()
end

function SWEP:PrimaryAttack()
	local ply = self:GetOwner()
	if not canAttack(ply) then return end
	if self:GetNextPrimaryFire() > CurTime() then return end

	self:SetNextPrimaryFire(CurTime() + (self.KnifeCooldown or 0.45))

	-- Viewmodel + player anims should run for both realms.
	self:SendWeaponAnim(ACT_VM_HITCENTER)
	ply:SetAnimation(PLAYER_ATTACK1)

	if SERVER then
		ply:LagCompensation(true)

		local shootPos = ply:GetShootPos()
		local endPos = shootPos + ply:GetAimVector() * (self.KnifeRange or 72)

		local tr = util.TraceHull({
			start = shootPos,
			endpos = endPos,
			filter = ply,
			mins = Vector(-self.KnifeHull, -self.KnifeHull, -self.KnifeHull),
			maxs = Vector(self.KnifeHull, self.KnifeHull, self.KnifeHull),
			mask = MASK_SHOT_HULL
		})

		ply:LagCompensation(false)

		if tr.Hit then
			local hitEnt = tr.Entity
			if IsValid(hitEnt) then
				local dmg = DamageInfo()
				dmg:SetAttacker(ply)
				dmg:SetInflictor(self)
				dmg:SetDamage(self.KnifeDamage or 50)
				dmg:SetDamageType(self.DamageType or DMG_SLASH)
				dmg:SetDamageForce(ply:GetAimVector() * 1200)
				dmg:SetDamagePosition(tr.HitPos)
				hitEnt:TakeDamageInfo(dmg)
			end

			-- Impact sound (kept simple; no extra assets required)
			self:EmitSound("Weapon_Knife.Hit")
		else
			self:EmitSound("Weapon_Knife.Slash")
		end
	end
end

function SWEP:SecondaryAttack()
	local ply = self:GetOwner()
	if not canAttack(ply) then return end
	if self:GetNextSecondaryFire() > CurTime() then return end

	-- Consume ammo for harpoon shots (Primary.Ammo is your "harpoon ammo type")
	if SERVER then
		local ammoType = self.Primary and self.Primary.Ammo or nil
		if not ammoType then return end

		local ammo = ply:GetAmmoCount(ammoType)
		if ammo <= 0 then
			self:SetNextSecondaryFire(CurTime() + 0.25)
			self:EmitSound("Weapon_Pistol.Empty", 70, 100, 0.8)
			return
		end

		ply:RemoveAmmo(1, ammoType)
	end

	self:SetNextSecondaryFire(CurTime() + (self.HarpoonCooldown or 1.25))

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	ply:SetAnimation(PLAYER_ATTACK1)

	if CLIENT then return end

	local entClass = self.HarpoonEntity or "robotnik_bo1_harpoon"
	if not scripted_ents.GetStored(entClass) then return end

	local src = ply:GetShootPos()
	local dir = ply:GetAimVector()

	local harpoon = ents.Create(entClass)
	if not IsValid(harpoon) then return end

	harpoon:SetOwner(ply)
	harpoon:SetPos(src + dir * 16)
	harpoon:SetAngles(dir:Angle())
	harpoon.Damage = self.HarpoonDamage or 90
	harpoon.Force = self.HarpoonForce or 4500
	harpoon:Spawn()
	harpoon:Activate()

	local phys = harpoon:GetPhysicsObject()
	if IsValid(phys) then
		phys:Wake()
		phys:SetVelocity(dir * (self.HarpoonVelocity or 2600))
	end

	-- Fallback sound so it always gives feedback
	self:EmitSound("weapons/crossbow/fire1.wav", 75, 125, 0.8)
end
