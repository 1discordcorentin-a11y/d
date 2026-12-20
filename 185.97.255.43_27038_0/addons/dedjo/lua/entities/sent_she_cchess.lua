-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_cchess.lua
local CCHESS_DEFAULT = { -- 初始棋盘
    [ "0_0" ] = "BC", [ "1_0" ] = "BM", [ "2_0" ] = "BX", [ "3_0" ] = "BS", [ "4_0" ] = "BJ", [ "5_0" ] = "BS",
    [ "6_0" ] = "BX", [ "7_0" ] = "BM", [ "8_0" ] = "BC", [ "1_2" ] = "BP", [ "7_2" ] = "BP", [ "0_3" ] = "BB",
    [ "2_3" ] = "BB", [ "4_3" ] = "BB", [ "6_3" ] = "BB", [ "8_3" ] = "BB",

    [ "0_9" ] = "RC", [ "1_9" ] = "RM", [ "2_9" ] = "RX", [ "3_9" ] = "RS", [ "4_9" ] = "RJ", [ "5_9" ] = "RS",
    [ "6_9" ] = "RX", [ "7_9" ] = "RM", [ "8_9" ] = "RC", [ "1_7" ] = "RP", [ "7_7" ] = "RP", [ "0_6" ] = "RB",
    [ "2_6" ] = "RB", [ "4_6" ] = "RB", [ "6_6" ] = "RB", [ "8_6" ] = "RB",
}

local CCHESS_PATTERNS = { -- 棋子文本
    [ "RJ" ] = "帥", [ "RS" ] = "仕", [ "RX" ] = "相", [ "RM" ] = "马", [ "RC" ] = "车", [ "RP" ] = "炮", [ "RB" ] = "兵",
    [ "BJ" ] = "將", [ "BS" ] = "士", [ "BX" ] = "象", [ "BM" ] = "馬", [ "BC" ] = "車", [ "BP" ] = "砲", [ "BB" ] = "卒",
}

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_cchess"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup     = RENDERGROUP_BOTH

ENT.XDE_SeatA       = nil -- 红方座椅
ENT.XDE_SeatB       = nil -- 黑方座椅
ENT.XDE_BotA        = nil -- 红方AI模型
ENT.XDE_BotB        = nil -- 黑方AI模型
ENT.XDE_Board       = {} -- 棋盘数据
ENT.XDE_Anim        = {} -- 棋子动作
ENT.XDE_Wait       = nil -- 结算后重置计时器

function ENT:SetupDataTables()
    self:NetworkVar( "Int", 0, "State" ) -- 状态
    self:NetworkVar( "Int", 1, "PTurn" ) -- 谁的回合,1黑2红
	self:NetworkVar( "Entity", 0, "PlayerA" ) -- 玩家1
	self:NetworkVar( "Entity", 1, "PlayerB" ) -- 玩家2
    self:NetworkVar( "String", 0, "BoardData" ) -- 棋盘数据同步
    self:NetworkVar( "String", 1, "BoardAnim" ) -- 棋盘棋子动作
    self:NetworkVar( "String", 2, "WhoWon" ) -- 获胜数据

    if CLIENT then
        self:NetworkVarNotify( "State", function( self, name, old, new )
            if old == new then return end
            if new == 0 then
                self.XDE_Board = {}
                self.XDE_Anim = {}
                self.XDE_AimTile = nil
                self.XDE_Selected = nil
                self.XDE_Checked = { false, false }
                self.XDE_WhoWon = nil
            end
        end )
        self:NetworkVarNotify( "BoardData", function( self, name, old, new )
            if old == new then return end
            local dat = util.JSONToTable( new )
            self.XDE_Board = istable( dat ) and dat or {}
            
            for k, v in pairs( self.XDE_Board ) do
                if v == "/" then self.XDE_Board[ k ] = nil end
            end
        end )
        self:NetworkVarNotify( "BoardAnim", function( self, name, old, new )
            if old == new then return end
            local dat = util.JSONToTable( new )
            self.XDE_Anim = istable( dat ) and dat or {}

            for k, v in ipairs( self.XDE_Anim ) do
                if !istable( v ) then continue end
                self.XDE_Anim[ k ][ 3 ] = SysTime() +0.3
            end
        end )
        self:NetworkVarNotify( "WhoWon", function( self, name, old, new )
            if old == new then return end
            local dat = util.JSONToTable( new )
            if !istable( dat ) then self.XDE_WhoWon = nil end
            self.XDE_WhoWon = dat
        end )
    end
end

function ENT:RefreshData()
    self:SetState( 0 )
    self:SetPlayerA( nil )
    self:SetPlayerB( nil )

    self:SetBoardData( "" )
    self:SetBoardAnim( "" )
    self:SetWhoWon( "" )

    self.XDE_Board = {}
    self.XDE_Anim = {}
    self.XDE_Wait = nil

    local function MakeASeat( pos, ang )
        local base = ents.Create( "base_anim" )
        base:SetModel( "models/props/rpd/wooden_chair.mdl" )
        local pp, aa = LocalToWorld( pos, ang, self:GetPos(), self:GetAngles() )
        base:SetPos( pp ) base:SetAngles( aa )
        base:SetOwner( self ) base:SetParent( self )
        base:Spawn() base:Activate()
        self:DeleteOnRemove( base )

        local seat = ents.Create( "prop_vehicle_prisoner_pod" )
        seat:SetModel( "models/nova/airboat_seat.mdl" )
        seat:SetOwner( self ) seat:SetParent( base )
        local pp, aa = LocalToWorld( Vector( 0, 0, -4 ), Angle( 0, 0, 0 ), base:GetPos(), base:GetAngles() )
        seat:SetPos( pp ) seat:SetAngles( aa )
        seat:SetVehicleClass( "Seat_Airboat" ) seat:SetKeyValue( "limitview", 0 )
        seat:Spawn() seat:Activate()

        seat:SetRenderMode( RENDERMODE_TRANSALPHA ) seat:SetColor( Color( 0, 0, 0, 0 ) ) seat:DrawShadow( false )
        seat:GetPhysicsObject():EnableMotion( false ) xdeshe_NoTool( seat ) seat:SetCollisionGroup( COLLISION_GROUP_WORLD )
        base:DeleteOnRemove( seat ) self:DeleteOnRemove( seat )

        base.XDE_Seat = seat  seat.XDE_Prop = base
        return seat, base
    end

    if !IsValid( self.XDE_SeatA ) then
        self.XDE_SeatA = MakeASeat( Vector( 0, 32, 20 ), Angle( 0, 180, 0 ) )
        self.XDE_SeatA.XDE_Base = self
    end
    if !IsValid( self.XDE_SeatB ) then
        self.XDE_SeatB = MakeASeat( Vector( 0, -32, 20 ), Angle( 0, 0, 0 ) )
        self.XDE_SeatB.XDE_Base = self
    end

    if IsValid( self.XDE_BotA ) then self.XDE_BotA:Remove() end
    if IsValid( self.XDE_BotB ) then self.XDE_BotB:Remove() end

    for k, v in ipairs( { self.XDE_SeatA, self.XDE_SeatB } ) do
        if !IsValid( v ) then continue end
        if IsValid( v:GetDriver() ) then v:GetDriver():ExitVehicle() end
        v:SetNotSolid( false )
    end
end

function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
    local yaw = math.Round( ply:EyeAngles().yaw/45 )*45 +180
	ent:SetPos( tr.HitPos -Vector( 0, 0, 1 ) )
	ent:SetAngles( Angle( 0, yaw, 0 ) )
	ent:Spawn()
	ent:Activate()

	return ent
end

function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/furniture/table02_mino.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )

	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false )
	self:GetPhysicsObject():SetMass( 128 )
	self:SetRenderMode( RENDERMODE_TRANSCOLOR )

	self:RefreshData()
end

function ENT:CreateBot( str, blk )
    if !isstring( str ) then
        for k, v in RandomPairs( player_manager.AllValidModels() ) do str = v break end
    end

    local pos, ang = LocalToWorld( Vector( 0, blk and 32 or -32, 20 ), Angle( 0, blk and 270 or 90, 0 ), self:GetPos(), self:GetAngles() )
    local bot = ents.Create( "xdeshe_fakeply" )
    bot:SetPos( pos )
    bot:SetAngles( ang )
    bot:SetModel( str )
    bot:SetAnim( "sit" )
    bot:SetNick( "CPU" )
    bot:SetOwner( self ) bot:SetParent( self )
    self:DeleteOnRemove( bot )
    bot:Spawn() bot:Activate()

    return bot
end

function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed >= 300 and "Wood_Box.ImpactHard" or "Wood_Box.ImpactSoft" )
	end
end

function ENT:BoardSync( dat ) -- 同步棋盘数据
    self.XDE_Board = istable( dat ) and dat or self.XDE_Board
    self:SetBoardData( util.TableToJSON( self.XDE_Board ) )
end

