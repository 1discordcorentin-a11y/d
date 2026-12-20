-- oink.industries
-- lua source: addons/snejki2909076505/lua/weapons/weapon_ballbase.lua
--hey guys
--I did everything in a hurry, so I'll finish the addon and fix the bugs later
AddCSLuaFile()

if CLIENT then
	SWEP.PrintName			= "BALLBASE"
	SWEP.DrawAmmo 			= true
	SWEP.DrawWeaponInfoBox	= true
	SWEP.Slot				= 1
	SWEP.SlotPos			= 2
	SWEP.DrawCrosshair		= false
	local _cvLH = GetConVar("cl_sbw_lefthandedsnowball")
	SWEP.ViewModelFlip 		= _cvLH and _cvLH:GetBool() or false
	SWEP.WepSelectIcon		= nil
end

SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Weight					= 0
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= false

SWEP.UseHands = true
SWEP.ViewModelFOV = 80

SWEP.S_NONE 				= 0
SWEP.S_PREVIEW 				= 1
SWEP.S_PRESSED 				= 2
SWEP.S_DRAW 				= 3
SWEP.S_TAKE 				= 4

SWEP.prevState = -1

SWEP.ThrowSound = ""
SWEP.EventEquip = nil
SWEP.EventTake = nil
SWEP.EventTakePressed = nil
SWEP.EventAttack = nil
SWEP.EventThrow = nil
SWEP.EventInspect = nil

SWEP.WepSelectIcon	= Material( "weapons/sbw_weapon.png" )

-- rewRiTe ALL LatEr flsdfmlskdfnm
function SWEP:SetupDataTables()
	self.Weapon:NetworkVar( "Int", 0, "State" )
	self.Weapon:NetworkVar( "Float", 0, "IdleLenght" )
	self.Weapon:NetworkVar( "Float", 1, "Strength" )
	self.Weapon:NetworkVar( "Float", 2, "Spread" )
	if SERVER then
		self.Weapon:SetState(3)
		self.Weapon:SetIdleLenght(0)
		self.Weapon:SetStrength(0)
		self.Weapon:SetSpread(40)
	end
end

function SWEP:Initialize()
	if CLIENT then return end
	self:SetHoldType("grenade")
end

function SWEP:SetVisibleBall(visible)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	local viewModel = owner:GetViewModel()
	if not IsValid(viewModel) then return end
	viewModel:SetBodygroup( 1, visible )
end

function SWEP:Equip( owner )
	if SERVER and self:Clip1() < 5 then self:SetClip1(5) end
	self:SetVisibleBall(0)
	self.Weapon:SetState(self.S_DRAW)
	self.Weapon:SetIdleLenght(0)
	self.Weapon:SetStrength(0)
	self.Weapon:SetSpread(40)
	if self.EventEquip then self.EventEquip(self) end
end

function SWEP:PrimaryAttack()
	return
end

function SWEP:SecondaryAttack()
	return
end

function SWEP:TakePressed()
	if(self:Clip1() > 0)then
		self:SendWeaponAnim(ACT_VM_HITRIGHT2)
	else
		self:SendWeaponAnim(ACT_VM_HITRIGHT)
	end
	self.EventTake(self)
	self:SetNextPrimaryFire(CurTime() + self:SequenceDuration()+0.15)
	self:SetIdleLenght(CurTime() + self:SequenceDuration()+0.15)
	self:SetVisibleBall(0)
