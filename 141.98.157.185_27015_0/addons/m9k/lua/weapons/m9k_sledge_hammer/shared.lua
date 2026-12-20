-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_sledge_hammer/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_sledge_hammer") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Roast's SWEPs"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ("Left click for normal swing\nRight click to begin charge\nRight click again to attack with charge\nReload to heal, double tap reload to leap")
SWEP.PrintName				= "Sledge Hammer"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 0				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= false		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "melee2"		-- how others view you carrying the weapon
SWEP.Melee = true
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
SWEP.HasNoIcon = true

if CLIENT then
	SWEP.WepSelectIcon = surface.GetTextureID("vgui/entities/weapon_lordi_sledgehammer")
	killicon.Add("m9k_sledge_hammer","vgui/entities/weapon_lordi_sledgehammer",Color(255,255,255,255))
	SWEP.BounceWeaponIcon = false
end

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/lordi/c_sledgehammer.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_crowbar.mdl"	-- Weapon world model
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.UseHands = true

SWEP.Primary.RPM			= 250			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= 60		-- Bullets you start with
SWEP.Primary.KickUp				= 0.4		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= ""			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.Automatic = true
//SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.NoSecondaryDelay = true
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 0		-- How much you 'zoom' in. Less is more! 	


SWEP.Primary.Damage		= 78	-- Base damage per bullet
SWEP.Primary.Spread		= .02	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .01 -- Ironsight accuracy, should be the same for shotguns
SWEP.DeployDelay = 1.75
SWEP.DeploySlowAnim = true
SWEP.SprintFire = true
SWEP.cooldown = 0

SWEP.Slash = 1

SWEP.Primary.Sound	= Sound("weapons/blades/woosh.mp3") //woosh
SWEP.ShowWorldModel 			= false

