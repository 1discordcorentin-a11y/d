-- oink.industries
-- lua source: addons/m9k/lua/weapons/bobs_gun_base/shared.lua
-- //Variables that are used on both client and server
SWEP.Category                           = ""
SWEP.Gun                                        = ""
SWEP.Author                             = "Generic Default, Worshipper, Clavus, and Bob"
SWEP.Contact                            = ""
SWEP.Purpose                            = ""
SWEP.Instructions                               = ""
SWEP.MuzzleAttachment                   = "1"           -- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.DrawCrosshair                      = true          -- Hell no, crosshairs r 4 nubz!
SWEP.ViewModelFOV                       = 65            -- How big the gun will look
SWEP.ViewModelFlip                      = true          -- True for CSS models, False for HL2 models
 
SWEP.Spawnable                          = false
SWEP.AdminSpawnable                     = false
SWEP.IsM9K = true
 
SWEP.Primary.Sound                      = Sound("")                             -- Sound of the gun
SWEP.Primary.Round                      = ("")                                  -- What kind of bullet?
SWEP.Primary.Cone                       = 0.2                                   -- Accuracy of NPCs
SWEP.Primary.Recoil             = 10
SWEP.Primary.Damage             = 10
SWEP.Primary.Spread             = .01                                   --define from-the-hip accuracy (1 is terrible, .0001 is exact)
SWEP.Primary.NumShots   = 1
SWEP.Primary.RPM                                = 0                                     -- This is in Rounds Per Minute
SWEP.Primary.ClipSize                   = 0                                     -- Size of a clip
SWEP.Primary.DefaultClip                        = 0                                     -- Default number of bullets in a clip
SWEP.Primary.KickUp                     = 0                                     -- Maximum up recoil (rise)
SWEP.Primary.KickDown                   = 0                                     -- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal                     = 0                                     -- Maximum side recoil (koolaid)
SWEP.Primary.Automatic                  = true                                  -- Automatic/Semi Auto
SWEP.Primary.Ammo                       = "none"                                        -- What kind of ammo
 
-- SWEP.Secondary.ClipSize                 = 0                                     -- Size of a clip
-- SWEP.Secondary.DefaultClip                      = 0                                     -- Default number of bullets in a clip
-- SWEP.Secondary.Automatic                        = false                                 -- Automatic/Semi Auto
SWEP.Secondary.Ammo                     = ""
--//HAHA! GOTCHA, YA BASTARD!

-- SWEP.Secondary.IronFOV                  = 0                                     -- How much you 'zoom' in. Less is more!
 
SWEP.Penetration                = true
SWEP.Ricochet                   = true
SWEP.MaxRicochet                        = 1
SWEP.RicochetCoin               = 1
SWEP.BoltAction                 = false
SWEP.Scoped                             = false
SWEP.ShellTime                  = .35
SWEP.Tracer                             = 0    
SWEP.CanBeSilenced              = false
SWEP.Silenced                   = false
SWEP.NextSilence                = 0
SWEP.SelectiveFire              = false
SWEP.NextFireSelect             = 0
SWEP.OrigCrossHair = true
SWEP.IronsightTime = 0.2
SWEP.IronsightTimeOut = 0.2
local bob_convar = CreateClientConVar("cg_weapon_bob", 0.75, true)
local sway_convar = CreateClientConVar("cg_weapon_sway", 0.75, true)
SWEP.BobScale = bob_convar:GetFloat()
SWEP.SwayScale = sway_convar:GetFloat()

local IRONSIGHT_TIME = 0.2
local SPRINT_TIME = 0.15
 
local PainMulti = 1

DEFINE_BASECLASS("weapon_base")

-- // Viewmodel activities that count as a sprint loop, in order of preference
local SPRINT_ACTIVITIES = {ACT_VM_SPRINT_IDLE, ACT_VM_SPRINT}

-- // The player models have no reload gesture for these hold types, so borrow the rifle one
local DEFAULT_RELOAD_GESTURES = {
	rpg = ACT_HL2MP_GESTURE_RELOAD_AR2,
	crossbow = ACT_HL2MP_GESTURE_RELOAD_AR2,
	physgun = ACT_HL2MP_GESTURE_RELOAD_AR2,
}

-- // Lua reload animation (SWEP.DoProceduralReload): weapon dips out of view, holds, then comes back
local PROCEDURAL_RELOAD_POS = Vector(1, -2, -6) -- // right, forward, up
local PROCEDURAL_RELOAD_ANG = Vector(-10, 15, 10) -- // around right, up, forward
local PROCEDURAL_RELOAD_BLEND = 0.2 -- // fraction of the reload spent lowering, and again raising

/*

nw.Register "IronSights"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()
*/

nw.Register "reloading"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()

if Cloud.TestMode then
	local tick_interval = engine.TickInterval()
	local function CalculateDPS(tick_delay, damage)
		local shots_per_second = math.Clamp((1/tick_interval)/tick_delay, 1, 5000)
		return damage * shots_per_second
	end
	concommand.Add("_dps", function(ply, cmd, args)
		if ply:IsSeniorAdmin() || Cloud.QAMode then
			local wep = ply:GetActiveWeapon()
			if args[1] then
				wep = weapons.GetStored(args[1])
			end
			if wep then
				if !wep.Primary.TickDelay then
					local num = math.Round(1/(wep.Primary.RPM/60), 2)
					wep.Primary.TickDelay = math.Round(num/tick_interval)
					wep.Primary.TickDelayScaled = true
				end
				local bullets_per_second = (1/tick_interval)/wep.Primary.TickDelay
				local dps = CalculateDPS(wep.Primary.TickDelay, wep.Primary.Damage)
				local spread = 1 - wep.Primary.Spread
				ply:ChatPrint("Rating: " .. (dps * spread))
				ply:ChatPrint("DPS ("..wep.ClassName.."): " .. dps)
				ply:ChatPrint("Damage/Spread: " .. wep.Primary.Damage .. "/" .. wep.Primary.Spread)
				ply:ChatPrint("DPM: " .. (wep.Primary.ClipSize / bullets_per_second) .. " seconds | " .. wep.Primary.ClipSize * wep.Primary.Damage .. ' DMG')
			end
		end
	end)

	concommand.Add("_spread", function(ply, cmd, args)
		if ply:IsSeniorAdmin() || Cloud.QAMode then
			local wep = ply:GetActiveWeapon()
			if args[1] then
				wep = weapons.GetStored(args[1])
			end
			if wep then
				if !wep.Primary.TickDelay then
					local num = math.Round(1/(wep.Primary.RPM/60), 2)
					wep.Primary.TickDelay = math.Round(num/tick_interval)
					wep.Primary.TickDelayScaled = true
				end
				local bullets_per_second = (1/tick_interval)/wep.Primary.TickDelay
				local dps = CalculateDPS(wep.Primary.TickDelay, wep.Primary.Damage)
				local spread = 1 - wep.Primary.Spread

				ply:ChatPrint("DPS + S: " .. (spread * dps))
			end
		end
	end)

	local function GetColor(dps)
		if dps > 350 then
			return Color(255, 0, 0)
		elseif dps > 300 then
			return Color(255, 166, 0)
		elseif dps > 230 then
			return Color(255, 255, 255)
		else
			return Color(0, 255, 0)
		end
	end

	concommand.Add("_weps_check", function(ply, cmd, args)
		if ply:IsSeniorAdmin() || Cloud.QAMode then
			local guns = {}
			for k, wep in pairs(weapons.GetList()) do
				if string.StartWith(wep.Base, "bob") && !string.EndsWith(wep.ClassName, "alt") && wep.Primary.Spread then
					if !wep.Primary.TickDelay then
						if !wep.Primary.RPM then
							continue
						end
						local num = math.Round(1/(wep.Primary.RPM/60), 2)
						wep.Primary.TickDelay = math.Round(num/tick_interval)
						wep.Primary.TickDelayScaled = true
					end
					if !wep.Primary.Damage then continue end
					local dps = CalculateDPS(wep.Primary.TickDelay, wep.Primary.Damage)
					wep.DPS = dps
					local dps = CalculateDPS(wep.Primary.TickDelay, wep.Primary.Damage)
					local spread = 1 - wep.Primary.Spread
					wep.Rating = dps * spread 
					table.insert(guns, wep)
				end
			end
			local mode = args[2] || 'Rating'
			for k, wep in SortedPairsByMemberValue(guns, mode) do
				local x = args[1] && tonumber(args[2]) || 0
				if x && wep[mode] >= x then
					if mode == 'Rating' then
						MsgC(Color(70, 0, 200), wep.ClassName .. ": ", GetColor(wep.Rating), wep.Rating.. " | ", color_white, wep.Primary.TickDelay .. " | " .. wep.Primary.Spread .. "\n")						
					else
						MsgC(Color(70, 0, 200), wep.ClassName .. ": ", GetColor(wep.DPS), wep.DPS.. " | ", color_white, wep.Primary.TickDelay .. " | " .. wep.Primary.Spread .. "\n")						
					end
				end
			end
		end
	end)