function ENT:BoardMove( frm, tow ) -- 移动单个棋子
    local clone = table.Copy( self.XDE_Board )
    local old_frm, old_tow = clone[ frm ], clone[ tow ]
    self.XDE_Board[ frm ] = nil
    self.XDE_Board[ tow ] = old_frm

    local res = { { frm, tow, 0 } }
    self:SetBoardAnim( util.TableToJSON( res ) )

    if old_tow == "BJ" then self:GameEnd( 1 ) return
    elseif old_tow == "RJ" then self:GameEnd( 2 ) return
    else -- 平局判定(只有将和士)
        local stale = true
        for pos, typ in pairs( self.XDE_Board ) do
            if typ != "RJ" and typ != "BJ" and typ != "RS" and typ != "BS" then
                stale = false  break
            end
        end
        if stale then self:EndGame( 0 ) return end
    end

    self:EmitSound( "physics/wood/wood_box_footstep3.wav", 75, 110, 1, CHAN_ITEM )
end

function ENT:GameNew() -- 开始新游戏
    if self:GetState() != 0 then return end
    self:SetState( 1 )
    self:SetPTurn( math.random( 0, 1 ) == 1 and 1 or 2 )
    self:EmitSound( "doors/door1_move.wav", 70, 100, 1, CHAN_ITEM )
    self:BoardSync( table.Copy( CCHESS_DEFAULT ) )

    for i, ply in ipairs( { self:GetPlayerA(), self:GetPlayerB() } ) do
        if !IsValid( ply ) then
            local ply = self:CreateBot( nil, i == 1 )
            ply:SetPlayerColor( Vector( math.Rand( 0, 1 ), math.Rand( 0, 1 ), math.Rand( 0, 1 ) ) )
            ply:SetNick( "CPU" )
            if i == 1 then self:SetPlayerA( ply ) self.XDE_BotA = ply
            else self:SetPlayerB( ply ) self.XDE_BotB = ply end
        end
    end

    self.XDE_Wait = CurTime() +1
end

function ENT:GameEnd( typ ) -- 结束游戏
    local tbl = { [ "Type" ] = typ, [ "Name" ] = "" }
    local pla, plb = self:GetPlayerA(), self:GetPlayerB()

    if typ == 1 and IsValid( plb ) then tbl.Name = plb:Nick()
    elseif typ == 2 and IsValid( pla ) then tbl.Name = pla:Nick() end

    self:SetState( 2 )
    self:SetWhoWon( util.TableToJSON( tbl ) )
    self.XDE_Wait = CurTime() +10

    for k, v in ipairs( { self.XDE_SeatA, self.XDE_SeatB } ) do
        if !IsValid( v ) then continue end
        v:SetNotSolid( true )
    end

    if typ == 0 then self:EmitSound( "vo/k_lab2/ba_getgoing.wav", 70, 100, 1, CHAN_STATIC )
    elseif typ == 1 then self:EmitSound( "garrysmod/save_load2.wav", 70, 100, 1, CHAN_STATIC )
    elseif typ == 2 then self:EmitSound( "garrysmod/save_load4.wav", 70, 100, 1, CHAN_STATIC ) end
end

function ENT:Get_AimPos( ply ) -- 获取玩家瞄准位置
    if CLIENT then ply = LocalPlayer() end
    if !IsValid( ply ) then return end
    local pos = nil

    if CLIENT and IsValid( CCHESS_PANEL ) and istable( CCHESS_ZOOM ) then
        local xx, yy = CCHESS_PANEL:LocalCursorPos()
        local aim = gui.ScreenToVector( xx, yy )
        local trc = util.QuickTrace( CCHESS_ZOOM[ 1 ], aim*128, ply )
        if trc.Entity == self then pos = self:WorldToLocal( trc.HitPos ) end
    elseif ply:GetEyeTrace().Entity == self then
        pos = self:WorldToLocal( ply:GetEyeTrace().HitPos )
    end

    if pos == nil then return nil, nil end
    if pos.z >= 35 and pos.z <= 35.5 and pos.x <= 20
    and pos.x >= -20 and pos.y <= 22 and pos.y >= -22 then
        return pos.x, pos.y
    end

    return nil, nil
end

function ENT:Get_AimTile( ply ) -- 获取玩家瞄准格
    local px, py = self:Get_AimPos( ply )
    if !px or !py then return nil, nil end
    
    local tx = ( ( px+18 ) /36 ) *8
    if tx <= 0.45 then tx = 0 elseif tx >= 7.5 then tx = 8
    else tx = math.Clamp( math.ceil( ( tx -0.5 ) ), 1, 7 ) end
    local ty = ( py+20 ) /40 *9
    if ty <= 0.5 then ty = 9 elseif ty >= 8.5 then ty = 0
    else ty = 9 -math.Clamp( math.ceil( ty -0.5 ), 1, 8 ) end

    return tx, ty
end

function ENT:Get_Moveable( px, py ) -- 获取棋子可移动位置
    if !isnumber( px ) or !isnumber( py ) then return nil end
    local pos = px.."_"..py
    local typ = self.XDE_Board[ pos ]
    if typ == nil or typ == "" then return nil end

    local brd, tbl = self.XDE_Board, {}
    local side = string.Left( typ, 1 )  -- R红方, B黑方

    local function canPlace( x, y ) -- 检查目标位置是否被己方棋子阻挡
        if x < 0 or x > 8 or y < 0 or y > 9 then return false end
        local target = brd[ x.."_"..y ]
        if target == nil then return true end
        return string.Left( target, 1 ) ~= side
    end

    local function inPalace( x, y, s ) -- 检查是否在九宫格内
        if s == "R" then
            return x >= 3 and x <= 5 and y >= 7 and y <= 9
        else -- "B"
            return x >= 3 and x <= 5 and y >= 0 and y <= 2
        end
    end

    local function inOwnHalf( x, y, s ) -- 检查是否在己方半场
        if s == "R" then
            return y >= 5 and y <= 9
        else -- "B"
            return y >= 0 and y <= 5
        end
    end

    if typ == "RB" then -- 红兵
        if py > 0 then
            if canPlace( px, py-1 ) then
                table.insert( tbl, { px, py-1, false } )
            end
        end
        if py <= 4 then -- 过河横走
            if px > 0 and canPlace( px-1, py ) then
                table.insert( tbl, { px-1, py, false } )
            end
            if px < 8 and canPlace( px+1, py ) then
                table.insert( tbl, { px+1, py, false } )
            end
        end

    elseif typ == "BB" then -- 黑兵
        if py < 9 then
            if canPlace( px, py+1 ) then
                table.insert( tbl, { px, py+1, false } )
            end
        end
        if py >= 5 then -- 过河横走
            if px > 0 and canPlace( px-1, py ) then
                table.insert( tbl, { px-1, py, false } )
            end
            if px < 8 and canPlace( px+1, py ) then
                table.insert( tbl, { px+1, py, false } )
            end
        end

    elseif typ == "RP" or typ == "BP" then -- 炮
        local dirs = { {1,0}, {-1,0}, {0,1}, {0,-1} }

        for _, dir in ipairs( dirs ) do
            local sta = { px, py }
            local jumped = false

            while true do
                local nx, ny = sta[1]+dir[1], sta[2]+dir[2]
                if nx < 0 or nx > 8 or ny < 0 or ny > 9 then break end
                sta = { nx, ny }

                local target = brd[ nx.."_"..ny ]
                if target == nil then
                    if !jumped then
                        table.insert( tbl, { nx, ny, false } )
                    end
                else
                    if !jumped then
                        jumped = true
                    else
                        if string.Left( target, 1 ) ~= side then
                            table.insert( tbl, { nx, ny, true } )
                        end
                        break
                    end
                end
            end
        end

    elseif typ == "BC" or typ == "RC" then -- 车
        local dirs = { {1,0}, {-1,0}, {0,1}, {0,-1} }
        for _, dir in ipairs( dirs ) do
            local sta = { px, py }
            while true do
                local nx, ny = sta[1]+dir[1], sta[2]+dir[2]
                if nx < 0 or nx > 8 or ny < 0 or ny > 9 then break end
                sta = { nx, ny }

                local target = brd[ nx.."_"..ny ]
                if target == nil then
                    table.insert( tbl, { nx, ny, false } )
                else
                    if string.Left( target, 1 ) ~= side then
                        table.insert( tbl, { nx, ny, true } )
                    end
                    break
                end
            end
        end

    elseif typ == "RJ" or typ == "BJ" then -- 将
        local dirs = { {1,0}, {-1,0}, {0,1}, {0,-1} }
        for _, dir in ipairs( dirs ) do
            local nx, ny = px+dir[1], py+dir[2]
            if inPalace( nx, ny, side ) and canPlace( nx, ny ) then
                table.insert( tbl, { nx, ny, false } )
            end
        end

        -- 将帅对面（飞将）
        local otherSide = side == "R" and "B" or "R"
        local otherKing = otherSide.."J"
        for y = 0, 9 do
            local pos2 = px.."_"..y
            if brd[ pos2 ] == otherKing then
                -- 检查中间是否有阻挡
                local blocked = false
                local minY, maxY = math.min( py, y ), math.max( py, y )
                for yy = minY+1, maxY-1 do
                    if brd[ px.."_"..yy ] ~= nil then
                        blocked = true
                        break
                    end
                end
                if !blocked then
                    table.insert( tbl, { px, y, true } )
                end
                break
            end
        end

    elseif typ == "RS" or typ == "BS" then -- 士
        local dirs = { {1,1}, {1,-1}, {-1,1}, {-1,-1} }
        for _, dir in ipairs( dirs ) do
            local nx, ny = px+dir[1], py+dir[2]
            if inPalace( nx, ny, side ) and canPlace( nx, ny ) then
                table.insert( tbl, { nx, ny, false } )
            end
        end

    elseif typ == "RX" or typ == "BX" then -- 象
        local dirs = { {2,2}, {2,-2}, {-2,2}, {-2,-2} }
        for _, dir in ipairs( dirs ) do
            local nx, ny = px+dir[1], py+dir[2]
            local bx, by = px+dir[1]/2, py+dir[2]/2 -- 象眼位置

            if nx >= 0 and nx <= 8 and ny >= 0 and ny <= 9 then
                if inOwnHalf( nx, ny, side ) and canPlace( nx, ny ) then
                    -- 检查象眼是否被塞
                    if brd[ bx.."_"..by ] == nil then
                        table.insert( tbl, { nx, ny, false } )
                    end
                end
            end
        end

    elseif typ == "RM" or typ == "BM" then -- 马
        local jumps = {
            {1,0, 1,1}, {1,0, 1,-1}, {-1,0, -1,1}, {-1,0, -1,-1},
            {0,1, 1,1}, {0,1, -1,1}, {0,-1, 1,-1}, {0,-1, -1,-1},
        }
        for _, jmp in ipairs( jumps ) do
            local lx, ly = px+jmp[1], py+jmp[2] -- 直走一步
            local nx, ny = lx+jmp[3], ly+jmp[4] -- 斜走一步

            if nx >= 0 and nx <= 8 and ny >= 0 and ny <= 9 then
                -- 检查马腿是否被蹩
                if brd[ lx.."_"..ly ] == nil and canPlace( nx, ny ) then
                    table.insert( tbl, { nx, ny, false } )
                end
            end
        end
    end

    return tbl
