-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_range.lua
local xdesr_values  = {
    [ "Timer" ] = { 30, 60, 90, 120, 0 },
    [ "Health" ] = { 10, 50, 100, 200, 500 },
    [ "Targets" ] = { 1, 2, 3, 4, 5 },
}

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_range"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup     = RENDERGROUP_BOTH

ENT.XDE_Configs     = { -- 规则配置
    1, 2, 3, { false, true, false }, { true, true, false },
}
ENT.XDE_Results     = { 0, 0, 0, 0, 0 } -- 射击数, 命中数, 爆头数, 伤害量, 击杀数

ENT.XDE_PropData    = { -- 静态模型
    { "models/hunter/plates/plate8x8.mdl", Vector( 189 +332, 0, 0 ), Angle( 0, 0, 0 ), Color( 255, 255, 255 ), "phoenix_storms/road" },
    { "models/hunter/plates/plate6x8.mdl", Vector( 189, 0, 0 ), Angle( 0, 0, 0 ), Color( 255, 255, 255 ), "phoenix_storms/road" },
    { "models/hunter/plates/plate3x16.mdl", Vector( 0 +332, 190, 69 ), Angle( 90, 90, 0 ), Color( 255, 255, 255 ), "phoenix_storms/concrete1" },
    { "models/hunter/plates/plate3x16.mdl", Vector( 0 +332, -190, 69 ), Angle( 90, 90, 0 ), Color( 255, 255, 255 ), "phoenix_storms/concrete1" },
    { "models/hunter/plates/plate3x8.mdl", Vector( 379 +332, 0, 69 ), Angle( 90, 0, 0 ), Color( 255, 255, 255 ), "phoenix_storms/concrete1" },
    { "models/hunter/plates/plate05x8.mdl", Vector( 48, 0, 13 ), Angle( 90, 0, 0 ), Color( 255, 255, 255 ), "phoenix_storms/concrete0" },
    { "models/hunter/plates/plate025x8.mdl", Vector( 48, 0, 26 ), Angle( 0, 0, 0 ), Color( 255, 255, 255 ), "phoenix_storms/concrete0" },
}
ENT.XDE_PropEnts    = {} -- 模型列表

ENT.XDE_EntWall     = nil -- 会动的墙
ENT.XDE_EntDisplay  = nil -- 配置显示屏
ENT.XDE_Targets     = {} -- 目标列表
ENT.XDE_Positions   = {} -- 已占据位置
ENT.XDE_NextSpawn   = 0 -- 刷怪间隔

function ENT:SetupDataTables()
    self:NetworkVar( "Int", 0, "State" )
    self:NetworkVar( "Int", 1, "Kills" )
    self:NetworkVar( "Float", 0, "Timeout" )
end

function ENT:RefreshData()
    self:SetState( 0 )
    self:SetKills( 0 )
    self:SetTimeout( 0 )
    self:BuildProps()
end

function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end

	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, math.Round( ( ply:EyeAngles().yaw )/90 )*90, 0 ) )
	ent:Spawn()
	ent:Activate()

	return ent
end

