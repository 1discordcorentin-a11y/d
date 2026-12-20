-- oink.industries
-- lua source: addons/m9k_assault_rifles_128089118/lua/weapons/bobs_gun_base/shared.lua
-- //Variables that are used on both client and server
SWEP.Category                           = ""
SWEP.Gun                                = ""
SWEP.Author                             = "Generic Default, Worshipper, Clavus, and Bob"
SWEP.Contact                            = ""
SWEP.Purpose                            = ""
SWEP.Instructions                       = ""
SWEP.MuzzleAttachment                   = "1"           -- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.DrawCrosshair                      = true          -- Hell no, crosshairs r 4 nubz!
SWEP.ViewModelFOV                       = 65            -- How big the gun will look
SWEP.ViewModelFlip                      = true          -- True for CSS models, False for HL2 models
 
SWEP.Spawnable                          = false
SWEP.AdminSpawnable                     = false
 
SWEP.Primary.Sound                      = Sound("")                             -- Sound of the gun
SWEP.Primary.Round                      = ("")                                  -- What kind of bullet?
SWEP.Primary.Cone                       = 0.2                                   -- Accuracy of NPCs
SWEP.Primary.Recoil                     = 10
SWEP.Primary.Damage                     = 10
SWEP.Primary.Spread                     = .01                                   --define from-the-hip accuracy (1 is terrible, .0001 is exact)
SWEP.Primary.NumShots                   = 1
SWEP.Primary.RPM                        = 0                                     -- This is in Rounds Per Minute
SWEP.Primary.ClipSize                   = 0                                     -- Size of a clip
SWEP.Primary.DefaultClip                = 0                                     -- Default number of bullets in a clip
SWEP.Primary.KickUp                     = 0                                     -- Maximum up recoil (rise)
SWEP.Primary.KickDown                   = 0                                     -- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal             = 0                                     -- Maximum side recoil (koolaid)
SWEP.Primary.Automatic                  = true                                  -- Automatic/Semi Auto
SWEP.Primary.Ammo                       = "none"                                -- What kind of ammo
 
-- SWEP.Secondary.ClipSize                 = 0                                     -- Size of a clip
-- SWEP.Secondary.DefaultClip              = 0                                     -- Default number of bullets in a clip
-- SWEP.Secondary.Automatic                = false                                 -- Automatic/Semi Auto
SWEP.Secondary.Ammo                     = ""
--//HAHA! GOTCHA, YA BASTARD!

-- SWEP.Secondary.IronFOV                  = 0                                     -- How much you 'zoom' in. Less is more!
 
SWEP.Penetration                        = true
SWEP.Ricochet                           = true
SWEP.MaxRicochet                        = 1
SWEP.RicochetCoin                       = 1
SWEP.BoltAction                         = false
SWEP.Scoped                             = false
SWEP.ShellTime                          = .35
SWEP.Tracer                             = 0    
SWEP.CanBeSilenced                      = false
SWEP.Silenced                           = false
SWEP.NextSilence                        = 0
SWEP.SelectiveFire                      = false
SWEP.NextFireSelect                     = 0
SWEP.OrigCrossHair                      = true

-- Локализация часто используемых глобальных функций для ускорения выполнения
local IsValid = IsValid
local CurTime = CurTime
local Vector = Vector
local Angle = Angle
local Color = Color
local pairs = pairs
local ipairs = ipairs
local type = type
local tostring = tostring
local math_Rand = math.Rand
local math_random = math.random
local math_Clamp = math.Clamp
local timer_Simple = timer.Simple
local util_Effect = util.Effect
local util_TraceLine = util.TraceLine
local util_ScreenShake = util.ScreenShake
local util_PrecacheSound = util.PrecacheSound
local util_PrecacheModel = util.PrecacheModel
local sound_Play = sound.Play
local string_gsub = string.gsub
local string_find = string.find
local table_insert = table.insert
local file_Exists = file.Exists
local GetConVar = GetConVar
local IsFirstTimePredicted = IsFirstTimePredicted
local EffectData = EffectData
local VectorRand = VectorRand
local Matrix = Matrix
local game_SinglePlayer = game.SinglePlayer

local IN_ATTACK2 = IN_ATTACK2
local IN_SPEED = IN_SPEED
local IN_USE = IN_USE
local IN_RELOAD = IN_RELOAD

local ACT_VM_DRAW = ACT_VM_DRAW
local ACT_VM_DRAW_SILENCED = ACT_VM_DRAW_SILENCED
local ACT_VM_PRIMARYATTACK = ACT_VM_PRIMARYATTACK
local ACT_VM_PRIMARYATTACK_SILENCED = ACT_VM_PRIMARYATTACK_SILENCED
local ACT_VM_RELOAD = ACT_VM_RELOAD
local ACT_VM_RELOAD_SILENCED = ACT_VM_RELOAD_SILENCED
local ACT_VM_DETACH_SILENCER = ACT_VM_DETACH_SILENCER
local ACT_VM_ATTACH_SILENCER = ACT_VM_ATTACH_SILENCER
local ACT_VM_IDLE = ACT_VM_IDLE
local ACT_VM_IDLE_SILENCED = ACT_VM_IDLE_SILENCED
local PLAYER_ATTACK1 = PLAYER_ATTACK1

local MAT_METAL = MAT_METAL
local MAT_GLASS = MAT_GLASS
local MAT_PLASTIC = MAT_PLASTIC
local MAT_WOOD = MAT_WOOD
local MAT_FLESH = MAT_FLESH
local MAT_ALIENFLESH = MAT_ALIENFLESH
local MAT_CONCRETE = MAT_CONCRETE
local MASK_SHOT = MASK_SHOT

local VEC_ZERO = Vector(0, 0, 0)
local VEC_ONE = Vector(1, 1, 1)
local ANG_ZERO = Angle(0, 0, 0)
local COLOR_WHITE = Color(255, 255, 255, 255)

-- Кэширование ConVar'ов (с ленивым получением, если они создаются позже загрузки файла)
local cvar_DamageMultiplier = GetConVar("M9KDamageMultiplier")
local cvar_DefaultClip = GetConVar("M9KDefaultClip")
local cvar_GasEffect = GetConVar("M9KGasEffect")
local cvar_WeaponStrip = GetConVar("M9KWeaponStrip")
local cvar_DynamicRecoil = GetConVar("M9KDynamicRecoil")
local cvar_DisablePenetration = GetConVar("M9KDisablePenetration")