end

function ENT:Get_InCheck( blk ) -- 检查是否将军, 黑或红
    local brd = self.XDE_Board
    local mySide = blk and "B" or "R"
    local king = mySide.."J"
    
    local kingPos = nil
    for pos, typ in pairs( brd ) do
        if typ == king then
            kingPos = pos
            break
        end
    end
    if !kingPos then return false end
    local kx, ky = tonumber( string.Explode( "_", kingPos )[1] ), tonumber( string.Explode( "_", kingPos )[2] )
    
    local enemySide = mySide == "R" and "B" or "R"
    for pos, typ in pairs( brd ) do
        if string.Left( typ, 1 ) == enemySide then
            local px, py = tonumber( string.Explode( "_", pos )[1] ), tonumber( string.Explode( "_", pos )[2] )
            local moves = self:Get_Moveable( px, py )
            if istable( moves ) then
                for _, move in ipairs( moves ) do
                    if move[1] == kx and move[2] == ky then
                        return true
                    end
                end
            end
        end
    end
    
    return false
end

function ENT:MoveChess( frm, tow ) -- 移动棋子
    if !isstring( frm ) or !isstring( tow ) then return false end
    local fp = string.Explode( "_", frm )
    if !istable( fp ) or #fp != 2 then return false end
    local tp = string.Explode( "_", tow )
    if !istable( tp ) or #tp != 2 then return false end

    local fx, fy = tonumber( fp[ 1 ] ), tonumber( fp[ 2 ] )
    if !isnumber( fx ) or !isnumber( fy ) then return false end
    fx, fy = math.Clamp( math.Round( fx ), 0, 8 ), math.Clamp( math.Round( fy ), 0, 9 )

    local tx, ty = tonumber( tp[ 1 ] ), tonumber( tp[ 2 ] )
    if !isnumber( tx ) or !isnumber( ty ) then return false end
    tx, ty = math.Clamp( math.Round( tx ), 0, 8 ), math.Clamp( math.Round( ty ), 0, 9 )

    local mov = self:Get_Moveable( fx, fy )
    if mov == nil then return false end

    local valid = false
    for k, v in ipairs( mov ) do
        if v[ 1 ].."_"..v[ 2 ] == tow then
            valid = true break
        end
    end
    if !valid then return false end

    self:BoardSync()
    self:BoardMove( frm, tow )

    return true    
end