function ENT:Initialize()
	if CLIENT then
        self:SetRenderBounds( Vector( -512, -512, -512 ), Vector( 512, 512, 512 ) )
        self:DrawShadow( false )
        return
    end
	self:SetModel( "models/hunter/plates/plate2x8.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	
	local phys = self:GetPhysicsObject()
	if IsValid( phys ) then
		phys:AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
		phys:AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
		phys:EnableMotion( false )
        self:SetMoveType( MOVETYPE_NONE )
	end

    self:RefreshData()
end

function ENT:BuildProps()
    self:SetMaterial( "phoenix_storms/concrete3" )

    for k, v in ipairs( self.XDE_PropData ) do
        if !IsValid( self.XDE_PropEnts[ k ] ) then
            local prop = ents.Create( "prop_physics"..( game.SinglePlayer() and "" or "_multiplayer" ) )
            prop:SetModel( v[ 1 ] )
            prop:SetPos( self:LocalToWorld( v[ 2 ] ) )
            prop:SetAngles( self:LocalToWorldAngles( v[ 3 ] ) )
            prop:SetColor( v[ 4 ] )
            prop:SetMaterial( v[ 5 ] )
            xdeshe_NoTool( prop )
            prop:Spawn() prop:SetParent( self )
            prop:GetPhysicsObject():EnableMotion( false )
            self:DeleteOnRemove( prop )
        end
    end

    if !IsValid( self.XDE_EntWall ) then

        local dis = 1
        for k, v in ipairs( self.XDE_Configs[ 5 ] ) do
            if v == true then dis = k end
        end

        local ent = ents.Create( "prop_physics"..( game.SinglePlayer() and "" or "_multiplayer" ) )
        ent:SetPos( self:LocalToWorld( Vector( 96 +192*dis, 0, 69 ) ) )
        ent:SetAngles( self:LocalToWorldAngles( Angle( 90, 0, 0 ) ) )
        ent:SetModel( "models/hunter/plates/plate3x8.mdl" )
        ent:SetMaterial( "models/combine_scanner/scanner_eye" )
        xdeshe_NoTool( ent )
        ent:Spawn() ent:SetParent( self )
        ent:GetPhysicsObject():EnableMotion( false )
        ent:SetCollisionGroup( COLLISION_GROUP_WORLD )
        
        self:DeleteOnRemove( ent )
        self.XDE_EntWall = ent
    end

    if !IsValid( self.XDE_EntDisplay ) then
        local ent = ents.Create( "xdesr_screen" )
        ent:SetPos( self:LocalToWorld( Vector( 48, 0, 75 ) ) )
        ent:SetAngles( self:LocalToWorldAngles( Angle( 90, 0, 0 ) ) )
        ent:Spawn() ent:SetParent( self )
        ent:GetPhysicsObject():EnableMotion( false )
        ent:SetBase( self )
        ent:UpdateConfigs()
        
        self:DeleteOnRemove( ent )
        self.XDE_EntDisplay = ent
    end

end

function ENT:FindPlayers()
    local plys = {}
    for k, v in ipairs( ents.FindInBox( self:LocalToWorld( Vector( -712, -192, 0 ) ), self:LocalToWorld( Vector( 712, 192, 192 ) ) ) ) do
        if !IsValid( v ) or !v:IsPlayer() or !v:Alive() then continue end
        if !xdeshe_InBox( v, self:GetPos(), self:GetAngles(), Vector( -48, -192, 0 ), Vector( 712, 192, 192 ) ) then continue end
        table.insert( plys, v )

        if self:GetState() == 2 then
            v.xdesr_Range = { self, CurTime() +0.2 }
        end
    end
    return plys
end

function ENT:StartGame()
    if self:GetState() != 0 then return false end
    local plys = self:FindPlayers()
    if #plys <= 0 then return false end

    self.XDE_Results = { 0, 0, 0, 0, 0 }
    self.XDE_NextSpawn = 0

    self:SetTimeout( CurTime() +3 )
    self:SetKills( 0 )
    self:SetState( 1 )
    self:NextThink( CurTime() )
    return true
end

function ENT:EndGame()
    if CLIENT then return end
    local display = self.XDE_EntDisplay

    for k, v in pairs( self.XDE_Targets ) do
        if IsValid( v ) then v:Remove() end
    end
    self.XDE_Targets = {}

    if self:GetState() == 1 then
        if IsValid( display ) then
            display:SetNotSolid( false ) display:SetState( 0 )
        end

        self:SetState( 0 )
        self:NextThink( CurTime() )
        return true
    elseif self:GetState() == 2 then
        if IsValid( display ) then
            display:SetNotSolid( false ) display:SetState( 3 )
            display:EmitSound( "buttons/combine_button1.wav" )
            display:SetResults( util.TableToJSON( self.XDE_Results ) )
        end

        self:SetState( 0 )
        self:NextThink( CurTime() )
        return true
    end

    return false
end

function ENT:Think()
    if CLIENT then self:SetNextClientThink( CurTime() +3600 ) return true end
    local state = self:GetState()

    if state == 0 then
        self:NextThink( CurTime() +3600 )
    elseif state == 1 then
        if self:GetTimeout() > CurTime() then
            if #self:FindPlayers() <= 0 then
                self:EndGame() return true
            end
        else
            local tim = xdesr_values[ "Timer" ][ self.XDE_Configs[ 1 ] ]
            self:SetTimeout( tim > 0 and ( CurTime() +tim ) or 0 )
            self:SetState( 2 )
        end
        self:NextThink( CurTime() +0.01 )
    elseif state == 2 then
        if #self:FindPlayers() <= 0 then
            self:EndGame() return true
        end

        if self:GetTimeout() <= 0 or self:GetTimeout() > CurTime() then
            if self.XDE_NextSpawn <= CurTime() and #self.XDE_Targets < xdesr_values[ "Targets" ][ self.XDE_Configs[ 3 ] ] then
                local tar = self:SpawnTarget()
                if IsValid( tar ) then
                    table.insert( self.XDE_Targets, tar )
                    self.XDE_NextSpawn = CurTime() +math.Rand( 0.5, 1 )
                end
            end
            for k, v in ipairs( self.XDE_Targets ) do
                if !IsValid( v ) then table.remove( self.XDE_Targets, k ) break end
            end
        else
            self:EndGame() return true
        end

        self:NextThink( CurTime() +0.01 )
    end

    return true
end

function ENT:SpawnTarget()
    local conf = self.XDE_Configs

    for _, i in RandomPairs( { 1, 2, 3 } ) do
        if !conf[ 5 ][ i ] then continue end

        local frm, tow = nil, nil
        for p=1, 2 do
            for _, h in RandomPairs( { 1, 2, 3, 4, 5, 6, 7, 8, 9 } ) do
                for _, z in RandomPairs( { 1, 2, 3 } ) do
                    if IsValid( self.XDE_Positions[ i.."_"..h.."_"..z ] ) then continue end
                    if p == 2 and frm[ 1 ] == h and frm[ 2 ] == z then continue end
                    if p == 1 then frm = { h, z } else tow = { h, z } end
                end
            end
        end

        if frm == nil then continue end

        --[[
        debugoverlay.Box( self:LocalToWorld( Vector( 64 +64*frm[ 2 ], 42*( frm[ 1 ]-5 ), 0 ) ), Vector( -16, -16, 0 ), Vector( 16, 16, 64 ), 1, Color( 255, 255, 255, 32 ) )
        if tow then
            debugoverlay.Box( self:LocalToWorld( Vector( 64 +64*tow[ 2 ], 42*( tow[ 1 ]-5 ), 0 ) ), Vector( -16, -16, 0 ), Vector( 16, 16, 64 ), 1, Color( 255, 255, 0, 32 ) )
        end
        ]]--

        local mov = 1
        for _, i in RandomPairs( { 1, 2, 3 } ) do
            if !conf[ 4 ][ i ] then continue end
            mov = i  break
        end
        if mov == 1 then tow = nil end

        local ent = ents.Create( "xdesr_threat" )
        ent:SetPos( self:LocalToWorld( Vector( 64 +64*( i-1 )*3 +64*frm[ 2 ], 42*( frm[ 1 ]-5 ), 3 ) ) )
        ent:SetAngles( self:LocalToWorldAngles( Angle( 0, 180, 0 ) ) )
        ent:SetParent( self )

        self.XDE_Positions[ i.."_"..frm[ 1 ].."_"..frm[ 2 ] ] = ent
        if tow then self.XDE_Positions[ i.."_"..tow[ 1 ].."_"..tow[ 2 ] ] = ent end

        ent:SetMaxHealth( xdesr_values[ "Health" ][ conf[ 2 ] ] or 1 )
        ent:SetHealth( ent:GetMaxHealth() )

        ent:SetBase( self )
        ent.XDE_Row = i
        ent.XDE_PosA = frm
        ent.XDE_PosB = tow
        ent:SetAction( mov-1 )

        ent:Spawn() ent:Activate()
        self:DeleteOnRemove( ent )

        return ent
    end

    return nil
end

if true then local CLASS = "xdesr_screen"
    local SENT       = {}
    SENT.PrintName 	 = ""
    SENT.Spawnable 	 = false
    SENT.Base 		 = "base_gmodentity"
    SENT.RenderGroup = RENDERGROUP_BOTH

    SENT.XDE_Configs = table.Copy( ENT.XDE_Configs )
    SENT.XDE_Results = { 0, 0, 0, 0, 0 } -- 射击数, 命中数, 爆头数, 伤害量, 击杀数
    SENT.XDE_Updater = nil

    function SENT:SetupDataTables()
        self:NetworkVar( "Entity", 0, "Base" )
        self:NetworkVar( "Int", 0, "State" )
        self:NetworkVar( "Bool", 0, "Locked" )
        self:NetworkVar( "String", 0, "Configs" )
        self:NetworkVar( "String", 1, "Results" )

        self:NetworkVarNotify( "Results", function( self, name, old, new )
            if old == new then return end
            local tbl = util.JSONToTable( new )
            self.XDE_Results = istable( tbl ) and tbl or { 0, 0, 0, 0, 0 }
        end )
    end

    function SENT:UpdateConfigs()
        if SERVER then
            local base, conf = self:GetBase(), self.XDE_Configs

            if IsValid( base ) and IsValid( base.XDE_EntWall ) then
                local dis = 1
                for k, v in ipairs( conf[ 5 ] ) do
                    if v == true then dis = k end
                end
                base.XDE_EntWall:SetPos( Vector( 96 +192*dis, 0, 69 ) )
            end

            self:SetConfigs( util.TableToJSON( conf ) )
        else
            local tbl = util.JSONToTable( self.XDE_Updater )
            if istable( tbl ) then self.XDE_Configs = tbl end
        end
    end

    function SENT:Initialize()
        if CLIENT then return end
        self:SetModel( "models/hunter/plates/plate2x4.mdl" )
        self:SetMaterial( "models/combine_scanner/scanner_eye" )
        self:PhysicsInit( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:SetSolid( SOLID_VPHYSICS )
        self:SetUseType( SIMPLE_USE )
        
        local phys = self:GetPhysicsObject()
        if IsValid( phys ) then
            phys:AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
            phys:AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
            phys:EnableMotion( false )
        end
        self:SetCollisionGroup( COLLISION_GROUP_WORLD )
        xdeshe_NoTool( self )
    end

    function SENT:Use( act )
        if !IsValid( act ) or !act:IsPlayer() or !act:Alive() then return end
        local base = self:GetBase()
        if !IsValid( base ) then return end

        self:DoTouch( act )
    end

    function SENT:DoTouch( act )
        if !IsValid( act ) or !act:IsPlayer() or !act:Alive() then return end
        if act:GetUseEntity() != self or self:GetLocked() then return end
        
        local tr = util.TraceHull( {
            start = act:EyePos(),
            endpos = act:EyePos() +act:GetAimVector()*1024,
            filter = { self },
            whitelist = true,
            mask = MASK_SHOT,
            mins = Vector( -1, -1, -1 ),
            maxs = Vector( 1, 1, 1 ),
        } )
        if !IsValid( tr.Entity ) or tr.Entity != self then return end
        pos = self:WorldToLocal( tr.HitPos )
        if pos.z > -2 then return end

        local mii, maa = self:OBBMins(), self:OBBMaxs()
        local aimX, aimY = math.Round( -( pos.y +mii.y ) -0.4, 1 ), math.Round( pos.x +maa.x -0.2, 1 )

        local function CheckButton( x, y, w, h )
            return aimX > x*0.1 and aimY > y*0.1 and aimX <= ( x +w )*0.1 and aimY <= ( y +h )*0.1
        end

        local state = self:GetState()
        local base = self:GetBase()
        if !IsValid( base ) then return end

        if state == 0 then -- 主菜单

            if CheckButton( 663, 474, 568, 142 ) then -- 开始
                if base:StartGame() then
                    base.XDE_Configs = table.Copy( self.XDE_Configs )
                    self:EmitSound( "buttons/button15.wav" )
                    self:SetNotSolid( true )
                    self:SetState( 2 )
                end
                return
            end
            
            if CheckButton( 663, 712, 568, 142 ) then -- 选项
                self:EmitSound( "buttons/button15.wav" )
                self:SetState( 1 )
                return
            end

        elseif state == 1 then -- 选项

            local conf = self.XDE_Configs

            for i=1, 5 do
                if CheckButton( ( 512 +96 +( i-1 )*( 192 +16 ) ), 64, 192, 64 ) then
                    self:EmitSound( "buttons/button15.wav" )
                    conf[ 1 ] = i  self:UpdateConfigs()
                    return
                end
            end

            for i=1, 5 do
                if CheckButton( ( 512 +96 +( i-1 )*( 192 +16 ) ), 64 +128*1, 192, 64 ) then
                    self:EmitSound( "buttons/button15.wav" )
                    conf[ 2 ] = i  self:UpdateConfigs()
                    return
                end
            end

            for i=1, 5 do
                if CheckButton( ( 512 +96 +( i-1 )*( 192 +16 ) ), 64 +128*2, 192, 64 ) then
                    self:EmitSound( "buttons/button15.wav" )
                    conf[ 3 ] = i  self:UpdateConfigs()
                    return
                end
            end

            for i=1, 3 do
                if CheckButton( ( 512 +96 +( i-1 )*( 192 +16 ) ), 64 +128*3, 192, 64 ) then
                    self:EmitSound( "buttons/button15.wav" )
                    conf[ 4 ][ i ] = !conf[ 4 ][ i ]
                    local tot = 0
                    for i2=1, 3 do if conf[ 4 ][ i2 ] == false then tot = tot +1 end end
                    if tot == 3 then conf[ 4 ][ i ] = true end
                    self:UpdateConfigs()
                    return
                end
            end

            for i=1, 3 do
                if CheckButton( ( 512 +96 +( i-1 )*( 192 +16 ) ), 64 +128*4, 192, 64 ) then
                    self:EmitSound( "buttons/button15.wav" )
                    conf[ 5 ][ i ] = !conf[ 5 ][ i ]
                    local tot = 0
                    for i2=1, 3 do if conf[ 5 ][ i2 ] == false then tot = tot +1 end end
                    if tot == 3 then conf[ 5 ][ i ] = true end
                    self:UpdateConfigs()
                    return
                end
            end

            if CheckButton( 663, 712, 568, 142 ) then -- 返回
                self:EmitSound( "buttons/button15.wav" )
                self:SetState( 0 )
                return
            end

        elseif state == 3 then -- 结算

            if CheckButton( 663, 712, 568, 142 ) then -- 返回
                self:EmitSound( "buttons/button15.wav" )
                self:SetState( 0 )
                return
            end
            
        end

    end

    function SENT:OnDuplicated() self:Remove() end
    function SENT:OnRestore() if SERVER then self:Remove() end end

    if CLIENT then
        local function lg( txt ) return language.GetPhrase( "xdeshe."..txt ) end

        function SENT:Draw()
            if self.XDE_Updater != self:GetConfigs() then
                self.XDE_Updater = self:GetConfigs()
                self:UpdateConfigs()
            end
            
            local ang = self:LocalToWorldAngles( Angle( 0, -90, 180 ) )
            local mii, maa = self:OBBMins(), self:OBBMaxs()
            local pos = self:LocalToWorld( Vector( mii.y/2, maa.x -mii.x, mii.z ) )

            local ply, state = LocalPlayer(), self:GetState()
            local staX, staY = 6, 2
            local scrW, scrH = maa.x*40 -12, maa.y*10 -2
            local base = self:GetBase()

            local aimX, aimY = -1, -1
            if IsValid( ply ) and ply:GetUseEntity() == self and ply:GetEyeTrace() and ply:GetEyeTrace().Entity == self then
                local pos = self:WorldToLocal( ply:GetEyeTrace().HitPos )
                if pos.z <= -1.5 then
                    aimX, aimY = math.Round( -( pos.y +mii.y ) ), math.Round( pos.x +maa.x )
                end
            end

            local function DoButton( x, y, w, h, t, lock )
                local hov = ( aimX > x/10 and aimY > y/10 and aimX <= ( x +w )/10 and aimY <= ( y +h )/10 )
                
                local bak = lock and Color( 0, 64, 0, 128 ) or ( hov and Color( 0, 32, 64, 128 ) or Color( 0, 0, 0, 128 ) )
                surface.SetDrawColor( bak )
                surface.DrawRect( staX +x, staY +y, w, h )

                local col = lock and Color( 0, 255, 0 ) or ( hov and Color( 0, 192, 255 ) or Color( 255, 255, 255 ) )
                surface.SetDrawColor( col )
                surface.DrawOutlinedRect( staX +x, staY +y, w, h, 4 )

                draw.SimpleText( t, "xdeshe_Font9", staX +x +w/2, staY +y +h/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end

            cam.Start3D2D( pos, ang, 0.1 )
                if state != 2 then
                    surface.SetDrawColor( Color( 0, 0, 0, 64 ) )
                    surface.DrawRect( staX, staY, scrW, scrH )
                    surface.SetDrawColor( Color( 255, 255, 255 ) )
                    surface.DrawOutlinedRect( staX, staY, scrW, scrH )
                end

                local conf = self.XDE_Configs

                if state == 0 then -- 主菜单

                    draw.SimpleText( lg( "sent_range" ), "xdeshe_Font8", staX +scrW/2, staY +128, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

                    DoButton( scrW/2 -scrW*0.15, scrH*0.5, scrW*0.3, scrH*0.15, lg( "Start" ), false )
                    DoButton( scrW/2 -scrW*0.15, scrH*0.75, scrW*0.3, scrH*0.15, lg( "Options" ), false )

                elseif state == 1 then -- 选项

                    draw.SimpleText( lg( "sr_time" ), "xdeshe_Font9", staX +512, staY +96, Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    for i=1, 5 do
                        DoButton( staX +512 +96 +( i-1 )*( 192 +16 ), staY +96 -32, 192, 64, lg( "sr_time"..i ), conf[ 1 ] == i )
                    end

                    draw.SimpleText( lg( "sr_health" ), "xdeshe_Font9", staX +512, staY +96 +128*1, Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    for i=1, 5 do
                        DoButton( staX +512 +96 +( i-1 )*( 192 +16 ), staY +96 +128*1 -32, 192, 64, lg( "sr_health"..i ), conf[ 2 ] == i )
                    end

                    draw.SimpleText( lg( "sr_amount" ), "xdeshe_Font9", staX +512, staY +96 +128*2, Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    for i=1, 5 do
                        DoButton( staX +512 +96 +( i-1 )*( 192 +16 ), staY +96 +128*2 -32, 192, 64, lg( "sr_amount"..i ), conf[ 3 ] == i )
                    end

                    draw.SimpleText( lg( "sr_move" ), "xdeshe_Font9", staX +512, staY +96 +128*3, Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    for i=1, 3 do
                        DoButton( staX +512 +96 +( i-1 )*( 192 +16 ), staY +96 +128*3 -32, 192, 64, lg( "sr_move"..i ), conf[ 4 ][ i ] == true )
                    end

                    draw.SimpleText( lg( "sr_dist" ), "xdeshe_Font9", staX +512, staY +96 +128*4, Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    for i=1, 3 do
                        DoButton( staX +512 +96 +( i-1 )*( 192 +16 ), staY +96 +128*4 -32, 192, 64, lg( "sr_dist"..i ), conf[ 5 ][ i ] == true )
                    end

                    DoButton( scrW/2 -scrW*0.15, scrH*0.75, scrW*0.3, scrH*0.15, lg( "Back" ), false )

                elseif state == 2 then -- 游戏
                    local base = self:GetBase()
                    if !IsValid( base ) then return end
                    local tim = math.max( 0, math.ceil( base:GetTimeout() -CurTime() ) )

                    if base:GetState() == 1 and base:GetTimeout() > 0 then
                        if self.XDE_Counter != tim and tim > 0 then
                            self.XDE_Counter = tim
                            self:EmitSound( "weapons/ar2/ar2_empty.wav" )
                        end

                        if tim > 0 then
                            draw.SimpleTextOutlined( tostring( math.abs( tim ) ), "xdeshe_Font8", staX +scrW/2, staY +scrH*0.85
                            , Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
                        end

                    elseif base:GetState() == 2 then
                        if self.XDE_Counter then
                            self.XDE_Counter = nil
                            self:EmitSound( "weapons/ak47/ak47_boltpull.wav" )
                        end

                        draw.SimpleTextOutlined( lg( "Kills" ), "xdeshe_Font9", staX +scrW/2 -48*10, staY +scrH*0.85
                        , Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
                        draw.SimpleTextOutlined( base:GetKills(), "xdeshe_Font9", staX +scrW/2 -48*10, staY +scrH*0.85 +64
                        , Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )

                        if base:GetTimeout() > 0 then
                            draw.SimpleTextOutlined( lg( "Timeout" ), "xdeshe_Font9", staX +scrW/2 +48*10, staY +scrH*0.85
                            , Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )

                            tim = math.max( 0, base:GetTimeout() -CurTime() )
                            local mii = math.floor( tim/60 )  local sec = ( tim -mii*60 )
                            local mmm = math.floor( sec )  local xxx = math.floor( ( sec -mmm )*100 )

                            draw.SimpleTextOutlined( xdeshe_SNum( mii )..":"..xdeshe_SNum( mmm )..":"..xdeshe_SNum( xxx ),
                            "xdeshe_Font9", staX +scrW/2 +48*10, staY +scrH*0.85 +64
                            , mmm < 10 and Color( 255, 0, 0 ) or Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )

                            if mmm < 10 then
                                if !self.XDE_Counter2 or self.XDE_Counter2 != mmm then
                                    self.XDE_Counter2 = mmm
                                    self:EmitSound( "buttons/blip1.wav" )
                                end
                            end
                        end
                    end

                elseif state == 3 then -- 结算
                    local res = self.XDE_Results

                    draw.SimpleText( lg( "Result" ), "xdeshe_Font7", staX +scrW/2, staY +144,
                    Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

                    draw.SimpleText( lg( "sr_tkills" ), "xdeshe_Font9", staX +scrW/2, staY +192 +100,
                    Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    draw.SimpleText( tostring( res[ 5 ] ), "xdeshe_Font9", staX +scrW/2 +4, staY +192 +100,
                    Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    draw.SimpleText( lg( "sr_tdamage" ), "xdeshe_Font9", staX +scrW/2, staY +192 +100*2,
                    Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    draw.SimpleText( tostring( math.Round( res[ 4 ] ) ), "xdeshe_Font9", staX +scrW/2 +4, staY +192 +100*2,
                    Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    draw.SimpleText( lg( "sr_acc" ), "xdeshe_Font9", staX +scrW/2, staY +192 +100*3,
                    Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    draw.SimpleText( math.Round( res[ 1 ] == 0 and 0 or ( res[ 2 ]/res[ 1 ] )*100, 2 ).."% ".. "( "..res[ 2 ].." / "..res[ 1 ].." )", "xdeshe_Font9", staX +scrW/2 +4, staY +192 +100*3,
                    Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    draw.SimpleText( lg( "sr_head" ), "xdeshe_Font9", staX +scrW/2, staY +192 +100*4,
                    Color( 255, 255, 255 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    draw.SimpleText( math.Round( res[ 2 ] == 0 and 0 or ( res[ 3 ]/res[ 2 ] )*100, 2 ).."% ".. "( "..res[ 3 ].." / "..res[ 2 ].." )", "xdeshe_Font9", staX +scrW/2 +4, staY +192 +100*4,
                    Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    DoButton( scrW/2 -scrW*0.15, scrH*0.75, scrW*0.3, scrH*0.15, lg( "Back" ), false )

                end

            cam.End3D2D()
        end
    end

    scripted_ents.Register( SENT, CLASS )
end

if true then local CLASS = "xdesr_threat"
    local SENT       = {}
    SENT.PrintName 	 = ""
    SENT.Spawnable 	 = false
    SENT.Base 		 = "base_ai"
    SENT.RenderGroup = RENDERGROUP_BOTH
    SENT.Type	     = "ai"
    SENT.AutomaticFrameAdvance	= true

    SENT.XDE_Holds   = {
        [ "normal" ] = { "idle_all_01", "walk_all", "run_all_01", "cidle_all", "cwalk_all" },
        [ "pistol" ] = { "idle_pistol", "walk_pistol", "run_pistol", "cidle_pistol", "cwalk_pistol" },
        [ "revolver" ] = { "idle_revolver", "walk_revolver", "run_revolver", "cidle_revolver", "cwalk_revolver" },
        [ "smg1" ] = { "idle_smg1", "walk_smg1", "run_smg1", "cidle_smg1", "cwalk_smg1" },
        [ "ar2" ] = { "idle_ar2", "walk_ar2", "run_ar2", "cidle_ar2", "cwalk_ar2" },
        [ "shotgun" ] = { "idle_shotgun", "walk_shotgun", "run_shotgun", "cidle_shotgun", "cwalk_shotgun" },
    }
    SENT.XDE_HoldSel = { "pistol", "revolver", "smg1", "ar2", "shotgun" }
    
    SENT.XDE_Flinch  = nil
    SENT.XDE_MoveAcc = 0
    SENT.XDE_Wait    = 0
    SENT.XDE_Row     = 0

    function SENT:SetupDataTables()
        self:NetworkVar( "Int", 0, "Anim" )
        self:NetworkVar( "Int", 1, "AnimType" )
        self:NetworkVar( "Int", 2, "Action" )
        self:NetworkVar( "String", 0, "HoldType" )

        self:NetworkVar( "Entity", 0, "Base" )
        self:NetworkVar( "Bool", 0, "Dead" )

        self:NetworkVar( "Float", 1, "APit" )
        self:NetworkVar( "Float", 2, "AYaw" )
        self:NetworkVar( "Float", 3, "Effect" )

        if CLIENT then return end

        self:NetworkVarNotify( "HoldType", function( self, name, old, new )
            if old == new then return end
            self:UpdateAnim( self.XDE_Holds[ new ][ self:GetAnimType() +1 ] )
        end )

        self:NetworkVarNotify( "AnimType", function( self, name, old, new )
            if old == new then return end
            self:UpdateAnim( self.XDE_Holds[ self:GetHoldType() ][ new +1 ] )
        end )

        self:NetworkVarNotify( "Dead", function( self, name, old, new )
            if old == new then return end
        end )
    end

    function SENT:Initialize()
        if SERVER then
            self:SetUseType( SIMPLE_USE )
            self:SetCollisionGroup( COLLISION_GROUP_PASSABLE_DOOR )
            self:SetLagCompensated( true )
            self:ClearSchedule()
            self:InitPhys( "models/player/combine_super_soldier.mdl" )

            //self:SetMaterial( "models/debug/debugwhite" )
            self:EmitSound( "player/portal_enter"..math.random( 1, 2 )..".wav", 80, math.random( 100, 105 ), 0.8 )
            
            self:SetHoldType( self.XDE_HoldSel[ math.random( #self.XDE_HoldSel ) ] )
            self:SetAnimType( 0 )
            self:SetEffect( CurTime() +0.2 )
        else self:DrawShadow( true ) end

        if self:GetHitBoxCount( 0 ) > 0 then
            self:SetSurroundingBoundsType( BOUNDS_HITBOXES )
        end
    end

    function SENT:GetPlayerColor()
        local per = math.Clamp( self:Health()/self:GetMaxHealth(), 0, 1 )
        return Vector( 1, per, per )
    end

    function SENT:InitPhys( mdl ) -- 初始化模型
        self:SetModel( mdl )
        self:ClearSchedule()
        local sca = self:GetModelScale()
        local min, max = self:GetModelBounds()
        min, max = Vector( min.x*sca, min.y*sca, math.max( 0, min.z*sca ) ), max*sca
        self:EnableCustomCollisions( true )
        self:PhysicsInitBox( min, max )
        self:SetCollisionBounds( min/sca, max/sca )
        self:SetSolid( SOLID_VPHYSICS )
        self:GetPhysicsObject():EnableMotion( false )
        self:SetMoveType( MOVETYPE_NONE )
        self:SetBloodColor( BLOOD_COLOR_RED )
        
        timer.Simple( 0, function() if !IsValid( self ) then return end
            if self:GetModel() == "" or !IsValid( self:GetPhysicsObject() ) then
                self:InitPhys( "models/player/combine_super_soldier.mdl" )
            end
        end )
    end

    function SENT:UpdateAnim( anim )
        if self:GetDead() then return end
        self:SetAnim( isstring( anim ) and self:LookupSequence( anim ) or anim )
    end

    function SENT:OnTakeDamage( dmg )
        if self:GetDead() then return end
        local base = self:GetBase()
        if !IsValid( base ) then return end
        local atk = dmg:GetAttacker()
        if !IsValid( atk ) or !atk:IsPlayer() or atk.xdesr_Range == nil
        or atk.xdesr_Range[ 1 ] != base or atk.xdesr_Range[ 2 ] <= CurTime() then return end
        
        if self:Health() > 0 and self:GetMaxHealth() > 0 and dmg:GetDamage() > 0 then
            self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )

            local fli, grp = 3, -1
            local tr = util.QuickTrace( dmg:GetDamagePosition(), dmg:GetDamageForce(), atk != self and atk or nil )
            if tr.Entity == self then
                grp = tr.HitGroup
                if grp == HITGROUP_HEAD then fli = 1
                elseif grp == HITGROUP_CHEST or grp == HITGROUP_STOMACH then
                    fli = ( grp == HITGROUP_CHEST and 2 or 3 )
                else fli = 4 end
            end

            base.XDE_Results[ 4 ] = base.XDE_Results[ 4 ] +dmg:GetDamage()

            if self:Health() <= 0 then
                self:SetDead( true )
                self:SetHealth( 0 ) self:SetMaxHealth( 0 )
                local rag = xdeshe_BecomeRagdoll( self )
                rag:SetColor( Color( 255, 0, 0 ) )
                rag:GetPhysicsObject():ApplyForceOffset( dmg:GetDamageForce()*4, dmg:GetDamagePosition() )
                rag:Fire( "FadeAndRemove" )

                if grp == HITGROUP_HEAD then self:EmitSound( "buttons/bell1.wav", 85, math.random( 100, 105 ), 1 )
                elseif grp == HITGROUP_CHEST or grp == HITGROUP_STOMACH then self:EmitSound( "buttons/button17.wav", 85, math.random( 100, 105 ), 1 )
                else self:EmitSound( "buttons/button17.wav", 85, math.random( 80, 85 ), 1 ) end

                base.XDE_Results[ 5 ] = base.XDE_Results[ 5 ] +1
                base:SetKills( base.XDE_Results[ 5 ] )
            else
                self:DoFlinch( fli )
                local per = math.Clamp( self:Health()/self:GetMaxHealth(), 0, 1 )
                //self:SetColor( Color( 255, per*255, per*255 ) )
            end
        end
    end

    local FLINCH_ANIMS  = { -- 受击动作
        { "flinch_head_01", "flinch_head_02", "flinch_02" }, -- 头
        { "flinch_phys_01", "flinch_phys_02" }, -- 身
        { "flinch_stomach_01", "flinch_stomach_02" }, -- 腹
        { "flinch_shoulder_l", "flinch_shoulder_r" }, -- 肢
    }
    function SENT:DoFlinch( inp )
        if self.XDE_Flinch and self:IsValidLayer( self.XDE_Flinch ) then return end
        if !isnumber( inp ) then inp = 2 end
        local tab = FLINCH_ANIMS[ inp ]
        if !istable( tab ) then return end

        local ani = self:LookupSequence( tab[ math.random( #tab ) ] )
        if ani <= 0 then return end
        self.XDE_Flinch = self:AddGestureSequence( ani, true )
    end

    function SENT:Think()
        if self:GetDead() then return true end
        self:NextThink( CurTime() +0 )
        
        if SERVER then
            local anim_fr = self:GetSequenceName( self:GetSequence() )
            local anim_to = self:GetSequenceName( self:GetAnim() )
            if anim_fr != anim_to then
                self:ResetSequence( anim_to )
                self:SetPlaybackRate( 1 )
                self:SetCycle( ( self:EntIndex()/10 +RealTime()*1.5 ) %1 )
            end
        end

        if IsValid( self:GetBase() ) and self:GetAction() >= 1 and self.XDE_PosA and self.XDE_PosB and self.XDE_Wait <= CurTime() then
            local base = self:GetBase()
            
            if !self.XDE_Desti then self.XDE_Desti = self.XDE_PosB end
            local spd = 1 -math.Clamp( ( self.XDE_MoveAcc -CurTime() )/( self:GetAction() == 1 and 0.4 or 0.2 ), 0, 1 )
            local des = base:LocalToWorld( Vector( 64 +64*( self.XDE_Row -1 )*3 +64*self.XDE_Desti[ 2 ], 42*( self.XDE_Desti[ 1 ]-5 ), 3 ) )
            local tar = self:GetPos() +( des -self:GetPos() ):GetNormalized()*1.5*self:GetAction()*spd

            if self:GetAnimType() != self:GetAction() then
                self:SetAnimType( self:GetAction() )
                self.XDE_MoveAcc = CurTime() +( self:GetAction() == 1 and 0.4 or 0.2 )
            end

            local VM = ( Vector( 64 +64*self.XDE_Desti[ 2 ], 42*( self.XDE_Desti[ 1 ]-5 ), 4 ) -self:GetPos() ):Angle()
            local VA = Angle( 0, 0, 0 )
            local _, AA = WorldToLocal( Vector(), VA, Vector(), VM )
            local NP = 1
            local NY = AA.yaw/90
            if ( NY > 0 and NY <= 1 ) then
                NY = NY  NP = 1 -NY
            elseif ( NY > 1 and NY <= 2 ) then
                NY = 1 -( NY -1 )  NP = -1 +NY
            elseif ( NY <= 0 and NY > -1 ) then
                NY = NY  NP = 1 +NY
            elseif ( NY <= -1 and NY >= -2 ) then
                NY = -1 -( NY +1 )  NP = -( 1 +NY )
            end
            self:SetPoseParameter( "move_x", math.Round( NP*spd, 2 ) )
            self:SetPoseParameter( "move_y", math.Round( NY*spd, 2 ) )
            self:SetPlaybackRate( 1 )

            local dis_des = des:Distance( self:GetPos() )
            local dis_tar = tar:Distance( self:GetPos() )
            
            if dis_tar < dis_des then
                self:SetPos( tar )
            else
                self:SetPos( des )
                self:SetAnimType( 0 )
                self.XDE_Desti = self.XDE_Desti == self.XDE_PosA and self.XDE_PosB or self.XDE_PosA
                self.XDE_Wait = CurTime() +math.Rand( 0.1, 0.3 )
            end

        end

        return true
    end
    
    function SENT:OnDuplicated() self:Remove() end
    function SENT:OnRestore() if SERVER then self:Remove() end end

    if CLIENT then
        local Mat = CreateMaterial( "xdesr_effect", "UnlitGeneric", {
            [ "$basetexture" ]  = "models/debug/debugwhite",
			[ "$translucent" ]  = 1,
        } )

        function SENT:Draw()
            local ef = self:GetEffect()
            if ef <= 0 then return end
            local ler = 1 -math.max( 0, ( ef -CurTime() )/0.2 )

            if ler >= 1 then self:DrawModel() return end

            local mii, maa = self:GetRenderBounds()
            render.SetBlend( ler )
            render.SetColorModulation( 1, 1, 1 )

            local ang = Angle( 0, 0, 0 ):Up()
            local norA = -ang
            local posA = norA:Dot( self:GetPos() -norA*maa.z*ler )
            local norB = ang
            local posB = norB:Dot( self:GetPos() -norA*maa.z*ler )

            local clia = render.EnableClipping( true )
            render.PushCustomClipPlane( norA, posA )
            self:DrawModel()
            render.PopCustomClipPlane()
            render.EnableClipping( clia )

            render.SetBlend( 1 )
            render.SetColorModulation( 1, 1, 1 )
        end
    end

    scripted_ents.Register( SENT, CLASS )
end

if SERVER then
    hook.Add( "PostEntityFireBullets", "xdesr_pefb", function( ent, bul )
        if IsValid( ent ) and ent:IsPlayer() and ent.xdesr_Range != nil and bul.Trace then
            local base, time = ent.xdesr_Range[ 1 ], ent.xdesr_Range[ 2 ]
            if time <= CurTime() then return end
            if !IsValid( base ) or base:GetClass() != "sent_she_range" or base:GetState() != 2 then return end

            local po1, po2 = bul.Trace.StartPos, ent:GetShootPos()

            if po1:Distance( po2 ) <= 0 then
                local tar, grp = bul.Trace.Entity, bul.Trace.HitGroup
                if IsValid( tar ) and tar:GetClass() == "xdesr_threat" and tar:GetBase() == base then
                    base.XDE_Results[ 2 ] = base.XDE_Results[ 2 ] +1
                    if grp == HITGROUP_HEAD then base.XDE_Results[ 3 ] = base.XDE_Results[ 3 ] +1 end
                end

                base.XDE_Results[ 1 ] = base.XDE_Results[ 1 ] +1
            end
        end
    end )

    return
end

function ENT:Draw()
    self:DrawModel()
    if halo.RenderedEntity() == self then return end
    
    --[[
    render.SetColorMaterial()
    for heng = -4, 4 do
        for zong = 1, 9 do
            render.DrawBox( self:LocalToWorld( Vector( 64 +64*zong, 42*heng, 0 ) ), self:GetAngles(), Vector( -16, -16, 0 ), Vector( 16, 16, 64 ), Color( 255, 255, 255, 32 ) )
            render.DrawWireframeBox( self:LocalToWorld( Vector( 64 +64*zong, 42*heng, 0 ) ), self:GetAngles(), Vector( -16, -16, 0 ), Vector( 16, 16, 64 ), Color( 255, 255, 255, 32 ) )
        end
    end
    ]]--
end
