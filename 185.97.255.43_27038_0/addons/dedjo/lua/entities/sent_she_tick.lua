-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_tick.lua
AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_tick"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
ENT.XDE_NextUse 	= 0
ENT.XDE_First 		= false
ENT.XDE_Parts 		= {}
ENT.XDE_Nums 		= { 0, 0, 0, 0, 0, 0, 0, 0, 0 }
ENT.XDE_Result 		= 0

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/props_c17/playgroundTick-tack-toe_post01.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false )
	timer.Simple( 0, function()
			if IsValid( self ) then
				for i=1, 9 do
				local lie = math.ceil( i/3 )
				local hang = i -( lie -1 )*3
				local part = ents.Create( "sent_she_tack" )
				part:SetPos( self:WorldSpaceCenter() +self:GetUp()*3.5 -self:GetForward()*0.3 -self:GetRight()*( hang-2 )*14 -self:GetUp()*( lie-2 )*17 )
				part:SetAngles( self:LocalToWorldAngles( Angle( 150, 0, 0 ) ) )
				part:SetOwner( self )
				part:SetParent( self )
				part:Spawn()
				part:Activate()
				part.XDE_ID = i
				part.XDE_Own = self
				self:DeleteOnRemove( part )
				table.insert( self.XDE_Parts, part )
			end
		end
	end )
end
function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_First = false
	self.XDE_Parts = {}
	self.XDE_Nums = { 0, 0, 0, 0, 0, 0, 0, 0, 0 }
	self.XDE_Result = 0
	self:SetColor( Color( 255, 255, 255 ) )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() or !IsValid( act ) or !act:IsPlayer() or self.XDE_Result > 0 then return end
	self.XDE_NextUse = CurTime() +0.05
	for k, v in pairs( self.XDE_Parts ) do if IsValid( v ) and v.XDE_Delta > CurTime() then return end end
	local tot = 0  for k, v in pairs( self.XDE_Nums ) do tot = tot +v end if tot == 0 then return end
	for k, v in pairs( self.XDE_Parts ) do
		if !IsValid( v ) then continue end
		v.XDE_Delta = CurTime() +0.4
		v.XDE_Last = v:GetXDE_NM()
		v:SetXDE_NM( 0 )
		v:SetColor( Color( 255, 255, 255 ) )
		self.XDE_Nums[ v.XDE_ID ] = 0
	end
	self.XDE_NextUse = CurTime() +0.5
	self.XDE_First = false
	self:EmitSound( "DoorSound.DefaultLocked" )
end
function ENT:Think()
	if SERVER then
		if self.XDE_Result > 0 and self.XDE_Result <= CurTime() then
			for k, v in pairs( self.XDE_Parts ) do
				if !IsValid( v ) then continue end
				v.XDE_Delta = CurTime() +0.4
				v.XDE_Last = v:GetXDE_NM()
				v:SetXDE_NM( 0 )
				v:SetColor( Color( 255, 255, 255 ) )
				self.XDE_Nums[ v.XDE_ID ] = 0
			end
			self.XDE_NextUse = CurTime() +0.5
			self.XDE_First = false
			self:EmitSound( "DoorSound.DefaultLocked" )
			self.XDE_Result = 0
		end
		self:NextThink( CurTime() +0.5 )
	end
	return true
