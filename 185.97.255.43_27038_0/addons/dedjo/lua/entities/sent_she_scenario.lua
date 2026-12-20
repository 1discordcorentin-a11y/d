-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_scenario.lua
AddCSLuaFile()

CreateConVar( "she_scenario_physgun", 1, bit.bor( FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE ) )

local fil, dir = file.Find( "somehandysents/xdesc_core.lua", "LUA" ) --底层代码警告
if fil and dir then if SERVER then AddCSLuaFile( "somehandysents/xdesc_core.lua" ) end include( "somehandysents/xdesc_core.lua" ) end

ENT.PrintName 	= "#xdeshe.sent_scenario"
ENT.Category 	= "#xdeshe.Category"
ENT.Author 		= "LemonCola3424"
ENT.Base 		= "base_gmodentity"
ENT.Spawnable 	= true
ENT.AdminOnly 	= true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.NextUse 	= 0
ENT.StoreDat 	= {}
ENT.PlayerJoin 	= {}
ENT.PlayerID 	= {}
ENT.Result 		= {}

ENT.PathEnt 	= nil
ENT.NextFix 	= 0

ENT.NB 			= "!V"
ENT.NBType 		= {}
ENT.NBNext 		= 0
ENT.NBSpawner 	= false

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_US" ) 	--使用者
	self:NetworkVar( "Entity", 1, "XDE_Boss" ) 	--首领
	self:NetworkVar( "Int", 0, "XDE_State" ) 	--机器状态
	self:NetworkVar( "Int", 1, "XDE_Player" ) 	--存活玩家数
	self:NetworkVar( "Int", 2, "XDE_Wave" ) 	--波数
	self:NetworkVar( "Int", 3, "XDE_MWave" ) 	--最大波数
	self:NetworkVar( "Int", 4, "XDE_Enemy" ) 	--敌人数
	self:NetworkVar( "Int", 5, "XDE_Supply" ) 	--补给数
	self:NetworkVar( "Int", 6, "XDE_Gamemode" ) --游戏模式
	self:NetworkVar( "Float", 0, "XDE_Timer" ) 	--计时器
	self:NetworkVar( "Float", 1, "XDE_BossHP" ) --Boss血量
	self:NetworkVar( "String", 0, "XDE_Spec" ) 	--特殊模式
	if SERVER then
		self:NetworkVarNotify( "XDE_BossHP", function( ent, nam, old, new )
			self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
		end )
		self:NetworkVarNotify( "XDE_Spec", function( ent, nam, old, new )
			self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
		end )
		self:NetworkVarNotify( "XDE_Player", function( ent, nam, old, new )
			self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
		end )
		self:NetworkVarNotify( "XDE_Enemy", function( ent, nam, old, new )
			self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
		end )
		self:NetworkVarNotify( "XDE_Supply", function( ent, nam, old, new )
			self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
		end )
	end