local CHESS_AI = {} -- 下棋AI
if true then
    -- 预测轮数
    CHESS_AI.Difficulty  = 1
    -- 棋子价值表
    CHESS_AI.PieceValues = {
        J = 10000, C = 600, P = 450, M = 400, 
        S = 200, X = 200, B = 100,
    }

    -- 兵/卒位置价值表
    CHESS_AI.PawnPosValue = {
        R = {
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {10,10,20,30,30,30,20,10,10},
            {10,20,30,40,40,40,30,20,10},
            {20,30,40,50,50,50,40,30,20},
            {30,40,50,60,60,60,50,40,30},
        },
        B = {
            {30,40,50,60,60,60,50,40,30},
            {20,30,40,50,50,50,40,30,20},
            {10,20,30,40,40,40,30,20,10},
            {0,10,20,30,30,30,20,10,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
            {0,0,0,0,0,0,0,0,0},
        }
    }

    -- 获取棋子价值
    function CHESS_AI.GetPieceValue(typ)
        if not typ then return 0 end
        local piece = string.sub(typ, 2, 2)
        return CHESS_AI.PieceValues[piece] or 0
    end

    -- 模拟走法
    function CHESS_AI.SimulateMove(board, from, to)
        board[to] = board[from]
        board[from] = nil
    end

    -- 获取所有走法
    function CHESS_AI.GetAllMoves(board, side)
        local moves = {}
        for pos, typ in pairs(board) do
            if string.Left(typ, 1) == side then
                local px, py = tonumber(string.Explode("_", pos)[1]), tonumber(string.Explode("_", pos)[2])
                local moveList = CHESS_AI.Get_MoveableOnBoard(board, px, py)
                if istable(moveList) then
                    for _, move in ipairs(moveList) do
                        table.insert(moves, {
                            from = pos,
                            to = move[1].."_"..move[2],
                            fromX = px,
                            fromY = py,
                            toX = move[1],
                            toY = move[2],
                            isCapture = move[3],
                        })
                    end
                end
            end
        end
        return moves
    end

    -- 获取棋盘上某位置的走法
    function CHESS_AI.Get_MoveableOnBoard(board, px, py)
        if !isnumber(px) or !isnumber(py) then return nil end
        local pos = px.."_"..py
        local typ = board[pos]
        if typ == nil or typ == "" then return nil end

        local tbl = {}
        local side = string.Left(typ, 1)

        local function canPlace(x, y)
            if x < 0 or x > 8 or y < 0 or y > 9 then return false end
            local target = board[x.."_"..y]
            if target == nil then return true end
            return string.Left(target, 1) ~= side
        end

        local function inPalace(x, y, s)
            if s == "R" then
                return x >= 3 and x <= 5 and y >= 7 and y <= 9
            else
                return x >= 3 and x <= 5 and y >= 0 and y <= 2
            end
        end

        local function inOwnHalf(x, y, s)
            if s == "R" then
                return y >= 5 and y <= 9
            else
                return y >= 0 and y <= 5
            end
        end

        if typ == "RB" then
            if py > 0 and canPlace(px, py-1) then
                table.insert(tbl, {px, py-1, false})
            end
            if py <= 4 then
                if px > 0 and canPlace(px-1, py) then table.insert(tbl, {px-1, py, false}) end
                if px < 8 and canPlace(px+1, py) then table.insert(tbl, {px+1, py, false}) end
            end

        elseif typ == "BB" then
            if py < 9 and canPlace(px, py+1) then
                table.insert(tbl, {px, py+1, false})
            end
            if py >= 5 then
                if px > 0 and canPlace(px-1, py) then table.insert(tbl, {px-1, py, false}) end
                if px < 8 and canPlace(px+1, py) then table.insert(tbl, {px+1, py, false}) end
            end

        elseif typ == "RP" or typ == "BP" then
            local dirs = {{1,0}, {-1,0}, {0,1}, {0,-1}}
            for _, dir in ipairs(dirs) do
                local sta = {px, py}
                local jumped = false
                while true do
                    local nx, ny = sta[1]+dir[1], sta[2]+dir[2]
                    if nx < 0 or nx > 8 or ny < 0 or ny > 9 then break end
                    sta = {nx, ny}
                    local target = board[nx.."_"..ny]
                    if target == nil then
                        if !jumped then table.insert(tbl, {nx, ny, false}) end
                    else
                        if !jumped then
                            jumped = true
                        else
                            if string.Left(target, 1) ~= side then
                                table.insert(tbl, {nx, ny, true})
                            end
                            break
                        end
                    end
                end
            end

        elseif typ == "BC" or typ == "RC" then
            local dirs = {{1,0}, {-1,0}, {0,1}, {0,-1}}
            for _, dir in ipairs(dirs) do
                local sta = {px, py}
                while true do
                    local nx, ny = sta[1]+dir[1], sta[2]+dir[2]
                    if nx < 0 or nx > 8 or ny < 0 or ny > 9 then break end
                    sta = {nx, ny}
                    local target = board[nx.."_"..ny]
                    if target == nil then
                        table.insert(tbl, {nx, ny, false})
                    else
                        if string.Left(target, 1) ~= side then
                            table.insert(tbl, {nx, ny, true})
                        end
                        break
                    end
                end
            end

        elseif typ == "RJ" or typ == "BJ" then
            local dirs = {{1,0}, {-1,0}, {0,1}, {0,-1}}
            for _, dir in ipairs(dirs) do
                local nx, ny = px+dir[1], py+dir[2]
                if inPalace(nx, ny, side) and canPlace(nx, ny) then
                    table.insert(tbl, {nx, ny, false})
                end
            end
            local otherSide = side == "R" and "B" or "R"
            local otherKing = otherSide.."J"
            for y = 0, 9 do
                local pos2 = px.."_"..y
                if board[pos2] == otherKing then
                    local blocked = false
                    local minY, maxY = math.min(py, y), math.max(py, y)
                    for yy = minY+1, maxY-1 do
                        if board[px.."_"..yy] ~= nil then
                            blocked = true
                            break
                        end
                    end
                    if !blocked then
                        table.insert(tbl, {px, y, true})
                    end
                    break
                end
            end

        elseif typ == "RS" or typ == "BS" then
            local dirs = {{1,1}, {1,-1}, {-1,1}, {-1,-1}}
            for _, dir in ipairs(dirs) do
                local nx, ny = px+dir[1], py+dir[2]
                if inPalace(nx, ny, side) and canPlace(nx, ny) then
                    table.insert(tbl, {nx, ny, false})
                end
            end

        elseif typ == "RX" or typ == "BX" then
            local dirs = {{2,2}, {2,-2}, {-2,2}, {-2,-2}}
            for _, dir in ipairs(dirs) do
                local nx, ny = px+dir[1], py+dir[2]
                local bx, by = px+dir[1]/2, py+dir[2]/2
                if nx >= 0 and nx <= 8 and ny >= 0 and ny <= 9 then
                    if inOwnHalf(nx, ny, side) and canPlace(nx, ny) then
                        if board[bx.."_"..by] == nil then
                            table.insert(tbl, {nx, ny, false})
                        end
                    end
                end
            end

        elseif typ == "RM" or typ == "BM" then
            local jumps = {
                {1,0, 1,1}, {1,0, 1,-1}, {-1,0, -1,1}, {-1,0, -1,-1},
                {0,1, 1,1}, {0,1, -1,1}, {0,-1, 1,-1}, {0,-1, -1,-1},
            }
            for _, jmp in ipairs(jumps) do
                local lx, ly = px+jmp[1], py+jmp[2]
                local nx, ny = lx+jmp[3], ly+jmp[4]
                if nx >= 0 and nx <= 8 and ny >= 0 and ny <= 9 then
                    if board[lx.."_"..ly] == nil and canPlace(nx, ny) then
                        table.insert(tbl, {nx, ny, false})
                    end
                end
            end
        end

        return tbl
    end

    -- 检查棋子是否能攻击到目标位置
    function CHESS_AI.CanAttack(board, px, py, tx, ty)
        local typ = board[px.."_"..py]
        if not typ then return false end

        local side = string.Left(typ, 1)
        local piece = string.sub(typ, 2, 2)
        local dx, dy = tx - px, ty - py
        local adx, ady = math.abs(dx), math.abs(dy)

        if piece == "J" then
            return adx + ady == 1 and adx <= 1 and ady <= 1
        end

        if piece == "S" then
            return adx == 1 and ady == 1
        end

        if piece == "X" then
            if adx == 2 and ady == 2 then
                local bx, by = (px + tx) / 2, (py + ty) / 2
                return not board[bx.."_"..by]
            end
            return false
        end

        if piece == "M" then
            if adx == 1 and ady == 2 then
                local bx, by = px, (py + ty) / 2
                return not board[bx.."_"..by]
            elseif adx == 2 and ady == 1 then
                local bx, by = (px + tx) / 2, py
                return not board[bx.."_"..by]
            end
            return false
        end

        if piece == "C" then
            if px == tx then
                local minY, maxY = math.min(py, ty), math.max(py, ty)
                for y = minY + 1, maxY - 1 do
                    if board[px.."_"..y] then return false end
                end
                return true
            elseif py == ty then
                local minX, maxX = math.min(px, tx), math.max(px, tx)
                for x = minX + 1, maxX - 1 do
                    if board[x.."_"..py] then return false end
                end
                return true
            end
            return false
        end

        if piece == "P" then
            if px == tx then
                local count = 0
                local minY, maxY = math.min(py, ty), math.max(py, ty)
                for y = minY + 1, maxY - 1 do
                    if board[px.."_"..y] then count = count + 1 end
                end
                return count == 1
            elseif py == ty then
                local count = 0
                local minX, maxX = math.min(px, tx), math.max(px, tx)
                for x = minX + 1, maxX - 1 do
                    if board[x.."_"..py] then count = count + 1 end
                end
                return count == 1
            end
            return false
        end

        if piece == "B" then
            if side == "R" then
                if dy == -1 and dx == 0 then return true
                elseif py <= 4 and (dx == -1 or dx == 1) and dy == 0 then return true end
            else
                if dy == 1 and dx == 0 then return true
                elseif py >= 5 and (dx == -1 or dx == 1) and dy == 0 then return true end
            end
            return false
        end

        return false
    end

    -- 检查走完后是否被将军
    function CHESS_AI.IsInCheckAfterMove(board, side)
        local king = side.."J"
        local kingPos = nil
        for pos, typ in pairs(board) do
            if typ == king then
                kingPos = pos
                break
            end
        end
        if not kingPos then return true end

        local kx, ky = tonumber(string.Explode("_", kingPos)[1]), tonumber(string.Explode("_", kingPos)[2])
        local enemySide = side == "R" and "B" or "R"

        for pos, typ in pairs(board) do
            if string.Left(typ, 1) == enemySide then
                local px, py = tonumber(string.Explode("_", pos)[1]), tonumber(string.Explode("_", pos)[2])
                if CHESS_AI.CanAttack(board, px, py, kx, ky) then
                    return true
                end
            end
        end
        return false
    end

    -- 评估棋盘
    function CHESS_AI.EvaluateBoard(board, side)
        local score = 0
        local enemySide = side == "R" and "B" or "R"

        for pos, typ in pairs(board) do
            local pSide = string.Left(typ, 1)
            local piece = string.sub(typ, 2, 2)
            local px, py = tonumber(string.Explode("_", pos)[1]), tonumber(string.Explode("_", pos)[2])
            local value = CHESS_AI.PieceValues[piece] or 0

            if piece == "B" and CHESS_AI.PawnPosValue[pSide] and CHESS_AI.PawnPosValue[pSide][py+1] then
                value = value + (CHESS_AI.PawnPosValue[pSide][py+1][px+1] or 0)
            end

            if piece == "M" then
                local centerDist = math.abs(px - 4) + math.abs(py - 4.5)
                value = value + (9 - centerDist) * 5
            end

            if pSide == side then
                score = score + value
            else
                score = score - value
            end
        end

        return score
    end

    -- 极小极大搜索
    function CHESS_AI.Minimax(board, depth, isMaximizing, alpha, beta, mySide, enemySide)
        local hasMyKing = false
        local hasEnemyKing = false
        for pos, typ in pairs(board) do
            if typ == mySide.."J" then hasMyKing = true end
            if typ == enemySide.."J" then hasEnemyKing = true end
        end

        if not hasEnemyKing then return 99999 + depth end
        if not hasMyKing then return -99999 - depth end

        if depth == 0 then
            return CHESS_AI.EvaluateBoard(board, mySide)
        end

        local currentSide = isMaximizing and mySide or enemySide
        local moves = CHESS_AI.GetAllMoves(board, currentSide)

        if #moves == 0 then
            return isMaximizing and -99999 or 99999
        end

        table.sort(moves, function(a, b)
            local va = CHESS_AI.GetPieceValue(board[a.to])
            local vb = CHESS_AI.GetPieceValue(board[b.to])
            return va > vb
        end)

        if isMaximizing then
            local maxEval = -99999
            for _, move in ipairs(moves) do
                local simBoard = table.Copy(board)
                CHESS_AI.SimulateMove(simBoard, move.from, move.to)
                if CHESS_AI.IsInCheckAfterMove(simBoard, mySide) then
                    continue
                end
                local eval = CHESS_AI.Minimax(simBoard, depth - 1, false, alpha, beta, mySide, enemySide)
                maxEval = math.max(maxEval, eval)
                alpha = math.max(alpha, eval)
                if beta <= alpha then break end
            end
            return maxEval
        else
            local minEval = 99999
            for _, move in ipairs(moves) do
                local simBoard = table.Copy(board)
                CHESS_AI.SimulateMove(simBoard, move.from, move.to)
                if CHESS_AI.IsInCheckAfterMove(simBoard, enemySide) then
                    continue
                end
                local eval = CHESS_AI.Minimax(simBoard, depth - 1, true, alpha, beta, mySide, enemySide)
                minEval = math.min(minEval, eval)
                beta = math.min(beta, eval)
                if beta <= alpha then break end
            end
            return minEval
        end
    end

    function CHESS_AI.Think(ent)
        if ent:GetState() != 1 then return end
        if ent:GetPTurn() == 0 then return end

        local isBlack = (ent:GetPTurn() == 1)
        local mySide = isBlack and "B" or "R"
        local enemySide = isBlack and "R" or "B"
        local board = ent.XDE_Board

        local allMoves = CHESS_AI.GetAllMoves(board, mySide)
        if #allMoves == 0 then return end

        -- 随机打乱
        for i = #allMoves, 2, -1 do
            local j = math.random(1, i)
            allMoves[i], allMoves[j] = allMoves[j], allMoves[i]
        end

        table.sort(allMoves, function(a, b)
            local va = CHESS_AI.GetPieceValue(board[a.to])
            local vb = CHESS_AI.GetPieceValue(board[b.to])
            return va > vb
        end)

        local bestMove = nil
        local bestScore = -99999
        local alpha = -99999
        local beta = 99999

        for _, move in ipairs(allMoves) do
            local simBoard = table.Copy(board)
            CHESS_AI.SimulateMove(simBoard, move.from, move.to)
            if CHESS_AI.IsInCheckAfterMove(simBoard, mySide) then
                continue
            end

            local score = CHESS_AI.Minimax(simBoard, CHESS_AI.Difficulty, false, alpha, beta, mySide, enemySide)

            if score > bestScore then
                bestScore = score
                bestMove = move
            end
            alpha = math.max(alpha, bestScore)
        end

        if not bestMove then
            local fallback = allMoves[math.random(1, #allMoves)]
            if fallback then
                if ent:MoveChess(fallback.from, fallback.to) then
                    ent:SetPTurn(ent:GetPTurn() == 1 and 2 or 1)
                    if ent:GetState() != 2 then ent.XDE_Wait = CurTime() +1 end
                end
            end
            return
        end

        if ent:MoveChess(bestMove.from, bestMove.to) then
            ent:SetPTurn(ent:GetPTurn() == 1 and 2 or 1)
            if ent:GetState() != 2 then ent.XDE_Wait = CurTime() +1 end
        end
    end
end

function ENT:Think()
    self:NextThink( CurTime() +0.1 )

    if SERVER then

        local sa, sb = self.XDE_SeatA, self.XDE_SeatB
        if !IsValid( sa ) or !IsValid( sb ) then return true end
        local pa, pb = sa:GetDriver() or nil, sb:GetDriver() or nil

        for i=1, 2 do
            local seat = ( i == 1 and self.XDE_SeatA or self.XDE_SeatB )
            if !IsValid( seat ) then continue end
            local driver = seat:GetDriver() or nil
            local ply = i == 1 and self:GetPlayerA() or self:GetPlayerB()
            local bot = i == 1 and self.XDE_BotA or self.XDE_BotB

            if !IsValid( driver ) and IsValid( bot ) then driver = bot end

            if driver != ply then
                local isPly = driver:IsPlayer()

                if self:GetState() != 2 then
                    seat:EmitSound( isPly and "items/ammocrate_open.wav" or "doors/default_move.wav", 70, math.random( 100, 105 ), 0.6, CHAN_ITEM )
                end

                if !isPly and ply:IsPlayer() then
                    ply:SetNWBool( "XDE_CChess_Zoom", false )
                    ply:SetNWEntity( "XDE_CChess_Ent", nil )
                    ply:SetNWBool( "XDE_CChess_Ready", false )

                    if self:GetState() == 1 then
                        if IsValid( bot ) then
                            bot:SetNoDraw( false )
                            ply = bot
                        else
                            ply = self:CreateBot( ply:GetModel(), i == 1 )
                            ply:SetPlayerColor( ply:GetPlayerColor() )
                            ply:SetNick( "CPU" )
                            if i == 1 then self.XDE_BotA = ply
                            else self.XDE_BotB = ply end
                        end
                    else ply = driver end
                elseif isPly then
                    ply = driver
                    ply:SetNWEntity( "XDE_CChess_Ent", self )
                    ply:SetNWBool( "XDE_CChess_Ready", false )

                    if IsValid( bot ) then
                        bot:SetNoDraw( true )
                    end

                    ply = driver
                end
                
                if i == 1 then self:SetPlayerA( ply )
                else self:SetPlayerB( ply ) end
                seat:SetNotSolid( true )

                if !isPly then
                    timer.Simple( 0.5, function()
                        if !IsValid( self ) or self:GetState() == 2 then return end
                        local ply = i == 1 and self:GetPlayerA() or self:GetPlayerB()
                        if IsValid( seat ) and ( !IsValid( ply ) or !ply:IsPlayer() ) then
                            seat:SetNotSolid( false )
                        end
                    end )
                end
            end
        end
        
        local state = self:GetState()

        if state == 0 then -- 大厅

            local start = false
            for k, v in ipairs( { self:GetPlayerA(), self:GetPlayerB() } ) do
                if IsValid( v ) and v:IsPlayer() then
                    if !v:GetNWBool( "XDE_CChess_Ready" ) then start = false break
                    else start = true end
                end
            end

            if start then self:GameNew() return end

        elseif state == 1 then -- 游戏

            local pla, plb = self:GetPlayerA(), self:GetPlayerB()
            local who = ( self:GetPTurn() == 1 and pla or ( self:GetPTurn() == 2 and plb or nil ) )
            if ( !self.XDE_Wait or self.XDE_Wait <= CurTime() ) and math.random( 1, 4 ) == 1
            and self:GetPTurn() > 0 and IsValid( who ) and who:GetClass() == "xdeshe_fakeply" then
                CHESS_AI.Think( self )
            end

        elseif state == 2 then -- 结算

            if self.XDE_Wait and self.XDE_Wait <= CurTime() then
                self:RefreshData()
            end

        end

    else
        
        local ply, state = LocalPlayer(), self:GetState()
        local pla, plb = self:GetPlayerA(), self:GetPlayerB()
        local role = ( pla == ply and 1 or ( plb == ply and 2 or 0 ) )

        if state == 1 then
            for k, v in ipairs( self.XDE_Anim ) do
                if !istable( v ) or v[ 3 ] > SysTime() then continue end
                
                local clone = table.Copy( self.XDE_Board )
                local old_frm, old_tow = clone[ v[ 1 ] ], clone[ v[ 2 ] ]
                self.XDE_Board[ v[ 1 ] ] = nil
                self.XDE_Board[ v[ 2 ] ] = old_frm
                self.XDE_Anim[ k ] = nil

                if old_tow != nil then
                    self:EmitSound( "physics/wood/wood_box_impact_bullet1.wav", 75, 100, 1, CHAN_ITEM )
                end

                local chk_red, chk_blk = self:Get_InCheck( false ), self:Get_InCheck( true )
                if self.XDE_Checked[ 1 ] != chk_red then
                    self.XDE_Checked[ 1 ] = chk_red
                    if chk_red then
                        self:EmitSound( "common/warning.wav", 75, 100, 1, CHAN_ITEM )
                    end
                end
                if self.XDE_Checked[ 2 ] != chk_blk then
                    self.XDE_Checked[ 2 ] = chk_blk
                    if chk_blk then
                        self:EmitSound( "common/warning.wav", 75, 100, 1, CHAN_ITEM )
                    end
                end
            end
        end

    end

    return true
end

if true then local cls = "xdeshe_fakeply"
    local SENT          = {}
    SENT.PrintName 		= ""
    SENT.Base 			= "base_ai"
    SENT.Spawnable 		= false
    SENT.RenderGroup 	= RENDERGROUP_BOTH
	SENT.AutomaticFrameAdvance = true

	function SENT:SetupDataTables()
		self:NetworkVar( "Vector", 0, "PlayerColor" )
		self:NetworkVar( "String", 0, "Nick" )
		self:NetworkVar( "String", 1, "Anim" )
	end

	function SENT:Initialize()
		if CLIENT then self:SetIK( false ) return end
		self:SetNotSolid( true )
		self:CapabilitiesAdd( CAP_ANIMATEDFACE )
		self:SetMoveType( MOVETYPE_NONE )
		self:SetCondition( COND.NPC_FREEZE )
	end

	function SENT:Nick() return self:GetNick() end

    function SENT:Think()
        self:NextThink( CurTime() +0.02 )
        if self:GetAnim() != "" and self:GetSequenceName( self:GetSequence() ) != self:GetAnim() then
            self:SetSequence( self:GetAnim()  )
            self:SetPlaybackRate( 1 )
        end
    end

	scripted_ents.Register( SENT, cls )
end

if SERVER then
    util.AddNetworkString( "xdeshe_CChess" )

    function ENT:OnRemove()
        for k, v in ipairs( { self:GetPlayerA(), self:GetPlayerB() } ) do
            if IsValid( v ) then
                v:SetNWBool( "XDE_CChess_Zoom", false )
                v:SetNWEntity( "XDE_CChess_Ent", nil )
                v:SetNWBool( "XDE_CChess_Ready", false )
            end
        end
    end

    net.Receive( "xdeshe_CChess", function( len, ply )
        if !IsValid( ply ) or len > 2048 then return end
        local now = CurTime(); ply._xdeNetCD = ply._xdeNetCD or {}; if ( ply._xdeNetCD.CChess or 0 ) > now then return end; ply._xdeNetCD.CChess = now + 0.15
        local act, dat = net.ReadString(), util.JSONToTable( net.ReadString() )
        if !isstring( act ) or act == "" or !istable( dat ) then return end
        local zom, ent = ply:GetNWBool( "XDE_CChess_Zoom" ), ply:GetNWEntity( "XDE_CChess_Ent" )
        if !IsValid( ent ) then return end

        if act == "unzoom" and zom then
            ply:SetNWBool( "XDE_CChess_Zoom", false )
        elseif act == "zoom" and !zom then
            ply:SetNWBool( "XDE_CChess_Zoom", true )
        elseif act == "ready" then
            if ent:GetState() == 0 then
                ent:EmitSound( "buttons/button15.wav", 70, 100, 1, CHAN_ITEM )
                ply:SetNWBool( "XDE_CChess_Ready", !ply:GetNWBool( "XDE_CChess_Ready" ) )
            end
        elseif act == "move" then
            if ent:GetState() == 1 and ( ( ent:GetPlayerA() == ply and ent:GetPTurn() == 1 )
            or ( ent:GetPlayerB() == ply and ent:GetPTurn() == 2 ) ) then
                if ent:MoveChess( dat[ 1 ], dat[ 2 ] ) then
                    if ent:GetState() != 2 then ent.XDE_Wait = CurTime() +1 end
                    local pt = ent:GetPTurn()
                    ent:SetPTurn( pt == 1 and 2 or ( pt == 2 and 1 or pt ) )
                end
            end
        end
    end )

    return
end

ENT.XDE_AimTile     = nil
ENT.XDE_Selected    = nil
ENT.XDE_Checked     = { false, false }

net.Receive( "xdeshe_CChess", function()
    local ply = LocalPlayer()
    local act, dat = net.ReadString(), util.JSONToTable( net.ReadString() )
    if !isstring( act ) or act == "" or !istable( dat ) then return end
    local zom, ent = ply:GetNWBool( "XDE_CChess_Zoom" ), ply:GetNWEntity( "XDE_CChess_Ent" )
    if !IsValid( ent ) then return end
end )

hook.Add( "KeyPress", "xdecc_kp", function( ply, key )
    local veh, ent = ply:GetVehicle(), ply:GetNWEntity( "XDE_CChess_Ent" )

    if ply:Alive() and IsValid( veh ) and veh:GetClass() == "prop_vehicle_prisoner_pod"
    and IsValid( ent ) and ent:GetClass() == "sent_she_cchess" and ( ent:GetPlayerA() == ply or ent:GetPlayerB() == ply ) then
        if key == IN_ATTACK then
            local state = ent:GetState()
            local pla = ent:GetPlayerA() == ply
            local ax, ay = ent:Get_AimPos()

            if state == 0 then
                if ax and ay and ( ( pla and ( ax >= -9 and ax <= 9 ) and ( ay <= 20 and ay >= 15.5 ) )
                or ( !pla and ( ax >= -9 and ax <= 9 ) and ( ay >= -20 and ay <= -15.5 ) ) ) then
                    net.Start( "xdeshe_CChess" )
                    net.WriteString( "ready" )
                    net.WriteString( util.TableToJSON( {} ) )
                    net.SendToServer()
                end
            elseif state == 1 then
                local tx, ty = ent:Get_AimTile()
                local tu = ( ent:GetPlayerA() == ply and ent:GetPTurn() == 1 )
                or ( ent:GetPlayerB() == ply and ent:GetPTurn() == 2 )
                if tx and ty and tu then
                    local pos = tx.."_"..ty
                    local typ = ent.XDE_Board[ pos ]
                    local sta = typ != nil and string.Left( typ, 1 ) or ""
                    
                    if ent.XDE_Selected != nil then
                        local sel = ent.XDE_Selected
                        if sel[ 3 ] == pos then
                            ent.XDE_Selected = nil return
                        else
                            local mov = ent:Get_Moveable( sel[ 1 ], sel[ 2 ] )
                            if mov == nil then ent.XDE_Selected = nil return else
                                for k, v in ipairs( mov ) do
                                    if v[1].."_"..v[2] == pos then
                                        net.Start( "xdeshe_CChess" )
                                        net.WriteString( "move" )
                                        net.WriteString( util.TableToJSON( { sel[ 3 ], pos } ) )
                                        net.SendToServer()
                                    end
                                end
                            end
                        end
                    end
                    ent.XDE_Selected = nil

                    if typ != nil and ( ent:GetPTurn() == 1 and sta == "B" ) or ( ent:GetPTurn() == 2 and sta == "R" ) then
                        ent.XDE_Selected = { tx, ty, pos }
                        sound.Play( "weapons/ar2/ar2_empty.wav", ent:WorldSpaceCenter(), 70, 100, 1 )
                    end
                end

            end

        elseif key == IN_ATTACK2 then
            net.Start( "xdeshe_CChess" )
            net.WriteString( "zoom" )
            net.WriteString( util.TableToJSON( {} ) )
            net.SendToServer()
        end
    end
end )

hook.Add( "CalcView", "xdecc_cv", function( ply, pos, ang, fov )
    if IsValid( ply ) and ply:Alive() then
        local zom, ent = ply:GetNWBool( "XDE_CChess_Zoom" ), ply:GetNWEntity( "XDE_CChess_Ent" )
        local yes = ( IsValid( ply:GetVehicle() ) and IsValid( ent ) and zom )
        
        if istable( CCHESS_ZOOM ) or yes then
            if yes then
                if !istable( CCHESS_ZOOM ) then
                    CCHESS_ZOOM = { ply:EyePos(), ply:EyeAngles() }

                    if IsValid( CCHESS_PANEL ) then CCHESS_PANEL:Remove() end
                    local pan = vgui.Create( "DPanel" )
                    CCHESS_PANEL = pan
                    pan:SetPos( 0, 0 )
                    pan:SetSize( ScrW(), ScrH() )
                    pan.E_Player = ply
                    pan.E_Base = ent
                    pan.N_FOV = fov
                    pan:MakePopup()
                    pan:SetKeyboardInputEnabled( false )

                    function pan:OnRemove()
                        net.Start( "xdeshe_CChess" )
                        net.WriteString( "unzoom" )
                        net.WriteString( util.TableToJSON( {} ) )
                        net.SendToServer()
                    end

                    function pan:Paint( w, h ) end

                    function pan:Think()
                        if !istable( CCHESS_ZOOM ) or !IsValid( pan.E_Base ) or !IsValid( pan.E_Player ) or
                        !pan.E_Player:InVehicle() then
                            self:Remove() return
                        end
                    end

                    function pan:OnMousePressed( key )
                        if key == MOUSE_LEFT then
                            hook.Call( "KeyPress", "xdecc_kp", LocalPlayer(), IN_ATTACK )
                        elseif key == MOUSE_RIGHT then self:Remove() end
                    end
                end
                local pos, ang = LocalToWorld( Vector( 0, 0, 60 ), Angle( 90, ply == ent:GetPlayerB() and 90 or -90, 0 ), ent:GetPos(), ent:GetAngles() )
                CCHESS_ZOOM[ 1 ] = LerpVector( math.min( 1, FrameTime()*15 ), CCHESS_ZOOM[ 1 ], pos )
                CCHESS_ZOOM[ 2 ] = ang
            else
                if IsValid( ply:GetVehicle() ) and IsValid( ent ) then
                    local pos, ang = ply:EyePos(), Angle()
                    CCHESS_ZOOM[ 1 ] = LerpVector( math.min( 1, FrameTime()*15 ), CCHESS_ZOOM[ 1 ], pos )
                    CCHESS_ZOOM[ 2 ] = ply:GetVehicle():LocalToWorldAngles( ply:EyeAngles() )
                    if CCHESS_ZOOM[ 1 ]:Distance( pos ) <= 1 then
                        CCHESS_ZOOM = nil
                    end
                elseif istable( CCHESS_ZOOM ) then CCHESS_ZOOM = nil end
            end

            if istable( CCHESS_ZOOM ) then
                return {
                    origin = CCHESS_ZOOM[ 1 ],
                    angles = CCHESS_ZOOM[ 2 ],
                    fov = fov,
                    drawviewer = false
                }
            end
        end
    end
end )

function ENT:Draw()
	self:DrawModel()

    if halo.RenderedEntity() == self or EyePos():DistToSqr( self:GetPos() ) > 65536 then return end
    local ply = LocalPlayer()

    if true then -- 棋盘绘制
        local pos, ang = LocalToWorld( Vector( -360/20, 405/20, 35.5 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
        cam.Start3D2D( pos, ang, 0.1 )
            surface.SetDrawColor( Color( 238, 184, 84 ) )
            surface.DrawRect( -15, -15, 360 +30, 405 +30 )
            
            surface.SetDrawColor( Color( 0, 0, 0 ) )
            surface.DrawOutlinedRect( 0, 0, 360, 405, 2 )
            surface.DrawOutlinedRect( -15, -15, 360 +30, 405 +30, 2 )

            local function DrawCross( px, py )
                if px > 0 then
                    xdeshe_DrawLine( px*45 -5 +1, py*45 -5, px*45 -15, py*45 -5, 2 )
                    xdeshe_DrawLine( px*45 -5, py*45 -5, px*45 -5, py*45 -15, 2 )

                    xdeshe_DrawLine( px*45 -5 +1, py*45 +5, px*45 -15, py*45 +5, 2 )
                    xdeshe_DrawLine( px*45 -5, py*45 +5, px*45 -5, py*45 +15, 2 )
                end

                if px < 8 then
                    xdeshe_DrawLine( px*45 +5 -1, py*45 -5, px*45 +15, py*45 -5, 2 )
                    xdeshe_DrawLine( px*45 +5, py*45 -5, px*45 +5, py*45 -15, 2 )

                    xdeshe_DrawLine( px*45 +5 -1, py*45 +5, px*45 +15, py*45 +5, 2 )
                    xdeshe_DrawLine( px*45 +5, py*45 +5, px*45 +5, py*45 +15, 2 )
                end
            end

            DrawCross( 1, 2, true, true ) DrawCross( 7, 2, true, true )
            DrawCross( 0, 3, false, true ) DrawCross( 2, 3, true, true )
            DrawCross( 4, 3, true, true ) DrawCross( 6, 3, true, true ) DrawCross( 8, 3, true, false )

            DrawCross( 1, 7, true, true ) DrawCross( 7, 7, true, true )
            DrawCross( 0, 6, false, true ) DrawCross( 2, 6, true, true )
            DrawCross( 4, 6, true, true ) DrawCross( 6, 6, true, true ) DrawCross( 8, 6, true, false )

            for side=1, 2 do
                xdeshe_DrawLine( 45*3, 45*0 +1 +( side==1 and 315 or 0 ), 45*5, 45*2 -1 +( side==1 and 315 or 0 ), 2 )
                xdeshe_DrawLine( 45*5, 45*0 +1 +( side==1 and 315 or 0 ), 45*3, 45*2 -1 +( side==1 and 315 or 0 ), 2 )

                for heng=1, 8 do
                    for zong=1, 4 do
                        surface.DrawOutlinedRect( ( heng-1 )*45, ( zong-1 )*45 +( side == 1 and 225 or 0 ), 45, 45 )
                    end
                end
            end

            surface.SetDrawColor( Color( 0, 0, 0 ) )
            surface.DrawOutlinedRect( 0, 180, 360, 45, 1 )
        cam.End3D2D()

        if self:GetState() == 1 and self:GetPTurn() > 0 then
            local blk = self:GetPTurn() == 1
            local pos, ang = LocalToWorld( Vector( 0, 0, 35.5 ), Angle( 0, blk and 180 or 0, 0 ), self:GetPos(), self:GetAngles() )
            local scale = 0.025
            local col = blk and Color( 0, 0, 0 ) or Color( 255, 0, 0 )

            cam.Start3D2D( pos, ang, scale )
                draw.SimpleText( "▼", "xdeshe_Font7", -600, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                draw.SimpleText( "▼", "xdeshe_Font7", 600, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            cam.End3D2D()

            local _, an2 = WorldToLocal( Vector(), ( ply:GetPos() -self:GetPos() ):Angle(), Vector(), self:GetAngles() )
            local pos, ang = LocalToWorld( Vector( 0, 0, 35.5 ), Angle( 0, an2.yaw <= 0 and 0 or 180, 0 ), self:GetPos(), self:GetAngles() )

            local isMine = ( blk and self:GetPlayerA() == ply ) or ( !blk and self:GetPlayerB() == ply )
            local other = blk and self:GetPlayerA() or self:GetPlayerB()
            local txt = language.GetPhrase( "xdeshe."..( isMine and "CC_TurnA" or "CC_TurnB" ) )
            txt = string.Replace( txt, "%NAME%", IsValid( other ) and other:Nick() or "???" )
            if self.XDE_Checked[ 1 ] or self.XDE_Checked[ 2 ] then txt = language.GetPhrase( "xdeshe.CC_Check" ) end

            cam.Start3D2D( pos, ang, scale )
                draw.SimpleText( txt, "xdeshe_Font7", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            cam.End3D2D()
        elseif self:GetState() == 2 then
            local col, scale = Color( 0, 0, 0 ), 0.025
            local _, an2 = WorldToLocal( Vector(), ( ply:GetPos() -self:GetPos() ):Angle(), Vector(), self:GetAngles() )
            local pos, ang = LocalToWorld( Vector( 0, 0, 35.5 ), Angle( 0, an2.yaw <= 0 and 0 or 180, 0 ), self:GetPos(), self:GetAngles() )

            local txt = ""
            if self.XDE_WhoWon then
                local who = self.XDE_WhoWon
                if who.Type == 0 then txt = language.GetPhrase( "xdeshe.CC_Stale" )
                else txt = language.GetPhrase( "xdeshe.CC_Win" )
                    txt = string.Replace( txt, "%NAME%", who.Name )
                    if who.Type == 1 then col = Color( 255, 0, 0 ) end
                end
            end

            cam.Start3D2D( pos, ang, scale )
                draw.SimpleText( txt, "xdeshe_Font7", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            cam.End3D2D()
        end
    end

    if true then -- 棋子绘制
        local deg = math.Round( ( LocalPlayer():GetPos() -self:GetPos() ):Angle().yaw/45 )*45 +90
        
        local anims = {}
        if istable( self.XDE_Anim ) then
            for k, v in ipairs( self.XDE_Anim ) do
                if !istable( v ) then continue end
                local exp = string.Explode( "_", v[ 2 ] )
                anims[ v[ 1 ] ] = { tonumber( exp[1] ), tonumber( exp[2] ), v[ 3 ] }
            end
        end

        local function DrawChess( px, py, ty, px2, py2 )
            if !CCHESS_PATTERNS[ ty ] then return end
            local txt = CCHESS_PATTERNS[ ty ]
            local pox = px.."_"..py

            local pos, ang = LocalToWorld( Vector( -360/20 +( px2 or px )*4.5, 405/20 -( py2 or py )*4.5, 35.5 ), Angle( 0, deg -self:GetAngles().yaw, 0 ), self:GetPos(), self:GetAngles() )
            local blk = string.StartWith( ty, "B" )

            local col = !blk and Color( 255, 220, 170 ) or Color( 220, 220, 220 )
            if ( ty == "BJ" and blk and self.XDE_Checked[ 2 ] ) or ( ty == "RJ" and !blk and self.XDE_Checked[ 1 ] ) then
                local shi = ( 1 -0.5*math.abs( math.sin( SysTime()*5 ) ) )
                col = Color( col.r, col.g*( 0.5 +0.5*shi ), col.b*( 0.5 +0.5*shi ) )
            end
            local bck = ( self.XDE_AimTile != nil and self.XDE_AimTile[ 2 ] > SysTime() and self.XDE_AimTile[ 1 ] == pox )
            local sel = ( self.XDE_Selected != nil and self.XDE_Selected[ 3 ] == pox )

            cam.Start3D2D( pos, ang, 0.022 )
                surface.SetDrawColor( Color( 0, 0, 0 ) )
                xdeshe_Circle( 0, 0, 94, 15 )
                surface.SetDrawColor( col )
                xdeshe_Circle( 0, 0, ( bck or sel ) and 84 or 88, 15 )
                draw.SimpleText( txt, "xdeshe_Font6", 0, 0, blk and Color( 0, 0, 0 ) or Color( 255, 0, 0 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            cam.End3D2D()
        end

        local anims = {}
        for k, v in ipairs( self.XDE_Anim ) do
            if !istable( v ) then continue end
            local frm = self.XDE_Board[ v[ 1 ] ]
            if !isstring( frm ) then continue end
            local ex1 = string.Explode( "_", v[ 1 ] )
            local ex2 = string.Explode( "_", v[ 2 ] )
            local px, py = tonumber( ex1[ 1 ] ), tonumber( ex1[ 2 ] )
            local px2, py2 = tonumber( ex2[ 1 ] ), tonumber( ex2[ 2 ] )

            local ler = 1 -math.Clamp( ( v[ 3 ] -SysTime() )/0.3, 0, 1 )
            local px2, py2 = px +( px2 -px )*ler, py +( py2 -py )*ler

            anims[ v[ 1 ] ] = { px, py, self.XDE_Board[ px.."_"..py ], px2, py2 }
        end

        for pos, typ in pairs( self.XDE_Board ) do
            if anims[ pos ] != nil then continue end
            local pot = string.Explode( "_", pos )
            local xx, yy = tonumber( pot[ 1 ] ), tonumber( pot[ 2 ] )
            DrawChess( xx, yy, typ )
        end

        for k, v in pairs( anims ) do
            DrawChess( unpack( v ) )
        end

        --[[
        for pos, typ in pairs( CCHESS_DEFAULT ) do
            local pot = string.Explode( "_", pos )
            local xx, yy = tonumber( pot[ 1 ] ), tonumber( pot[ 2 ] )
            DrawChess( xx, yy, typ )
        end
        ]]--
    end

	if true then -- 界面绘制
		local pos, _ = LocalToWorld( Vector( 0, 0, 48 ), Angle(), self:GetPos(), Angle() )
		local ang = Angle( 0, ( pos -EyePos() ):Angle().yaw +270, 90 )
		local scale, total, state = 0.03, 0, self:GetState()
        local alp = math.Clamp( 1 -( EyePos():Distance( pos ) -96 )/144, 0, 1 )
        if alp <= 0 then return end

        for k, v in ipairs( { self:GetPlayerA(), self:GetPlayerB() } ) do
            if IsValid( v ) and v:IsPlayer() then
                total = total +1

                if v == ply then continue end
                local pos, _ = LocalToWorld( Vector( 0, 0, 44 ) +self:LocalToWorldAngles( Angle( 0, -90 +k*180, 0 ) ):Forward()*32, Angle(), self:GetPos(), Angle() )
                local ang = Angle( 0, ( pos -EyePos() ):Angle().yaw -90, 90 )
                
                cam.IgnoreZ( true )
                cam.Start3D2D( pos, ang, scale )
                    draw.SimpleTextOutlined( v:Nick(), "xdeshe_Font8", 0, 0, Color( 255, 255, 255, alp*255 ),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp*255 ) )

                    if state == 0 then
                        local txt = language.GetPhrase( "xdeshe."..( v:GetNWBool( "XDE_CChess_Ready" ) and "CC_Ready" or "CC_NReady" ) )
                        local col = v:GetNWBool( "XDE_CChess_Ready" ) and Color( 0, 255, 0, alp*255 ) or Color( 255, 0, 0, alp*255 )
                        draw.SimpleTextOutlined( txt, "xdeshe_Font7", 0, 120, col,
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp*255 ) )
                    end
                cam.End3D2D()
                cam.IgnoreZ( false )
            end
        end
        
        if state == 0 then -- 大厅
            if !IsValid( CCHESS_PANEL ) then
                cam.Start3D2D( pos, ang, scale )
                    draw.SimpleTextOutlined( language.GetPhrase( self.PrintName ), "xdeshe_Font8", 0, -100, Color( 255, 255, 255, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
                    local txt = language.GetPhrase( "xdeshe.CC_Lobby" )
                    txt = string.Replace( txt, "%NUM%", total )
                    txt = string.Replace( txt, "%MAX%", 2 )
                    draw.SimpleTextOutlined( txt, "xdeshe_Font7", 0, 125, Color( 255, 255, 255, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
                cam.End3D2D()
            end
            
            if ply == self:GetPlayerA() or ply == self:GetPlayerB() then
                local pla = ( ply == self:GetPlayerA() )
                local pos, ang = LocalToWorld( Vector( -360/20, 405/20, 35.5 ), Angle( 0, pla and 180 or 0, 0 ), self:GetPos(), self:GetAngles() )

                local ax, ay = self:Get_AimPos()
                local but = false
                if ax and ay then
                    if pla and ( ax >= -9 and ax <= 9 ) and ( ay <= 20 and ay >= 15.5 ) then but = true
                    elseif !pla and ( ax >= -9 and ax <= 9 ) and ( ay >= -20 and ay <= -15.5 ) then but = true end
                end

                cam.Start3D2D( pos, ang, 0.05 )
                    local xx, yy, ww, hh = pla and -270 or 90, pla and -45 or 360, 180, 45
                    xx, yy, ww, hh = xx*2, yy*2, ww*2, hh*2
                    local col = but and ( ply:GetNWBool( "XDE_CChess_Ready" ) and Color( 0, 255, 0 ) or Color( 255, 0, 0 ) ) or Color( 255, 255, 255 )
                    surface.SetDrawColor( Color( 238, 184, 84 ) )
                    surface.DrawRect( xx, yy, ww, hh )
                    surface.SetDrawColor( col )
                    surface.DrawOutlinedRect( xx, yy, ww, hh, 4 )

                    local txt = language.GetPhrase( "xdeshe."..( ply:GetNWBool( "XDE_CChess_Ready" ) and "CC_Ready" or "CC_NReady" ) )
                    draw.SimpleTextOutlined( txt, "xdeshe_Font9", xx +ww/2, yy +hh/2,
                    ply:GetNWBool( "XDE_CChess_Ready" ) and Color( 0, 255, 0 ) or Color( 255, 0, 0 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0 ) )
                cam.End3D2D()
            end
        elseif state == 1 then -- 游戏
            local function DrawOuter( tx, ty, col )
                surface.SetDrawColor( col or Color( 0, 0, 0 ) )
                if tx > 0 then
                    if ty > 0 and ty != 5 then
                        xdeshe_DrawLine( tx*45 -21 -1, ty*45 -21, tx*45 -12, ty*45 -21, 2 )
                        xdeshe_DrawLine( tx*45 -21, ty*45 -21, tx*45 -21, ty*45 -12, 2 )
                    end
                    
                    if ty < 9 and ty != 4 then
                        xdeshe_DrawLine( tx*45 -21, ty*45 +21, tx*45 -21, ty*45 +12, 2 )
                        xdeshe_DrawLine( tx*45 -21 -1, ty*45 +21, tx*45 -12, ty*45 +21, 2 )
                    end
                end

                if tx < 8 then
                    if ty > 0 and ty != 5 then
                        xdeshe_DrawLine( tx*45 +21 +1, ty*45 -21, tx*45 +12, ty*45 -21, 2 )
                        xdeshe_DrawLine( tx*45 +21, ty*45 -21, tx*45 +21, ty*45 -12, 2 )
                    end
                    
                    if ty < 9 and ty != 4 then
                        xdeshe_DrawLine( tx*45 +21, ty*45 +21, tx*45 +21, ty*45 +12, 2 )
                        xdeshe_DrawLine( tx*45 +21 +1, ty*45 +21, tx*45 +12, ty*45 +21, 2 )
                    end
                end
            end

            local pos, ang = LocalToWorld( Vector( -360/20, 405/20, 35.5 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
            cam.Start3D2D( pos, ang, 0.1 )
                local tx, ty = self:Get_AimTile()
                local tu = ( self:GetPlayerA() == ply and self:GetPTurn() == 1 )
                or ( self:GetPlayerB() == ply and self:GetPTurn() == 2 )
                if tx and ty and tu then
                    local pos = tx.."_"..ty
                    local typ = self.XDE_Board[ pos ]
                    local sta = typ != nil and string.Left( typ, 1 ) or ""
                    if typ != nil and ( self:GetPTurn() == 1 and sta == "B" ) or ( self:GetPTurn() == 2 and sta == "R" ) then
                        self.XDE_AimTile = { pos, SysTime() +0.1 }
                    elseif self.XDE_AimTile != nil then
                        self.XDE_AimTile = nil
                    end
                end

                local sel = self.XDE_Selected
                if sel != nil then
                    local mov = self:Get_Moveable( sel[ 1 ], sel[ 2 ] )
                    DrawOuter( sel[ 1 ], sel[ 2 ] )
                    if mov != nil then
                        local ax, ay = self:Get_AimTile()
                        local pos = ax == nil and "" or ax.."_"..ay

                        for k, v in ipairs( mov ) do
                            local po2 = v[1].."_"..v[2]
                            local col = self.XDE_Board[ po2 ] != nil and Color( 192, 0, 0 ) or Color( 0, 192, 0 )
                            DrawOuter( v[ 1 ], v[ 2 ], col )
                            if pos == po2 then
                                surface.SetDrawColor( Color( col.r, col.g, col.b, 192 ) )
                                xdeshe_Circle( ax*45, ay*45, 20, 30 )
                            end
                        end
                    end
                end
            cam.End3D2D()

        elseif state == 2 then -- 结算
            local txt = ""
            if self.XDE_WhoWon then
                local who = self.XDE_WhoWon
                if who.Type == 0 then txt = language.GetPhrase( "xdeshe.CC_Stale" )
                else txt = language.GetPhrase( "xdeshe.CC_Win" )
                    txt = string.Replace( txt, "%NAME%", who.Name )
                end
            end
            cam.Start3D2D( pos, ang, 0.04 )
                draw.SimpleTextOutlined( txt, "xdeshe_Font8", 0, 0, Color( 255, 255, 255, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
            cam.End3D2D()
        end

        if IsValid( ply:GetVehicle() ) and ( ply == self:GetPlayerA() or ply == self:GetPlayerB() ) then
            local ax, ay = self:Get_AimPos()

            if ax and ay then
                local pos, ang = LocalToWorld( Vector( 0, 0, 35.5 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
                local scale = 0.025

                cam.Start3D2D( pos, ang, scale )
                    surface.DrawCircle( ax/scale, -ay/scale, 48, 255, 255, 255, alp*255 )
                    surface.DrawCircle( ax/scale, -ay/scale, 24, 255, 255, 255, alp*255 )
                cam.End3D2D()
            end
        end
    end

    local tx, ty = self:Get_AimTile()

end
