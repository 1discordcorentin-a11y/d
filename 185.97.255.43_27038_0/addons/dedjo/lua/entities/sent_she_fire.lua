-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_fire.lua
AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_fire"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"

ENT.XDE_NextUse 	= 0
ENT.XDE_Fire 		= nil
ENT.XDE_Sprite 		= nil

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 1, "XDE_US" )
	self:NetworkVar( "Float", 0, "XDE_Level" )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 90, 0, 0 ) +tr.HitNormal:Angle() )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize()
	if CLIENT then self:SetRenderBounds( Vector( -128, -128, -128 ), Vector( 128, 128, 128 ) ) return end
	self:SetModel( "models/props_unique/firepit_campground.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false )
	self:SetTrigger( true )
end
function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_Fire = nil
	self.XDE_Sprite = nil
	self:SetXDE_US( nil )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act )
	if !IsValid( act ) or !act:IsPlayer() or IsValid( act.XDE_Using ) or IsValid( self:GetXDE_US() ) then return end
	if isnumber( act.XDE_Cool ) and act.XDE_Cool > CurTime() or self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.25
	if act:KeyDown( IN_SPEED ) then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
		return
	end
	xdeshe_MenuOpen( act, "campfire", self, self:GetXDE_Level() )
end
function ENT:Think()
	if SERVER then local us = self:GetXDE_US()
		self:NextThink( CurTime() +0.25 )
		if IsValid( us ) then
			if !us:Alive() or us.XDE_Using != self or us:GetPos():Distance( self:GetPos() ) > 512 then
				xdeshe_MenuClose( us, "campfire" )
			end
		end
		if IsValid( self.XDE_Fire ) then
			if self:GetXDE_Level() <= 0 or self:WaterLevel() > 1 then self.XDE_Fire:Remove()
			else self:SetXDE_Level( math.max( 0, self:GetXDE_Level() -0.002 ) ) end
		elseif self:GetXDE_Level() > 0 then self:SetXDE_Level( 0 ) end
	end
	return true
end
function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed >= 300 and "Rock.ImpactHard" or "Rock.ImpactSoft" )
	end
end
if SERVER then
	xdeshe_ActionRegister( "campfire", function( ply, id, ent, dat )
		if ent:GetClass() != "sent_she_fire" then return end xdeshe_MenuClose( ply, id )
		local lv2 = tonumber( dat )  if !isnumber( lv2 ) then return end
		local lvl, lv2 = ent:GetXDE_Level(), math.Clamp( math.Round( lv2, 1 ), 0, 10 )
		if lv2 > 0 then
			ent:EmitSound( "ambient/fire/mtov_flame2.wav", 75, 130 -lv2*5, 0.5 )
			xdeshe_BroadEffect( "CBall_Bounce", { Origin = ent:WorldSpaceCenter(), Normal = ent:GetUp(), Magnitude = 1, Scale = 1, Radius = math.Round( lv2*5 ) } )
		elseif IsValid( ent.XDE_Fire ) then
			ent:EmitSound( "ambient/water/water_spray1.wav", 75, 100, 0.5 )
			xdeshe_BroadEffect( "watersplash", { Origin = ent:WorldSpaceCenter(), Flags = 0, Scale = 5 } )
		end
		if IsValid( ent.XDE_Fire ) then ent.XDE_Fire:Remove() end
		ent:SetXDE_Level( lv2 )
		if lv2 <= 0 then return end
		ent.XDE_Fire = ents.Create( "env_fire" )  local fir = ent.XDE_Fire
		fir:SetPos( ent:WorldSpaceCenter() )
		fir:SetKeyValue( "health", 0 )
		fir:SetKeyValue( "ignitionpoint", 0 )
		fir:SetKeyValue( "firesize", math.max( 8*lv2 ) )
		fir:SetKeyValue( "fireattack", 0 )
		fir:SetKeyValue( "damagescale", 32 )
		fir:SetKeyValue( "SpawnFlags", 1 +16 +128 )
		fir:Fire( "StartFire", "", "0" )
		fir:Spawn()
		fir:Activate()
		fir:SetParent( ent )
		fir.XDE_Camp = true
		ent:DeleteOnRemove( fir )
	end )
	return