end
 
if GetConVar("M9KDamageMultiplier") == nil then
		PainMulti = 1
		print("M9KDamageMultiplier is missing! You may have hit the lua limit! Reverting multiplier to 1.")
else
		PainMulti = GetConVar("M9KDamageMultiplier"):GetFloat()
		if PainMulti < 0 then
				PainMulti = PainMulti * -1
				print("Your damage multiplier was in the negatives. It has been reverted to a positive number. Your damage multiplier is now "..PainMulti)
		end
end
 
function NewM9KDamageMultiplier(cvar, previous, new)
		print("multiplier has been changed ")
		if GetConVar("M9KDamageMultiplier") == nil then
				PainMulti = 1
				print("M9KDamageMultiplier is missing! You may have hit the lua limit! Reverting multiplier to 1, you will notice no changes.")
		else
				PainMulti = GetConVar("M9KDamageMultiplier"):GetFloat()
				if PainMulti < 0 then
						PainMulti = PainMulti * -1
						print("Your damage multiplier was in the negatives. It has been reverted to a positive number. Your damage multiplier is now "..PainMulti)
				end
		end
end
cvars.AddChangeCallback("M9KDamageMultiplier", NewM9KDamageMultiplier)
 
function NewDefClips(cvar, previous, new)
		print("Default clip multiplier has changed. A server restart will be required for these changes to take effect.")
end
cvars.AddChangeCallback("M9KDefaultClip", NewDefClips)
 
if GetConVar("M9KDefaultClip") == nil then
		print("M9KDefaultClip is missing! You may have hit the lua limit!")
else
		if GetConVar("M9KDefaultClip"):GetInt() >= 0 then
				print("M9K Weapons will now spawn with "..GetConVar("M9KDefaultClip"):GetFloat().." clips.")
		else
				print("Default clips will be not be modified")
		end
end
 
SWEP.VElements = {}
SWEP.WElements = {}

local tick_interval = engine.TickInterval()
function SWEP:Initialize()
	if self.OnInit then self:OnInit() end

	self.Reloadaftershoot = 0                               -- Can't reload when firing
	self:SetHoldType(self.HoldType)
	self.OrigCrossHair = self.DrawCrosshair
	if !self.Primary.TickDelay then
		local num = math.Round(1/(self.Primary.RPM/60), 2)
		self.Primary.TickDelay = math.Round(num/tick_interval)
		self.Primary.TickDelayScaled = true
	elseif !self.Primary.TickDelayScaled then
		self.Primary.TickDelay = math.Round(self.Primary.TickDelay * 0.0625 / tick_interval)
		self.Primary.TickDelayScaled = true
	end
	
	if CLIENT then
		-- // Create a new table for every weapon instance
		self.VElements = table.FullCopy( self.VElements )
		self.WElements = table.FullCopy( self.WElements )
		self.ViewModelBoneMods = table.FullCopy( self.ViewModelBoneMods )

		self:CreateModels(self.VElements) -- create viewmodels
		self:CreateModels(self.WElements) -- create worldmodels
		
		-- // init view model bone build function
		if IsValid(self.Owner) and self.Owner:IsPlayer() then
			if self.Owner:Alive() then
				local vm = self.Owner:GetViewModel()
				if IsValid(vm) then
					self:ResetBonePositions(vm)
					-- // Init viewmodel visibility
					if (self.ShowViewModel == nil or self.ShowViewModel) then
							vm:SetColor(Color(255,255,255,255))
					else
							-- // however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
							vm:SetMaterial("Debug/hsv")                    
					end
				end
			end
		end
	end
	
	if CLIENT && !self.HasNoIcon then
		local oldpath = "vgui/hud/name" -- the path goes here
		local newpath = string.gsub(oldpath, "name", self.Gun)
		if self.Offset then return end
		self.WepSelectIcon = surface.GetTextureID(newpath)
	end
end
 
function SWEP:Equip()
	self:SetHoldType(self.HoldType)
end

function SWEP:DoDeployDelay()
	self.FinishDeploy = CurTime() + (self.DeployDelay || 0.5)
	self.Weapon:SetNextPrimaryFire(self.FinishDeploy)
	
	if self.Silenced then
		self.Weapon:SendWeaponAnim( ACT_VM_DRAW_SILENCED )
	else
		if self.DeploySlowAnim then
			local EnumToSeq = self.Weapon:SelectWeightedSequence( ACT_VM_DRAW)
			self.Weapon:SetActivity(ACT_VM_DRAW)
			self.Weapon:SetSequence(EnumToSeq)
			local duration = self.Owner:GetViewModel():SequenceDuration(1)
			self.Owner:GetViewModel():SendViewModelMatchingSequence(EnumToSeq)
			if duration < (self.DeployDelay || 0.5) then
				self.Owner:GetViewModel():SetPlaybackRate(duration/(self.DeployDelay || 0.5))
			else
				self.Owner:GetViewModel():SetPlaybackRate((self.DeployDelay || 0.5)/duration)
			end
		else
			self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
		end
	end
end
 
