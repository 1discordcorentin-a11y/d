-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpw_binoculars/shared.lua
if SERVER then AddCSLuaFile("pp/equipment/modules/binoculars/sh_session.lua") end
local Session=include("pp/equipment/modules/binoculars/sh_session.lua")
if (SERVER) then
	AddCSLuaFile( "shared.lua" )
	SWEP.Weight				= 5
	SWEP.AutoSwitchTo		= true
	SWEP.AutoSwitchFrom		= true
end

SWEP.Category 				= "Projet Patate"

SWEP.Spawnable     			= true
SWEP.AdminSpawnable  		= true

SWEP.UseHands				= true
SWEP.ViewModel				= "models/weapons/c_binoculars.mdl"
SWEP.WorldModel				= "models/weapons/w_binocularsbp.mdl"

SWEP.HoldType				= "slam"
SWEP.HoldTypeRaised			= "camera"

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Ammo 			= "none"
SWEP.Primary.Automatic		= false

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Ammo 		= false
SWEP.Secondary.Automatic 	= true

SWEP.Zoom_Interval			= 2
SWEP.Zoom_Current			= 0
SWEP.Zoom_Min				= 2
SWEP.Zoom_Max				= 8
SWEP.Zoom_Delta				= 0.2
SWEP.Zoom_Zooming			= false
SWEP.Zoom_InZoom			= false

SWEP.Zoom_TransitionTime	= nil

SWEP.Zoom_Sound_In				= "weapons/sniper/sniper_zoomin.wav"
SWEP.Zoom_Sound_Out				= "weapons/sniper/sniper_zoomout.wav"
SWEP.Zoom_Sound_Cloth			= "foley/alyx_hug_eli.wav"

SWEP.HasNightVision			= false

SWEP.WalkSpeed				= 250
SWEP.RunSpeed				= 500

SWEP.WalkSpeedMod			= 250

SWEP.SpeedMult				= 0.6

SWEP.UUID					= nil

function SWEP:SetupDataTables()
    self:NetworkVar("Bool",0,"RPWOpticalZoom")
end

function SWEP:PrimaryAttack()
    if not Session.Current(self) then return end
	if ( self.Zoom_Interval == 0 or self.Zoom_Min == self.Zoom_Max) then return end
	if self.HasNightVision and self.Owner:KeyDown(IN_USE) then
		if not SERVER then return end
		local enabled=not self:GetNWBool("nvon",true)
		self:SetNWBool("nvon",enabled)
		self:EmitSound("items/flashlight1.wav",60,enabled and 120 or 100)
	elseif (self.Zoom_InZoom) then
		if (self.Zoom_Current >= self.Zoom_Max) then
			sound.Play( self.Zoom_Sound_Out, self.Owner:GetPos() )
			self.Zoom_Current = self.Zoom_Min
			Session.SetFOV(self,90/self.Zoom_Current,self.Zoom_Delta)
		elseif ((self.Zoom_Current+self.Zoom_Interval)>= self.Zoom_Max) then
			sound.Play( self.Zoom_Sound_In, self.Owner:GetPos() )
			self.Zoom_Current = self.Zoom_Max
			Session.SetFOV(self,90/self.Zoom_Current,self.Zoom_Delta)
		else
			sound.Play( self.Zoom_Sound_In, self.Owner:GetPos() )
			self.Zoom_Current = self.Zoom_Current + self.Zoom_Interval
			Session.SetFOV(self,90/self.Zoom_Current,self.Zoom_Delta)
		end
	end
end

function SWEP:SecondaryAttack()
end

function SWEP:Deploy()
    if not Session.Begin(self,self:GetOwner()) then return false end
	self:SendWeaponAnim( ACT_VM_DRAW )
	self:SetNextPrimaryFire( CurTime() + self:SequenceDuration() )
	self.WalkSpeed = self.Owner:GetWalkSpeed()
	self.RunSpeed = self.Owner:GetRunSpeed()
	self.WalkSpeedMod = self.WalkSpeed * self.SpeedMult
	self.Zoom_Current = self.Zoom_Min
	Session.SetRaised(self,false)
	self.Zoom_Zooming = false
	self:SetHoldType( self.HoldType )
	self:Idle()
	return true
end

function SWEP:Initialize()
	self.UUID = tostring(self:EntIndex())
	self.Zoom_Current = self.Zoom_Interval
	self:SetHoldType( self.HoldType )
end

function SWEP:Holster()
    if self.Zoom_Zooming then return false end
    Session.Release(self)
    return true