end
function ENT:Initialize()
	if CLIENT then self:SetRenderBounds( Vector( -256, -256, -256 ), Vector( 256, 256, 256 ) ) return end
	self:SetModel( "models/props_trainstation/payphone001a.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:PhysicsInitShadow()
	self:AddEFlags( EFL_FORCE_CHECK_TRANSMIT )
	self:SetCollisionGroup( COLLISION_GROUP_WORLD )
	if IsValid( GetGlobal2Entity( "XDESC" ) ) then GetGlobal2Entity( "XDESC" ):Remove() end
	SetGlobal2Entity( "XDESC", self )
	if xdesc and table.IsEmpty( xdesc.spawn ) then xdesc.spawn = {}
        local navs = navmesh.GetAllNavAreas()
        for _, v in RandomPairs( navs ) do if v:IsUnderwater() then continue end
            local pos = v:GetHidingSpots( 1 )
			if table.IsEmpty( pos ) then continue end
			for _, n in pairs( pos ) do
            	table.insert( xdesc.spawn, n )
			end
        end
	end
	xdesc.spawn2 = {}
	self:CleanUp()
end
function ENT:OnDuplicated() self:CleanUp() end
function ENT:OnRestore() self:CleanUp() end
function ENT:UpdateTransmitState()
	if self:GetXDE_State() > 0 then return TRANSMIT_ALWAYS else return TRANSMIT_PVS end
end
function ENT:Use( ply )
	if !ply:IsPlayer() or !ply:Alive() or !ply:IsAdmin() or self.NextUse > CurTime() then return end self.NextUse = CurTime() +0.25
	if self:GetXDE_State() == 0 then xdeshe_MenuOpen( ply, "xdesc", self, "_" )
	elseif self:GetXDE_State() == 2 and self:GetXDE_Timer() > CurTime() then
		xdeshe_MenuOpen( ply, "xdesc5", nil, "_" )
	end
end
function ENT:CleanUp()
	self.NextUse = CurTime() +0.25
	for k, v in pairs( self.PlayerJoin ) do
		if !IsValid( v ) or !v:IsPlayer() or !v:GetNWBool( "XDESC" ) then continue end
		v:SetNWBool( "XDESC", false )
		v:SetNWBool( "XDESC_P", false )
		v:SetNWFloat( "XDESC_F", 0 )
		v.xdesc_C = nil  v.xdesc_M = nil
		v.XDESC_LWEP = nil  v.XDESC_LAMO = nil
		xdeshe_MenuClose( v, "xdesc2" )
	end
	for k, v in pairs( ents.FindByClass( "xdesc_bot" ) ) do
		if IsValid( v ) then v:Remove() end
	end
	for k, v in pairs( ents.FindByClass( "sent_she_supply" ) ) do
		if IsValid( v ) and v:GetXDE_SC() then v:Remove() end
	end
	self:SetXDE_State( 0 ) self:SetXDE_Player( 0 ) self:SetXDE_Wave( 0 )
	self:SetXDE_MWave( 0 ) self:SetXDE_Enemy( 0 ) self:SetXDE_Supply( 0 )
	self:SetXDE_BossHP( 0 ) self:SetXDE_Spec( "" ) self:SetXDE_Timer( 0 )
	self:SetXDE_US( nil ) self.PlayerJoin = {}  self.PlayerID = {}
	self.Result = {
		{ 0, 0, 0, 0, 0, 0 }, --存活波数,共计波数,敌人击杀,玩家死亡,物品拾取,游戏时间
		{}, --玩家数据,击杀死亡拾取
		{ "", "" }, --英雄名称,胜利或者失败会显示在结算表里
		{} 	--游戏配置
	}
	self.NB = "!V"  self.NBType = {}  self.NBNext = 0
	self.NextUse = 0  self.PlayerJoin = {}  self.PlayerID = {}
	self.PathEnt = nil  self.NextFix = 0
end
function ENT:RecordResult( k, sid )
	if sid then
		if !self.Result[ 2 ][ sid ] then self.Result[ 2 ][ sid ] = { 0, 0, 0, sid } end
		self.Result[ 2 ][ sid ][ k ] = self.Result[ 2 ][ sid ][ k ] +1
	else
		self.Result[ 1 ][ k ] = self.Result[ 1 ][ k ] +1
	end
end
function ENT:Think()
	if CLIENT then return end
	self:NextThink( CurTime() +0.1 )
	local us = self:GetXDE_US()
	if IsValid( us ) then
		if !us:Alive() or us.XDE_Using != self or us:GetPos():Distance( self:GetPos() ) > 512 or self:GetXDE_State() > 0 then
			xdeshe_MenuClose( us, "xdesc" )
		end
	end
	local sta = self:GetXDE_State()
	if sta > 1 and self.NextFix <= CurTime() then self.NextFix = CurTime() +5  --每5秒寻找距离玩家比较近的点生成敌人，说了别在超大图玩嗯看看你们
		local temp = {}
		for _, ent in pairs( ents.FindByClass( "xdesc_spawner" ) ) do
			local v, dist = ( ent:GetPos() +ent:GetUp()*2 ), 0
			for _, n in pairs( self.PlayerJoin ) do
				if !IsValid( n ) or !n:Alive() then continue end
				local dis2 = n:GetPos():Distance( v )
				if dist < dis2 then dist = dis2 end
			end
			table.insert( temp, { v, dist } )
		end
		if table.IsEmpty( temp ) then
			for _, v in pairs( xdesc.spawn ) do
				local dist, avai = 0, true
				for _, n in pairs( self.PlayerJoin ) do
					if !IsValid( n ) or !n:Alive() then continue end
					local dis2 = n:GetPos():Distance( v )
					if dis2 <= 128 then avai = false break end
					if dist < dis2 then dist = dis2 end
				end
				if avai then table.insert( temp, { v, dist } ) end
			end
			self.NBSpawner = false
		else self.NBSpawner = true end
		table.SortByMember( temp, 2, true ) xdesc.spawn2 = temp
	end
	if sta == 1 then
		self.PlayerJoin = {}
		for k, v in pairs( ents.FindInSphere( self:GetPos(), 256 ) ) do
			if IsValid( v ) and v:IsPlayer() and v:Alive() and !v:InVehicle() then
				if #self.PlayerJoin >= 8 then break end
				table.insert( self.PlayerJoin, v )
			end
		end
		self:SetXDE_Player( #self.PlayerJoin )
		if self:GetXDE_Timer() < CurTime() then
			if #self.PlayerJoin <= 0 then self:CleanUp()
			else self.PlayerID = {}
				for k, v in pairs( self.PlayerJoin ) do self.PlayerID[ v:SteamID() ] = 1 end
				for k, v in pairs( self.PlayerJoin ) do
					v:SetNWBool( "XDESC", true )
					v:SetNWBool( "XDESC_P", false )
					timer.Create( "XDESC"..v:EntIndex(), 0.25, 1, function()
						if !IsValid( v ) then return end
						xdeshe_HintMessage( v, "!V", 0, "ui/menu_horror01.wav" )
						net.Start( "xdesc_Hud" )
						net.WriteString( util.TableToJSON( self.PlayerID ) )
						net.Send( v )
						v.XDE_Cool = 0
						xdeshe_MenuOpen( v, "xdesc2", nil, "_" )
					end )
				end
				self:SetXDE_State( 2 ) self:SetXDE_Spec( "" )  self:SetXDE_Timer( CurTime() +45 )
				self.Result[ 1 ][ 2 ] = self:GetXDE_MWave()  self.Result[ 1 ][ 6 ] = CurTime()
			end
		end
	elseif sta == 2 then
		local pre = 0
		for k, v in pairs( self.PlayerJoin ) do
			if !IsValid( v ) or !v:IsPlayer() or !v:GetNWBool( "XDESC" ) then
				table.remove( self.PlayerJoin, k )
			else
				if !tobool(GetConVar("SHE_Scenario_Physgun"):GetInt()) then
					v:SetNWBool( "XDESC",true )
					v:SetNWBool( "XDESC_P",true )
				end
				if v:GetNWBool( "XDESC_P" ) or v:IsBot() then pre = pre +1 end
				if v:Health() < v:GetMaxHealth() then v:SetHealth( math.min( v:GetMaxHealth(), v:Health() +5 ) )
				elseif v:Health() > v:GetMaxHealth() then v:SetHealth( v:GetMaxHealth() ) end
				if v:Armor() < v:GetMaxArmor() then v:SetArmor( math.min( v:GetMaxArmor(), v:Armor() +5 ) )
				elseif v:Armor() > v:GetMaxArmor() then v:SetHealth( v:GetMaxArmor() ) end
			end
		end
		if #self.PlayerJoin <= 0 then self:CleanUp() return else
			self:SetXDE_Player( #self.PlayerJoin ) self:SetXDE_Enemy( 0 ) self:SetXDE_Supply( 0 )
			if ( pre >= #self.PlayerJoin or self:GetXDE_Timer() <= CurTime() ) then
				self.PlayerID = {}
				for k, v in pairs( self.PlayerJoin ) do
					self.PlayerID[ v:SteamID() ] = 1
				end
				self:WaveSetup( self:GetXDE_Wave() +1 )
			end
		end
	elseif sta == 3 then
		local spec = xdesc.mts[ self:GetXDE_Spec() ]
		if istable( spec ) and spec.OnTick then
			spec:OnTick( self, self.PlayerJoin )
		end
		local pls, ens = 0, 0
		for k, v in pairs( self.PlayerJoin ) do
			if !IsValid( v ) or !v:Alive() or !v:GetNWBool( "XDESC" ) then
				if !tobool(GetConVar("SHE_Scenario_Physgun"):GetInt()) then
					v:SetNWBool( "XDESC",true )
					v:SetNWBool( "XDESC_P",true )
				end
		
				if IsValid( v ) and !v:GetNWBool( "XDESC" ) then
					table.remove( self.PlayerJoin, k )
					if !v:IsBot() then self.PlayerID[ v:SteamID() ] = nil end
				end
				continue
			end
			pls = pls +1
		end
		for k, v in pairs( ents.FindByClass( "xdesc_bot" ) ) do
			if IsValid( v ) and v:Health() > 0 then
				ens = ens +1
			end
		end
		local gmm = self:GetXDE_Gamemode()
		local fin = ( gmm == 1 and self:GetXDE_Timer() <= CurTime() ) or ( gmm == 2 and self:GetXDE_Timer() <= 0 )
		or ( gmm == 3 and self:GetXDE_MWave() != -1 and ( CurTime() -self:GetXDE_Timer() ) >= self:GetXDE_MWave()*90 )
		self:SetXDE_Player( pls ) self:SetXDE_Enemy( ens )
		local plu, ran = xdesc.dts[ 6 ][ self.StoreDat[ 6 ] ], self.PlayerJoin[ math.random( #self.PlayerJoin ) ]
		if pls <= 0 then self.Result[ 1 ][ 1 ] = math.max( 0, self:GetXDE_Wave() -1 )
			for k, v in pairs( self.PlayerJoin ) do
				if IsValid( v ) then
					net.Start( "xdesc_Notify" )
					net.WriteString( util.TableToJSON( { "defeat", self:GetXDE_Wave()-1 } ) )
					net.Send( v )
					v.XDE_Cool = 0  xdeshe_MenuOpen( v, "xdesc4", nil, self.Result )
				end
			end
			self:CleanUp() return
		elseif self.NBNext <= CurTime() and !table.IsEmpty( xdesc.spawn2 ) and ens < 10*plu
		and ( self:GetXDE_BossHP() > 0 or !fin ) and self.NB != "!V" and IsValid( self.PathEnt ) then
			local tab, pos, boss, typ = xdesc.wvs[ self.NB ], xdesc.spawn2[ math.random( math.min( 16, #xdesc.spawn2 ) ) ][ 1 ], false, ""
			self.PathEnt:SetPos( IsValid( ran ) and ran:GetPos() or pos )
			local rou = self.PathEnt.Follower:Compute( self.PathEnt, pos )
			local len = self.PathEnt.Follower:GetLength()
			if rou == true and len > 256 then
				if self:GetXDE_Wave()%6 == 0 and self:GetXDE_BossHP() > 0 and !IsValid( self:GetXDE_Boss() ) then
					typ = tab.Bosses[ math.random( #tab.Bosses ) ]  boss = true
				else
					typ = ( math.random( 1, 3 ) == 1 and self.NBType[ 3 ] or self.NBType[ math.random( 1, 2 ) ] )
					typ = xdesc.PickTable( typ )
				end
				local ta2 = xdesc.uns[ typ ]
				if istable( ta2 ) then
					local nb = xdesc.UnitSpawn( typ, pos, false, self.StoreDat[ 4 ], self.StoreDat[ 5 ], self:GetXDE_Wave(), boss )
					if boss then nb:SetPlayerColor( Vector( 1, 0, 1 ) ) else
						nb:SetPlayerColor( ( self:GetXDE_Wave()%6 != 0 and self:GetXDE_Wave()%3 == 0 ) and Vector( 1, 1, 0 ) or Vector( 1, 0, 0 ) )
					end xdeshe_NoTool( nb ) nb.Spawned = !self.NBSpawner
					self.NBNext = CurTime() +math.Rand( 1.5, 4.5 )*( IsValid( self:GetXDE_Boss() ) and 1.5 or 1 ) -plu/4
					if boss and !IsValid( self:GetXDE_Boss() ) then self:SetXDE_Boss( nb ) end
				end
			end
			self.PathEnt.Follower:Invalidate()
		end
		if gmm == 3 and !fin and self:GetXDE_Wave() != math.ceil( ( CurTime() -self:GetXDE_Timer() )/90 ) then
			local wav = math.ceil( ( CurTime() -self:GetXDE_Timer() )/90 )  self:SetXDE_Wave( wav )
			local spe, bos, ext, nam = ( ( wav%3 ) == 0 ), ( ( wav%6 ) == 0 ), "", ""
			if bos then self:SetXDE_BossHP( 1 )
			elseif spe or ( wav > 15 and math.random( 1, 5 ) == 1 ) then
				ext = xdesc.PickSpec() self:SetXDE_Spec( ext )
				nam = xdesc.mts[ ext ].Info
			else local spec = xdesc.mts[ self:GetXDE_Spec() ]
				self:SetXDE_Spec( "" )
				if istable( spec ) and spec.OnTick then
					spec:OnTick( self, self.PlayerJoin )
				end
			end
			local typ = xdesc.dts[ 7 ][ self.StoreDat[ 7 ] == 6 and math.random( 1, 4 ) or self.StoreDat[ 7 ] ]
			local tab = xdesc.wvs[ typ ]
			if istable( tab ) then self.NB = typ
				if wav > tab.MaxWave then wav = tab.MaxWave end
				if tab.Waves[ wav ] then self.NBType = tab.Waves[ wav ] end
				self.NBNext = CurTime() +math.Rand( 1.5, 4.5 )
			end
		end
		if ens <= 0 and self:GetXDE_BossHP() <= 0 and fin then
			self:RecordResult( 1 )
			local mwv = xdesc.dts[ 1 ][ self.StoreDat[ 1 ] ]
			if mwv != -1 and self:GetXDE_Wave() >= mwv then
				self.Result[ 1 ][ 1 ] = self:GetXDE_Wave()
				for k, v in pairs( self.PlayerJoin ) do
					if IsValid( v ) then
						net.Start( "xdesc_Notify" )
						net.WriteString( util.TableToJSON( { "victory", self:GetXDE_Wave() } ) )
						net.Send( v )
						v.XDE_Cool = 0  xdeshe_MenuOpen( v, "xdesc4", nil, self.Result )
					end
				end
				self:CleanUp()
			else
				for k, v in pairs( self.PlayerJoin ) do
					if IsValid( v ) and v:IsPlayer() then
						net.Start( "xdesc_Notify" )
						net.WriteString( util.TableToJSON( { "waveend", self:GetXDE_Wave() } ) )
						net.Send( v )
						v:SetNWBool( "XDESC_P", false )
						timer.Create( "XDESC"..v:EntIndex(), 0.1, 1, function()
							if !IsValid( v ) then return end
							net.Start( "xdesc_Hud" )
							net.WriteString( util.TableToJSON( self.PlayerID ) )
							net.Send( v )
						end )
						if !v:Alive() then v:Spawn() end
					end
				end
				for k, v in pairs( ents.FindByClass( "sent_she_supply" ) ) do
					if IsValid( v ) and v:GetXDE_SC() then v:Remove() end
				end
				self:SetXDE_State( 2 ) self:SetXDE_Spec( "" )  self:SetXDE_Timer( CurTime() +45 )
			end
		end
	end
	
	if !IsValid( self.PathEnt ) then
		local nb = ents.Create( "xdesc_dummy" )
		nb:SetNoDraw( true )
		nb:SetPos( self:GetPos() )
		nb:Spawn()
		nb:Activate()
		self.PathEnt = nb
		self:DeleteOnRemove( nb )
	end
	return true
end
function ENT:OnRemove() if CLIENT then return end self:CleanUp() end
function ENT:WaveSetup( wav )
	if CLIENT then return end
	self:SetXDE_Wave( wav )
	local spe, bos, ext, nam, gmm = ( ( wav%3 ) == 0 ), ( ( wav%6 ) == 0 ), "", "", self:GetXDE_Gamemode()
	if bos then self:SetXDE_BossHP( 1 )
	elseif spe or ( wav > 15 and math.random( 1, 5 ) == 1 ) then
		ext = xdesc.PickSpec() self:SetXDE_Spec( ext )
		nam = xdesc.mts[ ext ].Info
	end
	if bos then self:SetXDE_Timer( 0 ) else
		self:SetXDE_Timer( gmm == 1 and CurTime() +120 or ( gmm == 2 and 50 or CurTime() ) )
	end
	self:SetXDE_State( 3 )
	local typ = xdesc.dts[ 7 ][ self.StoreDat[ 7 ] == 6 and math.random( 1, 4 ) or self.StoreDat[ 7 ] ]
	local tab = xdesc.wvs[ typ ]
	if istable( tab ) then self.NB = typ
		if wav > tab.MaxWave then wav = tab.MaxWave end
		if tab.Waves[ wav ] then self.NBType = tab.Waves[ wav ] end
		self.NBNext = CurTime() +math.Rand( 1.5, 4.5 )
	end
	for k, v in pairs( self.PlayerJoin ) do
		if IsValid( v ) and v:IsPlayer() then
			if !v:Alive() then v:Spawn() end
			net.Start( "xdesc_Notify" )
			net.WriteString( util.TableToJSON( { "wavestart", wav, nam, gmm } ) )
			net.Send( v )
			v:SetNWBool( "XDESC_P", true )
			if v:GetMoveType() == MOVETYPE_NOCLIP then
				v:SetMoveType( MOVETYPE_WALK )
			end
		end
	end
end
if CLIENT then
	function ENT:Draw()
		self:DrawModel()
		if ( self:GetXDE_State() == 1 or LocalPlayer():GetPos():DistToSqr( self:GetPos() ) <= 256^2 ) and !LocalPlayer():ShouldDrawLocalPlayer() then
			local alp = math.Clamp( 1 -( LocalPlayer():GetPos():DistToSqr( self:GetPos() ) )/( 256^2 ), 0, 1 )*255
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
			local txt, col = language.GetPhrase( "xdeshe.Available" ), Color( 0, 255, 0 )
			if self:GetXDE_State() == 1 then txt, col, alp = language.GetPhrase( "xdeshe.Commencing" ), Color( 255, 255, 0 ), 64 +math.abs( math.sin( SysTime()*2 ) )*128
			elseif self:GetXDE_State() >= 2 then txt, col = language.GetPhrase( "xdeshe.Wave" ).." "..self:GetXDE_Wave()..( self:GetXDE_MWave() > 0 and " / "..self:GetXDE_MWave() or "" ), Color( 0, 255, 255 ) end
			if self:GetXDE_State() == 1 then
				render.SetColorMaterial()
				render.DrawSphere( self:GetPos(), 256, 64, 64, Color( col.r*alp/255, col.g*alp/255, col.b*alp/255, alp/6 ) )
				render.DrawSphere( self:GetPos(), -256, 64, 64, Color( col.r*alp/255, col.g*alp/255, col.b*alp/255, alp/6 ) )
			elseif self:GetXDE_State() == 3 then txt, col = txt.."  "..language.GetPhrase( "xdeshe.Alive" ).." "..self:GetXDE_Player(), Color( 255, 0, 0, alp ) end
			local p1, a1 = ( self:GetPos() +self:OBBCenter() ), self:GetAngles()
			local yy = ( ( self:GetPos() +self:OBBCenter() ) -LocalPlayer():GetPos() ):Angle().yaw
			local p2, a2 = LocalToWorld( Vector( 0, 0, 48 ), Angle( 0, yy -90, 90 ), p1, Angle( 0, 0, 0 ) )
			cam.Start3D2D( p2, a2, 0.1 )
				draw.TextShadow( {
					text = language.GetPhrase( self.PrintName ),
					pos = { 0, -40 },
					font = "xdeshe_Font7",
					xalign = TEXT_ALIGN_CENTER,
					yalign = TEXT_ALIGN_CENTER,
					color = Color( 255, 255, 255, alp )
				}, 1, alp )
				draw.TextShadow( {
					text = txt,
					pos = { 0, 60 },
					font = "xdeshe_Font9",
					xalign = TEXT_ALIGN_CENTER,
					yalign = TEXT_ALIGN_CENTER,
					color = Color( col.r, col.g, col.b, alp )
				}, 1, alp )
			cam.End3D2D()
		end
	end
end