function SWEP:Deploy()
	self.ProceduralReloadStart = nil -- // don't resume a Lua reload animation from before it was put away
	if self:GetIronsights() then
		self:SetIronsights(false)
	end
	self:SetHoldType(self.HoldType)
	self:DoDeployDelay()

	if !self.Primary.TickDelay then
		local num = math.Round(1/(self.Primary.RPM/60), 2)
		self.Primary.TickDelay = math.Round(num/tick_interval)
		self.Primary.TickDelayScaled = true
	elseif !self.Primary.TickDelayScaled then
		self.Primary.TickDelay = math.Round(self.Primary.TickDelay * 0.0625 / tick_interval)
		self.Primary.TickDelayScaled = true
	end

	if SERVER then
		-- if self.RunSpeed then
		-- 	local speed = (self.Owner:isCP() and self.RunSpeed + 20) or (self.Owner:isArrested() and 200) or self.RunSpeed
		-- 	DarkRP.SetPlayerSpeed(self.Owner, self.WalkSpeed, speed)
		-- end
		if self:GetReloading() then
			self:SetReloading(false)
		end
		if self.BodyGroups then
			local vm = self.Owner:GetViewModel()
			for id, group in pairs(self.BodyGroups) do
				vm:SetBodygroup(id, group)
			end
		end
	end
	
	if !self.Owner:IsNPC() and self.Owner != nil then
		if self.ResetSights and self.Owner:GetViewModel() != nil then
				self.ResetSights = CurTime() + self.Owner:GetViewModel():SequenceDuration()
		end
	end

	return true
end
 
function SWEP:Holster()
	if SERVER then
		if self.RunSpeed then
			DarkRP.PreviousSpeeds(self.Owner)
		end
		if IsValid(self.Owner) && self.Owner:GetNetVar("reloading") then
			self.Owner:SetNetVar("reloading", nil)
		end
	end
	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
				self:ResetBonePositions(vm)
		end
	end
	if self.LoopingSound then self.LoopingSound:Stop() end
	return true
end

hook.Add("onDarkRPWeaponDropped", "M9KWeaponDropped", function(ply, ent, wep)
	if wep.RunSpeed then
		DarkRP.PreviousSpeeds(ply)
	end
end)
 
function SWEP:OnRemove()
	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
				self:ResetBonePositions(vm)
		end
	end
	if self.VElements then
		for k, v in pairs(self.VElements) do
			if IsValid(v.modelEnt) then
				v.modelEnt:Remove()
			end
		end
	end
	if self.WElements then
		for k, v in pairs(self.WElements) do
			if IsValid(v.modelEnt) then
				v.modelEnt:Remove()
			end
		end
	end

	if self.LoopingSound then self.LoopingSound:Stop() end
end
 
function SWEP:GetCapabilities()
	return CAP_WEAPON_RANGE_ATTACK1, CAP_INNATE_RANGE_ATTACK1
end
 
function SWEP:Precache()
	util.PrecacheSound(self.Primary.Sound)
	util.PrecacheModel(self.ViewModel)
	util.PrecacheModel(self.WorldModel)
end

-- // Returns act if the current viewmodel has a sequence for it, otherwise fallback.
-- // Results are cached per viewmodel model, so this is cheap to call every shot.
function SWEP:GetViewModelActivity(act, fallback)
	local owner = self.Owner
	local vm = IsValid(owner) && owner:IsPlayer() && owner:GetViewModel()
	if !IsValid(vm) then return act end

	local model = vm:GetModel()
	local cache = self.VMActivityCache
	if !cache || cache.model != model then
		cache = {model = model}
		self.VMActivityCache = cache
	end

	local available = cache[act]
	if available == nil then
		available = vm:SelectWeightedSequence(act) != -1
		cache[act] = available
	end

	return available && act || fallback
end

-- // Third-person reload gesture: SWEP.ReloadGesture if set, otherwise a stand-in for hold
-- // types the player models have no reload gesture for
function SWEP:TranslateActivity(act)
	if act == ACT_MP_RELOAD_STAND || act == ACT_MP_RELOAD_CROUCH then
		local gesture = self.ReloadGesture || DEFAULT_RELOAD_GESTURES[self:GetHoldType()]
		if gesture && IsValid(self.Owner) && self.Owner:IsPlayer() then
			return gesture
		end
	end

	return BaseClass.TranslateActivity(self, act)
end

local CT
function SWEP:PrimaryAttack()
	if !IsValid(self) || !IsValid(self.Weapon) || !IsValid(self.Owner) then
		return
	end
	
	if self:CanPrimaryAttack() && self.Owner:IsPlayer() && !self:GetReloading() then
		if !self.Owner:KeyDown(IN_SPEED) and !self:GetReloading() then
			if self.Owner:IsWorldClicking() then return end
			self:ShootBulletInformation()
			self.Weapon:TakePrimaryAmmo(1)
		
			if self.Silenced then
				self.Weapon:SendWeaponAnim( self:GetViewModelActivity(ACT_VM_PRIMARYATTACK_SILENCED, ACT_VM_PRIMARYATTACK) )
				self.Weapon:EmitSound(self.Primary.SilencedSound)
			else
				self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
				if self.AmmoPitch then
					local ammo_left = self.Primary.ClipSize - self.Weapon:Clip1() 
					local pitch = 50 / self.Primary.ClipSize
					self.Weapon:EmitSound(self.Primary.Sound, self.SoundLevel || 75, 90 + (pitch * ammo_left))
				else
					self.Weapon:EmitSound(self.Primary.Sound, self.SoundLevel || 75)
				end
			end    
	
			local fx = EffectData()
			fx:SetEntity(self.Weapon)
			fx:SetOrigin(self.Owner:GetShootPos())
			fx:SetNormal(self.Owner:GetAimVector())
			fx:SetAttachment(self.MuzzleAttachment)
			self.Owner:SetAnimation( PLAYER_ATTACK1 )
			self.Owner:MuzzleFlash()

			if !self.Primary.TickDelay then
				local num = math.Round(1/(self.Primary.RPM/60), 2)
				self.Primary.TickDelay = math.Round(num/tick_interval)
				self.Primary.TickDelayScaled = true
			elseif !self.Primary.TickDelayScaled then
				self.Primary.TickDelay = math.Round(self.Primary.TickDelay * 0.0625 / tick_interval)
				self.Primary.TickDelayScaled = true
			end

			self.Weapon:SetNextPrimaryFire(CurTime() + (self.Primary.TickDelay * tick_interval))
			self:CheckWeaponsAndAmmo()
			if self.Weapon:Clip1() > 0 then
				if self.RechamberSeqID then 
					timer.Simple(.25, function()
						if !IsValid(self.Owner) then return end
						self.Owner:GetViewModel():SendViewModelMatchingSequence(self.RechamberSeqID)
					end)
				elseif self.BoltAction then 
					self:BoltBack()
				end
			end
		end
		if (self.Weapon:Clip1() < 1) && self.Weapon:Clip2() > 0 then
			timer.Simple(.25, function()
				if !self.Weapon || !self.Owner || !IsValid(self.Owner) || self.Weapon:GetClass() != self.Owner:GetActiveWeapon():GetClass() then return end
				self:Reload()
			end)
		end
	end
end
 
function SWEP:CheckWeaponsAndAmmo()