SWEP.WElements = {
	["sledge"] = { type = "Model", model = "models/weapons/lordi/c_sledgehammer.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(-16.33, -3.294, -16.605), angle = Angle(8.395, 0, -115.988), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

function SWEP:GetPower()
	return self.Owner && self.Owner:GetNetVar("SwepPower") || 0
end

function SWEP:SetPower(val)
	val = math.Clamp(val, 0, 100)
	return self.Owner && self.Owner:SetNetVar("SwepPower", val)
end

function SWEP:OnInit()
	if SERVER then
		timer.Simple(1, function()
			if !IsValid(self) || !IsValid(self.Owner) then return end
			self.Owner:SetNetVar("SwepPower", 100)
		end)
	end
end

function SWEP:Attack(dmg)
	if not self.Owner:IsPlayer() then return end
	local pos = self.Owner:GetShootPos()
	local ang = self.Owner:GetAimVector()
	local vm = self.Owner:GetViewModel()
	if SERVER && self.Owner:Alive() then 
		if self.Owner:GetActiveWeapon():GetClass() == self.Gun then
			self.Owner:LagCompensation(true)
			local slash = {}
			slash.start = pos
			slash.endpos = pos + (ang * 58)
			slash.filter = self.Owner
			slash.mins = Vector(-15, -5, 0)
			slash.maxs = Vector(15, 5, 5)
			local slashtrace = util.TraceHull(slash)
			local targ = slashtrace.Entity
			self.Owner:LagCompensation(false)
			if targ && (targ:IsPlayer() or targ:IsNPC()) then
				self.Owner:EmitSound("physics/body/body_medium_break"..math.random(2,4)..".wav",75,math.random(70,90))
				self.Weapon:SendWeaponAnim(ACT_VM_HITKILL)
				local effectdata = EffectData()
				effectdata:SetOrigin(slashtrace.HitPos)
				effectdata:SetEntity(slashtrace.Entity)
				util.Effect( "BloodImpact", effectdata )
				local paininfo = DamageInfo()
				paininfo:SetDamage(dmg || 50)
				paininfo:SetDamageType(DMG_SLASH)
				paininfo:SetAttacker(self.Owner)
				paininfo:SetInflictor(self.Weapon)
				paininfo:SetDamageForce(slashtrace.Normal * (dmg * 400))
				targ:TakeDamageInfo(paininfo)
				targ:ScreenFade(SCREENFADE.IN, color_white, 1.2, 0)
			elseif IsValid(slashtrace.Entity) && slashtrace.Entity:IsDoor() then
				self:BreakDoor(slashtrace)
				self.Weapon:SendWeaponAnim(ACT_VM_HITKILL)
				slashtrace.Entity:EmitSound("physics/wood/wood_furniture_break1.wav")
			elseif IsValid(slashtrace.Entity) and slashtrace.Entity:GetClass() == "func_breakable_surf" then
				slashtrace.Entity:Fire("Shatter")
				self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
			elseif slashtrace.HitWorld then
				self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
				self.Owner:EmitSound("physics/metal/metal_canister_impact_hard"..math.random(1,3)..".wav",75,math.random(90,110))
			else
				self.Owner:EmitSound("npc/zombie/claw_miss1.wav",75,60)
				self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
			end
		end 
	end
end

hook.Add("PlayerDeath", "Hammer.DeathNoise", function(victim, inflictor, attacker)
	print(inflictor)
	if inflictor:GetClass() == "m9k_sledge_hammer" then
		victim:EmitSound("ambient/levels/canals/swamp_bird2.wav", 50, 80)
	end
end)

function SWEP:PrimaryAttack()
	if !self.Charging then
		self.Owner:SetAnimation( PLAYER_ATTACK1 )
		self:Attack(math.random(40, 60))
		self.Weapon:SetNextPrimaryFire(CurTime()+1)
	end
end

function SWEP:Holster()
	self:StopCharge()
	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	return true
end

local blue = Color( 60, 60, 158, 250 )
local red = Color(220, 65, 65, 220)
local yellow = Color( 243, 211, 122, 250)
local grey = Color( 20, 20, 20, 150 )
function SWEP:DrawHUD()
	local powerW = self:GetPower() * 3
	local w, h = 300, 30
	local x, y = math.floor( ScrW() / 2 - w / 2 ), ScrH() - h - 30
	draw.RoundedBox( 0, x, y, w, h, grey )
	draw.RoundedBox( 0, x + 1, y + 1, powerW - 2, h - 2, blue )
	draw.SimpleText( powerW / 3, "Trebuchet24", ScrW() / 2, y + 3, powerW > 50 and color_white or red, TEXT_ALIGN_CENTER )

	y = y - 50
	
	if !self.Charge then self.Charge = 0 end
	local charge_w = (w / 10) * self.Charge
	draw.RoundedBox( 0, x, y, w, h, grey )
	draw.RoundedBox( 0, x + 1, y + 1, charge_w - 2, h - 2, yellow )
	draw.SimpleText( self.Charge, "Trebuchet24", ScrW() / 2, y + 3, self.Charge < 8 and color_white or red, TEXT_ALIGN_CENTER )
end

function SWEP:LeapOwner()
	if (!self.Owner:IsOnGround() || CLIENT || self:GetPower() < 100 ) then return end
	self:SetPower(0)
	local power = self.Owner:GetJumpPower()
	self.Owner:SetVelocity( self.Owner:GetAimVector() * (power * 1.75) + Vector( 0, 0, power * 2.5 ) )
	self:CallOnClient( "ForceJumpAnim", "" )
	self.Owner:EmitSound("npc/antlion_guard/foot_heavy1.wav")
	timer.Simple(40, function()
		if !IsValid(self) then return end
		self:SetPower(100)
		self.Owner:EmitSound("HL1/fvox/power_restored.wav")	
	end)
end

function SWEP:Heal()
	local power = self:GetPower()
	local health = self.Owner:Health()
	if power >= 20 and CurTime() > self.cooldown and health < 100 then
		self.Owner:EmitSound("items/smallmedkit1.wav")
		if (health + 20) >= 100 then
			self.Owner:SetHealth(100)
		else
			self.Owner:SetHealth(health + 20)
		end
		self.cooldown = CurTime() + 1
		self:SetPower(power - 20)
		timer.Create("health_"..self.Owner:UniqueID()..CurTime(), 60, 1, function()
			if !IsValid(self) then return end
			self:SetPower(self:GetPower() + 20)
		end)
	end
end

function SWEP:Reload()
	if CLIENT then return end
	if self.NextReload && self.NextReload > CurTime() then return end
	self.NextReload = CurTime() + 0.1
	if timer.Exists("Hammer.Reload."..self.Owner:SteamID64()) then
		timer.Remove("Hammer.Reload."..self.Owner:SteamID64())
		if self.FinishDeploy && self.FinishDeploy < CurTime() then
			self:LeapOwner()
		end
		return
	end
	timer.Create("Hammer.Reload."..self.Owner:SteamID64(), 0.2, 1, function()
		self:Heal()
	end)
end

function SWEP:StopCharge()
	timer.Remove("SledgeHammer.Charge."..self.Owner:SteamID64())
	self.Charged = false
	self.Charge = 0
	self.Charging = false
	self:SetHoldType("melee2")
	self.Weapon:SendWeaponAnim(ACT_VM_IDLE)
	if SERVER && IsValid(self.Owner) then
		DarkRP.PreviousSpeeds(self.Owner)
	end
end

function SWEP:SecondaryAttack(called)
	if not self.Owner:IsPlayer() then return end
	if IsFirstTimePredicted() || called then
		local pos = self.Owner:GetShootPos()
		local ang = self.Owner:GetAimVector()
		local vm = self.Owner:GetViewModel()
		if !self.Charging && !self.Charged then
			self.Charging = true
			self.Charge = 1
			self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
			self:SetHoldType("melee")
			timer.Create("SledgeHammer.Charge."..self.Owner:SteamID64(), 0.6, 10, function()
				if IsValid(self) && IsValid(self.Owner) && self.Owner:Alive() && timer.RepsLeft("SledgeHammer.Charge."..self.Owner:SteamID64()) > 0 then
					self.Charge = self.Charge + 1
					if SERVER then
						self.Owner:SetWalkSpeed(180 + (self.Charge * 20))
						self.Owner:SetRunSpeed(GAMEMODE.Config.runspeed + (self.Charge * 8))
					end
				else
					self.Charge = self.Charge + 1
					self.Charging = false
					self.Charged = true
					self:SecondaryAttack(true)
					timer.Remove("SledgeHammer.Charge."..self.Owner:SteamID64())
				end
			end)
			return
		end
		local charge = self.Charge
		self:StopCharge()
		self.Weapon:SetNextSecondaryFire(CurTime()+1)
		if !self.Owner:KeyDown(IN_RELOAD) and !self.Owner:KeyDown(IN_ATTACK)  then
			if SERVER and IsValid(self.Owner) then
				timer.Simple(0, function()
					self.Owner:SetAnimation( PLAYER_ATTACK1 )
				end)
				self:Attack((charge * 16) + math.random(15, 30))
			end
			self.Weapon:SetNextSecondaryFire(CurTime()+2)
		end
	end
end

if SERVER then
	hook.Add( "GetFallDamage", "magic_sword_fall_damage", function( ply, speed )
		if IsValid( ply ) && IsValid(ply:GetActiveWeapon()) && ply:GetActiveWeapon():GetClass() == "weapon_lightsaber" then
			ply:ViewPunch( Angle( -10, 0, 0 ) )
			return 0
		end
	end)
end
