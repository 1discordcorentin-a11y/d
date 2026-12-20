-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_cirno.lua
AddCSLuaFile()

if SERVER then
	util.AddNetworkString( "xdeshe_S2C_Cirno" )
else
	killicon.Add( "sent_she_cirno", "HUD/killicons/9math", Color( 255, 255, 255  ) )
	net.Receive( "xdeshe_S2C_Cirno", function()
		local idx, sta, dat = math.Round( net.ReadFloat() ), math.Round( net.ReadFloat() ), util.JSONToTable( net.ReadString() )
		local ent = Entity( idx )  if !IsValid( ent ) or ent:GetClass() != "sent_she_cirno" then return end
		if sta == 0 then
			if istable( dat ) then ent.GameData = dat  ent.AnswerData = { -1, -1 }
			else ent.GameData = { 0, 0, "", 0, 0, 0 } end
			ent.AnswerType = 0  ent.AnimDelay = 0
		end
		if sta == 1 and istable( dat ) then ent.AnswerData = dat  ent.AnswerType = ( dat[ 3 ] == 0 and 2 or 1 )
			if ent.AnswerType == 2 then ent.AnimDelay = SysTime() +0.5 end
		end
	end )
end
sound.Add( { name = "xdeshe.CirnoYes", channel = CHAN_VOICE, volume = 0.75, level = 80, pitch = 100, sound = "xdeedited/6_correct.wav" } )