end
 
 
/*---------------------------------------------------------
   Name: SWEP:ShootBulletInformation()
   Desc: This func add the damage, the recoil, the number of shots and the cone on the bullet.
-----------------------------------------------------*/
function SWEP:ShootBulletInformation()
		local CurrentDamage
		local CurrentRecoil
		local CurrentCone
		local basedamage
	   
		if (self:GetIronsights() == true) and self.Owner:KeyDown(IN_ATTACK2) then
			CurrentCone = self.Primary.IronAccuracy
		else
			CurrentCone = self.Primary.Spread
		end
		local damagedice = math.Rand(.85,1.3)
	   
		basedamage = PainMulti * self.Primary.Damage
		CurrentDamage = basedamage * damagedice
		CurrentRecoil = self.Primary.Recoil
	   
		-- //Player is aiming
		if (self:GetIronsights() == true) and self.Owner:KeyDown(IN_ATTACK2) then
				self:ShootBullet(CurrentDamage, CurrentRecoil / 6, self.Primary.NumShots, CurrentCone)
		-- //Player is not aiming
		else
			if IsValid(self) then
				if IsValid(self.Weapon) then
					if IsValid(self.Owner) then
						self:ShootBullet(CurrentDamage, CurrentRecoil, self.Primary.NumShots, CurrentCone)
					end
				end
			end	
		end
	   
end
 
/*---------------------------------------------------------
   Name: SWEP:ShootBullet()
   Desc: A convenience func to shoot bullets.
-----------------------------------------------------*/
local TracerName = "Tracer"
 
function SWEP:ShootBullet(damage, recoil, num_bullets, aimcone)
		damage = damage * 1.2
 
		num_bullets             = num_bullets or 1
		aimcone                         = aimcone or 0
 
		self:ShootEffects()
 
		if self.Tracer == 1 then
			TracerName = "Ar2Tracer"
		elseif self.Tracer == 2 then
			TracerName = "AirboatGunHeavyTracer"
		else
			TracerName = "Tracer"
		end

		if self.BulletTracer then
			TracerName = self.BulletTracer
		end

		local bullet = {}
		bullet.Num              = num_bullets
		bullet.Src              = self.Owner:GetShootPos()                      -- Source
		bullet.Dir              = self.Owner:GetAimVector()                     -- Dir of bullet
		bullet.Spread   = Vector(aimcone, aimcone, 0)                   -- Aim Cone
		bullet.Tracer   = 3                                                     -- Show a tracer on every x bullets
		bullet.TracerName = TracerName
		bullet.Force    = damage * 0.1
		bullet.Damage   = damage
		bullet.Callback = function(attacker, trace, dmginfo)
		end

		if IsValid(self) && IsValid(self.Weapon) && IsValid(self.Owner) then
			self.Owner:FireBullets(bullet)
		end
 
		-- // Shared random so client and server roll the same kick for this shot
		local kickDown, kickUp, kickSide = self.Primary.KickDown, self.Primary.KickUp, self.Primary.KickHorizontal
		local anglo1 = Angle(util.SharedRandom("m9k_punch_p", -kickDown, -kickUp), util.SharedRandom("m9k_punch_y", -kickSide, kickSide), 0)
		self.Owner:ViewPunch(anglo1)

		-- // Prediction can re-run this shot several times on the client; only kick the camera once
		if CLIENT and !self.Owner:IsNPC() and IsFirstTimePredicted() then
			local anglo = Angle(util.SharedRandom("m9k_kick_p", -kickDown, -kickUp), util.SharedRandom("m9k_kick_y", -kickSide, kickSide), 0)

			local eyes = self.Owner:EyeAngles()
			eyes.pitch = eyes.pitch + (anglo.pitch/3)
			eyes.yaw = eyes.yaw + (anglo.yaw/3)
			self.Owner:SetEyeAngles(eyes)
		end
end
 
/*---------------------------------------------------------
   Name: SWEP:RicochetCallback()
-----------------------------------------------------*/
 
function SWEP:RicochetCallback(bouncenum, attacker, tr, dmginfo)
end
 
 
/*---------------------------------------------------------
   Name: SWEP:BulletPenetrate()
-----------------------------------------------------*/
function SWEP:BulletPenetrate(bouncenum, attacker, tr, paininfo)
end
 
function SWEP:SecondaryAttack()
	if !self.Owner.NextSecondaryFire or (self.Owner.NextSecondaryFire and self.Owner.NextSecondaryFire <= CurTime()) then
		if !self.Owner:IsSprinting() && !self:GetIronsights() && !self:GetReloading() && !self.Owner:KeyDown(IN_USE) && !self.BlockAimIn then
			self:AimIn()
		end
		if self.CanBeSilenced and self.NextSilence < CurTime() then
			if self.Owner:KeyDown(IN_USE) then
				self:Silencer()
			end
		end
	end
	return false
end

function SWEP:FinishReload()
	if self.Weapon == nil then return end

	self:SetReloading(false)

	if self.Owner:KeyDown(IN_SPEED) and self.Weapon:GetClass() == self.Gun then
		self:Running()
		return
	end

	if self.Owner:KeyDown(IN_ATTACK2) && self.Weapon:GetClass() == self.Gun && !self.BlockAimIn then
		self:AimIn()
	end
end

function SWEP:StartReload()
	-- // Use the silenced reload when the model has one; otherwise reload like an unsilenced weapon
	local silencedReload = self.Silenced && self:GetViewModelActivity(ACT_VM_RELOAD_SILENCED, false)
	if silencedReload then
		self.Weapon:DefaultReload(silencedReload)
	elseif self.StartReloadAnim then
		self.Weapon:DefaultReload(ACT_SHOTGUN_RELOAD_START)	
	elseif self.FuckedReload then
		self.Weapon:DefaultReload(self.FuckedReload)
	elseif self.Weapon:Clip1() == 0 && !self.NoEmptyReload then -- // SWEP.NoEmptyReload keeps the normal reload on an empty mag
		self.Weapon:DefaultReload(self:GetViewModelActivity(ACT_VM_RELOAD_EMPTY, ACT_VM_RELOAD))
	else
		self.Weapon:DefaultReload(ACT_VM_RELOAD)
	end

	-- // Lua-animated reload for models with no reload sequence. The engine adds the ammo once the
	-- // next-attack time passes, so pushing that out makes the reload last the full time.
	local proceduralTime = self.DoProceduralReload && self.ProceduralReloadTime
	if proceduralTime then
		local finish = CurTime() + proceduralTime
		self.Weapon:SetNextPrimaryFire(finish)
		self.Weapon:SetNextSecondaryFire(finish)
		if IsFirstTimePredicted() then
			self.ProceduralReloadStart = CurTime()
		end
	end

	if self:GetIronsights() then
		self:AimOut()
	end
	self:SetReloading(true)
	if CLIENT then
		LocalPlayer():DrawViewModel(true)
	end

	if self.Weapon != nil then
		local waitdammit = proceduralTime || self.Owner:GetViewModel():SequenceDuration()
		if self.FuckedReloadTime then
			waitdammit = self.FuckedReloadTime
		end
		if self.ReloadMultiply then 
			self.Owner:GetViewModel():SetPlaybackRate(1-self.ReloadMultiply)
			waitdammit = (waitdammit + (waitdammit * self.ReloadMultiply)) + .25
		end
		timer.Simple(waitdammit + .1, function()
			if IsValid(self) then
				// KILL IDLE ANIMATION
				if self.FuckedReload then
					self.Owner:GetViewModel():SendViewModelMatchingSequence(0)
				end
				self:FinishReload()
			end
		end)
	end
end

function SWEP:IsValidSelf()
	if !IsValid(self) then return false end 
	if !IsValid(self.Owner) then return false end
	if !self.Owner:Alive() then return false end
	return true
end

function SWEP:CanReload()
	if self:GetReloading() then return false end
	return (self.Weapon:Clip1() < self.Primary.ClipSize) && self.Owner:GetAmmoCount(self.Primary.Ammo) > 0
