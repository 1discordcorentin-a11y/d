-- oink.industries
-- lua source: addons/dedjo/lua/entities/xdesc_spawner.lua
local cet = {
	[ "#xdeshe.SC_Undead" ] = 0,
	[ "#xdeshe.SC_Resistance" ] = 1,
	[ "#xdeshe.SC_Enforcer" ] = 2,
	[ "#xdeshe.SC_Combine" ] = 3,
	[ "#xdeshe.SC_Random" ] = 4
}
local tec = { "#xdeshe.SC_Undead", "#xdeshe.SC_Resistance", "#xdeshe.SC_Enforcer", "#xdeshe.SC_Combine", "#xdeshe.SC_Random" }

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.xdesc_spawner"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly 		= true
ENT.Editable 		= true
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
ENT.Base 			= "base_gmodentity"
ENT.XDE_Total 		= {}

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local area = navmesh.GetNearestNavArea( tr.HitPos )
	if !IsValid( area ) then
		xdeshe_HintMessage( ply, "#xdeshe.NoNav", 1, "resource/warning.wav" ) return
	end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, 0, 0 ) )
	ent:Spawn()
	ent:Activate()
	xdeshe_HelperNote( ply, "sent_xdesc", { self.PrintName, "#xdeshe.Editable" } )

	return ent
end
function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "XDE_On", { KeyName = "xdeon", Edit = { title = "#xdeshe.Enable", category = "#xdeshe.Configs", type = "Boolean", order = 0 } } )
	self:NetworkVar( "Bool", 1, "XDE_Chase", { KeyName = "xdechase", Edit = { title = "#xdeshe.SC_Spawn1", category = "#xdeshe.Configs", type = "Boolean", order = 1 } } )
	self:NetworkVar( "Int", 0, "XDE_Type", { KeyName = "xdetype", Edit = { title = "#xdeshe.SC_EType", category = "#xdeshe.Configs", type = "Combo", values = cet, order = 2 } } )
	self:NetworkVar( "Int", 1, "XDE_Diff", { KeyName = "xdedifficulty", Edit = { title = "#xdeshe.SC_C4", category = "#xdeshe.Configs", type = "Int", min = 1, max = 4, order = 3 } } )
	self:NetworkVar( "Int", 2, "XDE_Move", { KeyName = "xdemovement", Edit = { title = "#xdeshe.SC_C5", category = "#xdeshe.Configs", type = "Int", min = 1, max = 3, order = 4 } } )
	self:NetworkVar( "Int", 3, "XDE_Weapon", { KeyName = "xdeweapon", Edit = { title = "#xdeshe.SC_Spawn2", category = "#xdeshe.Configs", type = "Int", min = 1, max = 4, order = 5 } } )
	self:NetworkVar( "Int", 4, "XDE_Delay", { KeyName = "xdedelay", Edit = { title = "#xdeshe.SS11", category = "#xdeshe.Configs", type = "Int", min = 1, max = 300, order = 6 } } )
	self:NetworkVar( "Int", 5, "XDE_Total", { KeyName = "xdetotal", Edit = { title = "#xdeshe.SC_Spawn3", category = "#xdeshe.Configs", type = "Int", min = 0, max = 32, order = 7 } } )
	self:NetworkVar( "Float", 0, "XDE_Timer" )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_On", function( self, name, old, new )
		if old == new then return end self:SetXDE_Timer( CurTime() +self:GetXDE_Delay() )
	end )
	self:NetworkVarNotify( "XDE_Delay", function( self, name, old, new )
		if old == new then return end self:SetXDE_Timer( CurTime() +new )
	end )
end
function ENT:Initialize()
	if CLIENT then return end
	self:DrawShadow( false )
	self:SetModel( "models/hunter/plates/plate025x025.mdl" )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetCollisionGroup( COLLISION_GROUP_DEBRIS_TRIGGER )
	self:SetUseType( SIMPLE_USE )
	self:SetXDE_On( false ) self:SetXDE_Chase( true ) self:SetXDE_Type( math.random( 0, 3 ) ) self:SetXDE_Delay( 3 )
	self:SetXDE_Diff( 1 ) self:SetXDE_Move( 2 ) self:SetXDE_Weapon( 2 ) self:SetXDE_Total( 8 )
	self:RefreshData()
end
function ENT:RefreshData() self:SetXDE_Timer( CurTime() +self:GetXDE_Delay() ) self.XDE_Total = {} end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Think() return true end
function ENT:Use( act )
	if !IsValid( act ) or !act:IsPlayer() or !act:Alive() then return end
	self:SetXDE_On( !self:GetXDE_On() )
	self:EmitSound( !self:GetXDE_On() and "weapons/shotgun/shotgun_empty.wav" or "weapons/ar2/ar2_empty.wav", 70, 100, 0.6, CHAN_ITEM )
