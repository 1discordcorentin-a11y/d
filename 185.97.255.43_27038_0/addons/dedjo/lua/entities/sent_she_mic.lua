-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_mic.lua
AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_mic"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly 		= true
ENT.Editable 		= true
ENT.Base 			= "base_gmodentity"
ENT.XDE_NextUse 	= 0
ENT.XDE_Target 		= nil
ENT.XDE_Phone 		= nil
function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "XDE_ON", { KeyName = "xdeon", Edit = { title = "#xdeshe.Enable", category = "#xdeshe.Configs", type = "Boolean", order = 0 } } )
	self:NetworkVar( "Bool", 1, "XDE_SR", { KeyName = "xdesr", Edit = { title = "#xdeshe.Mic1", category = "#xdeshe.Configs", type = "Boolean", order = 1 } } )
	self:NetworkVar( "Bool", 2, "XDE_DD", { KeyName = "xdedd", Edit = { title = "#xdeshe.Mic2", category = "#xdeshe.Configs", type = "Boolean", order = 2 } } )
	self:NetworkVar( "Int", 0, "XDE_RA", { KeyName = "xdera", Edit = { title = "#xdeshe.Range", category = "#xdeshe.Configs", type = "Int", min = 0, max = 4096, order = 3 } } )
	self:NetworkVar( "Int", 1, "XDE_DS", { KeyName = "xdeds", Edit = { title = "#xdeshe.Mic3", category = "#xdeshe.Configs", type = "Int", min = 0, max = 5, order = 4 } } )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_ON", function( self, name, old, new )
		if old == new or !IsValid( self.XDE_Phone ) then return end
		self.XDE_Phone:Fire( new and "Enable" or "Disable" )
	end )
	self:NetworkVarNotify( "XDE_SR", function( self, name, old, new )
		if old == new or !IsValid( self.XDE_Phone ) then return end
		self.XDE_Phone:SetKeyValue( "SpawnFlags", 1 +2 +4 +8 +( new and 16 or 0 ) +32 )
	end )
	self:NetworkVarNotify( "XDE_DS", function( self, name, old, new )
		if old == new or !IsValid( self.XDE_Phone ) then return end self:ResetPhone( new )
		self.XDE_Phone:Fire( new and "Disable" or ( self:GetXDE_ON() and "Enable" or "Disable" ) )
	end )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:SetXDE_ON( false )
	ent:SetXDE_SR( true )
	ent:SetXDE_DD( true )
	ent:SetXDE_RA( 512 )
	ent:SetXDE_DS( 3 )
	xdeshe_HelperNote( ply, "sent_mic", { self.PrintName, "#xdeshe.Editable" } )
	return ent
end
function ENT:ResetPhone( dsp ) if CLIENT then return end
	if IsValid( self.XDE_Phone ) then self.XDE_Phone:Remove() end
	if IsValid( self.XDE_Target ) then self.XDE_Target:Remove() end
	local tar = ents.Create( "info_target" )
	tar:SetPos( self:WorldSpaceCenter() +self:OBBCenter() )
	tar:SetParent( self ) tar:Spawn() tar:Activate()
	self:DeleteOnRemove( tar ) self.XDE_Target = tar
	tar:SetName( "["..self:EntIndex().."]xdephone" )
	local pho = ents.Create( "env_microphone" )
	pho:SetPos( self:WorldSpaceCenter() +self:OBBCenter() )
	pho:SetKeyValue( "SpawnFlags", 1 +2 +4 +8 +16 +32 )
	pho:SetKeyValue( "MaxRange", self:GetXDE_RA() )
	pho:SetKeyValue( "StartDisabled", 1 )
	pho:SetKeyValue( "speaker_dsp_preset", dsp == 0 and 0 or ( dsp +54 ) )
	pho:SetKeyValue( "SpeakerName", tar:GetName() )
	pho:SetParent( self ) pho:Spawn() pho:Activate()
	self:DeleteOnRemove( pho ) self.XDE_Phone = pho
	if self:GetXDE_ON() then pho:Fire( "Enable", "", 0.1 ) end
end
function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/props_fairgrounds/mic_stand.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false )
	timer.Simple( 0, function() if IsValid( self ) then self:ResetPhone( 0 ) end end )
end
function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_Target = nil
	self.XDE_Phone = nil
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:GetOverlayText()
	local t2 = "\n"..language.GetPhrase( "xdeshe.Status" )..": "..language.GetPhrase( "xdeshe."..( self:GetXDE_ON() and "Enabled" or "Disabled" ) )
	return self.PrintName..t2
end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.25
	if !act:IsPlayer() or !act:Alive() then return end
	self:SetXDE_ON( !self:GetXDE_ON() )
	self:EmitSound( "eli_lab.al_buttonmash" )
end
function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed >= 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft" )
	end
end
function ENT:OnRemove()
	for k, v in pairs( player.GetHumans() ) do
		if v:IsPlayer() and v.XDE_DSP == self then
			v:SetDSP( 0, true )  v.XDE_DSP = nil
		end
	end
end
if SERVER then return end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
	if self:BeingLookedAtByLocalPlayer() then
		halo.Add( { self }, self:GetXDE_ON() and Color( 0, 255, 0 ) or Color( 255, 0, 0 ), 2, 2, 2 )
		AddWorldTip( self:EntIndex(), self:GetOverlayText(), 0.5, self:WorldSpaceCenter(), self )
	end
	if self:GetXDE_DD() and self:GetXDE_ON() and ply:GetPos():Distance( self:GetPos() ) <= self:GetXDE_RA() then
		local dsp = ( self:GetXDE_DS() == 0 and 0 or ( self:GetXDE_DS() +54 ) )
		if !IsValid( ply.XDE_DSP ) then ply.XDE_DSP = self
		elseif ply.XDE_DSP == self then
			ply:SetDSP( self:GetXDE_ON() and ( self:GetXDE_DS() == 0 and 0 or ( self:GetXDE_DS() +54 ) ) or 0, true )
		end
	elseif ply.XDE_DSP == self then
		ply:SetDSP( 0, true )  ply.XDE_DSP = nil
	end
	return true
end
function ENT:Draw()
	self:DrawModel()
	if self:BeingLookedAtByLocalPlayer() then
		local ra = self:GetXDE_RA()
		local col = self:GetXDE_ON() and Color( 0, 255, 0 ) or Color( 255, 0, 0 )
		col = Color( col.r, col.g, col.b, 55 )
		render.SetColorMaterial()
		render.DrawSphere( self:GetPos(), ra, 32, 32, col )
		render.DrawSphere( self:GetPos(), -ra, 32, 32, col )
		render.DrawWireframeSphere( self:GetPos(), ra, 32, 32, col, true )
		render.DrawWireframeSphere( self:GetPos(), -ra, 32, 32, col, true )
	end
end
