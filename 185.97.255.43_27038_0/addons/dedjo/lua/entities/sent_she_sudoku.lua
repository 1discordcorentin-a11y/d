-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_sudoku.lua
if CLIENT then
	net.Receive( "xdeshe_S2C_Sudoku", function()
		local ent, pos, num = net.ReadEntity(), net.ReadFloat(), net.ReadFloat()
		pos = math.Round( pos or 0 )  num = math.Round( num or 0 )
		if IsValid( ent ) and ent:GetClass() == "sent_she_sudoku" then
			ent.XDE_DataCL[ pos ] = num
		end
	end )
	net.Receive( "xdeshe_S2C_SudokuFull", function()
		local ent = net.ReadEntity()
		local str = net.ReadString()
		if not str or str == "" then return end
		local ful = util.JSONToTable( str )
		if IsValid( ent ) and ent:GetClass() == "sent_she_sudoku" and istable( ful ) then
			ent.XDE_DataCL = ful
		end
	end )
else
	util.AddNetworkString( "xdeshe_S2C_Sudoku" ) 
	util.AddNetworkString( "xdeshe_S2C_SudokuFull" ) 
	util.AddNetworkString( "xdeshe_C2S_SudokuNeed" )
	
	net.Receive( "xdeshe_C2S_SudokuNeed", function( len, ply )
		if not IsValid( ply ) then return end
		-- Защита от флуда: строгий кулдаун в 1.5 секунды для предотвращения сетевого спама
		if ( ply.XDE_Cool or 0 ) > CurTime() then return end 
		ply.XDE_Cool = CurTime() + 1.5
		
		local ent = net.ReadEntity()
		if IsValid( ent ) and ent:GetClass() == "sent_she_sudoku" and ent.XDE_DataTM then
			net.Start( "xdeshe_S2C_SudokuFull" )
			net.WriteEntity( ent )
			net.WriteString( util.TableToJSON( ent.XDE_DataTM ) or "[]" )
			net.Send( ply )
		end
	end )
end
xdesd_diffs = { "xdeshe.Sudoku6", "xdeshe.Sudoku7", "xdeshe.Sudoku8", "xdeshe.Sudoku9" }  xdesd_blnks = { 43, 48, 53, 57 }
xdesd_base = {1,2,3,4,5,6,7,8,9,4,5,6,7,8,9,1,2,3,7,8,9,1,2,3,4,5,6,2,3,1,5,6,4,8,9,7,5,6,4,8,9,7,2,3,1,8,9,7,2,3,1,5,6,4,3,1,2,6,4,5,9,7,8,6,4,5,9,7,8,3,1,2,9,7,8,3,1,2,6,4,5}

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_sudoku"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
if CLIENT then
	ENT.XDE_Lerp 		= 0
	ENT.XDE_DataCL 		= {}
else
	ENT.NextUse 		= 0
	ENT.XDE_DataSV 		= {}
	ENT.XDE_DataTM 		= {}
