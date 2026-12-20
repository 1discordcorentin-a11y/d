-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_tray.lua
AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_tray"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
ENT.XDE_NextUse 	= 0
ENT.XDE_FruitEnt 	= {}
ENT.XDE_Seen        = false
ENT.XDE_Lerp        = 0
ENT.XDE_FixPos 		= Vector( 0, 0, 20 )

function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "XDE_Type" )
	self:NetworkVar( "Float", 0, "XDE_Water" )
	self:NetworkVar( "Float", 1, "XDE_Fertile" )
	self:NetworkVar( "Float", 2, "XDE_Growth" )
	self:NetworkVar( "Float", 3, "XDE_Health" )
	self:NetworkVar( "Float", 4, "XDE_Rate" )
	self:NetworkVar( "Entity", 0, "XDE_Plant" )
	self:NetworkVar( "Int", 0, "XDE_Ground" )
	if CLIENT then return end
	self:NetworkVarNotify( "XDE_Water", function( self, name, old, new )
		if old == new or self:GetXDE_Type() == "_" then return end
		self:CheckStatus()
	end )
	self:NetworkVarNotify( "XDE_Fertile", function( self, name, old, new )
		if old == new or self:GetXDE_Type() == "_" then return end
		self:CheckStatus()
	end )
	self:NetworkVarNotify( "XDE_Type", function( self, name, old, new )
		if old == new then return end self:SetXDE_Rate( 0 )
		if new == "_" then
			self:SetXDE_Health( 0 ) self:SetXDE_Growth( 0 ) self:SetSkin( 1 )
			if IsValid( self:GetXDE_Plant() ) then self:GetXDE_Plant():Remove() end
			for k, v in pairs( self.XDE_FruitEnt ) do if IsValid( v ) then v:Remove() end end
			if self:GetXDE_Ground() > 0 then self:Remove() end
			if old != "" then xdeshe_BroadEffect( "xdeshe_dirt", { Origin = self:WorldSpaceCenter() +self:GetUp()*16 } ) end
		end
	end )
	self:NetworkVarNotify( "XDE_Growth", function( self, name, old, new )
		if old == new or !IsValid( self:GetXDE_Plant() ) or self:GetXDE_Type() == "_" then return end
		local dat = xdegd.ItemGet( self:GetXDE_Type() )  if !istable( dat ) or !dat.Seed then return end
		local gro = math.Clamp( ( new/dat.Growth ), 0, 1 )  local siz = dat.MaxSize*gro
		self:GetXDE_Plant():SetModelScale( siz, 0.5 )
		if gro >= 0.5 then self:GetXDE_Plant():DrawShadow( true ) end
		self:GetXDE_Plant():SetPos( self:LocalToWorld( self.XDE_FixPos +( dat.FixPos or Vector( 0, 0, 0 ) )*siz ) )
	end )
	self:NetworkVarNotify( "XDE_Health", function( self, name, old, new )
		if old == new or !IsValid( self:GetXDE_Plant() ) then return end
		if old == new or self:GetXDE_Type() == "_" then return end
		local dat = xdegd.ItemGet( self:GetXDE_Type() )  if !istable( dat ) or !dat.Seed then return end
		local hp = math.Clamp( ( self:GetXDE_Health()/100 ), 0, 1 )
		self:GetXDE_Plant():SetColor( Color( 255, 255*hp, 255*hp ) )
	end )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:SetModel( "models/props_foliage/mall_pot_large01.mdl" )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize()
	if CLIENT then
		self:SetRenderBounds( Vector( -128, -128, -128 ), Vector( 128, 128, 128 ) )
		return
	end
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetMass(100)
		phys:AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
		phys:AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
		phys:Wake()
	end
	
	self:SetXDE_Type( "_" ) self:SetXDE_Water( 0 ) self:SetXDE_Fertile( 0 )
	self:SetXDE_Growth( 0 ) self:SetXDE_Health( 0 ) self:SetXDE_Rate( 0 )
	self:SetTrigger( true ) self:SetSkin( 1 )
end
function ENT:RefreshData()
	self:SetXDE_Water( 0 ) self:SetXDE_Fertile( 0 )
	self:SetXDE_Growth( 0 ) self:SetXDE_Health( 0 ) self:SetXDE_Rate( 0 )
	self:SetSkin( 1 ) self.XDE_FruitEnt = {}  self.XDE_NextUse = 0