local function GetCachedConVar(cached, name)
	if cached then return cached end
	cached = GetConVar(name)
	return cached
end

-- Кэшированный массив звуков пролета пули (вместо пересоздания глобальной таблицы при каждом выстреле)
local BULLET_MISS_SOUNDS = {
	Sound("weapons/fx/nearmiss/bulletLtoR03.wav"),
	Sound("weapons/fx/nearmiss/bulletLtoR04.wav"),
	Sound("weapons/fx/nearmiss/bulletLtoR06.wav"),
	Sound("weapons/fx/nearmiss/bulletLtoR07.wav"),
	Sound("weapons/fx/nearmiss/bulletLtoR09.wav"),
	Sound("weapons/fx/nearmiss/bulletLtoR10.wav"),
	Sound("weapons/fx/nearmiss/bulletLtoR13.wav"),
	Sound("weapons/fx/nearmiss/bulletLtoR14.wav")
}
local BULLET_MISS_COUNT = #BULLET_MISS_SOUNDS

-- Таблицы параметров боеприпасов для быстрого O(1) доступа вместо цепочек elseif
local RICOCHET_MAX_BY_AMMO = {
	["SniperPenetratedRound"] = 12,
	["pistol"] = 2,
	["357"] = 4,
	["smg1"] = 5,
	["ar2"] = 8,
	["buckshot"] = 1,
	["slam"] = 1,
	["AirboatGun"] = 8
}

local PENETRATION_DIST_BY_AMMO = {
	["SniperPenetratedRound"] = 20,
	["pistol"] = 9,
	["357"] = 12,
	["smg1"] = 14,
	["ar2"] = 16,
	["buckshot"] = 5,
	["slam"] = 5,
	["AirboatGun"] = 17
}

local PENETRATION_MAX_RICOCHET_BY_AMMO = {
	["SniperPenetratedRound"] = 10,
	["pistol"] = 2,
	["357"] = 5,
	["smg1"] = 4,
	["ar2"] = 5,
	["buckshot"] = 0,
	["slam"] = 0,
	["AirboatGun"] = 8
}

local PainMulti = 1
 
if cvar_DamageMultiplier == nil then
	PainMulti = 1
	print("M9KDamageMultiplier is missing! You may have hit the lua limit! Reverting multiplier to 1.")
else
	PainMulti = cvar_DamageMultiplier:GetFloat()
	if PainMulti < 0 then
		PainMulti = PainMulti * -1
		print("Your damage multiplier was in the negatives. It has been reverted to a positive number. Your damage multiplier is now " .. PainMulti)
	end
end
 
function NewM9KDamageMultiplier(cvar, previous, new)
	print("multiplier has been changed ")
	cvar_DamageMultiplier = GetCachedConVar(cvar_DamageMultiplier, "M9KDamageMultiplier")
	if cvar_DamageMultiplier == nil then
		PainMulti = 1
		print("M9KDamageMultiplier is missing! You may have hit the lua limit! Reverting multiplier to 1, you will notice no changes.")
	else
		PainMulti = cvar_DamageMultiplier:GetFloat()
		if PainMulti < 0 then
			PainMulti = PainMulti * -1
			print("Your damage multiplier was in the negatives. It has been reverted to a positive number. Your damage multiplier is now " .. PainMulti)
		end
	end
end
cvars.AddChangeCallback("M9KDamageMultiplier", NewM9KDamageMultiplier)
 
function NewDefClips(cvar, previous, new)
	print("Default clip multiplier has changed. A server restart will be required for these changes to take effect.")
end
cvars.AddChangeCallback("M9KDefaultClip", NewDefClips)
 
if cvar_DefaultClip == nil then
	print("M9KDefaultClip is missing! You may have hit the lua limit!")
else
	if cvar_DefaultClip:GetInt() >= 0 then
		print("M9K Weapons will now spawn with " .. cvar_DefaultClip:GetFloat() .. " clips.")
	else
		print("Default clips will be not be modified")
	end
end
 
SWEP.IronSightsPos = Vector(2.4537, 1.0923, 0.2696)
SWEP.IronSightsAng = Vector(0.0186, -0.0547, 0)
 
SWEP.VElements = {}
SWEP.WElements = {}

local function GetSafeFireDelay(rpm)
	if rpm and rpm > 0 then
		return 1 / (rpm / 60)
	end
	return 0.1
end
 
function SWEP:Initialize()
	self.Reloadaftershoot = 0                               -- Can't reload when firing
	self:SetHoldType(self.HoldType)
	self.OrigCrossHair = self.DrawCrosshair

	local owner = self:GetOwner()
	if SERVER and IsValid(owner) and owner:IsNPC() then
		self:SetNPCMinBurst(3)                 
		self:SetNPCMaxBurst(10)                 -- None of this really matters but you need it here anyway
		self:SetNPCFireRate(GetSafeFireDelay(self.Primary and self.Primary.RPM))   
		-- //self:SetCurrentWeaponProficiency( WEAPON_PROFICIENCY_VERY_GOOD )
	end
	   
	if CLIENT then
		-- // Create a new table for every weapon instance
		self.VElements = table.FullCopy(self.VElements)
		self.WElements = table.FullCopy(self.WElements)
		self.ViewModelBoneMods = table.FullCopy(self.ViewModelBoneMods)
 
		self:CreateModels(self.VElements) -- create viewmodels
		self:CreateModels(self.WElements) -- create worldmodels
			   
		-- // init view model bone build function
		if IsValid(owner) and owner:IsPlayer() and owner:Alive() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
				-- // Init viewmodel visibility
				if self.ShowViewModel == nil or self.ShowViewModel then
					vm:SetColor(COLOR_WHITE)
				else
					-- // however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
					vm:SetMaterial("Debug/hsv")                    
				end
			end
		end

		local oldpath = "vgui/hud/name" -- the path goes here
		local newpath = string_gsub(oldpath, "name", tostring(self.Gun or self:GetClass()))
		self.WepSelectIcon = surface.GetTextureID(newpath)
	end
end
 
function SWEP:Equip()
	self:SetHoldType(self.HoldType)
end
 