end
function ENT:GetOverlayText()
	if IsValid( GetGlobal2Entity( "XDESC" ) ) then return "" end
	local txt = self.PrintName
	txt = txt.."\n"..language.GetPhrase( "xdeshe.Status" )..": "..language.GetPhrase( "xdeshe."..( self:GetXDE_On() and "Enabled" or "Disabled" ) )
	if self:GetXDE_On() then
		local tim = math.max( 0, self:GetXDE_Timer() -CurTime() )
		local min = math.floor( tim/60 )  local sec = ( tim -min*60 )  local mmm = math.floor( sec )
		txt = txt.."\n"..xdeshe_SNum( min )..":"..xdeshe_SNum( mmm )..":"..xdeshe_SNum( math.floor( ( sec -mmm )*100 ) )
	end
	return txt
end
function ENT:Think()
	if CLIENT then
		self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end local txt = self:GetOverlayText()
		if self:BeingLookedAtByLocalPlayer() and txt != "" then
			halo.Add( { self }, Color( 255, 255, 255 ), 2, 2, 2 )
			AddWorldTip( self:EntIndex(), txt, 0.5, self:WorldSpaceCenter(), self )
		end
		return true
	end self:NextThink( CurTime() +1 )
	if IsValid( GetGlobal2Entity( "XDESC" ) ) then return true end
	if self:GetXDE_On() and self:GetXDE_Timer() <= CurTime() and istable( xdesc ) and istable( xdesc.wvs ) then local tot = 0
		for k, v in ipairs( self.XDE_Total ) do
			if !IsValid( v ) then table.remove( self.XDE_Total, k ) continue end
			tot = tot +1
		end if self:GetXDE_Total() > 0 and tot >= self:GetXDE_Total() then return true end
		self:SetXDE_Timer( CurTime() +self:GetXDE_Delay() )
		local tab = xdesc.wvs[ tec[ self:GetXDE_Type() +1 ] ]
		if istable( tab ) then local cls
			if self:GetXDE_Type() == 4 then
				cls = math.random( 1, 100 ) > ( self:GetXDE_Weapon() == 1 and 0 or self:GetXDE_Weapon() )*25 and "random2" or "random"
			else cls = xdesc.PickTable( tab.Waves[ self:GetXDE_Weapon()*4 ][ math.random( 1, 3 ) ] ) end
			local area = navmesh.GetNearestNavArea( self:GetPos() )
			if IsValid( area ) then
				local ent = xdesc.UnitSpawn( cls, self:GetPos(), !self:GetXDE_Chase(), self:GetXDE_Diff(), self:GetXDE_Move(), 0 )
				if IsValid( ent ) then local col = self:GetColor()
					ent:SetPlayerColor( Vector( col.r/255, col.g/255, col.b/255 ) )
					self:DeleteOnRemove( ent )
					table.insert( self.XDE_Total, ent )
				end
			end
		end
	end
end

if SERVER then return end
function ENT:Draw()
	local glo = GetGlobal2Entity( "XDESC" )
	if !IsValid( glo ) or glo:GetXDE_State() <= 0 then
		self:DrawModel()
		if self:BeingLookedAtByLocalPlayer() then local glo = GetGlobal2Entity( "XDESC" )
			local pp = ( self:GetPos() +self:GetUp()*2 )
			local tr = util.TraceHull( {
				start = pp,
				endpos = pp,
				filter = self,
				mins = Vector( -16, -16, 0 ),
				maxs = Vector( 16, 16, 72 ),
				mask = MASK_NPCSOLID
			} )
			local col = ( !self:GetXDE_On() and Color( 255, 0, 0 ) or Color( 0, 255, 0 ) )
			render.SetColorMaterial()
			render.SuppressEngineLighting( true )
			render.SetBlend( 1 )
			render.SetColorModulation( col.r/255, col.g/255, col.b/255 )
			self:DrawModel()
			render.SetBlend( 1 )
			render.SetColorModulation( 1, 1, 1 )
			render.DrawWireframeBox( pp, Angle( 0, 0, 0 ), Vector( -16, -16, 0 ), Vector( 16, 16, 72 ), col )
			local col = ( tr.Hit and Color( 255, 0, 0 ) or Color( 0, 255, 0 ) )
			render.DrawBox( pp, Angle( 0, 0, 0 ), Vector( -16, -16, 0 ), Vector( 16, 16, 72 ), Color( col.r, col.g, col.b, 32 ) )
			render.SuppressEngineLighting( false )
		end
	end
end