end

function SWEP:Reload()
	if !self:IsValidSelf() then return end

	if self.SelectiveFire and self.NextFireSelect < CurTime() and not (self:GetReloading()) then
		if self.Owner:KeyDown(IN_USE) then
			self:SelectFireMode()
		end
	end

	if !self:CanReload() then return end
	if self.Owner:KeyDown(IN_USE) then return end

	if !self.Owner:IsNPC() then
		if self.Owner:GetViewModel() == nil then 
			self.ResetSights = CurTime() + 3 
		else
			self.ResetSights = CurTime() + self.Owner:GetViewModel():SequenceDuration()
		end
	end

	if CLIENT && self.ReloadSound && self.EventTable && self.EventTable[ACT_VM_RELOAD] then
		for _, tbl in pairs(self.EventTable[ACT_VM_RELOAD]) do
			if tbl.type == "sound" then
				timer.Simple(tbl.time, function()
					if !IsValid(self) || !self.Weapon || !self.Owner || !IsValid(self.Owner) || !self.Owner:Alive() || self.Weapon:GetClass() != self.Owner:GetActiveWeapon():GetClass() then return end

					self.Weapon:EmitSound(tbl.value)
				end)
			end
		end
	end


	self:StartReload()
end
 
function SWEP:Silencer()
		if self.NextSilence > CurTime() then return end
	   
		if self:GetIronsights() then
			self:AimOut()
		end

		if CLIENT then
			if self.SilencerModel && self.VElements then
				for k, v in pairs(self.VElements) do
					if IsValid(v.modelEnt) then
						v.modelEnt:Remove()
					end
				end
			end
		end
	   
		if self.Silenced then
			self:SendWeaponAnim(ACT_VM_DETACH_SILENCER)
			self.Silenced = false
			if self.SilencerModel then
				self.VElements["silencer"] = nil
			end
		elseif not self.Silenced then
			self:SendWeaponAnim(ACT_VM_ATTACH_SILENCER)
			self.Silenced = true
			if CLIENT then
				if self.SilencerModel then
					self.VElements["silencer"] = self.SilencerModel
				end
			end
		end

		if CLIENT then
			if self.SilencerModel then
				self.vRenderOrder = nil
				self:CreateModels(self.VElements)
			end
		end
	   
		siltimer = CurTime() + (self.Owner:GetViewModel():SequenceDuration()) + 0.1
		if self.Weapon:GetNextPrimaryFire() <= siltimer then
			self.Weapon:SetNextPrimaryFire(siltimer)
		end
		self.NextSilence = siltimer
	   
		timer.Simple( ((self.Owner:GetViewModel():SequenceDuration()) + 0.1), function()
			if self.Weapon != nil then
				self:SetReloading(false)
				if self.Owner:KeyDown(IN_ATTACK2) and self.Weapon:GetClass() == self.Gun then
					self:AimIn()
				elseif self.Owner:KeyDown(IN_SPEED) and self.Weapon:GetClass() == self.Gun then
					if self.Weapon:GetNextPrimaryFire() <= (CurTime()+0.3) then
						self.Weapon:SetNextPrimaryFire(CurTime()+0.3)                   -- Make it so you can't shoot for another quarter second
					end
				end
			end
		end)
end
 
function SWEP:SelectFireMode()
	if self.Primary.Automatic then
			self.Primary.Automatic = false
			self.NextFireSelect = CurTime() + .5
			if CLIENT then
					self.Owner:PrintMessage(HUD_PRINTTALK, "Semi-automatic selected.")
			end
			self.Weapon:EmitSound("Weapon_AR2.Empty")
	else
			self.Primary.Automatic = true
			self.NextFireSelect = CurTime() + .5
			if CLIENT then
					self.Owner:PrintMessage(HUD_PRINTTALK, "Automatic selected.")
			end
			self.Weapon:EmitSound("Weapon_AR2.Empty")
	end
end
 
 
/*---------------------------------------------------------
IronSight
-----------------------------------------------------*/
function SWEP:IronSight()
	if self.Owner:KeyReleased(IN_ATTACK2) && self:GetIronsights() then
		self:AimOut()
	end

	if CLIENT then
		if self.Owner:KeyDown(IN_ATTACK2) and !self.Owner:KeyDown(IN_USE) and !self.Owner:KeyDown(IN_SPEED) then
			self.SwayScale  = 0.05
			self.BobScale   = 0.05
		elseif !self:GetIronsights() && self.BobScale < 1 && !self.AnimationInProgress then
			self.SwayScale  = sway_convar:GetFloat()
			self.BobScale   = bob_convar:GetFloat()
		end
	end
end
 
/*---------------------------------------------------------
Think
-----------------------------------------------------*/

-- // Finds the viewmodel's sprint loop sequence, or -1 if it has none. Order: an explicit
-- // SWEP.SprintSeqID, the loop named in a TFA-style SWEP.SprintAnimation table, then any
-- // sequence tagged with a sprint activity. Cached per viewmodel model.
function SWEP:GetSprintSequence(vm)
	local model = vm:GetModel()
	if self.SprintSeqModel == model then
		return self.SprintSeq
	end

	local seq = self.SprintSeqID || -1
	if seq == -1 then
		local loop = istable(self.SprintAnimation) && self.SprintAnimation.loop
		local value = loop && loop.value
		if isstring(value) then
			seq = vm:LookupSequence(value)
		elseif isnumber(value) then
			seq = vm:SelectWeightedSequence(value)
		end

		for _, act in ipairs(SPRINT_ACTIVITIES) do
			if seq != -1 then break end
			seq = vm:SelectWeightedSequence(act)
		end
	end

	self.SprintSeqModel, self.SprintSeq = model, seq
	return seq
end

function SWEP:Running()
	if self.SprintAnimation && (!self.NextSprint || self.NextSprint < CurTime()) then
		local vm = self.Owner:GetViewModel()
		local seq = IsValid(vm) && self:GetSprintSequence(vm) || -1
		if seq != -1 then
			vm:SendViewModelMatchingSequence(seq)
			self.NextSprint = self.NoRepeat && CurTime() + 300 || CurTime() + vm:SequenceDuration(seq)
		end
	end
	if self.Weapon:GetNextPrimaryFire() <= (CurTime() + .03) then
		self.Weapon:SetNextPrimaryFire(CurTime()+0.1)                   -- Make it so you can't shoot for another quarter second
	end
end

function SWEP:CheckRunning()
	if self.Owner:IsSprinting() then
		if self:GetIronsights() then
			self:AimOut()
		end
	end
	if SERVER && self.Owner:IsSprinting() and not (self:GetReloading()) then            -- If you are running
		self:Running()
	elseif self.SprintAnimation then
		self.NextSprint = CurTime()
	end
	if CLIENT && self.AnimationHack then
		self:SendWeaponAnim(ACT_VM_IDLE)
	end
	if self.Owner:KeyReleased(IN_SPEED) then       -- If you release run then
		local vm = self.Owner:GetViewModel()
		if self.SprintAnimation then
			vm:SendViewModelMatchingSequence(0)
		end
		if IsValid(self) && self.Owner:KeyDown(IN_ATTACK2) && !self.BlockAimIn && !self:GetIronsights() then
			self:SecondaryAttack()
		end
	end  