end
function ENT:CheckStatus()
	local dat = xdegd.ItemGet( self:GetXDE_Type() )  if !istable( dat ) or !dat.Seed then return end
	local wa1, wa2 = ( self:GetXDE_Water() > dat.WaterNeed[ 1 ] ), ( self:GetXDE_Water() > dat.WaterNeed[ 2 ] )
	local fe1, fe2 = ( self:GetXDE_Fertile() > dat.FertileNeed[ 1 ] ), ( self:GetXDE_Fertile() > dat.FertileNeed[ 2 ] )

	if !wa1 then if self:GetSkin() != 0 then self:SetSkin( 0 ) end
	else if self:GetSkin() != 1 then self:SetSkin( 1 ) end end
	local dar, col = wa2 and 0.5 or 1, Color( 255, 255, 255 )
	if !fe1 then col = Color( 255*dar, 255*dar, 192*dar )
	elseif fe2 then col = Color( 255*dar, 192*dar, 192*dar )
	else col = Color( 255*dar, 255*dar, 255*dar ) end
	if self:GetColor() != col then self:SetColor( col ) end
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:GetOverlayText()
	local txt, cc0 = "", "<color=255,255,255>"
	local dat = xdegd.ItemGet( self:GetXDE_Type() )
	local cc1, cc2 = cc0, cc0
	if istable( dat ) and dat.Seed then
		local wt = ( self:GetXDE_Water() < dat.WaterNeed[ 1 ] or self:GetXDE_Water() > dat.WaterNeed[ 2 ] )
		local ft = ( self:GetXDE_Fertile() < dat.FertileNeed[ 1 ] or self:GetXDE_Fertile() > dat.FertileNeed[ 2 ] )
		cc1 = wt and "<color=255,0,0>" or "<color=255,255,255>"
		cc2 = ft and "<color=255,0,0>" or "<color=255,255,255>"
		cc0 = ( self:GetXDE_Water() >= dat.WaterNeed[ 1 ] and self:GetXDE_Fertile() <= dat.FertileNeed[ 2 ] ) and "<color=255,255,255>" or "<color=255,0,0>"
		local cc3 = ( wt or ft ) and "<color=255,0,0,255>" or "<color=255,255,255>"
		txt = txt.."<color=255,255,255><font=xdeshe_Font4>"..dat.Name.."</font></color>"
		txt = txt.."\n"..language.GetPhrase( "xdeshe.GDGrowth" ).."  -  "..cc0..math.Round( math.Clamp( ( self:GetXDE_Growth()/dat.Growth ), 0, 1 )*100 ).."%</color>"
		txt = txt.."\n"..language.GetPhrase( "xdeshe.Health" ).."  -  "..cc3..math.Round( self:GetXDE_Health() ).."%</color>"
	end
	txt = txt.."\n"..language.GetPhrase( "xdeshe.GDWater" ).."  -  "..cc1..math.Round( self:GetXDE_Water() ).."%</color>"
	txt = txt.."\n"..language.GetPhrase( "xdeshe.GDFertile" ).."  -  "..cc2..math.Round( self:GetXDE_Fertile() ).."%</color>"
	return txt
end
function ENT:StartTouch( ent )
	if !IsValid( ent ) or self.XDE_NextUse > CurTime() or ent:GetClass() != "sent_she_xdegd" or ent.XDE_Used or self:GetXDE_Ground() > 0 then return end
	local dat = xdegd.ItemGet( ent:GetXDE_DT() )  if !istable( dat ) then return end local cls = ent:GetXDE_DT()
	if dat.Seed and self:GetXDE_Type() == "_" then ent.XDE_Used = true
		xdeshe_BroadEffect( "xdeshe_dirt", { Origin = self:WorldSpaceCenter() +self:GetUp()*16 } )
		self:SetXDE_Type( cls ) self:SetXDE_Health( 100 )
		local pla = ents.Create( "base_anim" )  pla:SetModel( dat.Seed ) self:SetXDE_Plant( pla )
		pla:SetAngles( self:WorldToLocalAngles( Angle( 0, math.random( 0, 360 ), 0 ) ) )
		pla:SetOwner( self ) pla:SetParent( self ) pla:Spawn() pla:Activate()
		pla:SetModelScale( 0.01 ) pla:SetRenderMode( RENDERMODE_TRANSADD )
		pla:SetPos( self:LocalToWorld( Vector( 0, 0, 20 ) +( dat.FixPos or Vector( 0, 0, 0 ) )*0.01 ) )
		self:DeleteOnRemove( pla ) ent:Remove()
		//timer.Simple( 0.1, function()
		//	self:SetXDE_Growth( dat.Growth ) self:SetXDE_Water( dat.WaterNeed[ 2 ] ) self:SetXDE_Fertile( dat.FertileNeed[ 2 ] )
		//end )
	end