ENT.PrintName 		= "#xdeshe.sent_cirno"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
ENT.GameTime 		= 0 //倒计时
ENT.GameData 		= { 0, 0, "", 0, 0, 0 } //问题数,数字1,符号,数字2,答案1,答案2
ENT.AnswerData 		= { -1, -1, 0 } //左答案,右答案,对错
ENT.AnswerType 		= 0
ENT.AnimDelay 		= 0
ENT.SndLvl 			= -1
function ENT:SetupDataTables() self:NetworkVar( "Int", 0, "XDE_ST" ) end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local yaw = math.Round( ( ply:EyeAngles().yaw +180 )/90 )
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 90, yaw*90, 0 ) )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize()
	if CLIENT then self:SetRenderBounds( Vector( -512, -512, -512 ), Vector( 512, 512, 512 ) ) return end
	self:SetModel( "models/hunter/plates/plate4x8.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:SetMaterial( "models/shiny" )
	self:SetXDE_ST( 0 )
	self:DrawShadow( false )
end
function ENT:RefreshData() if self.XDE_Dead then self:Remove() return end
	self.GameTime = 0
	self.GameData = { 0, 0, "", 0, 0, 0 }
	self.AnswerData = { -1, -1, 0 }
	self.AnswerType = 0
	self.AnimDelay = 0
	self.SndLvl = -1
	self:SetXDE_ST( 0 )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
local Snds = {
	"xdeedited/5_180_loop.wav",
	"xdeedited/4_200_loop.wav",
	"xdeedited/3_240_loop.wav",
	"xdeedited/2_300_loop.wav",
	"xdeedited/1_360_loop.wav"
}
function ENT:Cirno()
	local n1, n2 = math.random( 0, 9 ), math.random( 0, 9 )
	local fh = math.random( 0, 1 )
	if fh == 0 then
		local ys = 9-( n1 +n2 )
		if ys <0 then
			if math.random( 0, 1 ) == 0 then n1 = n1 +ys else n2 = n2 +ys end
		end
	else
		local ys = n1 -n2
		if ys < 0 then
			n1 = n1 +math.random( math.abs( ys ), ( n1 +math.abs( ys ) < 9 and math.abs( ys )+9 -( n1 +math.abs( ys ) ) or math.abs( ys ) ) )
			n1 = math.Clamp( n1, 0, 9 )
		end
	end
	local tu = ( fh == 0 and n1 +n2 or n1 -n2 )
	local a1, a2 = math.random( 0, 9 ), math.random( 0, 9 )
	if a1 == tu and a2 == tu then
		if math.random( 0, 1 ) == 0 then a1 = 9 else a2 = 9 end
	elseif a1 != tu and a2 != tu then
		if math.random( 0, 1 ) == 0 then a1 = tu else a2 = tu end
	end
	self.GameData = { self.GameData[ 1 ] +1, n1, fh == 0 and "+" or "-", n2, a1, a2 }
	self.GameTime = CurTime() +( 2 -1.5*math.Clamp( self.GameData[ 1 ]/50, 0, 1 ) )
	net.Start( "xdeshe_S2C_Cirno" ) net.WriteFloat( self:EntIndex() ) net.WriteFloat( 0 )
	net.WriteString( util.TableToJSON( self.GameData ) ) net.Broadcast() self.AnswerType = 1
	if !self.XDESnd or !self.XDESnd:IsPlaying() or self.SndLvl != math.Clamp( math.floor( self.GameData[ 1 ]/10 ), 0, 5 ) then
		if self.XDESnd then self.XDESnd:Stop() self.XDESnd = nil end
		self.SndLvl = math.Clamp( math.floor( self.GameData[ 1 ]/10 ), 0, 4 )
		self.XDESnd = CreateSound( self, Sound( Snds[ self.SndLvl +1 ] ) )
		self.XDESnd:Play() self.XDESnd:ChangeVolume( 0.75 ) self.XDESnd:ChangePitch( 100 )
	end
end
function ENT:OnDuplicated() self:SetXDE_ST( 0 ) end
function ENT:OnRestore() self:SetXDE_ST( 0 ) end
function ENT:OnRemove() if self.XDESnd then self.XDESnd:Stop() end end
function ENT:Use( act )
	if self:GetXDE_ST() == 0 then self:SetXDE_ST( 1 ) self.AnswerType = 0
		if self.XDESnd then self.XDESnd:Stop() end
		self:SetAngles( Angle( 90, math.Round( self:GetAngles().yaw/90 )*90, 0 ) )
	elseif self:GetXDE_ST() == 2 then self:SetXDE_ST( 0 )
		self.GameData = { 0, 0, "", 0, 0, 0 }  self.GameTime = 0
		net.Start( "xdeshe_S2C_Cirno" ) net.WriteFloat( self:EntIndex() ) net.WriteFloat( 0 )
		net.WriteString( util.TableToJSON( self.GameData ) ) net.Broadcast() self.SndLvl = -1
	end
end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if SERVER and self:GetXDE_ST() == 1 then
		local sta = self.AnswerType
		if sta == 0 and self.GameTime <= CurTime() then
			self:Cirno()
		elseif sta == 1 and self.GameTime <= CurTime() then
			local bb1 = self:LocalToWorld( Vector( -64, 0, 128 ) +Vector( -32, -190, -128 ) )
			local bb2 = self:LocalToWorld( Vector( -64, 0, 128 ) +Vector( 159, 190, 168 ) )
			local bba1 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 0, -232, -64 ) )
			local bbb1 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 159, -104, 64 ) )
			local bba2 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 0, -232 +168, -64 ) )
			local bbb2 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 159, 64, 64 ) )
			local val, gdt = false, self.GameData
			local a1, a2, wr = false, false, ( gdt[ 3 ] == "+" and ( gdt[ 2 ] +gdt[ 4 ] ) or ( gdt[ 2 ] -gdt[ 4 ] ) )
			if gdt[ 5 ] != wr then a1 = true end if gdt[ 6 ] != wr then a2 = true end
			if gdt[ 5 ] == 9 then a1 = true  if gdt[ 6 ] != 9 then a2 = false end end
			if gdt[ 6 ] == 9 then a2 = true  if gdt[ 5 ] != 9 then a1 = false end end
			for k, v in pairs( ents.FindInBox( bb1, bb2 ) ) do
				if IsValid( v ) and v:IsPlayer() and v:Alive() then
					if ( v:WorldSpaceCenter():WithinAABox( bba1, bbb1 ) and a1 ) or ( v:WorldSpaceCenter():WithinAABox( bba2, bbb2 ) and a2 ) then
						if !val then val = true end
					elseif v:WorldSpaceCenter():WithinAABox( bb1, bb2 ) then
						hook.Run( "PlayerDeath", v, self, self )
						v:KillSilent()
					end
				end
			end
			net.Start( "xdeshe_S2C_Cirno" ) net.WriteFloat( self:EntIndex() ) net.WriteFloat( 1 )
			net.WriteString( util.TableToJSON( { a1 and 1 or 0, a2 and 1 or 0, val and 1 or 0 } ) ) net.Broadcast()
			if val then
				self:EmitSound( "xdeshe.CirnoYes" )
				self.AnswerType = 0
				self.GameTime = CurTime() +( 1 -0.7*math.Clamp( self.GameData[ 1 ]/50, 0, 1 ) )
			else
				self:SetXDE_ST( 2 )
				self.GameTime = CurTime() +10
				if self.XDESnd then self.XDESnd:Stop() self.XDESnd = nil end
			end
		end
	elseif SERVER and self:GetXDE_ST() == 2 and self.GameTime <= CurTime() then self:SetXDE_ST( 0 )
		self.GameData = { 0, 0, "", 0, 0, 0 }  self.GameTime = 0
		net.Start( "xdeshe_S2C_Cirno" ) net.WriteFloat( self:EntIndex() ) net.WriteFloat( 0 )
		net.WriteString( util.TableToJSON( self.GameData ) ) net.Broadcast()
	end
	return true