function SWEP:Deploy()
	local owner = self:GetOwner()
	self:SetIronsights(false, owner)                                   -- Set the ironsight false
	self:SetHoldType(self.HoldType)
	   
	if self.Silenced then
		self:SendWeaponAnim(ACT_VM_DRAW_SILENCED)
	else
		self:SendWeaponAnim(ACT_VM_DRAW)
	end
 
	self:SetNWBool("Reloading", false)
	   
	if IsValid(owner) and not owner:IsNPC() then
		local vm = owner:GetViewModel()
		if self.ResetSights and IsValid(vm) then
			self.ResetSights = CurTime() + vm:SequenceDuration()
		end
	end
	return true
end
 
function SWEP:Holster()
	if CLIENT then
		local owner = self:GetOwner()
		if IsValid(owner) and not owner:IsNPC() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
			end
		end
	end
	   
	return true
end
 
function SWEP:OnRemove()
	if CLIENT then
		local owner = self:GetOwner()
		if IsValid(owner) and not owner:IsNPC() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
			end
		end

		-- Очистка созданных ClientsideModel во избежание утечки памяти
		if self.VElements then
			for _, v in pairs(self.VElements) do
				if IsValid(v.modelEnt) then
					v.modelEnt:Remove()
					v.modelEnt = nil
				end
			end
		end
		if self.WElements then
			for _, v in pairs(self.WElements) do
				if IsValid(v.modelEnt) then
					v.modelEnt:Remove()
					v.modelEnt = nil
				end
			end
		end
	end
end
 
function SWEP:GetCapabilities()
	return CAP_WEAPON_RANGE_ATTACK1, CAP_INNATE_RANGE_ATTACK1
end
 
function SWEP:Precache()
	if self.Primary and self.Primary.Sound and self.Primary.Sound ~= "" then
		util_PrecacheSound(self.Primary.Sound)
	end
	if self.ViewModel and self.ViewModel ~= "" then
		util_PrecacheModel(self.ViewModel)
	end
	if self.WorldModel and self.WorldModel ~= "" then
		util_PrecacheModel(self.WorldModel)
	end
end
 
function SWEP:PrimaryAttack()
	if not IsValid(self) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	
	if not self:CanPrimaryAttack() then return end

	if owner:IsPlayer() then
		if not owner:KeyDown(IN_SPEED) and not owner:KeyDown(IN_RELOAD) then
			self:ShootBulletInformation()
			self:TakePrimaryAmmo(1)
			   
			if self.Silenced then
				self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_SILENCED)
				self:EmitSound(self.Primary.SilencedSound or "")
			else
				self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
				self:EmitSound(self.Primary.Sound or "")
			end    
	   
			cvar_GasEffect = GetCachedConVar(cvar_GasEffect, "M9KGasEffect")
			if cvar_GasEffect and cvar_GasEffect:GetBool() then
				local fx = EffectData()
				fx:SetEntity(self)
				fx:SetOrigin(owner:GetShootPos())
				fx:SetNormal(owner:GetAimVector())
				fx:SetAttachment(self.MuzzleAttachment)
				util_Effect("m9k_rg_muzzle_rifle", fx)
			end

			owner:SetAnimation(PLAYER_ATTACK1)
			owner:MuzzleFlash()
			self:SetNextPrimaryFire(CurTime() + GetSafeFireDelay(self.Primary.RPM))
			self:CheckWeaponsAndAmmo()
			self.RicochetCoin = math_random(1, 4)
			if self.BoltAction then self:BoltBack() end
		end
	elseif owner:IsNPC() then
		self:ShootBulletInformation()
		self:TakePrimaryAmmo(1)
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self:EmitSound(self.Primary.Sound or "")
		owner:SetAnimation(PLAYER_ATTACK1)
		owner:MuzzleFlash()
		self:SetNextPrimaryFire(CurTime() + GetSafeFireDelay(self.Primary.RPM))
		self.RicochetCoin = math_random(1, 4)
	end
end
 
function SWEP:CheckWeaponsAndAmmo()
	if not SERVER or not IsValid(self) then return end
	cvar_WeaponStrip = GetCachedConVar(cvar_WeaponStrip, "M9KWeaponStrip")
	if cvar_WeaponStrip and cvar_WeaponStrip:GetBool() then
		local owner = self:GetOwner()
		if IsValid(owner) and owner:IsPlayer() and self:Clip1() == 0 and owner:GetAmmoCount(self:GetPrimaryAmmoType()) == 0 then
			timer_Simple(.1, function()
				if not SERVER or not IsValid(self) then return end
				local currentOwner = self:GetOwner()
				if not IsValid(currentOwner) or not currentOwner:IsPlayer() then return end
				if self.Gun and self.Gun ~= "" then
					currentOwner:StripWeapon(self.Gun)
				end
			end)
		end
	end
end
 
 
/*---------------------------------------------------------
   Name: SWEP:ShootBulletInformation()
   Desc: This func add the damage, the recoil, the number of shots and the cone on the bullet.
-----------------------------------------------------*/
function SWEP:ShootBulletInformation()
	if not IsValid(self) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local isAiming = (self:GetIronsights() == true) and owner:IsPlayer() and owner:KeyDown(IN_ATTACK2)
	local CurrentCone = isAiming and self.Primary.IronAccuracy or self.Primary.Spread
	local damagedice = math_Rand(.85, 1.3)
	   
	local basedamage = PainMulti * self.Primary.Damage
	local CurrentDamage = basedamage * damagedice
	local CurrentRecoil = self.Primary.Recoil
	   
	-- //Player is aiming
	if isAiming then
		self:ShootBullet(CurrentDamage, CurrentRecoil / 6, self.Primary.NumShots, CurrentCone)
	-- //Player is not aiming
	else
		self:ShootBullet(CurrentDamage, CurrentRecoil, self.Primary.NumShots, CurrentCone)
	end
end
 
/*---------------------------------------------------------
   Name: SWEP:ShootBullet()
   Desc: A convenience func to shoot bullets.
-----------------------------------------------------*/
local TracerName = "Tracer"
 