end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.25
	if !act:IsPlayer() or !act:Alive() then return end
	if act:KeyDown( IN_SPEED ) then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
	else
		if act:KeyDown( IN_RELOAD ) and self:GetXDE_Type() != "_" then self:SetXDE_Type( "_" ) end
	end
end
function ENT:Think()
	if CLIENT then
		self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return true end
        if self.XDE_Seen != self:BeingLookedAtByLocalPlayer() then
            self.XDE_Seen = self:BeingLookedAtByLocalPlayer()  self.XDE_Lerp = SysTime() +0.2
        end
		if self:BeingLookedAtByLocalPlayer() and IsValid( self:GetXDE_Plant() ) then
			halo.Add( { self:GetXDE_Plant() }, Color( 0, 255, 0 ), 1, 1, 1 )
		end
	else
		local dat = xdegd.ItemGet( self:GetXDE_Type() )
		if self:GetXDE_Water() > 0 then
			self:SetXDE_Water( math.Clamp( self:GetXDE_Water() -( self:WaterLevel() > 0 and -self:WaterLevel()/2 or math.Rand( 0, 0.4 ) ), 0, 100 ) )
		end
		if self:GetXDE_Fertile() > 0 then
			self:SetXDE_Fertile( math.Clamp( self:GetXDE_Fertile() -math.Rand( 0, 0.2 ), 0, 100 ) )
		end
		if istable( dat ) and dat.Seed and self:GetXDE_Health() > 0 then
			if !IsValid( self:GetXDE_Plant() ) then self:SetXDE_Type( "_" ) return true end
			local sp1 = ( self:GetXDE_Water() < dat.WaterNeed[ 1 ] and 0 or math.Clamp( ( self:GetXDE_Water()-dat.WaterNeed[ 1 ] )/dat.WaterNeed[ 2 ], 0, 1 ) )
			local sp2 = math.Clamp( ( self:GetXDE_Fertile()-dat.FertileNeed[ 1 ] )/dat.FertileNeed[ 2 ], 0, 1 )
			if self:GetXDE_Water() >= dat.WaterNeed[ 1 ] and self:GetXDE_Fertile() <= dat.FertileNeed[ 2 ] then
				self:SetXDE_Growth( math.Clamp( self:GetXDE_Growth() +sp1 +sp2, 0, dat.Growth ) )
				local rat = math.Round( ( sp1 +sp2 )*( xdegd.dirts[ self:GetXDE_Ground() ] or 1 ), 1 )
				self:SetXDE_Rate( rat )
			elseif self:GetXDE_Rate() > 0 then self:SetXDE_Rate( 0 ) end
			if self:GetXDE_Water() > dat.WaterNeed[ 2 ] or self:GetXDE_Fertile() > dat.FertileNeed[ 2 ] or self:WaterLevel() > 2 or self:IsOnFire()
			or self:GetXDE_Water() < dat.WaterNeed[ 1 ] then
				local ht1 = math.Clamp( ( self:GetXDE_Water()-dat.WaterNeed[ 2 ] )/( 100-dat.WaterNeed[ 2 ] ), 0, 1 )/4
				local ht2 = math.Clamp( ( self:GetXDE_Fertile()-dat.FertileNeed[ 2 ] )/( 100-dat.FertileNeed[ 2 ] ), 0, 1 )/4
				local ht3 = math.Clamp( ( dat.WaterNeed[ 1 ]-self:GetXDE_Water() )/dat.WaterNeed[ 1 ], 0, 1 )/4
				local ht4 = ( math.max( ( self:WaterLevel() -2 )*8, 0 ) +( self:IsOnFire() and 16 or 0 ) )
				self:SetXDE_Health( math.Clamp( self:GetXDE_Health() -math.Rand( 0, ht1 +ht2 +ht3 +ht4 ), 0, 100 ) )
			elseif self:GetXDE_Rate() > 0 and self:GetXDE_Growth() < dat.Growth then
				self:SetXDE_Health( math.Clamp( self:GetXDE_Health() +math.Rand( 0, self:GetXDE_Rate()/4 ), 0, 100 ) )
			end
			if self:GetXDE_Growth() >= dat.Growth and self:GetXDE_Fertile() >= dat.FertileNeed[ 1 ] and math.random( 1, dat.FruitRate ) == 1 then
				local da2 = xdegd.ItemGet( dat.FruitName )
				if istable( da2 ) then
					for k, v in RandomPairs( dat.FruitPos ) do
						local pos = self:GetXDE_Plant():LocalToWorld( v )
						if IsValid( self.XDE_FruitEnt[ k ] ) or !util.IsInWorld( pos ) then continue end
						local ent = xdegd.ItemSpawn( dat.FruitName, pos, self:GetXDE_Plant():LocalToWorldAngles( Angle( 0, math.random( 0, 360 ), 0 ) +( dat.FixAng or Angle( 0, 0, 0 ) ) ) )
						if IsValid( ent ) then
							ent:SetParent( self )
							ent.XDE_Place = k
							self.XDE_FruitEnt[ k ] = ent
							self:DeleteOnRemove( ent )
						end
						break
					end
				end
			end
		end
		self:NextThink( CurTime() +1 )
	end
	return true