end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if SERVER and self:Clip1() <= 0 then
		self:SetClip1(5)
	end
	if(self:Clip1() > 0)then
		if(self.Weapon:GetState() == self.S_NONE)then
			if CurTime() >= self:GetIdleLenght() then
				self:SendWeaponAnim( ACT_VM_IDLE )
				self:SetIdleLenght(CurTime() + self:SequenceDuration())
			end
		end
	end

	if(CurTime() <= self:GetNextPrimaryFire())then return end

	local attackPressed = self.Owner:KeyDown(IN_ATTACK)
	local takePressed = self.Owner:KeyDown(IN_ATTACK2)
	local zoomPressed = self.Owner:KeyDown(IN_ZOOM)
	if(self.Weapon:GetState() == self.S_PRESSED)then
		if(self.Weapon:GetStrength() < 1000)then
			self.Weapon:SetStrength(self.Weapon:GetStrength()+(FrameTime()*1000))
		end
		if(self.Weapon:GetSpread()>0)then
			self.Weapon:SetSpread(self.Weapon:GetSpread()-0.4)
		end
		if !attackPressed then

			self:ThrowBall(self.Weapon:GetStrength(), self.Weapon:GetSpread())

			self:SendWeaponAnim(ACT_RANGE_ATTACK2)
			local cd = 0.60
			if SERVER and _G.SBWNeon and _G.SBWNeon.GetProfileFor then
				local prof = _G.SBWNeon.GetProfileFor(owner)
				cd = math.Clamp(tonumber(prof and prof.cooldown) or 0.60, 0.25, 3.0)
			end
			local delay = math.max(self:SequenceDuration() + 0.05, cd)
			self:SetNextPrimaryFire(CurTime() + delay)
			self:SetIdleLenght(CurTime() + delay)

			self.Weapon:EmitSound(self.ThrowSound)

			self.Weapon:SetStrength(0)
			self.Weapon:SetSpread(40)
			
			self:SetVisibleBall(1)
			
			self.EventAttack(self)
			
			self.Weapon:SetState(self.S_DRAW)
			self.prevState = self.S_PRESSED
			self:GetOwner():SetAnimation( PLAYER_ATTACK1 )
		end
	elseif(self.Weapon:GetState() == self.S_NONE)then
		if attackPressed and self:Clip1() > 0 then
			self.Weapon:SetState(self.S_PRESSED)
			self:SendWeaponAnim(ACT_RANGE_ATTACK1)
			self.prevState = self.S_NONE
		elseif takePressed then
		
			if(SERVER)then
			
				self.EventTakePressed(self)
			
			end
		elseif zoomPressed and self:Clip1() > 0 then
			self.Weapon:SetState(self.S_PREVIEW)
			self:SendWeaponAnim(ACT_VM_HITLEFT)
			self:SetNextPrimaryFire(CurTime() + self:SequenceDuration())
			self:SetIdleLenght(CurTime() + self:SequenceDuration())
			
			self.EventInspect(self)
			
			self:SetVisibleBall(0)
			self.prevState = self.S_PREVIEW
		end
	elseif(self.Weapon:GetState() == self.S_DRAW)then
		if(self:Clip1() > 0)then
			if(self.prevState == self.S_PREVIEW or self.prevState == self.S_TAKE)then
				self:SendWeaponAnim(ACT_VM_HITLEFT2)
			elseif(self.prevState == self.S_PRESSED or self.prevState == self.S_NONE)then
				self:SendWeaponAnim(ACT_VM_DRAW)
			end
			self.Weapon:SetState(self.S_NONE)
			self:SetNextPrimaryFire(CurTime() + math.max(0.15, self:SequenceDuration() - 0.2))
			self:SetIdleLenght(CurTime() + self:SequenceDuration()-0.2)
			self:SetVisibleBall(0)
		else
			if SERVER then self:SetClip1(5) end
			self:SendWeaponAnim(ACT_VM_DRAW)
			self.Weapon:SetState(self.S_NONE)
			self:SetNextPrimaryFire(CurTime() + self:SequenceDuration() - 0.15)
			self:SetIdleLenght(CurTime() + self:SequenceDuration() - 0.15)
			self:SetVisibleBall(0)
		end
	elseif(self.Weapon:GetState() == self.S_PREVIEW)then
		self.Weapon:SetState(self.S_DRAW)
	end
end

function SWEP:ThrowBall(Strength, Spread)
	self.EventThrow(self, Strength, Spread)
end

function SWEP:CustomAmmoDisplay()

	self.AmmoDisplay = self.AmmoDisplay or {}
	self.AmmoDisplay.Draw = true
	self.AmmoDisplay.PrimaryClip = self:Clip1()

	return self.AmmoDisplay

end

function SWEP:ShouldDropOnDie()
	return
end

function SWEP:Deploy()
	local owner = self:GetOwner()
	if IsValid(owner) then owner:SetCanZoom( false ) end
	if SERVER and self:Clip1() <= 0 then self:SetClip1(5) end
	self:SetVisibleBall(0)
	self.Weapon:SetState(self.S_NONE)
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + 0.2)
	self:SetIdleLenght(CurTime() + self:SequenceDuration())
	return true
end

function SWEP:Holster( wep )
	local owner = self:GetOwner()
	if IsValid(owner) then owner:SetCanZoom( true ) end
	self:SetVisibleBall(0)
	self.Weapon:SetState(self.S_NONE)
	return true
end

if SERVER then return end
function SWEP:DrawWeaponSelection( x, y, wide, tall, alpha )
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.SetMaterial( self.WepSelectIcon )
	local s = wide/3
	surface.DrawTexturedRect( x + (wide/2) - s/2, y + (tall/2) - s/2,  s, s )
end
local alpha, alphaLerp, percent, percentLerp, scale, scaleLerp, spLerp = 0, 0, 0, 0, 0, 0, 0
function SWEP:DrawHUD()
	local str = 0
	if (self.Weapon:GetState() == 2) then
		alpha = 255
		str = self.Weapon:GetStrength()
		scale = 0
	else
		alpha = 0
		str = 1000
		scale = 20
		percentLerp = 0
		percent = 0
	end

	percent = 300 * (str / 1000)
	alphaLerp = Lerp( FrameTime()*10, alphaLerp, alpha)
	scaleLerp = Lerp( FrameTime()*8, scaleLerp, scale)
	percentLerp = Lerp( FrameTime()*2, percentLerp, percent)

	local sp = self.Weapon:GetSpread()
	if sp < 2 then sp = 2 end
	spLerp = Lerp( FrameTime()*12, spLerp, sp)

	if(alphaLerp>0)then
		surface.SetDrawColor( 0, 0, 0, alphaLerp-55 )
		surface.DrawRect( ScrW()/2-150-(scaleLerp/2), ScrH()-200-(scaleLerp/2), 300+scaleLerp, 12+scaleLerp )
		surface.SetDrawColor( 255, 255, 255, alphaLerp )
		surface.DrawRect( ScrW()/2-150-(scaleLerp/2), ScrH()-200-(scaleLerp/2), percentLerp+scaleLerp, 12+scaleLerp )

		surface.DrawCircle( ScrW()/2, ScrH()/2, spLerp, 255, 255, 255, alphaLerp-100 )
	end
end