end
function SWEP:OnRemove() Session.Release(self) end
function SWEP:OwnerChanged() Session.Release(self) end
function SWEP:OnDrop() Session.Release(self) end

function SWEP:Think()
    if not Session.Current(self) then return end
    if (self.HasNightVision or self:GetClass() == "weapon_rpw_binoculars_scout") and PPGM.EMP.Active(self:GetOwner()) then
        if self.Zoom_InZoom or self.Zoom_Zooming then Session.Begin(self, self:GetOwner()) end
        return
    end

	if !(GetConVar("rpw_binoculars_hold"):GetBool()) then

		if self.Owner:KeyPressed( IN_ATTACK2 ) then
			if !(self.Zoom_Zooming) then
				if (self.Zoom_InZoom) then
					self:EndZoom()
				else
					self:SetZoom()
				end
			end
		end

	else

		if self.Owner:KeyPressed( IN_ATTACK2 ) then
			if !(self.Zoom_Zooming) then
				self:SetZoom()
			end
		end

		if self.Owner:KeyReleased( IN_ATTACK2 ) then
			if !(self.Zoom_Zooming) then
				self:EndZoom()
			end
		end

	end

	if ( self.Owner:KeyReleased( IN_ATTACK ) || ( !self.Owner:KeyDown( IN_ATTACK ) && self.Sound ) ) then
		self:Idle()
	end

	if ( self.Owner:KeyPressed( IN_USE ) and ( self.Zoom_InZoom ) ) then
		Session.After(self, 0.01, function()
			if !(self:IsValid()) then return end
			Session.ViewModel(self,false)
		end)
	end

end

function SWEP:SetZoom()
    if not Session.Current(self) then return end
	self.Zoom_Zooming = true
	self:StopIdle()

	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	self:EmitSound(self.Zoom_Sound_Cloth, 50, 110)
	if not Session.ApplySpeed(self) then return end
	self:SetHoldType( self.HoldTypeRaised )
	Session.After(self,self:SequenceDuration()*4/5, function()
		if !self:IsValid() then return end
		Session.SetRaised(self,true)
		self.Zoom_Current = self.Zoom_Interval
		Session.ViewModel(self,false)
		Session.SetFOV(self,90/self.Zoom_Current,self.Zoom_Delta)
		Session.SetDSP(self,30)
	end)
	Session.After(self,self:SequenceDuration(), function()
		if !self:IsValid() then return end
		self.Zoom_Zooming = false
		if (GetConVar("rpw_binoculars_hold"):GetBool()) then
			if !self.Owner:KeyDown( IN_ATTACK2 ) then
				self:EndZoom()
			end
		end
	end)
end

function SWEP:EndZoom()
    if not Session.Current(self) then return end
	self.Zoom_Zooming = true

	self:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
	self:EmitSound(self.Zoom_Sound_Cloth, 50, 90)
	Session.RestoreSpeed(self)
	self:SetHoldType( self.HoldType )
	Session.After(self,self:SequenceDuration()*1/5, function()
		if !self:IsValid() then return end
		Session.SetRaised(self,false)
		self.Zoom_Current = self.Zoom_Interval
		Session.ViewModel(self,true)
		Session.SetFOV(self,0,self.Zoom_Delta)
		Session.SetDSP(self,0)
	end)
	Session.After(self,self:SequenceDuration(), function()
		if !self:IsValid() then return end
		self.Zoom_Zooming = false
		self:Idle()
		if (GetConVar("rpw_binoculars_hold"):GetBool()) then
			if self.Owner:KeyDown( IN_ATTACK2 ) then
				self:SetZoom()
			end
		end
	end)
end

function SWEP:DoIdleAnimation()
	self:SendWeaponAnim( ACT_VM_IDLE )
end

function SWEP:DoIdle()
    if not Session.Current(self) then return end
    local state=self.PPRPWState
	self:DoIdleAnimation()

	timer.Adjust( "weapon_idle" .. self:EntIndex(), self:SequenceDuration(), 0, function()
		if not Session.Current(self,state) then self:StopIdle() return end

		self:DoIdleAnimation()
	end )
end

function SWEP:StopIdle()
	timer.Destroy( "weapon_idle" .. self:EntIndex() )
end

function SWEP:Idle()
    if not Session.Current(self) then return end
    local state=self.PPRPWState
	if ( CLIENT || !IsValid( self.Owner ) ) then return end
	timer.Create( "weapon_idle" .. self:EntIndex(), self:SequenceDuration() - 0.2, 1, function()
		if not Session.Current(self,state) then return end
		self:DoIdle()
	end )
end

