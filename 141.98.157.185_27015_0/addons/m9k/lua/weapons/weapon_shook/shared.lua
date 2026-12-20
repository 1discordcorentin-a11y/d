-- oink.industries
-- lua source: addons/m9k/lua/weapons/weapon_shook/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("weapon_shook") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Roast's SWEPs"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ("Left click to backstab".."\n".."Right mouse to leap and heal.")
SWEP.PrintName				= "Claws"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 0				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= false		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "fist"		-- how others view you carrying the weapon
SWEP.Melee = true
SWEP.HasNoIcon = true


SWEP.ViewModel = Model( "models/weapons/c_arms.mdl" )
SWEP.WorldModel = ""
SWEP.ViewModelFOV = 54
SWEP.UseHands = true

SWEP.Base				= "bobs_gun_base"

SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.RPM			= 250			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= 60		-- Bullets you start with
SWEP.Primary.KickUp				= 0.4		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= ""			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.NoSecondaryDelay = true
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 0		-- How much you 'zoom' in. Less is more! 	

SWEP.IsMagicMelee = true 


SWEP.Primary.Damage		= 78	-- Base damage per bullet
SWEP.Primary.Spread		= .02	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .01 -- Ironsight accuracy, should be the same for shotguns
SWEP.DeployDelay = 0.25
SWEP.DeploySlowAnim = false

SWEP.Slash = 1

SWEP.Primary.Sound	= Sound("weapons/blades/woosh.mp3") //woosh
SWEP.KnifeShink = Sound("weapons/blades/hitwall.mp3")
SWEP.KnifeSlash = Sound("weapons/blades/slash.mp3")
SWEP.KnifeStab = Sound("weapons/blades/nastystab.mp3")

SWEP.SwordChop = Sound("weapons/blades/swordchop.mp3")
SWEP.SwordClash = Sound("weapons/blades/clash.mp3")
SWEP.cooldown = 0
SWEP.DeployDelay = 0.25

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

function SWEP:LeapOwner()
	if (!self.Owner:IsOnGround() || CLIENT || self:GetPower() < 100 ) then return end
	self:SetPower(0)
	local power = self.Owner:GetJumpPower()
	self.Owner:SetVelocity( self.Owner:GetAimVector() * (power * 1.75) + Vector( 0, 0, power * 2.5 ) )
	self:CallOnClient( "ForceJumpAnim", "" )
	self.Owner:EmitSound("physics/body/body_medium_break3.wav")
	timer.Simple(40, function()
		if !IsValid(self) then return end
		self:SetPower(100)
		self.Owner:EmitSound("HL1/fvox/power_restored.wav")	
	end)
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
	if not self.Owner:IsPlayer() then return end
	pos = self.Owner:GetShootPos()
	ang = self.Owner:GetAimVector()
	vm = self.Owner:GetViewModel()
	damagedice = math.Rand(.85,1.25)
	pain = self.Primary.Damage * damagedice
	if self:CanPrimaryAttack() and self.Owner:IsPlayer() then
	self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
		if !self.Owner:KeyDown(IN_RELOAD) and !self.Owner:KeyDown(IN_ATTACK2)  then
			self.Owner:SetAnimation( PLAYER_ATTACK1 )
			local vm = self.Owner:GetViewModel()
			vm:SendViewModelMatchingSequence( vm:LookupSequence("fists_left") )

			self.Weapon:EmitSound(self.Primary.Sound)--slash in the wind sound here
				if SERVER and IsValid(self.Owner) then
					if self.Owner:Alive() then if self.Owner:GetActiveWeapon():GetClass() == self.Gun then
						local slash = {}
						slash.start = pos
						slash.endpos = pos + (ang * 52)
						slash.filter = self.Owner
						slash.mins = Vector(-15, -5, 0)
						slash.maxs = Vector(15, 5, 5)
						local slashtrace = util.TraceHull(slash)
						if slashtrace.Hit then
							targ = slashtrace.Entity
							if targ:IsPlayer() or targ:IsNPC() then
									self.Weapon:EmitSound(self.SwordChop)
								paininfo = DamageInfo()
								paininfo:SetDamage(pain)
								paininfo:SetDamageType(DMG_SLASH)
								paininfo:SetAttacker(self.Owner)
								paininfo:SetInflictor(self.Weapon)
								paininfo:SetDamageForce(slashtrace.Normal *35000)
								if SERVER then targ:TakeDamageInfo(paininfo) end
							elseif IsValid(slashtrace.Entity) and slashtrace.Entity:GetClass() == "func_breakable_surf" then
								slashtrace.Entity:Fire("Shatter")
							else
								self.Weapon:EmitSound(self.KnifeShink)//SHINK!
								look = self.Owner:GetEyeTrace()
								util.Decal("ManhackCut", look.HitPos + look.HitNormal, look.HitPos - look.HitNormal )
							end
						end
					end end
				end
			self.Owner:SetAnimation( PLAYER_ATTACK1 )
			self.Weapon:SetNextPrimaryFire(CurTime()+.4)
		end
	end
end