function SWEP:ShootBullet(damage, recoil, num_bullets, aimcone)
	if not IsValid(self) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	num_bullets = num_bullets or 1
	aimcone = aimcone or 0
 
	self:ShootEffects()
 
	if self.Tracer == 1 then
		TracerName = "Ar2Tracer"
	elseif self.Tracer == 2 then
		TracerName = "AirboatGunHeavyTracer"
	else
		TracerName = "Tracer"
	end
	   
	local bullet = {}
	bullet.Num        = num_bullets
	bullet.Src        = owner:GetShootPos()                      -- Source
	bullet.Dir        = owner:GetAimVector()                     -- Dir of bullet
	bullet.Spread     = Vector(aimcone, aimcone, 0)              -- Aim Cone
	bullet.Tracer     = 3                                        -- Show a tracer on every x bullets
	bullet.TracerName = TracerName
	bullet.Force      = damage * 0.25                            -- Amount of force to give to phys objects
	bullet.Damage     = damage
	bullet.Callback   = function(attacker, tracedata, dmginfo)
		if not IsValid(self) then return end
		return self:RicochetCallback(0, attacker, tracedata, dmginfo)
	end

	owner:FireBullets(bullet)

	if owner:IsNPC() then return end
 
	local anglo1 = Angle(math_Rand(-self.Primary.KickDown, -self.Primary.KickUp), math_Rand(-self.Primary.KickHorizontal, self.Primary.KickHorizontal), 0)
	owner:ViewPunch(anglo1)
	   
	cvar_DynamicRecoil = GetCachedConVar(cvar_DynamicRecoil, "M9KDynamicRecoil")
	local dynRecoil = cvar_DynamicRecoil and cvar_DynamicRecoil:GetBool()

	if SERVER and game_SinglePlayer() then
		if dynRecoil then
			local offlineeyes = owner:EyeAngles()
			offlineeyes.pitch = offlineeyes.pitch + anglo1.pitch
			offlineeyes.yaw = offlineeyes.yaw + anglo1.yaw
			owner:SetEyeAngles(offlineeyes)
		end
	elseif CLIENT and not game_SinglePlayer() then
		if dynRecoil then
			local anglo = Angle(math_Rand(-self.Primary.KickDown, -self.Primary.KickUp), math_Rand(-self.Primary.KickHorizontal, self.Primary.KickHorizontal), 0)
			local eyes = owner:EyeAngles()
			eyes.pitch = eyes.pitch + (anglo.pitch / 3)
			eyes.yaw = eyes.yaw + (anglo.yaw / 3)
			owner:SetEyeAngles(eyes)
		end
	end
end
 
/*---------------------------------------------------------
   Name: SWEP:RicochetCallback()
-----------------------------------------------------*/
function SWEP:RicochetCallback(bouncenum, attacker, tr, dmginfo)
	if not IsFirstTimePredicted() then
		return {damage = false, effects = false}
	end
	   
	local DoDefaultEffect = true

	cvar_DisablePenetration = GetCachedConVar(cvar_DisablePenetration, "M9KDisablePenetration")
	local PenetrationChecker = cvar_DisablePenetration ~= nil and cvar_DisablePenetration:GetBool() or false
	   
	if PenetrationChecker then return {damage = true, effects = DoDefaultEffect} end
			   
	if tr.HitSky then return end
	   
	-- // Can we go through whatever we hit?
	if self.Penetration and self:BulletPenetrate(bouncenum, attacker, tr, dmginfo) then
		return {damage = true, effects = DoDefaultEffect}
	end
	   
	-- // Your screen will shake and you'll hear the savage hiss of an approaching bullet which passing if someone is shooting at you.
	if tr.MatType ~= MAT_METAL then
		if SERVER then
			util_ScreenShake(tr.HitPos, 5, 0.1, 0.5, 64)
			sound_Play(BULLET_MISS_SOUNDS[math_random(1, BULLET_MISS_COUNT)], tr.HitPos, 75, math_random(75, 150), 1)
		end
 
		if self.Tracer == 0 or self.Tracer == 1 or self.Tracer == 2 then
			local effectdata = EffectData()
			effectdata:SetOrigin(tr.HitPos)
			effectdata:SetNormal(tr.HitNormal)
			effectdata:SetScale(20)
			util_Effect("AR2Impact", effectdata)
		elseif self.Tracer == 3 then
			local effectdata = EffectData()
			effectdata:SetOrigin(tr.HitPos)
			effectdata:SetNormal(tr.HitNormal)
			effectdata:SetScale(20)
			util_Effect("StunstickImpact", effectdata)
		end
 
		return
	end
 
	if self.Ricochet == false then return {damage = true, effects = DoDefaultEffect} end
	   
	local ammoType = self.Primary and self.Primary.Ammo
	if RICOCHET_MAX_BY_AMMO[ammoType] then
		self.MaxRicochet = RICOCHET_MAX_BY_AMMO[ammoType]
	end
	   
	if bouncenum > self.MaxRicochet then return end
	   
	-- // Bounce vector
	local DotProduct = tr.HitNormal:Dot(tr.Normal * -1)
	local dmg = dmginfo:GetDamage()
	   
	local ricochetbullet = {}
	ricochetbullet.Num        = 1
	ricochetbullet.Src        = tr.HitPos + (tr.HitNormal * 5)
	ricochetbullet.Dir        = ((2 * tr.HitNormal * DotProduct) + tr.Normal) + (VectorRand() * 0.05)
	ricochetbullet.Spread     = VEC_ZERO
	ricochetbullet.Tracer     = 1
	ricochetbullet.TracerName = "m9k_effect_mad_ricochet_trace"
	ricochetbullet.Force      = dmg * 0.15
	ricochetbullet.Damage     = dmg * 0.5
	ricochetbullet.Callback   = function(a, b, c)
		if IsValid(self) and self.Ricochet then  
			local impactnum = (tr.MatType == MAT_GLASS) and 0 or 1
			return self:RicochetCallback(bouncenum + impactnum, a, b, c)
		end
	end
 
	timer_Simple(0, function()
		if IsValid(attacker) then
			attacker:FireBullets(ricochetbullet)
		end
	end)
	   
	return {damage = true, effects = DoDefaultEffect}