end

function SWEP:Think()
	if not IsValid(self) then return end
	if not IsValid(self.Owner) then return end
	if SERVER then
		self:SetNWBool("cg_automatic", self.Primary.Automatic)
	elseif self.Primary.Automatic != self:GetNWBool("cg_automatic", self.Primary.Automatic) then
		self.Primary.Automatic = self:GetNWBool("cg_automatic", self.Primary.Automatic)
	end
	self:IronSight()
	if !self.SprintFire then
		self:CheckRunning()
	end
	if self.Shotgun then
		self:Shotgun()
	end
	if self.OnThink then
		self:OnThink()
	end
end

function SWEP:AimIn()
	self:SetIronsights(true)
	self.DrawCrosshair = false
end

function SWEP:AimOut()
	self.DrawCrosshair = self.OrigCrossHair
	self:SetIronsights(false)
end

/*---------------------------------------------------------
SetIronsights
-----------------------------------------------------*/
function SWEP:SetIronsights(bool)
	self.IronSights = bool
end
 
function SWEP:GetIronsights()
	return self.IronSights
end

function SWEP:SetReloading(bool)
	if SERVER && IsValid(self.Owner) then
		self.Owner:SetNetVar("reloading", bool)
	end
end

function SWEP:GetReloading()
	if IsValid(self.Owner) then
		return self.Owner:GetNetVar("reloading")
	end
	return false
end

function SWEP:GetMul(cur, start_time, duration, reverse)
	local Mul = 1
	if (start_time > cur - duration) then
		local elapsed = cur - start_time
		if reverse then 
			Mul = Lerp(elapsed / duration, 1, 0)
		else
			Mul = Lerp(elapsed / duration, 0, 1)
		end
	end
	return Mul
end
 
-- // Weight (0-1) of the Lua reload animation: eases out of view, holds, then eases back
function SWEP:GetProceduralReloadMul()
	local start = self.ProceduralReloadStart
	if !start then return 0 end

	local t = (CurTime() - start) / self.ProceduralReloadTime
	if t >= 1 then
		self.ProceduralReloadStart = nil
		return 0
	end

	local w = math.Clamp(math.min(t, 1 - t) / PROCEDURAL_RELOAD_BLEND, 0, 1)
	return w * w * (3 - 2 * w) -- // smoothstep
end

function SWEP:ApplyProceduralReload(pos, ang, mul)
	local offset = self.ProceduralReloadPos || PROCEDURAL_RELOAD_POS
	local rotate = self.ProceduralReloadAng || PROCEDURAL_RELOAD_ANG

	ang = ang * 1
	ang:RotateAroundAxis(ang:Right(), rotate.x * mul)
	ang:RotateAroundAxis(ang:Up(), rotate.y * mul)
	ang:RotateAroundAxis(ang:Forward(), rotate.z * mul)

	pos = pos + (ang:Right() * offset.x + ang:Forward() * offset.y + ang:Up() * offset.z) * mul
	return pos, ang
end

function SWEP:GetViewModelPosition(pos, ang)
		local reloadMul = self:GetProceduralReloadMul()
		if reloadMul > 0 then
			pos, ang = self:ApplyProceduralReload(pos, ang, reloadMul)
		end

		if (!self.IronSightsPos && !self.SightsPos) then return pos, ang end
		local bIron = self:GetIronsights()
		local sprinting = self.Owner:IsSprinting()
		local cur_time = SysTime()
 
		if (bIron != self.bLastIron) then
			self.bLastIron = bIron
			self.fIronTime = cur_time
		end

		if sprinting != self.LastSprintStatus then
			self.LastSprintStatus = sprinting
			self.LastSprintTime = cur_time
		end

		local fIronTime = self.fIronTime or 0
		local SprintStartTime = self.LastSprintTime or 0
		local ironsight_time = bIron && self.IronsightTime || self.IronsightTimeOut
		local in_progress_iron = (fIronTime + ironsight_time > cur_time)
		local in_progress_sprint = (SprintStartTime + SPRINT_TIME > cur_time)
		self.AnimationInProgress = in_progress_sprint || in_progress_iron
 
		if (!sprinting && !bIron && !in_progress_iron && !in_progress_sprint) then
			return pos, ang
		end
 
		local Mul
		local target_pos, target_ang 
		if (self.Owner:IsSprinting() || in_progress_sprint) && !bIron then
			target_pos, target_ang = self.RunSightsPos, self.RunSightsAng
			Mul = self:GetMul(cur_time, SprintStartTime, SPRINT_TIME, !sprinting)
		end
			
		if (bIron || in_progress_iron) && !self.Owner:IsSprinting() then
			target_pos, target_ang = self.IronSightsPos || self.SightsPos, self.IronSightsAng || self.SightsAng
			Mul = self:GetMul(cur_time, fIronTime, ironsight_time, !bIron)
		end

		if !target_pos then 
			return pos, ang 
		end

		local Offset = target_pos
 
		if (target_ang) then
			ang = ang * 1
			ang:RotateAroundAxis(ang:Right(), target_ang.x * Mul)
			ang:RotateAroundAxis(ang:Up(), target_ang.y * Mul)
			ang:RotateAroundAxis(ang:Forward(), target_ang.z * Mul)
		end
 
		local Right     = ang:Right()
		local Up                = ang:Up()
		local Forward   = ang:Forward()
 
		pos = pos + Offset.x * Right * Mul
		pos = pos + Offset.y * Forward * Mul
		pos = pos + Offset.z * Up * Mul
 
		return pos, ang
end

local function ResetDoor(door, fakedoor)
	door:SetNotSolid(false)
	door:SetNoDraw(false)
	fakedoor:Remove()
end

function SWEP:BreakDoor(trace)
	if trace.Entity:GetClass() == "prop_door_rotating" and (SERVER) then
		if trace.Entity:DoorGangOwned() then
			local gang = trace.Entity:DoorGetOwner():GetGang()
			if Gangs.Cache.HasItem(gang, "anti_ithaca") then
				return
			end
		end
		if hook.Run("DarkRP.CanBreakDoor", self.Owner, trace.Entity) == false then
			return
		end
		trace.Entity:Fire("open", "", 0.1)
		trace.Entity:Fire("unlock", "", 0.1)

		local pos = trace.Entity:GetPos()
		local ang = trace.Entity:GetAngles()
		local model = trace.Entity:GetModel()
		local skin = trace.Entity:GetSkin()

		trace.Entity:SetNotSolid(true)
		trace.Entity:SetNoDraw(true)

		local ent = ents.Create("prop_physics")
		ent:SetPos(pos)
		ent:SetAngles(ang)
		ent:SetModel(model)
		ent:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER) 
		
		if(skin) then
			ent:SetSkin(skin)
		end

		ent:Spawn()
		timer.Simple( 25 , function() ResetDoor(trace.Entity, ent) end)
	end
end
 
