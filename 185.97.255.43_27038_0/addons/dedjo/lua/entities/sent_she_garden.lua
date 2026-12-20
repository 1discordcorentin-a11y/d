-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_garden.lua
AddCSLuaFile()

local fil, dir = file.Find( "somehandysents/xdegd_core.lua", "LUA" )
if fil and dir then if SERVER then AddCSLuaFile( "somehandysents/xdegd_core.lua" ) end include( "somehandysents/xdegd_core.lua" ) end

ENT.PrintName 		= "#xdeshe.sent_garden"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.XDE_NextUse 	= 0
ENT.XDE_Seen        = false
ENT.XDE_Lerp        = 0

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_US" )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/props/cs_militia/footlocker01_closed.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():Wake()
	self:RefreshData()
end
function ENT:RefreshData()
	self.XDE_NextUse = 0  self:SetXDE_US( nil )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:GetOverlayText()
	local txt, cc0 = "", "<color=255,255,255,255>"
	txt = txt.."<color=255,255,255,255>"..language.GetPhrase( "xdeshe.Garden1" ).."\n</color>"
	txt = txt.."<color=255,255,255,255>"..language.GetPhrase( "xdeshe.Garden2" ).."\n</color>"
	txt = txt.."<color=255,255,255,255>"..language.GetPhrase( "xdeshe.Garden3" ).."\n</color>"
	return txt
end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if CLIENT then
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
        if self.XDE_Seen != self:BeingLookedAtByLocalPlayer() then
            self.XDE_Seen = self:BeingLookedAtByLocalPlayer()  self.XDE_Lerp = SysTime() +0.2
        end
		if self:BeingLookedAtByLocalPlayer() and ply != self:GetXDE_US() then
			halo.Add( { self }, IsValid( self:GetXDE_US() ) and Color( 255, 0, 0 ) or Color( 0, 255, 0 ), 1, 1, 1 )
		end
	else local us = self:GetXDE_US()
		if IsValid( us ) then
			if !us:Alive() or us.XDE_Using != self or us:GetPos():Distance( self:GetPos() ) > 256 then
				xdeshe_MenuClose( us, "garden" )
			end
		end
	end
	return true
end
function ENT:Use( act )
	if !IsValid( act ) or !act:IsPlayer() or IsValid( act.XDE_Using ) or IsValid( self:GetXDE_US() ) then return end
	if act:KeyDown( IN_SPEED ) then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
	else
		if isnumber( act.XDE_Cool ) and act.XDE_Cool > CurTime() or self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.25
		xdeshe_MenuOpen( act, "garden", self, "_" )
	end
end
function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed >= 300 and "Wood.ImpactHard" or "Wood.ImpactSoft" )
	end
end
if SERVER then return end
function ENT:Draw()
	self:DrawModel()
    if self.XDE_Seen or self.XDE_Lerp > SysTime() then
        local ler = math.Clamp( ( self.XDE_Lerp -SysTime() )/0.2, 0, 1 )
        if self.XDE_Seen then ler = 1-ler end
        local pos = self:GetPos():ToScreen()  local txt = self:GetOverlayText()
        local mark = markup.Parse( "<color=0,255,0,255><font=xdeshe_Font4>"..txt.."</color></font>", 256 )
        cam.Start2D()
		cam.IgnoreZ( true )
            surface.SetDrawColor( 0, 32, 0, 192*ler )
            surface.DrawRect( pos.x -8 +16, pos.y -8 +48 -ler*mark:GetHeight(), mark:GetWidth() +16, mark:GetHeight() +16 )
            surface.SetDrawColor( 100, 100, 100, 255*ler )
            surface.DrawOutlinedRect( pos.x -8 +16, pos.y +48 -8-ler*mark:GetHeight(), mark:GetWidth() +16, mark:GetHeight() +16, 4 )
            surface.SetDrawColor( 0, 255, 0, 255*ler )
            surface.DrawOutlinedRect( pos.x -8 +16, pos.y +48 -8-ler*mark:GetHeight(), mark:GetWidth() +16, mark:GetHeight() +16, 2 )
            mark:Draw( pos.x +16, pos.y +48 -ler*mark:GetHeight(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255*ler )
        cam.IgnoreZ( false )
		cam.End2D()
    end
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) <= 256^2 and !LocalPlayer():ShouldDrawLocalPlayer() then
		local alp = math.Clamp( 1 -( LocalPlayer():GetPos():DistToSqr( self:GetPos() ) )/( 256^2 ), 0, 1 )*255
		surface.SetFont( "xdeshe_Font10" )
		local col = Color( 218, 165, 32 )
		local p1, a1 = self:WorldSpaceCenter(), self:GetAngles()
		local p2, a2 = LocalToWorld( Vector( 0, 0, 12.1 ), Angle( 0, 90, 0 ), p1, a1 )
		cam.Start3D2D( p2, a2, 0.1 )
			surface.SetDrawColor( 0, 0, 0, 55 )
			local xx, yy, ww, hh = -240, -20, 480, 50
			surface.DrawOutlinedRect( xx, yy, ww, hh, 2 )
			draw.RoundedBox( 0, xx, yy, ww, hh, Color( 0, 0, 0, alp/2 ) )
			draw.TextShadow( {
				text = self.PrintName,
				pos = { 0, 4 },
				font = "xdeshe_Font3",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255, alp )
			}, 1, alp )
		cam.End3D2D()
		if IsValid( self:GetXDE_US() ) and self:GetXDE_US():IsPlayer() and self:GetXDE_US() != LocalPlayer() then
			local scr = self:WorldSpaceCenter():ToScreen()
			cam.Start2D()
				draw.TextShadow( {
					text = language.GetPhrase( "xdeshe.User" )..": "..self:GetXDE_US():Nick(),
					pos = { math.Round( scr.x ), math.Round( scr.y ) },
					font = "xdeshe_Font2",
					xalign = TEXT_ALIGN_CENTER,
					yalign = TEXT_ALIGN_CENTER,
					color = Color( 255, 255, 255, alp )
				}, 1, alp )
			cam.End2D()
		end
	end
end
