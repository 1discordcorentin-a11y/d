-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_machete/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_machete") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Specialties"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.PrintName				= "Magic Machete"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 0				-- Slot in the weapon selection menu
SWEP.SlotPos				= 25			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= false		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "melee"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 60
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_machete.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_fc2_machete.mdl"	-- Weapon world model
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.IsMagicMelee = true 

SWEP.Primary.RPM			= 75			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= 60		-- Bullets you start with
SWEP.Primary.KickUp				= 0.4		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= ""			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.Melee = true
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 55		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.Damage		= 150	-- Base damage per bullet
SWEP.cooldown = 0

//Enter iron sight info and bone mod info below
-- SWEP.IronSightsPos = Vector(-2.652, 0.187, -0.003)
-- SWEP.IronSightsAng = Vector(2.565, 0.034, 0) 		//not for the knife
-- SWEP.SightsPos = Vector(-2.652, 0.187, -0.003)		//just lower it when running
-- SWEP.SightsAng = Vector(2.565, 0.034, 0)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-25.577, 0, 0)

-- SWEP.Primary.Sound	= Sound("Weapon_Knife.Slash") //woosh
-- SWEP.KnifeShink = ("Weapon_Knife.HitWall")
-- SWEP.KnifeSlash = ("Weapon_Knife.Hit")
-- SWEP.KnifeStab = ("Weapon_Knife.Stab")

SWEP.Primary.Sound	= Sound("weapons/blades/woosh.mp3") //woosh
SWEP.KnifeShink = Sound("weapons/blades/hitwall.mp3")
SWEP.KnifeSlash = Sound("weapons/blades/slash.mp3")
SWEP.KnifeStab = Sound("weapons/blades/nastystab.mp3")

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
	self.Weapon:SetNextPrimaryFire(CurTime() + 1)
	self.Weapon:EmitSound("weapons/knife/knife_draw_x.mp3", 50, 100)
	return true
end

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

function SWEP:Holster()
	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	return true
end

function SWEP:Think()
end

local blue = Color( 60, 60, 158, 250 )
local red = Color(220, 65, 65, 220)
local grey = Color( 20, 20, 20, 150 )
function SWEP:DrawHUD()
	local powerW = self:GetPower() * 3
	local w, h = 300, 30
	local x, y = math.floor( ScrW() / 2 - w / 2 ), ScrH() - h - 30
	draw.RoundedBox( 0, x, y, w, h, grey )
	draw.RoundedBox( 0, x + 1, y + 1, powerW - 2, h - 2, blue )
	draw.SimpleText( powerW / 3, "Trebuchet24", ScrW() / 2, y + 3, powerW > 50 and color_white or red, TEXT_ALIGN_CENTER )
end

function SWEP:Reload()
	if CLIENT then return end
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

function SWEP:LeapOwner()
	if (!self.Owner:IsOnGround() || CLIENT || self:GetPower() < 100 ) then return end
	self:SetPower(0)
	local power = self.Owner:GetJumpPower()
	self.Owner:SetVelocity( self.Owner:GetAimVector() * (power * 1.75) + Vector( 0, 0, power * 2.5 ) )
	self:CallOnClient( "ForceJumpAnim", "" )
	self.Owner:EmitSound("npc/antlion/shell_impact1.wav")
	timer.Simple(40, function()
		if !IsValid(self) then return end
		self:SetPower(100)
		self.Owner:EmitSound("HL1/fvox/power_restored.wav")	
	end)
end

function SWEP:Deploy()
	local speed = GetConVarNumber( "sv_defaultdeployspeed" )
	local vm = self:GetOwner():GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( "fists_draw" ) )
	vm:SetPlaybackRate( speed )

	self.FinishDeploy = CurTime() + (self.DeployDelay || 0.5)
	self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
end

function SWEP:SecondaryAttack()
	if self.FinishDeploy && self.FinishDeploy < CurTime() then
		self:LeapOwner()
	end
end

function SWEP:PrimaryAttack()
	vm = self.Owner:GetViewModel()
	self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
	self.Owner:ViewPunch(Angle(-10,0,0))
	if self:CanPrimaryAttack() and self.Owner:IsPlayer() then
		self.Weapon:EmitSound(self.Primary.Sound)
		if SERVER then
			if !self.Owner:KeyDown(IN_SPEED) and !self.Owner:KeyDown(IN_RELOAD) then 
				vm:SetSequence(vm:LookupSequence("stab"))
				timer.Create("hack-n-slash", .23, 1, function() if not IsValid(self) then return end
				if IsValid(self.Owner) and
				IsValid(self.Weapon) then 
					if self.Owner:Alive() and self.Owner:GetActiveWeapon():GetClass() == self.Gun then 
						self:HackNSlash() end end end)
				self.Owner:SetAnimation( PLAYER_ATTACK1 )
				self.Weapon:SetNextPrimaryFire(CurTime()+1/(self.Primary.RPM/60))
		end
		end
		self.Owner:SetAnimation( PLAYER_ATTACK1 )
	end
end

function SWEP:HackNSlash()

	pos = self.Owner:GetShootPos()
	ang = self.Owner:GetAimVector()
	damagedice = math.Rand(.85,1.25)
	pain = self.Primary.Damage * damagedice
	self.Owner:LagCompensation(true)
	
	if IsValid(self.Owner) and IsValid(self.Weapon) then
		if self.Owner:Alive() then if self.Owner:GetActiveWeapon():GetClass() == self.Gun then
			local slash = {}
			slash.start = pos
			slash.endpos = pos + (ang * 60)
			slash.filter = self.Owner
			slash.mins = Vector(-8, -10, 0)
			slash.maxs = Vector(8, 10, 5)
			local slashtrace = util.TraceHull(slash)
			self.Owner:ViewPunch(Angle(20,0,0))
			if slashtrace.Hit then
				targ = slashtrace.Entity
				if targ:IsPlayer() or targ:IsNPC() then
					//find a way to splash a little blood
					self.Weapon:EmitSound(self.KnifeSlash)//stab noise
					paininfo = DamageInfo()
					paininfo:SetDamage(pain)
					paininfo:SetDamageType(DMG_SLASH)
					paininfo:SetAttacker(self.Owner)
					paininfo:SetInflictor(self.Weapon)
					paininfo:SetDamageForce(slashtrace.Normal *35000)
					targ:TakeDamageInfo(paininfo)
				else
					self.Weapon:EmitSound(self.KnifeShink)//SHINK!
					look = self.Owner:GetEyeTrace()
					util.Decal("ManhackCut", look.HitPos + look.HitNormal, look.HitPos - look.HitNormal )
				end
			end
		end end
	end
	self.Owner:LagCompensation(false)
end
