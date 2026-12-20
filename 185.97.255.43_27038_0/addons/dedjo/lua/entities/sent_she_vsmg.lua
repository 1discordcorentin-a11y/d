-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_vsmg.lua
AddCSLuaFile()

if !game.SinglePlayer() then //单人不载入,节省空间
	local fil, dir = file.Find( "somehandysents/vsmg_core.lua", "LUA" )
	if fil and dir then if SERVER then AddCSLuaFile( "somehandysents/vsmg_core.lua" ) end include( "somehandysents/vsmg_core.lua" ) end
end

ENT.PrintName 		= "#xdeshe.sent_vsmg"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
ENT.XDE_NextUse 	= 0
ENT.XDE_Core 		= nil
ENT.XDE_TempOwn 	= nil
function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_PA" ) --玩家A
	self:NetworkVar( "Entity", 1, "XDE_PB" ) --玩家B
	self:NetworkVar( "Int", 0, "XDE_State" ) --状态,0待机,1准备,2进行,3结束
	self:NetworkVar( "Int", 2, "XDE_Timer" ) --计时器ID
	self:NetworkVar( "Int", 3, "XDE_Round" ) --回合数
	self:NetworkVar( "Int", 4, "XDE_WinA" ) --A获胜数
	self:NetworkVar( "Int", 5, "XDE_WinB" ) --B获胜数
	self:NetworkVar( "Float", 0, "XDE_Delay" ) --过渡时间
	self:NetworkVar( "Float", 1, "XDE_Time" ) --计时时间
	self:NetworkVar( "Vector", 0, "XDE_SavePos" ) --核心存储位置
	self:NetworkVar( "String", 0, "XDE_SaveMap" ) --核心存储的地图
	self:NetworkVar( "Bool", 0, "XDE_SaveAllow" ) --核心是否已存储位置
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	if vsmg and IsValid( vsmg.entity ) then return end
	local yaw = math.Round( ( ply:EyeAngles().yaw +180 )/90 )
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 90, yaw*90, 0 ) )
	ent.XDE_TempOwn = ply
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize()
	if CLIENT then self:SetRenderBounds( Vector( -256, -256, -256 ), Vector( 256, 256, 256 ) ) return end
	if vsmg and IsValid( vsmg.entity ) then vsmg.entity:Remove() end
	self:SetModel( "models/hunter/plates/plate2x4.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:SetMaterial( "models/shiny" )
	self:DrawShadow( false )
	if vsmg then vsmg.entity = self end
	self:VSMG_Setup()
end
function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_Core = nil
	self:SetXDE_PA( nil ) self:SetXDE_PB( nil ) self:SetXDE_State( 0 )
	self:SetXDE_Timer( 0 ) self:SetXDE_Round( 0 ) self:SetXDE_WinA( 0 )
	self:SetXDE_WinB( 0 ) self:SetXDE_Delay( 0 ) self:SetXDE_Time( 0 )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act )
	if !IsValid( act ) or !act:IsPlayer() or act:GetEyeTrace().Entity != self
	or self.XDE_NextUse > CurTime() or self:GetXDE_State() > 0 or !vsmg then return end
	self.XDE_NextUse = CurTime() +0.25
	local p1, a1 = LocalToWorld( Vector( 46, -95, 0 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
	local p2, a2 = LocalToWorld( Vector( -46, 95, 190 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
	if act:WorldSpaceCenter():WithinAABox( p1, p2 ) then
		local p3 = self:WorldToLocal( act:GetEyeTrace().HitPos )  local sl = p3.x +p3.y
		if sl <= 0 then
			if !IsValid( self:GetXDE_PA() ) then
				self:SetXDE_PA( act )
				act:SetNWBool( "VSMG", true )
				if self:GetXDE_PB() == act then self:SetXDE_PB( nil ) end
				self:EmitSound( "Buttons.snd3" )
				self.XDE_NextUse = CurTime() +0.25
			elseif self:GetXDE_PA() == act then
				self:SetXDE_PA( nil )
				act:SetNWBool( "VSMG", false )
				self:EmitSound( "Buttons.snd2" )
				self.XDE_NextUse = CurTime() +0.25
			elseif !IsValid( self:GetXDE_PB() ) then
				self:SetXDE_PB( act )
				act:SetNWBool( "VSMG", true )
				self:EmitSound( "Buttons.snd3" )
				self.XDE_NextUse = CurTime() +0.25
			end
		else
			if !IsValid( self:GetXDE_PB() ) then
				self:SetXDE_PB( act )
				act:SetNWBool( "VSMG", true )
				if self:GetXDE_PA() == act then self:SetXDE_PA( nil ) end
				self:EmitSound( "Buttons.snd3" )
				self.XDE_NextUse = CurTime() +0.25
			elseif self:GetXDE_PB() == act then
				self:SetXDE_PB( nil )
				act:SetNWBool( "VSMG", false )
				self:EmitSound( "Buttons.snd2" )
				self.XDE_NextUse = CurTime() +0.25
			elseif !IsValid( self:GetXDE_PA() ) then
				self:SetXDE_PA( act )
				act:SetNWBool( "VSMG", true )
				self:EmitSound( "Buttons.snd3" )
				self.XDE_NextUse = CurTime() +0.25
			end
		end
		self:NextThink( CurTime() +0.25 )
	end
end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if SERVER and vsmg then
		local stt, pa, pb = self:GetXDE_State(), self:GetXDE_PA(), self:GetXDE_PB()
		if stt == 0 then
			local p1, a1 = LocalToWorld( Vector( 46, -95, 0 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
			local p2, a2 = LocalToWorld( Vector( -46, 95, 190 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
			if IsValid( pa ) and ( !pa:Alive() or !pa:WorldSpaceCenter():WithinAABox( p1, p2 ) ) then
				pa:SetNWBool( "VSMG", false ) self:SetXDE_PA( nil )
			end
			if IsValid( pb ) and ( !pb:Alive() or !pb:WorldSpaceCenter():WithinAABox( p1, p2 ) ) then
				pb:SetNWBool( "VSMG", false ) self:SetXDE_PB( nil )
			end
			if IsValid( pa ) and IsValid( pb ) then
				self:SetXDE_State( 1 )
				xdeshe_MenuOpen( pa, "vsmg", self, "", true )
				xdeshe_MenuOpen( pb, "vsmg", self, "", true )
				pa:ScreenFade( SCREENFADE.OUT, Color( 0, 0, 0 ), 1, 3 )
				pb:ScreenFade( SCREENFADE.OUT, Color( 0, 0, 0 ), 1, 3 )
				self:SetXDE_Delay( CurTime() +3 )
			end
		elseif stt == 1 then
			if IsValid( pa ) and IsValid( pb ) then
				if self:GetXDE_Delay() <= CurTime() then
					self:VSMG_LoadoutSave( pa )
					self:VSMG_LoadoutSave( pb )
					self:VSMG_BuildGame()
					self:SetXDE_State( 2 )
				end
			else self:VSMG_Cleanup() end
		elseif stt == 2 then
			if IsValid( pa ) and IsValid( pb ) then
				if self:GetXDE_Delay() > 0 then
					if self:GetXDE_Delay() > CurTime() then
						if !pa:IsFlagSet( FL_FROZEN ) or !pa:IsFlagSet( FL_GODMODE ) then pa:Lock() end
						if !pb:IsFlagSet( FL_FROZEN ) or !pb:IsFlagSet( FL_GODMODE ) then pb:Lock() end
					else
						pa:StripWeapons() pb:StripWeapons() pa:UnLock() pb:UnLock()
						pa:RemoveAllAmmo() pb:RemoveAllAmmo() pa:ExitVehicle() pb:ExitVehicle()
						pa:RemoveAllDecals() pb:RemoveAllDecals()
						pa:SetMoveType( MOVETYPE_WALK ) pb:SetMoveType( MOVETYPE_WALK )
						vsmg.SetHealth( pa, 100 ) vsmg.SetHealth( pb, 100 )
						vsmg.SetArmor( pa, 0 ) vsmg.SetArmor( pb, 0 )
						if IsValid( vsmg.core ) then local core = vsmg.core
							if isfunction( core.Func_Start ) then core:Func_Start() end
							if isfunction( core.Func_Think ) then
								local timername = ( "["..core:EntIndex().."]vsmg_think" )
								timer.Create( timername, 0.1, 0, function()
									if IsValid( core ) and IsValid( core.VSMG_PA ) and IsValid( core.VSMG_PB ) then
										if core:GetNWBool( "VSMG_End" ) then
											if core.Func_End then core:Func_End() end
											timer.Remove( timername )
										else
											core:Func_Think()
										end
									else timer.Remove( timername ) end
								end )
							end
						end
						self:SetXDE_Delay( 0 )
					end
				else
					if IsValid( vsmg.core ) then local Core = vsmg.core
						if Core:GetNWBool( "VSMG_End" ) then
							if self:GetXDE_Timer() > 0 then
								self:SetXDE_Timer( 0 ) self:SetXDE_Time( 0 )
								net.Start( "NET_VSMG_HUDNotify" )
								net.WriteString( util.TableToJSON( { "timer", "", 0 } ) )
								net.Send( { pa, pb } )
							end
						else
							if istable( Core.Timers ) and #Core.Timers > 0 and self:GetXDE_Timer() <= #Core.Timers and self:GetXDE_Time() < CurTime() then
								if self:GetXDE_Timer() > 0 and Core.Func_Timer then
									Core:Func_Timer( self:GetXDE_Timer() )
								end
								self:SetXDE_Timer( self:GetXDE_Timer() +1 )
								if self:GetXDE_Timer() > #Core.Timers then
									net.Start( "NET_VSMG_HUDNotify" )
									net.WriteString( util.TableToJSON( { "timer", "", 0 } ) )
									net.Send( { pa, pb } )
								else
									local time = Core.Timers[ self:GetXDE_Timer() ]
									self:SetXDE_Time( CurTime() +time[ 2 ] )
									net.Start( "NET_VSMG_HUDNotify" )
									net.WriteString( util.TableToJSON( { "timer", time[ 1 ], time[ 2 ] } ) )
									net.Send( { pa, pb } )
								end
							end
						end
					end
				end
			else self:VSMG_Cleanup() end
		end
	end
	return true
end
function ENT:OnRemove()
	self:VSMG_Cleanup()
end
function ENT:VSMG_LoadoutSave( ply )
	if CLIENT or !IsValid( ply ) or !ply:Alive() then return end
	ply.VSMG_LWEP = {}  ply.VSMG_LAMO = {}
	for k, v in pairs( ply:GetWeapons() ) do ply.VSMG_LWEP[ v:GetClass() ] = tostring( v:Clip1() ).."|"..tostring( v:Clip2() ) end
	for k, v in pairs( game.GetAmmoTypes() ) do ply.VSMG_LAMO[ v ] = ply:GetAmmoCount( v ) end
	ply:StripAmmo() ply:StripWeapons()
end
function ENT:VSMG_LoadoutLoad( ply )
	if CLIENT or !IsValid( ply ) or !ply:Alive() then return end
	timer.Simple( 0, function()
		if IsValid( ply ) and ply:Alive() then
			ply:StripWeapons() ply:RemoveAllAmmo()
			if istable( ply.VSMG_LWEP ) then for k, v in pairs( ply.VSMG_LWEP ) do
				ply:Give( k ) local wep = ply:GetWeapon( k ) local tab = string.Explode( "|", v )
				if IsValid( wep ) then wep:SetClip1( tonumber( tab[ 1 ] ) ) wep:SetClip2( tonumber( tab[ 2 ] ) ) end end
			end
			if istable( ply.VSMG_LAMO ) then for k, v in pairs( ply.VSMG_LAMO ) do ply:SetAmmo( v, k ) end end
			ply.VSMG_LWEP = nil  ply.VSMG_LAMO = nil
		end
	end )
end
function ENT:VSMG_Setup()
	if CLIENT or !istable( vsmg ) or self:GetXDE_State() > 0 then return end local Size = 2500
	self:VSMG_Cleanup()
	if self:GetXDE_SaveAllow() and game.GetMap() and self:GetXDE_SaveMap() == game.GetMap() then else
		local tr = util.TraceLine( {
			start = self:WorldSpaceCenter(),
			endpos = self:WorldSpaceCenter() +Vector( 0, 0, 1048576 ),
			filter = self,
			mask = MASK_SOLID_BRUSHONLY
		} )
		if tr.Entity == Entity( 0 ) then
			local tr2 = util.TraceHull( {
				start = tr.HitPos -Vector( 0, 0, Size ),
				endpos = tr.HitPos -Vector( 0, 0, Size ),
				filter = self,
				mask = MASK_SOLID_BRUSHONLY,
				mins = Vector( -Size, -Size, -Size ),
				maxs = Vector( Size, Size, Size )
			} )
			if tr2.HitWorld or IsValid( tr2.Entity ) then
				if IsValid( self.XDE_TempOwn ) then
					xdeshe_HintMessage( self.XDE_TempOwn, "#xdeshe.VM_Space", 1, "ui/beep_error01.wav" )
				end
				self:Remove()
				return
			end
			self:SetXDE_SavePos( tr2.HitPos )
			if isstring( game.GetMap() ) then
				self:SetXDE_SaveMap( game.GetMap() )
				self:SetXDE_SaveAllow( true )
			end
		end
	end
	self.XDE_TempOwn = nil
	self.XDE_Core = nil
end
function ENT:VSMG_Cleanup()
	if CLIENT or !istable( vsmg ) then return end
	if IsValid( vsmg.core ) then vsmg.core:Remove() end
	local PA, PB = self:GetXDE_PA(), self:GetXDE_PB()
	for _, ply in pairs( { PA, PB } ) do
		if !IsValid( ply ) then continue end
		ply:KillSilent() ply:Spawn() ply:UnLock()
		ply:SetGravity( 1 ) ply:RemoveAllDecals()
		ply:SetNWBool( "VSMG", false )
		ply:SetNWInt( "VSMG_Health", 0 ) ply:SetNWInt( "VSMG_Armor", 0 )
		ply.VSMG_InfAmmo = nil  ply.VSMG_GodMode = nil  ply.VSMG_Dead = false
		ply:ScreenFade( SCREENFADE.IN, Color( 0, 0, 0 ), 0.5, 0.5 )
	end
	self:SetXDE_PA( nil ) self:SetXDE_PB( nil ) self:SetXDE_State( 0 )
	self:SetXDE_Timer( 0 ) self:SetXDE_Round( 0 )
	self:SetXDE_WinA( 0 ) self:SetXDE_WinB( 0 ) self:SetXDE_Delay( 0 )
	self:SetXDE_Time( 0 )
	self:VSMG_LoadoutLoad( PA )  self:VSMG_LoadoutLoad( PB )
	timer.Remove( "["..self:EntIndex().."]timer3" )
	timer.Remove( "["..self:EntIndex().."]timer2" )
	timer.Remove( "["..self:EntIndex().."]timer1" )
	timer.Remove( "["..self:EntIndex().."]timergo" )
	timer.Remove( "["..self:EntIndex().."]nextstage" )
end
function ENT:VSMG_BuildGame()
	if CLIENT or self:GetXDE_State() == 0 or !istable( vsmg ) then return end
	if IsValid( vsmg.core ) then vsmg.core:Remove() end
	local core = ents.Create( "base_anim" )  vsmg.core = core
	core:SetModel( "models/hunter/blocks/cube025x025x025.mdl" )
	core:SetPos( self:GetXDE_SavePos() )
	core:Spawn()
	core:SetNoDraw( true )
	core:SetTrigger( true )
	core:UseTriggerBounds( true, 0 )
	core:SetCollisionBounds( Vector( -2500, -2500, -2500 ), Vector( 2500, 2500, 2500 ) )
	self:DeleteOnRemove( core )
	core:SetNWBool( "VSMG_StageCore", true )
	function core:StartTouch( ent )
		local self = vsmg.entity
		if !IsValid( self ) or self:GetXDE_State() != 2 then return end
		if ent:GetSolid() != SOLID_NONE and !ent:IsWorld() and ent:GetOwner() != Entity( 0 ) and !ent.VSMG_Immune then
			if vsmg.filter[ ent:GetClass() ] and IsValid( ent.Owner ) and ent.Owner:GetNWBool( "VSMG" ) then return end
			if ent:IsPlayer() then
				if ent:Alive() and !ent:GetNWBool( "VSMG" ) then
					ent:SetLocalVelocity( Vector( 0, 0, 0 ) )
					ent:KillSilent()
				end
			elseif !ent.VSMG_Immune and ent:GetNWInt( "VSMG" ) <= 0 and !ent.XDE_Immune then
				SafeRemoveEntity( ent )
			end
		end
	end
	function core:EndTouch( ent )
		local self = vsmg.entity
		if !IsValid( self ) or self:GetXDE_State() != 2 or ent:GetPos():WithinAABox( core:GetPos() +core:OBBMins(), core:GetPos() +core:OBBMaxs() ) or ent.XDE_Immune then return end
		if ent:IsPlayer() and ent:GetNWBool( "VSMG" ) and ent:Alive() and !ent.VSMG_Dead then
			if !ent.VSMG_Dead and ( self:GetXDE_PA() == ent or self:GetXDE_PB() == ent ) then
				ent:SetVelocity( Vector( 0, 0, 0 ) ) ent:SetLocalVelocity( Vector( 0, 0, 0 ) )
				vsmg.MakeRagdoll( ent, Vector( 0, 0, 1 ) )
			end
		elseif !ent:IsPlayer() and ( ent.VSMG_Immune or ent:GetNWInt( "VSMG" ) > 0 ) then
			SafeRemoveEntity( ent )
		end
	end
	local PA, PB = self:GetXDE_PA(), self:GetXDE_PB()
	if !PA:IsPlayer() or !PB:IsPlayer() then self:VSMG_StopGame() return end
	local StageClass = vsmg.PickStage()  local Data = vsmg.GetStage( StageClass )
	if !istable( Data ) then self:VSMG_StopGame() return end
	if math.random( 1, 2 ) == 1 then core.VSMG_PA = PA  core.VSMG_PB = PB
	else core.VSMG_PA = PB  core.VSMG_PB = PA end
	vsmg.CreateStage( StageClass )
	if isfunction( core.Func_Init ) then core:Func_Init() end
	self:VSMG_InitStat()
	net.Start( "NET_VSMG_HUDNotify" )
	net.WriteString( util.TableToJSON( { "stage", Data.Name, Data.HelperA } ) )
	net.Send( core.VSMG_PA )
	net.Start( "NET_VSMG_HUDNotify" )
	net.WriteString( util.TableToJSON( { "stage", Data.Name, Data.HelperB } ) )
	net.Send( core.VSMG_PB )
	timer.Create( "["..self:EntIndex().."]timer3", 2, 1, function()
		if IsValid( self ) and IsValid( core ) and IsValid( core.VSMG_PA ) and IsValid( core.VSMG_PB ) then
			net.Start( "NET_VSMG_HUDNotify" )
			net.WriteString( util.TableToJSON( { "count", "3", 255, 255, 255 } ) )
			net.Send( { core.VSMG_PA, core.VSMG_PB } )
		end
	end )
	timer.Create( "["..self:EntIndex().."]timer2", 3, 1, function()
		if IsValid( self ) and IsValid( core ) and IsValid( core.VSMG_PA ) and IsValid( core.VSMG_PB ) then
			net.Start( "NET_VSMG_HUDNotify" )
			net.WriteString( util.TableToJSON( { "count", "2", 255, 255, 255 } ) )
			net.Send( { core.VSMG_PA, core.VSMG_PB } )
		end
	end )
	timer.Create( "["..self:EntIndex().."]timer1", 4, 1, function()
		if IsValid( self ) and IsValid( core ) and IsValid( core.VSMG_PA ) and IsValid( core.VSMG_PB ) then
			net.Start( "NET_VSMG_HUDNotify" )
			net.WriteString( util.TableToJSON( { "count", "1", 255, 255, 0 } ) )
			net.Send( { core.VSMG_PA, core.VSMG_PB } )
		end
	end )
	timer.Create( "["..self:EntIndex().."]timergo", 5, 1, function()
		if IsValid( self ) and IsValid( core ) and IsValid( core.VSMG_PA ) and IsValid( core.VSMG_PB ) then
			net.Start( "NET_VSMG_HUDNotify" )
			net.WriteString( util.TableToJSON( { "count", "Go!", 255, 0, 0 } ) )
			net.Send( { core.VSMG_PA, core.VSMG_PB } )
		end
	end )
	self:SetXDE_Delay( CurTime() +5 )
end
function ENT:VSMG_InitStat()
	if CLIENT or !vsmg or !IsValid( vsmg.core ) then return end
	local PA, PB = self:GetXDE_PA(), self:GetXDE_PB()
	if !PA:IsPlayer() or !PB:IsPlayer() then return end local core = vsmg.core
	for _, ply in pairs( { PA, PB } ) do
		ply:ExitVehicle() ply:KillSilent() ply:Spawn()
		ply:SetPlayerColor( ply == PA and Vector( 1, 0, 0 ) or Vector( 0, 1, 1 ) )
		ply:SetMoveType( MOVETYPE_NONE )
		timer.Simple( 0.01, function() if IsValid( ply ) then ply:StripWeapons() ply:RemoveAllAmmo() end end )
		ply:ScreenFade( SCREENFADE.IN, Color( 0, 0, 0, 255 ), 1, 1 )
		ply:SetGravity( 1 ) ply:RemoveAllDecals()
		vsmg.SetHealth( ply, 100 ) vsmg.SetArmor( ply, 0 )
		ply:SetWalkSpeed( 200 ) ply:SetRunSpeed( 400 ) ply:SetJumpPower( 200 )
		ply.VSMG_InfAmmo = nil  ply.VSMG_GodMode = nil  ply.VSMG_Dead = false
		if core.VSMG_PA == ply then
			ply:SetPos( core:GetPos() +core.SpawnA.Pos ) ply:SetEyeAngles( core.SpawnA.Ang )
		elseif core.VSMG_PB == ply then
			ply:SetPos( core:GetPos() +core.SpawnB.Pos ) ply:SetEyeAngles( core.SpawnB.Ang )
		end
	end
end
function ENT:VSMG_Result( num, wit )
	if CLIENT or self:GetXDE_State() != 2 or !istable( vsmg ) then return end
	local Core, Ent, PA, PB = vsmg.core, vsmg.entity, self:GetXDE_PA(), self:GetXDE_PB()
	if !IsValid( PA ) or !IsValid( PB ) then return end
	PA:ScreenFade( SCREENFADE.OUT, Color( 0, 0, 0 ), 1, 5 )
	PB:ScreenFade( SCREENFADE.OUT, Color( 0, 0, 0 ), 1, 5 )
	PA:SetNWInt( "VSMG_Health", 0 ) PB:SetNWInt( "VSMG_Health", 0 )
	PB:SetNWInt( "VSMG_Armor", 0 ) PB:SetNWInt( "VSMG_Armor", 0 )
	if num == 1 then self:SetXDE_WinA( self:GetXDE_WinA() +1 ) elseif num == 2 then self:SetXDE_WinB( self:GetXDE_WinB() +1 ) end
	self:SetXDE_Round( self:GetXDE_Round() +1 )
	if self:GetXDE_WinA() >= 8 or self:GetXDE_WinB() >= 8 or self:GetXDE_Round() >= 16 then
		local res = ( self:GetXDE_WinA() == self:GetXDE_WinB() and 0 or ( self:GetXDE_WinA() > self:GetXDE_WinB() and 1 or 2 ) )
		xdeshe_MenuOpen( PA, "vsmg_result", self, { self:GetXDE_WinA(), self:GetXDE_WinB(), res }, true )
		xdeshe_MenuOpen( PB, "vsmg_result", self, { self:GetXDE_WinA(), self:GetXDE_WinB(), res }, true )
		if self:GetXDE_WinA() >= 8 then
			xdeshe_ChatMessage( PA, "!V", "garrysmod/save_load4.wav" )
			xdeshe_ChatMessage( PB, "!V", "garrysmod/save_load2.wav" )
		elseif self:GetXDE_WinB() >= 8 then
			xdeshe_ChatMessage( PA, "!V", "garrysmod/save_load2.wav" )
			xdeshe_ChatMessage( PB, "!V", "garrysmod/save_load4.wav" )
		else
			xdeshe_ChatMessage( PA, "!V", "garrysmod/save_load1.wav" )
			xdeshe_ChatMessage( PB, "!V", "garrysmod/save_load1.wav" )
		end
		if !wit then local txt = "!V"
			local TA, TB, TL = "", "", false
			if self:GetXDE_WinA() >= 8 then TA, TB, TL = PA:Nick(), PB:Nick(), true
			elseif self:GetXDE_WinB() >= 8 then TB, TA, TL = PA:Nick(), PB:Nick(), true end
			net.Start( "NET_VSMG_WinNotice" ) net.WriteString( TA ) net.WriteString( TB ) net.WriteBool( TL ) net.Broadcast()
		end
		timer.Create( "["..self:EntIndex().."]nextstage", 3, 1, function()
			if IsValid( Ent ) and IsValid( PA ) and IsValid( PB ) and Ent:GetXDE_State() == 3 then
				self:VSMG_Cleanup()
			end
		end )
		self:SetXDE_State( 3 )
		return
	end
	net.Start( "NET_VSMG_HUDNotify" )
	net.WriteString( util.TableToJSON( { "score", num } ) )
	net.Send( { PA, PB } )
	timer.Create( "["..self:EntIndex().."]nextstage", 3, 1, function()
		if IsValid( Ent ) and IsValid( PA ) and IsValid( PB ) and Ent:GetXDE_State() == 2 then
			self:VSMG_BuildGame( num )
		end
	end )
end
function ENT:Draw()
	local pp, aa = LocalToWorld( Vector( 0, 0, 0 ), Angle( 90, 0, 0 ), self:GetPos(), self:GetAngles() )
	render.SetColorMaterial() render.DrawBox( pp, aa, Vector( 0, -95, -47 ), Vector( 0, 95, 47 ), Color( 0, 0, 0, 128 ), true )
	render.SetColorMaterial() render.DrawWireframeBox( pp, aa, Vector( -190, -95, -47 ), Vector( 0, 95, 47 ), Color( 0, 0, 0 ), true )
	local p2, a2 = LocalToWorld( Vector( 0, -95, 95 ), Angle( 90, 90, 0 ), self:GetPos(), self:GetAngles() )
	p2, a2 = LocalToWorld( Vector( 0, 0, 0 ), Angle( 0, 90, 0 ), self:GetPos(), self:GetAngles() )
	cam.Start3D2D( p2, a2, 0.1 )
		draw.TextShadow( {
			text = language.GetPhrase( self.PrintName ),
			pos = { 0, 0 },
			font = "xdeshe_Font7",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255 )
		}, 2, 128 )
		if !game.SinglePlayer() then
			local stt = self:GetXDE_State()
			if stt == 1 then
				local per = math.abs( math.sin( SysTime()*5 ) )*255
				draw.TextShadow( {
					text = language.GetPhrase( "xdeshe.VM_Start" ),
					pos = { 0, 12*10 },
					font = "xdeshe_Font9",
					xalign = TEXT_ALIGN_CENTER,
					yalign = TEXT_ALIGN_CENTER,
					color = Color( per, 255, per )
				}, 2, 128 )
			elseif stt >= 2 then
				local PA, PB = self:GetXDE_PA(), self:GetXDE_PB()
				local WA, WB = self:GetXDE_WinA(), self:GetXDE_WinB()
				if IsValid( PA ) and IsValid( PB ) then
					draw.TextShadow( {
						text = PA:Nick(),
						pos = { -40*10, 12*10 },
						font = "xdeshe_Font9",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( 255, 0, 0 )
					}, 2, 128 )
					draw.TextShadow( {
						text = PB:Nick(),
						pos = { 40*10, 12*10 },
						font = "xdeshe_Font9",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( 0, 255, 255 )
					}, 2, 128 )
					draw.TextShadow( {
						text = WA,
						pos = { -40*10, 24*10 },
						font = "xdeshe_Font9",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( 255, 0, 0 )
					}, 2, 128 )
					draw.TextShadow( {
						text = WB,
						pos = { 40*10, 24*10 },
						font = "xdeshe_Font9",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( 0, 255, 255 )
					}, 2, 128 )
					draw.TextShadow( {
						text = ":",
						pos = { 0, 24*10 },
						font = "xdeshe_Font7",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( 255, 255, 255 )
					}, 2, 128 )
				else
					draw.TextShadow( {
						text = language.GetPhrase( "xdeshe.VM_Going" ),
						pos = { 0, 12*10 },
						font = "xdeshe_Font9",
						xalign = TEXT_ALIGN_CENTER,
						yalign = TEXT_ALIGN_CENTER,
						color = Color( 255, 0, 0 )
					}, 2, 128 )
				end
			else
				draw.RoundedBoxEx( 32, -84*10, -42*10, 168*10, 16*10, Color( 255, 0, 0 ), true, true, false, true )
				draw.RoundedBoxEx( 32, -83*10, -41*10, 166*10, 14*10, Color( 0, 0, 0, 128 ), true, true, false, true )
				draw.RoundedBoxEx( 32, -84*10, -24*10, 50*10, 16*10, Color( 255, 0, 0 ), false, false, true, true )
				draw.RoundedBoxEx( 32, -83*10, -23*10, 48*10, 14*10, Color( 0, 0, 0, 128 ), false, false, true, true )
				draw.Text( {
					text = language.GetPhrase( "xdeshe.VM_PA" ),
					pos = { -82*10, -16*10 },
					font = "xdeshe_Font7",
					xalign = TEXT_ALIGN_LEFT,
					yalign = TEXT_ALIGN_CENTER,
					color = IsValid( self:GetXDE_PA() ) and Color( 255, 255, 0 ) or Color( 255, 255, 255 )
				} )
				local pa = IsValid( self:GetXDE_PA() ) and self:GetXDE_PA():Nick() or language.GetPhrase( "xdeshe.VM_Join" )
				draw.Text( {
					text = pa,
					pos = { -82*10, -34*10 },
					font = "xdeshe_Font7",
					xalign = TEXT_ALIGN_LEFT,
					yalign = TEXT_ALIGN_CENTER,
					color = IsValid( self:GetXDE_PA() ) and Color( 255, 255, 0 ) or Color( 255, 255, 255 )
				} )
				draw.RoundedBoxEx( 32, -44*10, 26*10, 128*10, 16*10, Color( 0, 255, 255 ), true, false, true, true )
				draw.RoundedBoxEx( 32, -43*10, 27*10, 126*10, 14*10, Color( 0, 0, 0, 128 ), true, false, true, true )
				draw.RoundedBoxEx( 32, 34*10, 8*10, 50*10, 16*10, Color( 0, 255, 255 ), true, true, false, false )
				draw.RoundedBoxEx( 32, 35*10, 9*10, 48*10, 14*10, Color( 0, 0, 0, 128 ), true, true, false, false )
				draw.Text( {
					text = language.GetPhrase( "xdeshe.VM_PB" ),
					pos = { 82*10, 16*10 },
					font = "xdeshe_Font7",
					xalign = TEXT_ALIGN_RIGHT,
					yalign = TEXT_ALIGN_CENTER,
					color = IsValid( self:GetXDE_PB() ) and Color( 0, 0, 255 ) or Color( 255, 255, 255 )
				} )
				local pb = IsValid( self:GetXDE_PB() ) and self:GetXDE_PB():Nick() or language.GetPhrase( "xdeshe.VM_Join" )
				draw.Text( {
					text = pb,
					pos = { 81*10, 34*10 },
					font = "xdeshe_Font7",
					xalign = TEXT_ALIGN_RIGHT,
					yalign = TEXT_ALIGN_CENTER,
					color = IsValid( self:GetXDE_PB() ) and Color( 0, 0, 255 ) or Color( 255, 255, 255 )
				} )
			end
		else
			draw.TextShadow( {
				text = language.GetPhrase( "xdeshe.VM_Only" ),
				pos = { 0, 12*10 },
				font = "xdeshe_Font9",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 0, 0 )
			}, 2, 128 )
		end
	cam.End3D2D()
end