end
function ENT:Draw()
	self:DrawModel()
	if self:GetXDE_Level() > 0 then
		local lit = DynamicLight( self:EntIndex() )
		if lit then
			lit.pos = self:WorldSpaceCenter() +Vector( 0, 0, self:GetXDE_Level() )*4
			lit.r = 255
			lit.g = 255
			lit.b = 155
			lit.brightness = 2
			lit.Decay = 2048
			lit.Size = 128*( self:GetXDE_Level() +1 ) +math.sin( CurTime()*16 +self:EntIndex()*8 )*16
			lit.DieTime = CurTime() +1
		end
	end
	local ply = LocalPlayer()
	if !IsValid( ply ) or !ply:Alive() or ply:GetPos():DistToSqr( self:GetPos() ) > 256^2 or LocalPlayer():ShouldDrawLocalPlayer() then return end
	if IsValid( self:GetXDE_US() ) and self:GetXDE_US():IsPlayer() and self:GetXDE_US() != LocalPlayer() then
		local scr = self:WorldSpaceCenter():ToScreen()
		cam.Start2D()
			draw.TextShadow( {
				text = language.GetPhrase( "xdeshe.User" )..": "..self:GetXDE_US():Nick(),
				pos = { math.Round( scr.x ), math.Round( scr.y ) },
				font = "xdeshe_Font3",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255, alp )
			}, 1, alp )
		cam.End2D()
	end