end
 
 
/*---------------------------------------------------------
   Name: SWEP:BulletPenetrate()
-----------------------------------------------------*/
function SWEP:BulletPenetrate(bouncenum, attacker, tr, paininfo)
	local ammoType = self.Primary and self.Primary.Ammo
	local MaxPenetration = PENETRATION_DIST_BY_AMMO[ammoType] or 14
 
	-- // Don't go through metal, sand or player
	if ammoType == "pistol" or ammoType == "buckshot" or ammoType == "slam" or ammoType == "SniperPenetratedRound" then
		self.Ricochet = true
	else
		if self.RicochetCoin == 1 then
			self.Ricochet = true
		elseif self.RicochetCoin >= 2 then
			self.Ricochet = false
		end
	end
	   
	if PENETRATION_MAX_RICOCHET_BY_AMMO[ammoType] ~= nil then
		self.MaxRicochet = PENETRATION_MAX_RICOCHET_BY_AMMO[ammoType]
	end
	   
	if tr.MatType == MAT_METAL and self.Ricochet == true and ammoType ~= "SniperPenetratedRound" then
		return false
	end
 
	-- // Don't go through more than MaxRicochet times
	if bouncenum > self.MaxRicochet then return false end
	   
	-- // Direction (and length) that we are going to penetrate
	local mat = tr.MatType
	local PenetrationDirection
	if mat == MAT_GLASS or mat == MAT_PLASTIC or mat == MAT_WOOD or mat == MAT_FLESH or mat == MAT_ALIENFLESH then
		PenetrationDirection = tr.Normal * (MaxPenetration * 2)
	else
		PenetrationDirection = tr.Normal * MaxPenetration
	end
			   
	local traceData = {
		endpos = tr.HitPos,
		start  = tr.HitPos + PenetrationDirection,
		mask   = MASK_SHOT,
		filter = {self:GetOwner()}
	}
		   
	local trace = util_TraceLine(traceData)
	   
	-- // Bullet didn't penetrate.
	if trace.StartSolid or trace.Fraction >= 1.0 or tr.Fraction <= 0.0 then return false end
	   
	-- // Damage multiplier depending on surface
	local fDamageMulti = 0.5
	   
	if ammoType == "SniperPenetratedRound" then
		fDamageMulti = 1
	elseif mat == MAT_CONCRETE or mat == MAT_METAL then
		fDamageMulti = 0.3
	elseif mat == MAT_WOOD or mat == MAT_PLASTIC or mat == MAT_GLASS then
		fDamageMulti = 0.8
	elseif mat == MAT_FLESH or mat == MAT_ALIENFLESH then
		fDamageMulti = 0.9
	end
			   
	-- // Fire bullet from the exit point using the original trajectory
	local penetratedbullet = {}
	penetratedbullet.Num        = 1
	penetratedbullet.Src        = trace.HitPos
	penetratedbullet.Dir        = tr.Normal    
	penetratedbullet.Spread     = VEC_ZERO
	penetratedbullet.Tracer     = 2
	penetratedbullet.TracerName = "m9k_effect_mad_penetration_trace"
	penetratedbullet.Force      = 5
	penetratedbullet.Damage     = paininfo:GetDamage() * fDamageMulti
	penetratedbullet.Callback   = function(a, b, c)
		if IsValid(self) and self.Ricochet then    
			local impactnum = (mat == MAT_GLASS) and 0 or 1
			return self:RicochetCallback(bouncenum + impactnum, a, b, c)
		end
	end     
			   
	timer_Simple(0, function()
		if IsValid(attacker) then
			attacker:FireBullets(penetratedbullet)
		end
	end)
 
	return true
end
 
 
function SWEP:SecondaryAttack()
	return false
end
 
function SWEP:Reload()
	if not IsValid(self) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	   
	if owner:IsNPC() then
		self:DefaultReload(ACT_VM_RELOAD)
		return
	end
	   
	if owner:KeyDown(IN_USE) then return end
	   
	if self.Silenced then
		self:DefaultReload(ACT_VM_RELOAD_SILENCED)
	else
		self:DefaultReload(ACT_VM_RELOAD)
	end
	   
	local vm = owner:GetViewModel()
	local seqDur = IsValid(vm) and vm:SequenceDuration() or 3
	self.ResetSights = CurTime() + seqDur
	   
	if SERVER then
		if self:Clip1() < self.Primary.ClipSize then
		-- //When the current clip < full clip and the rest of your ammo > 0, then
			owner:SetFOV(0, 0.3)
			-- //Zoom = 0
			self:SetIronsights(false)
			-- //Set the ironsight to false
			self:SetNWBool("Reloading", true)
		end

		timer_Simple(seqDur + .1, function()
			if not IsValid(self) then return end
			self:PostReloadScopeCheck()
		end)
	end
end
 
function SWEP:PostReloadScopeCheck()
	if not IsValid(self) then return end
	self:SetNWBool("Reloading", false)

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	if owner:KeyDown(IN_ATTACK2) and self:GetClass() == self.Gun then
		if CLIENT then return end
		if self.Scoped == false then
			owner:SetFOV(self.Secondary.IronFOV or 0, 0.3)
			self.IronSightsPos = self.SightsPos                                     -- Bring it up
			self.IronSightsAng = self.SightsAng                                     -- Bring it up
			self:SetIronsights(true, owner)
			self.DrawCrosshair = false
		else
			return
		end
	elseif owner:KeyDown(IN_SPEED) and self:GetClass() == self.Gun then
		local curTime = CurTime()
		if self:GetNextPrimaryFire() <= (curTime + .03) then
			self:SetNextPrimaryFire(curTime + 0.3)                           -- Make it so you can't shoot for another quarter second
		end
		self.IronSightsPos = self.RunSightsPos                                  -- Hold it down
		self.IronSightsAng = self.RunSightsAng                                  -- Hold it down
		self:SetIronsights(true, owner)                                         -- Set the ironsight true
		owner:SetFOV(0, 0.3)
	else
		return
	end
end
 
function SWEP:Silencer()
	if not IsValid(self) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local curTime = CurTime()
	if self.NextSilence > curTime then return end
	   
	owner:SetFOV(0, 0.3)
	self:SetIronsights(false)
	self:SetNWBool("Reloading", true) -- i know we're not reloading but it works
	   
	if self.Silenced then
		self:SendWeaponAnim(ACT_VM_DETACH_SILENCER)
		self.Silenced = false
	else
		self:SendWeaponAnim(ACT_VM_ATTACH_SILENCER)
		self.Silenced = true
	end
	   
	local vm = owner:GetViewModel()
	local seqDur = IsValid(vm) and vm:SequenceDuration() or 1
	local siltimer = curTime + seqDur + 0.1

	if self:GetNextPrimaryFire() <= siltimer then
		self:SetNextPrimaryFire(siltimer)
	end
	self.NextSilence = siltimer
	   
	timer_Simple(seqDur + 0.1, function()
		if not IsValid(self) then return end
		self:SetNWBool("Reloading", false)

		local currentOwner = self:GetOwner()
		if not IsValid(currentOwner) or not currentOwner:IsPlayer() then return end

		if currentOwner:KeyDown(IN_ATTACK2) and self:GetClass() == self.Gun then
			if CLIENT then return end
			if self.Scoped == false then
				currentOwner:SetFOV(self.Secondary.IronFOV or 0, 0.3)
				self.IronSightsPos = self.SightsPos                                     -- Bring it up
				self.IronSightsAng = self.SightsAng                                     -- Bring it up
				self:SetIronsights(true, currentOwner)
				self.DrawCrosshair = false
			else
				return
			end
		elseif currentOwner:KeyDown(IN_SPEED) and self:GetClass() == self.Gun then
			local now = CurTime()
			if self:GetNextPrimaryFire() <= (now + 0.3) then
				self:SetNextPrimaryFire(now + 0.3)                   -- Make it so you can't shoot for another quarter second
			end
			self.IronSightsPos = self.RunSightsPos                                  -- Hold it down
			self.IronSightsAng = self.RunSightsAng                                  -- Hold it down
			self:SetIronsights(true, currentOwner)                                  -- Set the ironsight true
			currentOwner:SetFOV(0, 0.3)
		else
			return
		end
	end)