end
function ENT:CheckResult()
	if self.XDE_Result > CurTime() then return 0 end
	local i1, i2, i3, i4, i5, i6, i7, i8, i9 = self.XDE_Nums[ 1 ], self.XDE_Nums[ 2 ], self.XDE_Nums[ 3 ],
	self.XDE_Nums[ 4 ], self.XDE_Nums[ 5 ], self.XDE_Nums[ 6 ], self.XDE_Nums[ 7 ], self.XDE_Nums[ 8 ], self.XDE_Nums[ 9 ]
	if i1 == i2 and i2 == i3 and i3 != 0 then
		local col = i1 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 1 ] ) then self.XDE_Parts[ 1 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 2 ] ) then self.XDE_Parts[ 2 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 3 ] ) then self.XDE_Parts[ 3 ]:SetColor( col ) end
		return i1
	elseif i4 == i5 and i5 == i6 and i4 != 0 then
		local col = i4 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 4 ] ) then self.XDE_Parts[ 4 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 5 ] ) then self.XDE_Parts[ 5 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 6 ] ) then self.XDE_Parts[ 6 ]:SetColor( col ) end
		return i4
	elseif i7 == i8 and i8 == i9 and i7 != 0 then
		local col = i7 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 7 ] ) then self.XDE_Parts[ 7 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 8 ] ) then self.XDE_Parts[ 8 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 9 ] ) then self.XDE_Parts[ 9 ]:SetColor( col ) end
		return i7
	elseif i1 == i4 and i4 == i7 and i1 != 0 then
		local col = i1 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 1 ] ) then self.XDE_Parts[ 1 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 4 ] ) then self.XDE_Parts[ 4 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 7 ] ) then self.XDE_Parts[ 7 ]:SetColor( col ) end
		return i1
	elseif i2 == i5 and i5 == i8 and i2 != 0 then
		local col = i2 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 2 ] ) then self.XDE_Parts[ 2 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 5 ] ) then self.XDE_Parts[ 5 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 8 ] ) then self.XDE_Parts[ 8 ]:SetColor( col ) end
		return i2
	elseif i3 == i6 and i6 == i9 and i3 != 0 then
		local col = i3 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 3 ] ) then self.XDE_Parts[ 3 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 6 ] ) then self.XDE_Parts[ 6 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 9 ] ) then self.XDE_Parts[ 9 ]:SetColor( col ) end
		return i3
	elseif i1 == i5 and i5 == i9 and i1 != 0 then
		local col = i1 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 1 ] ) then self.XDE_Parts[ 1 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 5 ] ) then self.XDE_Parts[ 5 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 9 ] ) then self.XDE_Parts[ 9 ]:SetColor( col ) end
		return i1
	elseif i3 == i5 and i5 == i7 and i3 != 0 then
		local col = i3 == 1 and Color( 128, 128, 255 ) or Color( 255, 128, 128 )
		if IsValid( self.XDE_Parts[ 3 ] ) then self.XDE_Parts[ 3 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 5 ] ) then self.XDE_Parts[ 5 ]:SetColor( col ) end
		if IsValid( self.XDE_Parts[ 7 ] ) then self.XDE_Parts[ 7 ]:SetColor( col ) end
		return i3
	elseif i1 > 0 and i2 > 0 and i3 > 0 and i4 > 0 and i5 > 0 and i6 > 0 and i7 > 0 and i8 > 0 and i9 > 0 then
		for k, v in pairs( self.XDE_Parts ) do if IsValid( v ) then v:SetColor( Color( 255, 255, 0 ) ) end end
		return -1
	end
	return 0
end
function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed >= 300 and "Wood.ImpactHard" or "Wood.ImpactSoft" )
	end
end
if CLIENT then
	function ENT:Draw() self:DrawModel() end
end

if true then
	local angs = { 150, 30, 270 }
	local cols = { Color( 255, 255, 255 ), Color( 0, 0, 255 ), Color( 255, 0, 0 ) }
	local SENT 			= {}
	SENT.PrintName 		= "Tick-tack-toe"
	SENT.Base 			= "base_gmodentity"
	SENT.Spawnable 		= false
	SENT.RenderGroup 	= RENDERGROUP_OPAQUE
	SENT.XDE_ID 		= 0
	SENT.XDE_Delta 		= 0
	SENT.XDE_Last 		= 0
	SENT.XDE_Own 		= nil
	function SENT:SetupDataTables()
		self:NetworkVar( "Int", 0, "XDE_NM" )
	end
	function SENT:Initialize()
		if !SERVER then return end
		self:SetModel( "models/props_c17/playgroundTick-tack-toe_block01a.mdl" )
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_NONE )
		self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
		self:SetUseType( SIMPLE_USE )
		xdeshe_NoTool( self )
		self:SetXDE_NM( 0 )
	end
	function SENT:Use( act )
		if !IsValid( act ) or !act:IsPlayer() or !IsValid( self.XDE_Own ) or self.XDE_Own.XDE_NextUse > CurTime()
		or self:GetXDE_NM() > 0 or self.XDE_Own.XDE_Result > 0 then return end
		self.XDE_Delta = CurTime() +0.4
		self.XDE_Last = self:GetXDE_NM()
		self:SetXDE_NM( self.XDE_Own.XDE_First and 2 or 1 )
		self.XDE_Own.XDE_First = !self.XDE_Own.XDE_First
		self.XDE_Own.XDE_NextUse = CurTime() +0.5
		self.XDE_Own.XDE_Nums[ self.XDE_ID ] = self:GetXDE_NM()
		self:EmitSound( "DoorSound.DefaultMove" )
		local res = self.XDE_Own:CheckResult()
		if res != 0 then
			self.XDE_Own.XDE_Result = CurTime() +1.5
			self:EmitSound( "Buttons.snd3" )
		end
	end
	function SENT:Think()
		if SERVER then
			if !IsValid( self.XDE_Own ) then return true end
			local per = math.Clamp( ( self.XDE_Delta -CurTime() )/0.4, 0, 1 )
			self:SetAngles( self.XDE_Own:LocalToWorldAngles( Angle( angs[ self.XDE_Last+1 ]*per +angs[ self:GetXDE_NM()+1 ]*( 1-per ), 0, 0 ) ) )
			self:NextThink( CurTime() +0.02 )
		else
			if self:BeingLookedAtByLocalPlayer() then
				local col = cols[ self:GetXDE_NM() +1 ]
				halo.Add( { self }, col and col or Color( 0, 0, 0 ), 2, 2, 2 )
			end
			self:NextThink( CurTime() +0.1 )
		end
		return true
	end
	scripted_ents.Register( SENT, "sent_she_tack" )
end