end
local Gra, Cor = Material( "gui/center_gradient" ), Material( "vgui/zoom" )
xdeshe_MenuRegister( "campfire", function( id, ent, dat )
	local now = IsValid( xdeshe_vguis[ id ] )
	if now and xdeshe_vguis[ id ].B_Close then xdeshe_vguis[ id ]:Remove()  now = false end
	local pan = ( IsValid( xdeshe_vguis[ id ] ) and xdeshe_vguis[ id ] or vgui.Create( "DFrame" ) )
	surface.PlaySound( "ui/hint.wav" )
	pan:Stop() pan:Show()
	pan:SetKeyboardInputEnabled( true )
	pan:SetMouseInputEnabled( true )
	pan:MakePopup()
	pan:SetAlpha( 1 )
	pan:AlphaTo( 255, 0.2 )
	pan:SetSize( 500, 0 )
	pan:SetPos( ScrW()/2 -250, ScrH()/2 )
	pan:SetAlpha( 1 )
	pan:MakePopup()
	pan:AlphaTo( 255, 0.2 )
	pan:SizeTo( 500, 140, 0.2 )
	pan:MoveTo( ScrW()/2 -250, ScrH()/2 -70, 0.2 )
	pan.B_Close = false
	pan.N_Level = dat[ 1 ] or 0
	pan.N_Lerp = 0
	pan.S_Class = cls
	if now then return end
	pan:SetTitle( "" )
	pan:ShowCloseButton( false )
	pan:SetScreenLock( true )
	function pan:Paint( w, h )
		pan.N_Lerp = Lerp( 0.1, pan.N_Lerp, math.Round( pan.N_Level, 1 ) )
		surface.SetDrawColor( Color( 75, 0, 130 ) )
		surface.DrawRect( 0, 0, w, h )
		surface.SetDrawColor( Color( 0, 0, 0 ) )
		surface.DrawOutlinedRect( 0, 0, w, h )
		surface.SetDrawColor( Color( 138, 43, 226 ) )
		surface.DrawOutlinedRect( 2, 2, w -4, h -4 )
		draw.TextShadow( {
			text = language.GetPhrase( "xdeshe.EditFire" ),
			pos = { 10, 24 },
			font = "xdeshe_Font3",
			xalign = TEXT_ALIGN_LEFT,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255 )
		}, 1, alp )
		surface.SetDrawColor( Color( 64, 64, 64 ) )
		surface.DrawRect( 8, 48, w -16, 40 )
		local per = math.Clamp( pan.N_Lerp/10, 0, 1 )
		surface.SetDrawColor( Color( 255, 255*( 1 -per ), 0 ) )
		surface.DrawRect( 8, 48, ( w -16 )*per, 40 )
		surface.SetDrawColor( Color( 0, 0, 0 ) )
		surface.DrawOutlinedRect( 8, 48, w -16, 40, 3 )
		surface.SetDrawColor( Color( 138, 43, 226 ) )
		surface.DrawOutlinedRect( 8, 48, w -16, 40 )
	end
	function pan:MenuClose()
		if pan.B_Close then return end pan.B_Close = true  pan:AlphaTo( 1, 0.2 )
		timer.Simple( 0.2, function() if IsValid( pan ) then pan:Hide() end end )
		pan:SetMouseInputEnabled( false ) pan:SetKeyboardInputEnabled( false )
		net.Start( "xdeshe_C2S_MenuClose" ) net.SendToServer()
	end
	if true then //滑条
		pan.P_Slide = vgui.Create( "DButton", pan )
		pan.P_Slide:SetPos( 8, 48 )
		pan.P_Slide:SetSize( 480, 40 )
		pan.P_Slide:SetText( "" )
		pan.P_Slide.B_Hover = false
		function pan.P_Slide:Paint( w, h )
			local xx, yy = pan.P_Slide:LocalCursorPos()
			if pan.P_Slide.B_Hover and input.IsMouseDown( MOUSE_LEFT ) then
				pan.N_Level = math.Clamp( ( xx/480 )*10, 0, 10 )
			end
			local num = math.Round( pan.N_Level, 1 )
			draw.TextShadow( {
				text = num > 0 and tostring( num ) or language.GetPhrase( "xdeshe.Extinguish" ),
				pos = { w/2, h/2 },
				font = "xdeshe_Font2",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			}, 1, alp )
		end
		function pan.P_Slide:OnCursorEntered()
			pan.P_Slide.B_Hover = true
		end
		function pan.P_Slide:OnCursorExited()
			pan.P_Slide.B_Hover = false
		end
	end
	if true then //确定
		local but = vgui.Create( "DButton", pan )
		but:SetPos( 480/2 -60, 95 )
		but:SetSize( 120, 35 )
		but:SetText( "" )
		but.B_Hover = false
		but.N_Lerp = 0
		function but:Paint( w, h )
			but.N_Lerp = Lerp( 0.2, but.N_Lerp, but.B_Hover and 1 or 0 )
			local ler = but.N_Lerp
			surface.SetDrawColor( Color( 75, 0, 130 ) )
			surface.DrawRect( 0, 0, w, h )
			surface.SetMaterial( Gra )
			surface.SetDrawColor( Color( Color( 75, 0, 130 ).r +ler*55, Color( 75, 0, 130 ).g +ler*55, Color( 75, 0, 130 ).b +ler*55 ) )
			surface.DrawTexturedRect( 0, 0, w, h )
			surface.SetDrawColor( Color( 138, 43, 226 ) )
			surface.DrawOutlinedRect( 0, 0, w, h, 2 )
			surface.SetDrawColor( Color( 0, 0, 0 ) )
			surface.DrawOutlinedRect( 0, 0, w, h, 1 )
			draw.TextShadow( {
				text = language.GetPhrase( "xdeshe.Confirm" ),
				pos = { w/2, h/2 },
				font = "xdeshe_Font2",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255, 255 )
			}, 1, alp )
		end
		function but:OnCursorEntered() but.B_Hover = true end
		function but:OnCursorExited() but.B_Hover = false end
		function but:DoClick()
			xdeshe_MenuAction( LocalPlayer(), id, pan.N_Level )
			pan:MenuClose()
		end
	end
	return pan
end )