end
function ENT:SetupDataTables()
	self:NetworkVar( "Int", 1, "XDE_DF" )		--难度
	self:NetworkVar( "Int", 2, "XDE_NM" )		--选择数字
	self:NetworkVar( "Int", 3, "XDE_TM" )		--游戏时间
	self:NetworkVar( "Bool", 0, "XDE_PS" )		--暂停
	self:NetworkVar( "Bool", 1, "XDE_FN" )		--是否完成
	self:NetworkVar( "Bool", 2, "XDE_NG" )		--新游戏
	self:NetworkVar( "Entity", 0, "XDE_OW" )	--主人
	if CLIENT then
		self:NetworkVarNotify( "XDE_NG", function( self, name, old, new )
			if old == new then return end
			self.XDE_Lerp = SysTime() +0.25
		end )
	else
		self:NetworkVarNotify( "XDE_DF", function( self, name, old, new )
			if old == new or new == 0 then return end
			self:SetXDE_NM( 0 ) self:SetXDE_PS( false ) self:SetXDE_TM( 0 )
			self:SetXDE_FN( false ) self:SetXDE_NG( false )
			self:XDESD_Generate( new )
			self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
		end )
		self:NetworkVarNotify( "XDE_PS", function( self, name, old, new )
			self:NextThink( CurTime() +1 )
			self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
		end )
	end
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +tr.HitNormal )
	ent:SetAngles( Angle( 45, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:SetXDE_OW( ply )
	xdeshe_HelperNote( ply, "sent_sudoku", { "#xdeshe.Sudoku1" } )
	
	return ent
end
function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/hunter/plates/plate1x2.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetUseType( SIMPLE_USE )
	self:DrawShadow( false )
	self:SetRenderMode( RENDERMODE_WORLDGLOW )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false )
	self:SetMaterial( "phoenix_storms/fender_white" )
	if self:GetXDE_DF() == 0 then self:SetXDE_DF( 2 ) end
end
function ENT:RefreshData() self.NextUse = 0 end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:OnTakeDamage( dmg )
	self:TakePhysicsDamage( dmg ) self:RemoveAllDecals()
	if !IsValid( dmg:GetAttacker() ) or !dmg:GetAttacker():IsPlayer() then return end
	self:TouchBoard( dmg:GetDamagePosition() )
end
function ENT:Use( act )
	if !IsValid( act ) or !act:IsPlayer() or !act:Alive() or act:GetUseEntity() != self then return end
	self:TouchBoard( act:GetEyeTrace().HitPos )
end
function ENT:Think()
	if CLIENT then
		-- Исправление клиентского спама: устанавливаем корректную частоту обновления хука
		self:SetNextClientThink( CurTime() + 0.5 )
		self:NextThink( CurTime() + 0.5 )
		if table.IsEmpty( self.XDE_DataCL ) then
			if ( self.XDE_CoolCL or 0 ) < CurTime() then
				self.XDE_CoolCL = CurTime() + 1.5
				net.Start( "xdeshe_C2S_SudokuNeed" )
				net.WriteEntity( self )
				net.SendToServer()
			end
		end
	else
		self:NextThink( CurTime() + 1 )
		if not self:GetXDE_PS() and not self:GetXDE_FN() then
			self:SetXDE_TM( math.min( 86400, self:GetXDE_TM() + 1 ) )
		end
	end
	return true
end
function ENT:XDESD_GetCube( xx, yy ) --坐标得到数字
	return xx +( yy -1 )*9
end
function ENT:XDESD_GetPos( num ) --数字得到坐标
	local shu = ( math.ceil( num/9 )-1 )
	local heng = math.ceil( num -shu*9 )
	return heng, shu+1
end
function ENT:XDESD_Heng( num ) --横行所有数字
	local shu = ( math.ceil( num/9 )-1 )*9
	return { shu +1, shu+2, shu+3, shu+4, shu+5, shu+6, shu+7, shu+8, shu+9 } --别看了,使山
end
function ENT:XDESD_Shu( num ) --竖行所有数字
	local shu = ( math.ceil( num/9 )-1 )*9  local heng = num -shu
	return { heng, heng+9, heng+18, heng+27, heng+36, heng+45, heng+54, heng+63, heng+72 }
end
function ENT:XDESD_Cube( num ) --九宫格所有数字
	local shu = ( math.ceil( num/9 )-1 )*9
	local heng = math.ceil( ( num -shu )/3 )
	shu = math.ceil( math.ceil( ( shu +1 )/9 )/3 )
	local star = 1 +( heng-1 )*3 +( shu-1 )*27
	return { star, star+1, star+2, star+9, star+10, star+11, star+18, star+19, star+20 }
end
function ENT:XDESD_Rule( num ) --范围格所有数字
	local shu = ( math.ceil( num/9 )-1 )*9  local heng = num -shu  local tb = {}
	table.Add( tb, { shu +1, shu+2, shu+3, shu+4, shu+5, shu+6, shu+7, shu+8, shu+9 } )
	table.Add( tb, { heng, heng+9, heng+18, heng+27, heng+36, heng+45, heng+54, heng+63, heng+72 } )
	heng = math.ceil( heng/3 )  shu = math.ceil( math.ceil( ( shu +1 )/9 )/3 )
	local star = 1 +( heng-1 )*3 +( shu-1 )*27
	table.Add( tb, { star, star+1, star+2, star+9, star+10, star+11, star+18, star+19, star+20 } )
	return tb
end
function ENT:XDESD_Generate( dif ) --生成数独
	if CLIENT then return end --难度越高空越多,且洗牌次数更多
	local tab = { 1, 2, 3, 4, 5, 6, 7, 8, 9 }  table.Shuffle( tab )
	local base = table.Copy( xdesd_base )
	for k, v in pairs( base ) do self.XDE_DataSV[ k ] = tab[ base[ v ] ] end --混淆基本表
	for i=1, dif*6 do
		local heng = 1 +math.random( 0, 2 )*3
		local num1 = heng +math.random( 0, 8 )*9
		local tb1 = { self.XDE_DataSV[ num1 ], self.XDE_DataSV[ num1+1 ], self.XDE_DataSV[ num1+2 ] }
		local ttt = { [ tb1[ 1 ] ] = 0, [ tb1[ 2 ] ] = 0, [ tb1[ 3 ] ] = 0 }
		for k, v in RandomPairs( { 0, 1, 2, 3, 4, 5, 6, 7 } ) do
			local num3 = heng +v*9
			if ttt[ self.XDE_DataSV[ num3 ] ] and ttt[ self.XDE_DataSV[ num3+1 ] ] and ttt[ self.XDE_DataSV[ num3+2 ] ] then
				num2 = num3  break
			end
		end if num2 == 0 then continue end
		local tb2 = { self.XDE_DataSV[ num2 ], self.XDE_DataSV[ num2+1 ], self.XDE_DataSV[ num2+2 ] }
		local tb3 = table.Copy( tb1 )
		self.XDE_DataSV[ num1 ] = tb2[ 1 ]  self.XDE_DataSV[ num1+1 ] = tb2[ 2 ]  self.XDE_DataSV[ num1+2 ] = tb2[ 3 ]
		self.XDE_DataSV[ num2 ] = tb3[ 1 ]  self.XDE_DataSV[ num2+1 ] = tb3[ 2 ]  self.XDE_DataSV[ num2+2 ] = tb3[ 3 ]
	end
	for i=1, dif*6 do local way = math.random( 1, 2 )
		if way == 1 then --横向交换
			local hen1 = math.random( 1, 3 )  hen1 = ( hen1-1 )*3 --三个横向大行
			local hen2 = math.random( 1, 3 ) --交换横向小行A
			local othe = { 1, 2, 3 }  table.RemoveByValue( othe, hen2 )  local hen3 = othe[ math.random( 1, 2 ) ] --交换横向小行B
			local tb1, tb2, tb3 = self:XDESD_Heng( ( hen1 +hen2 )*9 ), self:XDESD_Heng( ( hen1 +hen3 )*9 ), {}
			for k, v in pairs( tb2 ) do tb3[ k ] = self.XDE_DataSV[ v ]  self.XDE_DataSV[ v ] = self.XDE_DataSV[ tb1[ k ] ] end
			for k, v in pairs( tb1 ) do self.XDE_DataSV[ v ] = tb3[ k ] end
		elseif way == 2 then --纵向交换
			local hen1 = math.random( 1, 3 )  hen1 = ( hen1-1 )*3 --三个纵向大列
			local hen2 = math.random( 1, 3 ) --交换纵向小列A
			local othe = { 1, 2, 3 }  table.RemoveByValue( othe, hen2 )  local hen3 = othe[ math.random( 1, 2 ) ] --交换纵向小列B
			local tb1, tb2, tb3 = self:XDESD_Shu( ( hen1 +hen2 ) ), self:XDESD_Shu( ( hen1 +hen3 ) ), {}
			for k, v in pairs( tb2 ) do tb3[ k ] = self.XDE_DataSV[ v ]  self.XDE_DataSV[ v ] = self.XDE_DataSV[ tb1[ k ] ] end
			for k, v in pairs( tb1 ) do self.XDE_DataSV[ v ] = tb3[ k ] end
		end
	end
	self.XDE_DataTM = table.Copy( self.XDE_DataSV )
	local hole = xdesd_blnks[ dif or self:GetXDE_DF() ]
	for k, v in RandomPairs( self.XDE_DataTM ) do
		if hole <= 0 then break end hole = hole -1
		self.XDE_DataTM[ k ] = 0
	end
	net.Start( "xdeshe_S2C_SudokuFull" )
	net.WriteEntity( self )
	net.WriteString( util.TableToJSON( self.XDE_DataTM ) )
	net.Broadcast()
	self:NextThink( CurTime() +1 )
end
function ENT:TouchBoard( pos )
	if self.NextUse > CurTime() then return end self.NextUse = CurTime() +0.2
	local pp = self:WorldToLocal( pos )
	local function InBox( xa, ya, xb, yb )
		return ( pp.x >= xa and pp.x <= xb and pp.y >= ya and pp.y <= yb )
	end if !InBox( -23, -47, 23, 47 ) then return end
	if InBox( -22.4, 0, -17.4, 22.5 ) and !self:GetXDE_FN() then
		self:SetXDE_PS( !self:GetXDE_PS() )
		self:EmitSound( "buttons/button16.wav", 70, 100, 0.75, CHAN_STATIC )
		return
	end
	if !self:GetXDE_NG() then
		for i=1, 9 do if self:GetXDE_FN() or self:GetXDE_PS() then break end
			local heng = math.ceil( i/3 ) -1
			local shu = i -heng*3 -1
			if InBox( -16.4 +heng*10.5, 15.5*shu, -16.4 +heng*10.5 +10, 15.5*shu +15 ) then
				self:EmitSound( "buttons/button15.wav", 70, 100, 0.75, CHAN_STATIC )
				self:SetXDE_NM( self:GetXDE_NM() == i and 0 or i )
				return
			end
		end
	else
		for i=1, #xdesd_diffs do
			if InBox( -16.4 +( i-1 )*6.3, 0, 5.8 -16.4 +( i-1 )*6.3, 46 ) then
				self:SetXDE_DF( 0 ) self:SetXDE_DF( i )
				self:EmitSound( "buttons/button1.wav", 70, 100, 0.75, CHAN_STATIC )
				break
			end
		end
	end
	if InBox( -22.4, -46.4, 22.4, -1.5 ) and !self:GetXDE_FN() then
		if self:GetXDE_PS() then
			self:SetXDE_PS( false )
			self:EmitSound( "buttons/button16.wav", 70, 100, 0.75, CHAN_STATIC )
			return
		else
			local heng = 10 -( 1 -math.ceil( ( pp.y +1.4 )/46*9 ) )
			local shu = ( math.ceil( ( pp.x +22.4 )/44.8*9 ) )
			local num = self:XDESD_GetCube( heng, shu )
			if self.XDE_DataTM[ num ] < 0 then
				self.XDE_DataTM[ num ] = 0
				self:EmitSound( "weapons/ar2/ar2_empty.wav", 70, 100, 0.75, CHAN_STATIC )
				net.Start( "xdeshe_S2C_Sudoku" )
				net.WriteEntity( self )
				net.WriteFloat( num )
				net.WriteFloat( 0 )
				net.Broadcast()
				return
			elseif self:GetXDE_NM() > 0 then
				if self.XDE_DataTM[ num ] > 0 then
					self:EmitSound( "buttons/button10.wav", 70, 100, 0.75, CHAN_STATIC )
					return
				end
				for k, v in pairs( self:XDESD_Rule( num ) ) do
					if math.abs( self.XDE_DataTM[ v ] ) == self:GetXDE_NM() then
						self:EmitSound( "buttons/button10.wav", 70, 100, 0.75, CHAN_STATIC )
						return
					end
				end local win = true
				self.XDE_DataTM[ num ] = -self:GetXDE_NM()
				for i=1, 81 do if self.XDE_DataTM[ i ] == 0 then win = false break end end
				if win then
					net.Start( "xdeshe_S2C_SudokuFull" )
					net.WriteEntity( self )
					net.WriteString( util.TableToJSON( self.XDE_DataTM ) )
					net.Broadcast()
					-- Исправлен тип переменной: используем false вместо 0 для сетевой переменной типа Bool
					self:SetXDE_FN( true ) self:SetXDE_NM( 0 ) self:SetXDE_PS( false )
					self:EmitSound( "garrysmod/save_load"..math.random( 1, 4 )..".wav", 75, 100, 0.75, CHAN_STATIC )
				else
					self:EmitSound( "weapons/ar2/ar2_empty.wav", 70, 100, 0.75, CHAN_STATIC )
					net.Start( "xdeshe_S2C_Sudoku" )
					net.WriteEntity( self )
					net.WriteFloat( num )
					net.WriteFloat( -self:GetXDE_NM() )
					net.Broadcast()
				end
			end
		end
	end
	if InBox( 15.6, 0, 22.5, 46 ) then
		self:EmitSound( "buttons/button15.wav", 70, 100, 0.75, CHAN_STATIC )
		self:SetXDE_NG( !self:GetXDE_NG() )
		return
	end
end

if SERVER then return end
function ENT:Draw()
	local ply = LocalPlayer()  self:DrawModel()
	if LocalPlayer():GetPos():Distance( self:GetPos() ) <= 128 then
		local pp, aa = LocalToWorld( Vector( 0, 0, 1.75 ), Angle( 0, 90, 0 ), self:WorldSpaceCenter(), self:GetAngles() )
		local mul = 10  cam.Start3D2D( pp, aa, 1/mul ) local aim, all, num = {}, false, 0
			local pp = self:WorldToLocal( LocalPlayer():GetEyeTrace().HitPos )
			local function InBox( xa, ya, xb, yb )
				return ( pp.x >= xa and pp.x <= xb and pp.y >= ya and pp.y <= yb )
			end
			if LocalPlayer():GetEyeTrace().Entity == self then
				if InBox( -23, -47, 23, 47 ) then all = true
					if InBox( -22.4, -46.4, 22.4, -1.5 ) then
						local heng = 10 -( 1 -math.ceil( ( pp.y +1.4 )/46*9 ) )
						local shu = ( math.ceil( ( pp.x +22.4 )/44.8*9 ) )
						num = self:XDESD_GetCube( heng, shu )
						for k, v in pairs( self:XDESD_Rule( num ) ) do if aim[ v ] then continue end aim[ v ] = 0 end
					end
				end
			end
			local inb = InBox( -22.4, 0, -17.4, 22.5 ) --暂停键
			local col = ( inb and Color( 226, 235, 243 ) or Color( 187, 222, 251 ) )
			draw.RoundedBox( 0, -47*mul, -23*mul, 94*mul, 46*mul, Color( 255, 255, 255 ) )
			draw.RoundedBox( 0, 0, -22.4*mul, 22.5*mul, 5*mul, col )
			draw.RoundedBox( 0, 23.5*mul, -22.4*mul, 22.5*mul, 5*mul, Color( 187, 222, 251 ) )
			local tim = self:GetXDE_TM()
			local mii = math.floor( tim/60 )  local sec = ( tim -mii*60 )
			local hou = math.floor( mii/60 )  mii = mii -hou*60
			local str = tim >= 86400 and language.GetPhrase( "xdeshe.Sudoku2" ) or xdeshe_SNum( hou )..":"..xdeshe_SNum( mii )..":"..xdeshe_SNum( sec ) --超过24小时不再计时
			local pau = ( self:GetXDE_FN() or self:GetXDE_PS() )
			draw.SimpleTextOutlined( str, "xdeshe_Font2", 6.25*mul, -19.8*mul, pau and Color( 50, 90, 175 ) or Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
			draw.SimpleTextOutlined( language.GetPhrase( "xdeshe.Difficulty" )..": "..language.GetPhrase( xdesd_diffs[ self:GetXDE_DF() ] or "???" ), "xdeshe_Font2", ( 11.25 +23.5 )*mul, -19.8*mul, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
			draw.NoTexture() surface.SetDrawColor( 255, 255, 255 ) xdeshe_Circle( 3*mul, -19.9*mul, 2*mul, 32 )
			draw.SimpleText( pau and "▷" or "▶", "xdeshe_Font10", 3.2*mul, -20*mul, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			local ler = math.Clamp( ( self.XDE_Lerp -SysTime() )/0.25, 0, 1 )
			if !self:GetXDE_NG() then ler = 1-ler end
			if self:GetXDE_NG() or self.XDE_Lerp > SysTime() then local alp = ( 1-ler )*255
				for i=1, #xdesd_diffs do
					local inb = InBox( -16.4 +( i-1 )*6.3, 0, 5.8 -16.4 +( i-1 )*6.3, 46 ) --难度选择键
					draw.RoundedBox( 0, 0, -16.4*mul +( i-1 )*6.3*mul, 46*mul, 5.8*mul, inb and Color( 226, 235, 243, alp ) or Color( 187, 222, 251, alp ) )
					surface.SetDrawColor( 255, 255, 255, alp ) xdeshe_Circle( 3*mul, -16.4*mul +( i-1 )*6.3*mul +2.9*mul, 2.5*mul, 32 )
					draw.SimpleText( i, "xdeshe_Font10", 3*mul, -16.2*mul +( i-1 )*6.3*mul +2.9*mul, Color( 187, 222, 251, alp ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
					draw.SimpleTextOutlined( language.GetPhrase( xdesd_diffs[ i ] ), "xdeshe_Font3", 7*mul, -16.4*mul +( i-1 )*6.3*mul +3*mul, Color( 255, 255, 255, alp ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp ) )
					draw.SimpleTextOutlined( "-", "xdeshe_Font3", 24*mul, -16.4*mul +( i-1 )*6.3*mul +3*mul, Color( 255, 255, 255, alp ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp ) )
					draw.SimpleTextOutlined( language.GetPhrase( xdesd_blnks[ i ] ).." "..language.GetPhrase( "xdeshe.Sudoku3" ), "xdeshe_Font3", 30*mul, -16.4*mul +( i-1 )*6.3*mul +3*mul, Color( 255, 255, 255, alp ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp ) )
				end
			end
			if !self:GetXDE_NG() or self.XDE_Lerp > SysTime() then local alp = ler*255
				for i=1, 9 do
					local heng = math.ceil( i/3 ) -1
					local shu = i -heng*3 -1
					local inb = InBox( -16.4 +heng*10.5, 15.5*shu, -16.4 +heng*10.5 +10, 15.5*shu +15 )
					local col = ( self:GetXDE_NM() == i and Color( 50, 90, 175, alp ) or Color( 255, 255, 255, alp ) )
					draw.RoundedBox( 0, 15.5*mul*shu, -16.4*mul +heng*10.5*mul, 15*mul, 10*mul, inb and Color( 226, 235, 243, alp ) or Color( 187, 222, 251, alp ) )
					draw.SimpleTextOutlined( i, "xdeshe_Font9", 15.5*mul*shu +7.5*mul, -16.4*mul +heng*10.5*mul +5*mul, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp ) )
				end
			end
			local inb = InBox( 15.6, 0, 22.5, 46 ) --新游戏键
			draw.RoundedBox( 0, 0, 15.6*mul, 46*mul, 6.9*mul, inb and Color( 226, 235, 243 ) or ( self:GetXDE_NG() and Color( 187, 222, 251 ) or ( self:GetXDE_FN() and Color( 128, 255, 128 ) or Color( 50, 90, 175 ) ) ) )
			draw.SimpleTextOutlined( language.GetPhrase( "xdeshe.Sudoku"..( self:GetXDE_FN() and "4" or "5" ) ), "xdeshe_Font3", 15.5*mul*1 +7.5*mul, 19*mul, self:GetXDE_NG() and Color( 50, 90, 175 ) or Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
			local mi, ma = self:OBBMins(), self:OBBMaxs()  local tab, noo = self.XDE_DataCL, false
			if self:GetXDE_PS() and !self:GetXDE_FN() then
				surface.SetDrawColor( 50, 90, 175 ) xdeshe_Circle( ( -4.65*mul +15*1.5 )*mul, ( -2.25*mul +15*1.5 )*mul, 6*mul, 32 )
				draw.SimpleText( "▶", "xdeshe_Font7", ( -4.65*mul +15*1.5 +0.5 )*mul, ( -2.25*mul +15*1.5 -0.5 )*mul, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			else
				for i=1, 81 do
					local shu = math.ceil( i/9 )  local heng = i -( shu -1 )*9
					surface.SetDrawColor( 128, 128, 128 ) surface.DrawOutlinedRect( ( -4.65*mul +5*( heng -1 ) )*mul, ( -2.25*mul +5*( shu -1 ) )*mul, 5*mul, 5*mul )
					if self:GetXDE_FN() then
						surface.SetDrawColor( 128, 255, 128 )
						surface.DrawRect( ( -4.65*mul +5*( heng -1 ) )*mul +2, ( -2.25*mul +5*( shu -1 ) )*mul +2, 5*mul -4, 5*mul -4 )
					elseif num != i and aim[ i ] == 0 then
						local col = Color( 226, 235, 243 )
						if self:GetXDE_NM() > 0 and tab[ i ] and math.abs( tab[ i ] ) == self:GetXDE_NM() then col = Color( 255, 128, 128 )  noo = true end
						if num == i and !tab[ i ] then col = ( noo and Color( 255, 128, 128 ) or Color( 187, 222, 251 ) ) end
						surface.SetDrawColor( col )
						surface.DrawRect( ( -4.65*mul +5*( heng -1 ) )*mul +2, ( -2.25*mul +5*( shu -1 ) )*mul +2, 5*mul -4, 5*mul -4 )
					end
					if tab[ i ] and tab[ i ] != 0 and ( tab[ i ] > 0 or num != i or self:GetXDE_FN() ) then
						local col = ( tab[ i ] < 0 and Color( 50, 90, 175 ) or Color( 255, 255, 255 ) )
						draw.SimpleTextOutlined( math.abs( tab[ i ] ), "xdeshe_Font3", ( -4.4*mul +5*( heng -1 ) )*mul, ( -1.99*mul +5*( shu -1 ) )*mul, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
					end
				end
				if !self:GetXDE_FN() and num and num != 0 and tab[ num ] and tab[ num ] <= 0 then
					surface.SetDrawColor( noo and Color( 255, 128, 128 ) or ( self:GetXDE_NM() > 0 and Color( 187, 222, 251 ) or Color( 226, 235, 243 ) ) )
					local shu = math.ceil( num/9 )  local heng = num -( shu -1 )*9
					surface.DrawRect( ( -4.65*mul +5*( heng -1 ) )*mul +2, ( -2.25*mul +5*( shu -1 ) )*mul +2, 5*mul -4, 5*mul -4 )
					if tab[ num ] and tab[ num ] != 0 then
						draw.SimpleTextOutlined( math.abs( tab[ num ] ), "xdeshe_Font3", ( -4.4*mul +5*( heng -1 ) )*mul, ( -1.99*mul +5*( shu -1 ) )*mul, Color( 187, 222, 251 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
					end
				end
			end
			for i=1, 9 do
				local shu = math.ceil( i/3 )  local heng = i -( shu -1 )*3
				surface.SetDrawColor( 0, 0, 0 ) surface.DrawOutlinedRect( ( -4.65*mul +15*( heng -1 ) )*mul, ( -2.25*mul +15*( shu -1 ) )*mul, 15*mul, 15*mul )
			end
			if all then
				draw.SimpleTextOutlined( "○", "xdeshe_Font3", pp.y*mul, pp.x*mul -mul/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
			end
		cam.End3D2D()
	end
end
