-- oink.industries
-- lua source: lua/entities/prop_door_dynamic.lua
AddCSLuaFile()

ENT.Base = "base_entity"
ENT.Type = "anim"

ENT.AutomaticFrameAdvance = true

function ENT:Initialize()
	if ( CLIENT ) then return end

	self.door = ents.Create( "prop_dynamic" )
	self.door:SetModel( self:GetModel() )
	self.door:SetPos( self:GetPos() )
	self.door:SetAngles( self:GetAngles() )
	self.door:SetKeyValue( "solid", "6" )
	self.door:SetKeyValue( "MinAnimTime", "1" )
	self.door:SetKeyValue( "MaxAnimTime", "5" )
	self.door:SetParent( self )
	self.door:Spawn()
	self.door:Activate()
	
	self.door:DeleteOnRemove( self )
	self:DeleteOnRemove( self.door )
	
	self.first = true
	
	self.Locked = false
	self.Opened = false
	self.NextToggle = 0
	self.CloseDelay = 0
end

function ENT:SetCloseDelay( num )
	self.CloseDelay = tonumber( num )
end

function ENT:Open()
	self:ResetSequence( self:LookupSequence( "open" ) )
	self.door:Fire( "SetAnimation", "Open" )
	
	if ( self.door:GetModel() == "models/props_mining/elevator01_cagedoor.mdl" ) then
		self.door:EmitSound( "ambient/levels/outland/OL04ElevatorGate_UP.wav" )
	end

	self.NextToggle = CurTime() + self:SequenceDuration()
	self.Opened = true

	if ( self.CloseDelay < 0 ) then return end
	timer.Create("rb655_door_autoclose_" .. self:EntIndex(), self:SequenceDuration() + self.CloseDelay, 1, function() self:Close() end)
end

function ENT:Close()
	timer.Destroy( "rb655_door_autoclose_" .. self:EntIndex() )

	self:ResetSequence( self:LookupSequence( "close" ) )
	self.door:Fire( "SetAnimation", "Close" )

	if ( self.door:GetModel() == "models/props_mining/elevator01_cagedoor.mdl" ) then
		self.door:EmitSound( "ambient/levels/outland/OL01a_Gate_Open.wav" )
	end

	self.NextToggle = CurTime() + self:SequenceDuration()
	self.Opened = false
end

function ENT:Think()
	if ( CLIENT ) then self:DestroyShadow() end
	if self.first then
		self.first = false
		if self.CPPIGetOwner and self:CPPIGetOwner() then
			self.door:CPPISetOwner(self:CPPIGetOwner())
		end
	end
end

function ENT:AcceptInput( name, activator, caller, data )
	name = string.lower( name )

	if ( name == "open" and self.NextToggle < CurTime() and !self.Locked and self.Opened == false ) then
		self:Open()
	elseif ( name == "close" and self.NextToggle < CurTime() and !self.Locked and self.Opened == true ) then
		self:Close()
	elseif ( name == "lock" ) then
		self.Locked = true
	elseif ( name == "unlock" ) then
		self.Locked = false
	end
end