end
 
function SWEP:SelectFireMode()
	if not IsValid(self) then return end
	local owner = self:GetOwner()

	if self.Primary.Automatic then
		self.Primary.Automatic = false
		self.NextFireSelect = CurTime() + .5
		if CLIENT and IsValid(owner) and owner:IsPlayer() then
			owner:PrintMessage(HUD_PRINTTALK, "Semi-automatic selected.")
		end
		self:EmitSound("Weapon_AR2.Empty")
	else
		self.Primary.Automatic = true
		self.NextFireSelect = CurTime() + .5
		if CLIENT and IsValid(owner) and owner:IsPlayer() then
			owner:PrintMessage(HUD_PRINTTALK, "Automatic selected.")
		end
		self:EmitSound("Weapon_AR2.Empty")
	end
end
 
 
/*---------------------------------------------------------
IronSight
-----------------------------------------------------*/
function SWEP:IronSight()
	if not IsValid(self) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) or owner:IsNPC() then return end

	local curTime = CurTime()

	if self.ResetSights and curTime >= self.ResetSights then
		self.ResetSights = nil
		if self.Silenced then
			self:SendWeaponAnim(ACT_VM_IDLE_SILENCED)
		else
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
	end

	local downUse = owner:KeyDown(IN_USE)
	local downSpeed = owner:KeyDown(IN_SPEED)
	local downAttack2 = owner:KeyDown(IN_ATTACK2)
	local pressedAttack2 = owner:KeyPressed(IN_ATTACK2)
	local isReloading = self:GetNWBool("Reloading")
	   
	if self.CanBeSilenced and self.NextSilence < curTime then
		if downUse and pressedAttack2 then
			self:Silencer()
		end
	end
	   
	if self.SelectiveFire and self.NextFireSelect < curTime and not isReloading then
		if downUse and owner:KeyPressed(IN_RELOAD) then
			self:SelectFireMode()
		end
	end    
	   
	-- //copy this...
	if owner:KeyPressed(IN_SPEED) and not isReloading then            -- If you are running
		local nextFire = curTime + 0.3
		if self:GetNextPrimaryFire() <= nextFire then
			self:SetNextPrimaryFire(nextFire)                        -- Make it so you can't shoot for another quarter second
		end
		self.IronSightsPos = self.RunSightsPos                       -- Hold it down
		self.IronSightsAng = self.RunSightsAng                       -- Hold it down
		self:SetIronsights(true, owner)                              -- Set the ironsight true
		owner:SetFOV(0, 0.3)
		self.DrawCrosshair = false
	end                                                            
 
	if owner:KeyReleased(IN_SPEED) then                              -- If you release run then
		self:SetIronsights(false, owner)                             -- Set the ironsight false
		owner:SetFOV(0, 0.3)
		self.DrawCrosshair = self.OrigCrossHair
	end                                                              -- Shoulder the gun
 
	-- //down to this
	if not downUse and not downSpeed then
		-- //If the key E (Use Key) is not pressed, then
		if pressedAttack2 and not isReloading then
			owner:SetFOV(self.Secondary.IronFOV or 0, 0.3)
			self.IronSightsPos = self.SightsPos                      -- Bring it up
			self.IronSightsAng = self.SightsAng                      -- Bring it up
			self:SetIronsights(true, owner)
			self.DrawCrosshair = false
			-- //Set the ironsight true
 
			if CLIENT then return end
		end
	end
 
	if owner:KeyReleased(IN_ATTACK2) and not downUse and not downSpeed then
		-- //If the right click is released, then
		owner:SetFOV(0, 0.3)
		self.DrawCrosshair = self.OrigCrossHair
		self:SetIronsights(false, owner)
		-- //Set the ironsight false
 
		if CLIENT then return end
	end
 
	if downAttack2 and not downUse and not downSpeed then
		self.SwayScale = 0.05
		self.BobScale  = 0.05
	else
		self.SwayScale = 1.0
		self.BobScale  = 1.0
	end
end
 
/*---------------------------------------------------------
Think
-----------------------------------------------------*/
function SWEP:Think()
	self:IronSight()
end
 
/*---------------------------------------------------------
GetViewModelPosition
-----------------------------------------------------*/
local IRONSIGHT_TIME = 0.3
-- //Time to enter in the ironsight mod
 
function SWEP:GetViewModelPosition(pos, ang)
	if not self.IronSightsPos then return pos, ang end
 
	local bIron = self:GetNWBool("M9K_Ironsights")
	local curTime = CurTime()
 
	if bIron ~= self.bLastIron then
		self.bLastIron = bIron
		self.fIronTime = curTime
	end
 
	local fIronTime = self.fIronTime or 0
 
	if not bIron and fIronTime < curTime - IRONSIGHT_TIME then
		return pos, ang
	end
 
	local Mul = 1.0
 
	if fIronTime > curTime - IRONSIGHT_TIME then
		Mul = math_Clamp((curTime - fIronTime) / IRONSIGHT_TIME, 0, 1)
		if not bIron then Mul = 1 - Mul end
	end
 
	local Offset = self.IronSightsPos
 
	if self.IronSightsAng then
		ang = ang * 1
		ang:RotateAroundAxis(ang:Right(),   self.IronSightsAng.x * Mul)
		ang:RotateAroundAxis(ang:Up(),      self.IronSightsAng.y * Mul)
		ang:RotateAroundAxis(ang:Forward(), self.IronSightsAng.z * Mul)
	end
 
	local Right   = ang:Right()
	local Up      = ang:Up()
	local Forward = ang:Forward()
 
	pos = pos + Offset.x * Right * Mul
	pos = pos + Offset.y * Forward * Mul
	pos = pos + Offset.z * Up * Mul
 
	return pos, ang