if CLIENT then
 
		SWEP.vRenderOrder = nil
		function SWEP:ViewModelDrawn()
			   
				if not IsValid(self) then return end 
				if not IsValid(self.Owner) then return end
				local vm = self.Owner:GetViewModel()
				if !IsValid(vm) then return end
			   
				if (!self.VElements) then return end
			   
				self:UpdateBonePositions(vm)
 
				if (!self.vRenderOrder) then
					   
						-- // we build a render order because sprites need to be drawn after models
						self.vRenderOrder = {}
 
						for k, v in pairs( self.VElements ) do
								if (v.type == "Model") then
										table.insert(self.vRenderOrder, 1, k)
								elseif (v.type == "Sprite" or v.type == "Quad") then
										table.insert(self.vRenderOrder, k)
								end
						end
					   
				end

				for k, name in ipairs( self.vRenderOrder ) do
			   
						local v = self.VElements[name]
						if (!v) then self.vRenderOrder = nil break end
						if (v.hide) then continue end
					   
						local model = v.modelEnt
						local sprite = v.spriteMaterial
					   
						if (!v.bone) then continue end
					   
						local pos, ang = self:GetBoneOrientation( self.VElements, v, vm )
					   
						if (!pos) then continue end

						if (v.type == "Model" and IsValid(model)) then
 
								model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
								ang:RotateAroundAxis(ang:Up(), v.angle.y)
								ang:RotateAroundAxis(ang:Right(), v.angle.p)
								ang:RotateAroundAxis(ang:Forward(), v.angle.r)
 
								model:SetAngles(ang)
								-- //model:SetModelScale(v.size)
								local matrix = Matrix()
								matrix:Scale(v.size)
								model:EnableMatrix( "RenderMultiply", matrix )
							   
								if (v.material == "") then
										model:SetMaterial("")
								elseif (model:GetMaterial() != v.material) then
										model:SetMaterial( v.material )
								end
							   
								if (v.skin and v.skin != model:GetSkin()) then
										model:SetSkin(v.skin)
								end
							   
								if (v.bodygroup) then
										for k, v in pairs( v.bodygroup ) do
												if (model:GetBodygroup(k) != v) then
														model:SetBodygroup(k, v)
												end
										end
								end
							   
								if (v.surpresslightning) then
										render.SuppressEngineLighting(true)
								end
							   
								render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
								render.SetBlend(v.color.a/255)
								model:DrawModel()
								render.SetBlend(1)
								render.SetColorModulation(1, 1, 1)
							   
								if (v.surpresslightning) then
										render.SuppressEngineLighting(false)
								end
							   
						elseif (v.type == "Sprite" and sprite) then
							   
								local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
								render.SetMaterial(sprite)
								render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
							   
						elseif (v.type == "Quad" and v.draw_func) then
							   
								local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
								ang:RotateAroundAxis(ang:Up(), v.angle.y)
								ang:RotateAroundAxis(ang:Right(), v.angle.p)
								ang:RotateAroundAxis(ang:Forward(), v.angle.r)
							   
								cam.Start3D2D(drawpos, ang, v.size)
										v.draw_func( self )
								cam.End3D2D()
 
						end
					   
				end
			   
		end

		function SWEP:ApplyWorldModelOffset()
			local ply = self.Owner
			if !IsValid(ply) then return end
			local handBone = ply:LookupBone("ValveBiped.Bip01_R_Hand")

			if handBone then
				--local pos, ang = ply:GetBonePosition(handBone)
				local pos, ang
				local mat = ply:GetBoneMatrix(handBone)

				if mat then
					pos, ang = mat:GetTranslation(), mat:GetAngles()
				else
					pos, ang = ply:GetBonePosition(handBone)
				end

				local opos, oang, oscale = self.Offset.Pos, self.Offset.Ang, self.Offset.Scale

				pos = pos + ang:Forward() * opos.Forward + ang:Right() * opos.Right + ang:Up() * opos.Up
				ang:RotateAroundAxis(ang:Up(), oang.Up)
				ang:RotateAroundAxis(ang:Right(), oang.Right)
				ang:RotateAroundAxis(ang:Forward(), oang.Forward)
				self:SetRenderOrigin(pos)
				self:SetRenderAngles(ang)
				--if WorldModelOffset.Scale and ( !self2.MyModelScale or ( WorldModelOffset and self2.MyModelScale!=WorldModelOffset.Scale ) ) then
				self:SetModelScale(oscale or 1, 0)
				--end
			end
		end

		SWEP.wRenderOrder = nil
		function SWEP:DrawWorldModel()
				if (self.ShowWorldModel == nil or self.ShowWorldModel) then
						self:DrawModel()
						if self.Offset then
							self:ApplyWorldModelOffset()
						end
				end
			   
				if (!self.WElements) then return end
			   
				if (!self.wRenderOrder) then
 
						self.wRenderOrder = {}
 
						for k, v in pairs( self.WElements ) do
								if (v.type == "Model") then
										table.insert(self.wRenderOrder, 1, k)
								elseif (v.type == "Sprite" or v.type == "Quad") then
										table.insert(self.wRenderOrder, k)
								end
						end
 
				end
			   
				if (IsValid(self.Owner)) then
						bone_ent = self.Owner
				else
						-- // when the weapon is dropped
						bone_ent = self
				end
			   
				for k, name in pairs( self.wRenderOrder ) do
			   
						local v = self.WElements[name]
						if (!v) then self.wRenderOrder = nil break end
						if (v.hide) then continue end
					   
						local pos, ang
					   
						if (v.bone) then
								pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent )
						else
								pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand" )
						end
					   
						if (!pos) then continue end
					   
						local model = v.modelEnt
						local sprite = v.spriteMaterial
					   
						if (v.type == "Model" and IsValid(model)) then
 
								model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
								ang:RotateAroundAxis(ang:Up(), v.angle.y)
								ang:RotateAroundAxis(ang:Right(), v.angle.p)
								ang:RotateAroundAxis(ang:Forward(), v.angle.r)
 
								model:SetAngles(ang)
								-- //model:SetModelScale(v.size)
								local matrix = Matrix()
								matrix:Scale(v.size)
								model:EnableMatrix( "RenderMultiply", matrix )
							   
								if (v.material == "") then
										model:SetMaterial("")
								elseif (model:GetMaterial() != v.material) then
										model:SetMaterial( v.material )
								end
							   
								if (v.skin and v.skin != model:GetSkin()) then
										model:SetSkin(v.skin)
								end
							   
								if (v.bodygroup) then
										for k, v in pairs( v.bodygroup ) do
												if (model:GetBodygroup(k) != v) then
														model:SetBodygroup(k, v)
												end
										end
								end
							   
								if (v.surpresslightning) then
										render.SuppressEngineLighting(true)
								end
							   
								render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
								render.SetBlend(v.color.a/255)
								model:DrawModel()
								render.SetBlend(1)
								render.SetColorModulation(1, 1, 1)
							   
								if (v.surpresslightning) then
										render.SuppressEngineLighting(false)
								end
							   
						elseif (v.type == "Sprite" and sprite) then
							   
								local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
								render.SetMaterial(sprite)
								render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
							   
						elseif (v.type == "Quad" and v.draw_func) then
							   
								local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
								ang:RotateAroundAxis(ang:Up(), v.angle.y)
								ang:RotateAroundAxis(ang:Right(), v.angle.p)
								ang:RotateAroundAxis(ang:Forward(), v.angle.r)
							   
								cam.Start3D2D(drawpos, ang, v.size)
										v.draw_func( self )
								cam.End3D2D()
 
						end
					   
				end
			   
		end
 
		function SWEP:GetBoneOrientation( basetab, tab, ent, bone_override )
			   
				local bone, pos, ang
				if (tab.rel and tab.rel != "") then
					   
						local v = basetab[tab.rel]
					   
						if (!v) then return end
					   
						-- // Technically, if there exists an element with the same name as a bone
						-- // you can get in an infinite loop. Let's just hope nobody's that stupid.
						pos, ang = self:GetBoneOrientation( basetab, v, ent )
					   
						if (!pos) then return end
					   
						pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
						ang:RotateAroundAxis(ang:Up(), v.angle.y)
						ang:RotateAroundAxis(ang:Right(), v.angle.p)
						ang:RotateAroundAxis(ang:Forward(), v.angle.r)
							   
				else
			   
						bone = ent:LookupBone(bone_override or tab.bone)
 
						if (!bone) then return end
					   
						pos, ang = Vector(0,0,0), Angle(0,0,0)
						local m = ent:GetBoneMatrix(bone)
						if (m) then
								pos, ang = m:GetTranslation(), m:GetAngles()
						end
					   
						if (IsValid(self.Owner) and self.Owner:IsPlayer() and
								ent == self.Owner:GetViewModel() and self.ViewModelFlip) then
								ang.r = -ang.r --// Fixes mirrored models
						end
			   
				end
			   
				return pos, ang
		end
 
		function SWEP:CreateModels( tab )
 
				if (!tab) then return end
 
				-- // Create the clientside models here because Garry says we can't do it in the render hook
				for k, v in pairs( tab ) do
						if (v.type == "Model" and v.model and v.model != "" and (!IsValid(v.modelEnt) or v.createdModel != v.model) and
										string.find(v.model, ".mdl") and file.Exists (v.model, "GAME") ) then
							   
								v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
								if (IsValid(v.modelEnt)) then
										v.modelEnt:SetPos(self:GetPos())
										v.modelEnt:SetAngles(self:GetAngles())
										v.modelEnt:SetParent(self)
										v.modelEnt:SetNoDraw(true)
										v.createdModel = v.model
								else
										v.modelEnt = nil
								end
							   
						elseif (v.type == "Sprite" and v.sprite and v.sprite != "" and (!v.spriteMaterial or v.createdSprite != v.sprite)
								and file.Exists ("materials/"..v.sprite..".vmt", "GAME")) then
							   
								local name = v.sprite.."-"
								local params = { ["$basetexture"] = v.sprite }
								-- // make sure we create a unique name based on the selected options
								local tocheck = { "nocull", "additive", "vertexalpha", "vertexcolor", "ignorez" }
								for i, j in pairs( tocheck ) do
										if (v[j]) then
												params["$"..j] = 1
												name = name.."1"
										else
												name = name.."0"
										end
								end
 
								v.createdSprite = v.sprite
								v.spriteMaterial = CreateMaterial(name,"UnlitGeneric",params)
							   
						end
				end
			   
		end
	   
		local allbones
		local hasGarryFixedBoneScalingYet = false
 
		function SWEP:UpdateBonePositions(vm)
			   
				if self.ViewModelBoneMods then
					   
						if (!vm:GetBoneCount()) then return end
					   
						-- // !! WORKAROUND !! --//
						-- // We need to check all model names :/
						local loopthrough = self.ViewModelBoneMods
						if (!hasGarryFixedBoneScalingYet) then
								allbones = {}
								for i=0, vm:GetBoneCount() do
										local bonename = vm:GetBoneName(i)
										if (self.ViewModelBoneMods[bonename]) then
												allbones[bonename] = self.ViewModelBoneMods[bonename]
										else
												allbones[bonename] = {
														scale = Vector(1,1,1),
														pos = Vector(0,0,0),
														angle = Angle(0,0,0)
												}
										end
								end
							   
								loopthrough = allbones
						end
						//!! ----------- !! --
					   
						for k, v in pairs( loopthrough ) do
								local bone = vm:LookupBone(k)
								if (!bone) then continue end
							   
								-- // !! WORKAROUND !! --//
								local s = Vector(v.scale.x,v.scale.y,v.scale.z)
								local p = Vector(v.pos.x,v.pos.y,v.pos.z)
								local ms = Vector(1,1,1)
								if (!hasGarryFixedBoneScalingYet) then
										local cur = vm:GetBoneParent(bone)
										while(cur >= 0) do
												local pscale = loopthrough[vm:GetBoneName(cur)].scale
												ms = ms * pscale
												cur = vm:GetBoneParent(cur)
										end
								end
							   
								s = s * ms
								//!! ----------- !! --
							   
								if vm:GetManipulateBoneScale(bone) != s then
										vm:ManipulateBoneScale( bone, s )
								end
								if vm:GetManipulateBoneAngles(bone) != v.angle then
										vm:ManipulateBoneAngles( bone, v.angle )
								end
								if vm:GetManipulateBonePosition(bone) != p then
										vm:ManipulateBonePosition( bone, p )
								end
						end
				else
						self:ResetBonePositions(vm)
				end
				   
		end
		 
		function SWEP:ResetBonePositions(vm)
			   
				if (!vm:GetBoneCount()) then return end
				for i=0, vm:GetBoneCount() do
						vm:ManipulateBoneScale( i, Vector(1, 1, 1) )
						vm:ManipulateBoneAngles( i, Angle(0, 0, 0) )
						vm:ManipulateBonePosition( i, Vector(0, 0, 0) )
				end
			   
		end
 
		/**************************
				Global utility code
		**************************/
 
		-- // Fully copies the table, meaning all tables inside this table are copied too and so on (normal table.Copy copies only their reference).
		-- // Does not copy entities of course, only copies their reference.
		-- // WARNING: do not use on tables that contain themselves somewhere down the line or you'll get an infinite loop
		function table.FullCopy( tab )
 
				if (!tab) then return nil end
			   
				local res = {}
				for k, v in pairs( tab ) do
						if (type(v) == "table") then
								res[k] = table.FullCopy(v) --// recursion ho!
						elseif (type(v) == "Vector") then
								res[k] = Vector(v.x, v.y, v.z)
						elseif (type(v) == "Angle") then
								res[k] = Angle(v.p, v.y, v.r)
						else
								res[k] = v
						end
				end
			   
				return res
			   
		end
	   
end

function SWEP:PostReloadScopeCheck()
		if self.Weapon == nil then return end
		self:SetReloading(false)
		if self.Owner:KeyDown(IN_ATTACK2) and self.Weapon:GetClass() == self.Gun then
				if CLIENT then return end
				if self.Scoped == false then
						self.Owner:SetFOV( self.Secondary.IronFOV, 0.3 )
						self.IronSightsPos = self.SightsPos                                     -- Bring it up
						self.IronSightsAng = self.SightsAng                                     -- Bring it up
						self:SetIronsights(true)
						self.DrawCrosshair = false
				else return end
		elseif self.Owner:KeyDown(IN_SPEED) and self.Weapon:GetClass() == self.Gun then
				if self.Weapon:GetNextPrimaryFire() <= (CurTime() + .03) then
						self.Weapon:SetNextPrimaryFire(CurTime()+0.3)                           -- Make it so you can't shoot for another quarter second
				end
				self.IronSightsPos = self.RunSightsPos                                  -- Hold it down
				self.IronSightsAng = self.RunSightsAng                                  -- Hold it down
				self:SetIronsights(true)                                    -- Set the ironsight tre
				self.Owner:SetFOV( 0, 0.3 )
		else return end
end