end
function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed >= 300 and "Pottery.ImpactHard" or "Pottery.ImpactSoft" )
	end
end
if SERVER then return end
function ENT:Draw()
	self:DrawModel()
    if self.XDE_Seen or self.XDE_Lerp > SysTime() then
        local ler = math.Clamp( ( self.XDE_Lerp -SysTime() )/0.2, 0, 1 )
        if self.XDE_Seen then ler = 1-ler end
        local pos = self:WorldSpaceCenter():ToScreen()  local txt = self:GetOverlayText()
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
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) <= 256^2 then
		local alp = math.Clamp( 1 -( LocalPlayer():GetPos():DistToSqr( self:GetPos() ) )/( 256^2 ), 0, 1 )*128
		local co2, txt = Color( 255, 255, 255 ), language.GetPhrase( "xdeshe.Empty" )
		local dat = xdegd.ItemGet( self:GetXDE_Type() )
		if istable( dat ) and dat.FruitName and xdegd.ItemGet( dat.FruitName ) then
			txt = xdegd.ItemGet( dat.FruitName ).Name
			local gro = math.Clamp( ( self:GetXDE_Health()/100 ), 0, 1 )
			co2 = Color( 255, 255*gro, 255*gro )
		end
		if !LocalPlayer():ShouldDrawLocalPlayer() then
			local p1, a1 = ( self:GetPos() ), self:GetAngles()
			local yy = ( ( self:GetPos() ) -LocalPlayer():GetPos() ):Angle().yaw
			local p2, a2 = LocalToWorld( Vector( 0, 0, 72 ), Angle( 0, yy -90, 90 ), p1, Angle( 0, 0, 0 ) )
			cam.Start3D2D( p2, a2, 0.1 )
			cam.IgnoreZ( true )
				draw.TextShadow( {
					text = txt,
					pos = { 0, 24*10 },
					font = "xdeshe_Font9",
					xalign = TEXT_ALIGN_CENTER,
					yalign = TEXT_ALIGN_CENTER,
					color = Color( co2.r, co2.g, co2.b, alp )
				}, 1, alp )
				if istable( dat ) then
					local gro = math.Clamp( ( self:GetXDE_Growth()/dat.Growth ), 0, 1 )
					draw.TextShadow( {
						text = gro >= 1 and language.GetPhrase( "xdeshe.GDGrown" ) or language.GetPhrase( "xdeshe.GDSpeed" )..": "..math.Round( self:GetXDE_Rate(), 1 ),
						pos = { 0, 30*10 },
						font = "xdeshe_Font10",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( co2.r, co2.g, co2.b, alp )
					}, 1, alp )
				end
			cam.IgnoreZ( false )
			cam.End3D2D()
		end
		if GetConVar( "developer" ):GetInt() > 0 and istable( dat ) and istable( dat.FruitPos ) and IsValid( self:GetXDE_Plant() ) and !table.IsEmpty( dat.FruitPos ) then
			render.SetColorMaterial()
			for k, v in pairs( dat.FruitPos ) do
				local pos = self:GetXDE_Plant():LocalToWorld( v )
				render.DrawWireframeSphere( pos, 2, 6, 6, Color( dat.Color.r, dat.Color.g, dat.Color.b, alp ) )
				cam.Start2D()
				cam.IgnoreZ( true )
					pos = pos:ToScreen()
					draw.TextShadow( {
						text = tostring( k ),
						pos = { pos.x, pos.y },
						font = "xdeshe_Font2",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( 255, 255, 255, alp )
					}, 1, alp )
				cam.IgnoreZ( false )
				cam.End2D()
			end
		end
	end
end