end
 
/*---------------------------------------------------------
SetIronsights
-----------------------------------------------------*/
function SWEP:SetIronsights(b)
	if self:GetNWBool("M9K_Ironsights") ~= b then
		self:SetNWBool("M9K_Ironsights", b)
	end
end
 
function SWEP:GetIronsights()
	return self:GetNWBool("M9K_Ironsights")
end
 
 
if CLIENT then
	local render_SuppressEngineLighting = render.SuppressEngineLighting
	local render_SetColorModulation = render.SetColorModulation
	local render_SetBlend = render.SetBlend
	local render_SetMaterial = render.SetMaterial
	local render_DrawSprite = render.DrawSprite
	local cam_Start3D2D = cam.Start3D2D
	local cam_End3D2D = cam.End3D2D
	local ClientsideModel = ClientsideModel
	local CreateMaterial = CreateMaterial
	local RENDER_GROUP_VIEW_MODEL_OPAQUE = RENDER_GROUP_VIEW_MODEL_OPAQUE
 
	SWEP.vRenderOrder = nil
	function SWEP:ViewModelDrawn()
		if not IsValid(self) then return end 
		local owner = self:GetOwner()
		if not IsValid(owner) then return end
		local vm = owner:GetViewModel()
		if not IsValid(vm) then return end
			   
		if not self.VElements then return end
			   
		self:UpdateBonePositions(vm)
 
		if not self.vRenderOrder then
			-- // we build a render order because sprites need to be drawn after models
			self.vRenderOrder = {}
 
			for k, v in pairs(self.VElements) do
				if v.type == "Model" then
					table_insert(self.vRenderOrder, 1, k)
				elseif v.type == "Sprite" or v.type == "Quad" then
					table_insert(self.vRenderOrder, k)
				end
			end
		end
 
		for k, name in ipairs(self.vRenderOrder) do
			local v = self.VElements[name]
			if not v then self.vRenderOrder = nil break end
			if v.hide then continue end
					   
			local model = v.modelEnt
			local sprite = v.spriteMaterial
					   
			if not v.bone then continue end
					   
			local pos, ang = self:GetBoneOrientation(self.VElements, v, vm)
					   
			if not pos then continue end
					   
			if v.type == "Model" and IsValid(model) then
				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
 
				model:SetAngles(ang)
				-- //model:SetModelScale(v.size)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix("RenderMultiply", matrix)
							   
				if v.material == "" then
					model:SetMaterial("")
				elseif model:GetMaterial() ~= v.material then
					model:SetMaterial(v.material)
				end
							   
				if v.skin and v.skin ~= model:GetSkin() then
					model:SetSkin(v.skin)
				end
							   
				if v.bodygroup then
					for bg_k, bg_v in pairs(v.bodygroup) do
						if model:GetBodygroup(bg_k) ~= bg_v then
							model:SetBodygroup(bg_k, bg_v)
						end
					end
				end
							   
				if v.surpresslightning then
					render_SuppressEngineLighting(true)
				end
							   
				render_SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
				render_SetBlend(v.color.a / 255)
				model:DrawModel()
				render_SetBlend(1)
				render_SetColorModulation(1, 1, 1)
							   
				if v.surpresslightning then
					render_SuppressEngineLighting(false)
				end
							   
			elseif v.type == "Sprite" and sprite then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render_SetMaterial(sprite)
				render_DrawSprite(drawpos, v.size.x, v.size.y, v.color)
							   
			elseif v.type == "Quad" and v.draw_func then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
							   
				cam_Start3D2D(drawpos, ang, v.size)
					v.draw_func(self)
				cam_End3D2D()
			end
		end
	end
 
	SWEP.wRenderOrder = nil
	function SWEP:DrawWorldModel()
		if self.ShowWorldModel == nil or self.ShowWorldModel then
			self:DrawModel()
		end
			   
		if not self.WElements then return end
			   
		if not self.wRenderOrder then
			self.wRenderOrder = {}
 
			for k, v in pairs(self.WElements) do
				if v.type == "Model" then
					table_insert(self.wRenderOrder, 1, k)
				elseif v.type == "Sprite" or v.type == "Quad" then
					table_insert(self.wRenderOrder, k)
				end
			end
		end
			   
		local owner = self:GetOwner()
		local bone_ent = IsValid(owner) and owner or self
			   
		for k, name in ipairs(self.wRenderOrder) do
			local v = self.WElements[name]
			if not v then self.wRenderOrder = nil break end
			if v.hide then continue end
					   
			local pos, ang
					   
			if v.bone then
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent)
			else
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand")
			end
					   
			if not pos then continue end
					   
			local model = v.modelEnt
			local sprite = v.spriteMaterial
					   
			if v.type == "Model" and IsValid(model) then
				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
 
				model:SetAngles(ang)
				-- //model:SetModelScale(v.size)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix("RenderMultiply", matrix)
							   
				if v.material == "" then
					model:SetMaterial("")
				elseif model:GetMaterial() ~= v.material then
					model:SetMaterial(v.material)
				end
							   
				if v.skin and v.skin ~= model:GetSkin() then
					model:SetSkin(v.skin)
				end
							   
				if v.bodygroup then
					for bg_k, bg_v in pairs(v.bodygroup) do
						if model:GetBodygroup(bg_k) ~= bg_v then
							model:SetBodygroup(bg_k, bg_v)
						end
					end
				end
							   
				if v.surpresslightning then
					render_SuppressEngineLighting(true)
				end
							   
				render_SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
				render_SetBlend(v.color.a / 255)
				model:DrawModel()
				render_SetBlend(1)
				render_SetColorModulation(1, 1, 1)
							   
				if v.surpresslightning then
					render_SuppressEngineLighting(false)
				end
							   
			elseif v.type == "Sprite" and sprite then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render_SetMaterial(sprite)
				render_DrawSprite(drawpos, v.size.x, v.size.y, v.color)
							   
			elseif v.type == "Quad" and v.draw_func then
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
							   
				cam_Start3D2D(drawpos, ang, v.size)
					v.draw_func(self)
				cam_End3D2D()
			end
		end
	end
 
	function SWEP:GetBoneOrientation(basetab, tab, ent, bone_override)
		local bone, pos, ang
		if tab.rel and tab.rel ~= "" then
			local v = basetab[tab.rel]
			if not v then return end
					   
			-- // Technically, if there exists an element with the same name as a bone
			-- // you can get in an infinite loop. Let's just hope nobody's that stupid.
			pos, ang = self:GetBoneOrientation(basetab, v, ent)
			if not pos then return end
					   
			pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
			ang:RotateAroundAxis(ang:Up(), v.angle.y)
			ang:RotateAroundAxis(ang:Right(), v.angle.p)
			ang:RotateAroundAxis(ang:Forward(), v.angle.r)
		else
			if not IsValid(ent) then return end
			bone = ent:LookupBone(bone_override or tab.bone)
			if not bone then return end
					   
			pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
			local m = ent:GetBoneMatrix(bone)
			if m then
				pos, ang = m:GetTranslation(), m:GetAngles()
			end
					   
			local owner = self:GetOwner()
			if IsValid(owner) and owner:IsPlayer() and ent == owner:GetViewModel() and self.ViewModelFlip then
				ang.r = -ang.r --// Fixes mirrored models
			end
		end
			   
		return pos, ang
	end
 
	local SPRITE_PARAMS_TO_CHECK = { "nocull", "additive", "vertexalpha", "vertexcolor", "ignorez" }

	function SWEP:CreateModels(tab)
		if not tab then return end
 
		-- // Create the clientside models here because Garry says we can't do it in the render hook
		for k, v in pairs(tab) do
			if v.type == "Model" and v.model and v.model ~= "" and (not IsValid(v.modelEnt) or v.createdModel ~= v.model) and
				string_find(v.model, ".mdl") and file_Exists(v.model, "GAME") then
							   
				if IsValid(v.modelEnt) then
					v.modelEnt:Remove()
				end

				v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
				if IsValid(v.modelEnt) then
					v.modelEnt:SetPos(self:GetPos())
					v.modelEnt:SetAngles(self:GetAngles())
					v.modelEnt:SetParent(self)
					v.modelEnt:SetNoDraw(true)
					v.createdModel = v.model
				else
					v.modelEnt = nil
				end
							   
			elseif v.type == "Sprite" and v.sprite and v.sprite ~= "" and (not v.spriteMaterial or v.createdSprite ~= v.sprite) and
				file_Exists("materials/" .. v.sprite .. ".vmt", "GAME") then
							   
				local name = v.sprite .. "-"
				local params = { ["$basetexture"] = v.sprite }
				-- // make sure we create a unique name based on the selected options
				for _, j in ipairs(SPRITE_PARAMS_TO_CHECK) do
					if v[j] then
						params["$" .. j] = 1
						name = name .. "1"
					else
						name = name .. "0"
					end
				end
 
				v.createdSprite = v.sprite
				v.spriteMaterial = CreateMaterial(name, "UnlitGeneric", params)
			end
		end
	end
	   
	local DEFAULT_BONE_MOD = {
		scale = VEC_ONE,
		pos = VEC_ZERO,
		angle = ANG_ZERO
	}
	local hasGarryFixedBoneScalingYet = false
 
	function SWEP:UpdateBonePositions(vm)
		if self.ViewModelBoneMods then
			local boneCount = vm:GetBoneCount()
			if not boneCount then return end
					   
			-- // !! WORKAROUND !! --//
			-- // We need to check all model names :/
			local loopthrough = self.ViewModelBoneMods
			if not hasGarryFixedBoneScalingYet then
				local allbones = {}
				for i = 0, boneCount do
					local bonename = vm:GetBoneName(i)
					if self.ViewModelBoneMods[bonename] then
						allbones[bonename] = self.ViewModelBoneMods[bonename]
					else
						allbones[bonename] = DEFAULT_BONE_MOD
					end
				end
				loopthrough = allbones
			end
			-- //!! ----------- !! --
					   
			for k, v in pairs(loopthrough) do
				local bone = vm:LookupBone(k)
				if not bone then continue end
							   
				-- // !! WORKAROUND !! --//
				local s = Vector(v.scale.x, v.scale.y, v.scale.z)
				local p = Vector(v.pos.x, v.pos.y, v.pos.z)
				local ms = Vector(1, 1, 1)
				if not hasGarryFixedBoneScalingYet then
					local cur = vm:GetBoneParent(bone)
					while cur >= 0 do
						local parentBone = loopthrough[vm:GetBoneName(cur)]
						if parentBone then
							ms = ms * parentBone.scale
						end
						cur = vm:GetBoneParent(cur)
					end
				end
							   
				s = s * ms
				-- //!! ----------- !! --
							   
				if vm:GetManipulateBoneScale(bone) ~= s then
					vm:ManipulateBoneScale(bone, s)
				end
				if vm:GetManipulateBoneAngles(bone) ~= v.angle then
					vm:ManipulateBoneAngles(bone, v.angle)
				end
				if vm:GetManipulateBonePosition(bone) ~= p then
					vm:ManipulateBonePosition(bone, p)
				end
			end
		else
			self:ResetBonePositions(vm)
		end
	end
		 
	function SWEP:ResetBonePositions(vm)
		local boneCount = vm:GetBoneCount()
		if not boneCount then return end
		for i = 0, boneCount do
			vm:ManipulateBoneScale(i, VEC_ONE)
			vm:ManipulateBoneAngles(i, ANG_ZERO)
			vm:ManipulateBonePosition(i, VEC_ZERO)
		end
	end
 
	/**************************
			Global utility code
	**************************/
 
	-- // Fully copies the table, meaning all tables inside this table are copied too and so on (normal table.Copy copies only their reference).
	-- // Does not copy entities of course, only copies their reference.
	-- // WARNING: do not use on tables that contain themselves somewhere down the line or you'll get an infinite loop
	function table.FullCopy(tab)
		if not tab then return nil end
			   
		local res = {}
		for k, v in pairs(tab) do
			local tv = type(v)
			if tv == "table" then
				res[k] = table.FullCopy(v) --// recursion ho!
			elseif tv == "Vector" then
				res[k] = Vector(v.x, v.y, v.z)
			elseif tv == "Angle" then
				res[k] = Angle(v.p, v.y, v.r)
			else
				res[k] = v
			end
		end
			   
		return res
	end
end
