-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_wunderwaffle/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_wunderwaffle") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then 
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Assault Rifles"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Wunderwaffe DG-2"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 41			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 3			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"	-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModel			= "models/weapons/world_at_war/wunderwaffe/v_wunderwaffe.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 70		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands = true --Use gmod c_arms system.

SWEP.WorldModel			= "models/weapons/world_at_war/wunderwaffe/w_wunderwaffe.mdl" -- Weapon world model path
SWEP.Base 				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Sound 			= Sound("weapons/tesla_gun/new/wpn_tesla_flux.mp3")				-- This is the sound of the weapon, when you shoot.
SWEP.Primary.RPM				= 66		-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 8
SWEP.Primary.DefaultClip			= 8
SWEP.Primary.KickUp			= 1.5
SWEP.Primary.KickDown			= 1.5
SWEP.Primary.KickHorizontal			= 0.5
SWEP.Primary.Automatic			= false		-- Automatic/Semi Auto
SWEP.Primary.Ammo			= "ar2"	-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 70		-- How much you 'zoom' in. Less is more! 
SWEP.ShellTime			= .54

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 95
SWEP.Primary.Spread		= 0.01
SWEP.Primary.IronAccuracy = 0.0001
-- Because irons don't magically give you less pellet spread!, but this isn't a shotgun so whatever, man!

SWEP.IronSightsPos = Vector(-4.9, -3.7, 0)
SWEP.IronSightsAng = Vector(-1.55, -0.055, 0)

SWEP.SightsPos = Vector(-4.9, -3.7, 0)
SWEP.SightsAng = Vector(-1.55, -0.055, 0)

SWEP.RunSightsPos = Vector(0.0, -7.5, 0.0)
SWEP.RunSightsAng = Vector(-20.0, 50.0, -32.0)

function SWEP:OnInit()
	if CLIENT then
		self.LoopingSound = CreateSound( self, "weapons/tesla_gun/wpn_tesla_idle_d.wav")
		self.LoopingSound:ChangeVolume(0.5)
		self.LoopingSound:SetSoundLevel(45)
		//self.Ispackapunched = true
	end
end

function SWEP:ShootEffects()
	if CLIENT && !IsFirstTimePredicted() then return end

	if CLIENT then
		if self:Clip1() > 1 then
			self:EmitSound("weapons/tesla_gun/new/wpn_tesla_fire_st.mp3", 80, 100, 1, CHAN_ITEM)
		else
			self:EmitSound("weapons/tesla_gun/new/wpn_tesla_fire_lst.mp3", 80, 100, 1, CHAN_ITEM)
		end
		self.NextWave = CurTime() + math.random(2, 12)
	end

	if self.Ispackapunched then
		ParticleEffect( "tesla_beam_pap", (self.Owner:EyePos() - Vector(0, 0, 10)) + self.Owner:GetForward() * 60 + self.Owner:GetRight() * 10, Angle(0,0,0), self)
	else
		ParticleEffect( "tesla_beam", (self.Owner:EyePos() - Vector(0, 0, 10)) + self.Owner:GetForward() * 60 + self.Owner:GetRight() * 10, Angle(0,0,0), self)
	end

	timer.Simple(.2, function()
		self:StopParticles()
	end)
end

function SWEP:OnThink()
	if CLIENT then
		if self.NextWave == nil then self.NextWave = CurTime() + math.random(2, 12) end
		if self:Clip1() > 0 and self.NextWave < CurTime() then
			self.NextWave = CurTime() + 12
			local own = self:GetOwner()
			local vm = own:GetViewModel()
			
			if self.Ispackapunched then
				ParticleEffectAttach( "tesla_vm_excited_pap", PATTACH_POINT_FOLLOW, vm, 1)
			else
				ParticleEffectAttach( "tesla_vm_excited", PATTACH_POINT_FOLLOW, vm, 1)
			end
			surface.PlaySound("weapons/tesla_gun/effects/effects_0"..math.random(0,2)..".mp3")
		end
	end
end

SWEP.Offset = { --Procedural world model animation, defaulted for CS:S purposes.
        Pos = {
        Up = 0,
        Right = 0,
        Forward = 0,
        },
        Ang = {
        Up = -1,
        Right = -2,
        Forward = 178
        },
		Scale = 1
}

SWEP.ViewModelBoneMods = {
	["shell"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.LightNum = 3
local bulb = {2, 3, 4}

SWEP.FuncList = {
	[9001] = function(vm, self, lightpcf) 
		vm:StopParticles()
		if self:Clip1() > 0 then self.LoopingSound:Play() end

		for i = 1, math.Round(self:Clip1() / 3) do
			ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, bulb[i])
		end

		if self:Clip1() > 0 then
			ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, 5)
		end
	end,
	[9061] = function(vm, self, lightpcf) 
		vm:StopParticles()

		if self:Clip1() > 0 then
			for i = 1, math.ceil(self:Clip1() / 3) do
				ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, bulb[i])
			end
		end

		if self.Ispackapunched then
			ParticleEffectAttach( "tesla_mflash_pap", PATTACH_POINT_FOLLOW, vm, 1) -- Fire
		else
			ParticleEffectAttach( "tesla_mflash", PATTACH_POINT_FOLLOW, vm, 1)
		end

		if self:Clip1() > 0 then
			ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, 5)
		else
			self.LoopingSound:Stop()
		end
	end,
	[9071] = function(vm, self, lightpcf) 
		vm:StopParticles()
		for i = 1, self.LightNum do
			ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, bulb[i]) --Finish reloading
		end
		if self.LightNum > 0 then
			ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, 5)
		end
		timer.Simple(0.25, function() 
			if IsValid(self) then
				self.LoopingSound:Play()
			end
		end)
	end,
	[9081] = function(vm, self, lightpcf) 
		vm:StopParticles()
		self.LoopingSound:Stop()
	end,
	[9091] = function(vm, self, lightpcf) 
		ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, 2)
		ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, 3)
		ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, 4)
		ParticleEffectAttach( lightpcf, PATTACH_POINT_FOLLOW, vm, 5) -- First raise
		timer.Simple(0.25, function() 
			if IsValid(self) then
				self.LoopingSound:Play()
			end
		end)
	end
}

function SWEP:FireAnimationEvent(pos, ang, event, options)
	if CLIENT then
		local own = self:GetOwner()
		local lightpcf
		if self.Ispackapunched then
			lightpcf = "tesla_vm_glow_pap"
		else
			lightpcf = "tesla_vm_glow"
		end
		local vm = own:GetViewModel()
		
		-- First Raise = 9091
		-- Pullout = 9001
		-- Fire = 9061
		-- Finish Reload = 9071
		-- Start Reload = 9081

		//self.LightNum = math.Clamp(self:Clip1() + self.Owner:GetAmmoCount(self.Primary.Ammo), 0, 3)
		

		
		local getfunc = self.FuncList[event]
		if getfunc == nil then return end
		getfunc(vm, self, lightpcf)
	end
end