end
if SERVER then return end
local Mats = {
	xdeshe_OnceMat( "xdeedited/31.png" ),
	xdeshe_OnceMat( "xdeedited/33.png" ),
	xdeshe_OnceMat( "xdeedited/34.png" ),
	xdeshe_OnceMat( "xdeedited/36.png" ),
	xdeshe_OnceMat( "xdeedited/32.png" )
}
function ENT:Draw()
	local pp, aa = LocalToWorld( Vector( -64, 0, 128 ), Angle( 90, 0, 0 ), self:GetPos(), self:GetAngles() )
	render.SetColorMaterial() local sta, dat = self:GetXDE_ST(), self.GameData
	render.DrawWireframeBox( pp, aa, Vector( -168, -190, -31 ), Vector( 128, 190, 159 ), Color( 0, 0, 0 ), true )
	local p2, a2 = LocalToWorld( Vector( 0, 0, 0 ), Angle( 0, 90, 0 ), self:GetPos(), self:GetAngles() )
	cam.Start3D2D( p2, a2, 0.1 )
		render.SetColorMaterial()
		draw.RoundedBox( 0, -190*10, -95*10, 190*2*10, 190*10, Color( 0, 0, 0, 128 ) )
		if sta == 0 then
			draw.Text( {
				text = language.GetPhrase( "xdeshe.Cirno1" ),
				pos = { -184*10, -80*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_LEFT,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = language.GetPhrase( "xdeshe.Cirno2" ),
				pos = { -184*10, -60*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_LEFT,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.NoTexture()
			surface.SetDrawColor( 255, 255, 255 )
			draw.Text( {
				text = language.GetPhrase( "xdeshe.Cirno3" ),
				pos = { 0, -24*10 },
				font = "xdeshe_Font7",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = language.GetPhrase( "xdeshe.Cirno4" ),
				pos = { 0, -12*10 },
				font = "xdeshe_Font7",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = language.GetPhrase( "xdeshe.Cirno5" ),
				pos = { 0, 0*10 },
				font = "xdeshe_Font7",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = language.GetPhrase( "xdeshe.Cirno6" ),
				pos = { 0, 12*10 },
				font = "xdeshe_Font7",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = language.GetPhrase( "xdeshe.Cirno7" ),
				pos = { 0, 24*10 },
				font = "xdeshe_Font7",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.TextShadow( {
				text = language.GetPhrase( "xdeshe.Cirno8" ),
				pos = { 0, 60*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255 -math.abs( math.cos( SysTime()*2 ) )*255, 255, 255, 255 )
			}, 2, 255 )
			surface.SetMaterial( Mats[ 4 ] )
			surface.DrawTexturedRectRotated( 150*10, -60*10, 362/6*10, 338/6*10, math.cos( SysTime()*4 )*5 )
		elseif sta == 1 and self.GameData[ 3 ] != "" then
			draw.Text( {
				text = language.GetPhrase( "xdeshe.CirnoQ" )..": "..dat[ 1 ],
				pos = { 0, -66*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
		elseif sta == 2 then
			draw.Text( {
				text = language.GetPhrase( "xdeshe.CirnoO" ),
				pos = { 96*10, 0 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = language.GetPhrase( "xdeshe.CirnoS" )..": "..( dat[ 1 ] -1 ),
				pos = { 96*10, 32*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
		end
		if sta > 0 then
			draw.Text( {
				text = dat[ 2 ],
				pos = { -144*10, -16*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = dat[ 3 ],
				pos = { -120*10, -16*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = dat[ 4 ],
				pos = { -96*10, -16*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.Text( {
				text = "=   ?",
				pos = { -60*10, -16*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255 )
			} )
			draw.NoTexture()
			surface.SetDrawColor( 0, 0, 0 ) xdeshe_Circle( -144*10, 52*10, 26*10, 48 )
			local a1, a2 = self.AnswerData[ 1 ], self.AnswerData[ 2 ]
			surface.SetDrawColor( a1 == -1 and Color( 255, 255, 255 ) or ( a1 == 1 and Color( 0, 255, 0 ) or Color( 255, 0, 0 ) ) )
			if a1 != -1 and self.GameData[ 5 ] == 9 then surface.SetDrawColor( Color( 0, 225, 0 ) ) end xdeshe_Circle( -144*10, 52*10, 24*10, 48 )
			surface.SetDrawColor( 0, 0, 0 ) xdeshe_Circle( -48*10, 52*10, 26*10, 48 )
			surface.SetDrawColor( a2 == -1 and Color( 255, 255, 255 ) or ( a2 == 1 and Color( 0, 255, 0 ) or Color( 255, 0, 0 ) ) )
			if a2 != -1 and self.GameData[ 6 ] == 9 then surface.SetDrawColor( Color( 0, 225, 0 ) ) end  xdeshe_Circle( -48*10, 52*10, 24*10, 48 )
			draw.TextShadow( {
				text = dat[ 5 ],
				pos = { -144*10, 52*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 0, 0, 0 )
			}, 1, 255 )
			draw.TextShadow( {
				text = dat[ 6 ],
				pos = { -48*10, 52*10 },
				font = "xdeshe_Font8",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 0, 0, 0 )
			}, 1, 255 )
		end
	cam.End3D2D()
	if sta != 0 then
		local down = ( self.AnswerType == 2 and 1- math.Clamp( ( self.AnimDelay -SysTime() )/0.5, 0, 1 ) or 0 ) //倒地
		local yess = ( self.AnswerType == 1 and down == 0 ) //笑颜
		local wave = yess and math.abs( math.sin( SysTime()*20 ) ) or 0 //摇翅
		local p3, a3 = LocalToWorld( Vector( down*120 +10, down*240, 0 ), Angle( 0, 90 -down*60, 0 ), self:GetPos(), self:GetAngles() )
		if down != 1 then
			cam.Start3D2D( p3, a3, 0.7 )
				surface.SetMaterial( Mats[ 1 ] ) surface.SetDrawColor( 255, 255, 255 )
				surface.DrawTexturedRectRotated( -175 +360 -wave*30, -70 +220 -168/2, 240/2, 268/2, -30 +30*wave )
				surface.SetMaterial( Mats[ 5 ] ) surface.SetDrawColor( 255, 255, 255 )
				surface.DrawTexturedRectRotated( -175 +230 +wave*30, -70 +190 -168/2, 240/2, 268/2, 0 -30*wave )
				surface.SetMaterial( Mats[ 2 ] ) surface.SetDrawColor( 255, 255, 255 )
				surface.DrawTexturedRectRotated( -190 +300, -95 +190, 277/2, 178/2, 0 )
				if yess then
					surface.SetMaterial( Mats[ 4 ] ) surface.SetDrawColor( 255, 255, 255 )
					surface.DrawTexturedRectRotated( -175 +290, -95 +180 -168/2, 362/2, 338/2, 0 )
				else
					surface.SetMaterial( Mats[ 3 ] ) surface.SetDrawColor( 255, 255, 255 )
					surface.DrawTexturedRectRotated( -175 +300, -95 +190 -168/2, 356/2, 359/2, 0 )
				end
			cam.End3D2D()
		end
	end
	if sta == 1 then
		local pp2, aa2 = LocalToWorld( Vector( -64, 84, 100 ), Angle( 90, 0, 0 ), self:GetPos(), self:GetAngles() )
		local pp3, aa3 = LocalToWorld( Vector( -64, -84, 100 ), Angle( 90, 0, 0 ), self:GetPos(), self:GetAngles() )
		local pa1, pa2 = ( pp3 -Vector( 0, 0, 128 ) ):ToScreen(), ( pp2 -Vector( 0, 0, 128 ) ):ToScreen()
		local bb1 = self:LocalToWorld( Vector( -64, 0, 128 ) +Vector( -32, -190, -128 ) )
		local bb2 = self:LocalToWorld( Vector( -64, 0, 128 ) +Vector( 159, 190, 168 ) )
		if LocalPlayer():WorldSpaceCenter():WithinAABox( bb1, bb2 ) then
			local bba1 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 0, -232, -64 ) )
			local bbb1 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 159, -104, 64 ) )
			local bba2 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 0, -232 +168, -64 ) )
			local bbb2 = self:LocalToWorld( Vector( -64, 84, 100 ) +Vector( 159, 64, 64 ) )
			local a1, a2 = self.AnswerData[ 2 ], self.AnswerData[ 1 ]
			local c1 = ( a1 == -1 and ( LocalPlayer():WorldSpaceCenter():WithinAABox( bba2, bbb2 ) and Color( 255, 255, 255 ) or Color( 0, 0, 0 ) ) or ( a1 == 1 and Color( 0, 255, 0 ) or Color( 255, 0, 0 ) ) )
			if a2 != -1 and self.GameData[ 6 ] == 9 then c1 = Color( 0, 225, 0 ) end
			local c2 = ( a2 == -1 and ( LocalPlayer():WorldSpaceCenter():WithinAABox( bba1, bbb1 ) and Color( 255, 255, 255 ) or Color( 0, 0, 0 ) ) or ( a2 == 1 and Color( 0, 255, 0 ) or Color( 255, 0, 0 ) ) )
			if a1 != -1 and self.GameData[ 5 ] == 9 then c2 = Color( 0, 225, 0 ) end
			c1 = Color( c1.r, c1.g, c1.b, 64 )  c2 = Color( c2.r, c2.g, c2.b, 64 )
			render.DrawBox( pp2, aa2, Vector( -64, -64, 155 ), Vector( 64, 64, 159 ), c1, true )
			render.DrawWireframeBox( pp2, aa2, Vector( -64, -64, 155 ), Vector( 64, 64, 159 ), Color( 0, 0, 0 ), true )
			render.DrawBox( pp3, aa3, Vector( -64, -64, 155 ), Vector( 64, 64, 159 ), c2, true )
			render.DrawWireframeBox( pp3, aa3, Vector( -64, -64, 155 ), Vector( 64, 64, 159 ), Color( 0, 0, 0 ), true )
			cam.Start2D()
				draw.Text( {
					text = dat[ 5 ],
					pos = { pa1.x, pa1.y },
					font = "xdeshe_Font7",
					xalign = TEXT_ALIGN_CENTER,
					yalign = TEXT_ALIGN_CENTER,
					color = c2
				} )
				draw.Text( {
					text = dat[ 6 ],
					pos = { pa2.x, pa2.y },
					font = "xdeshe_Font7",
					xalign = TEXT_ALIGN_CENTER,
					yalign = TEXT_ALIGN_CENTER,
					color = c1
				} )
			cam.End2D()
		end
	end
end
