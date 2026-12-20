-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_chess_board.lua

if SERVER then
	AddCSLuaFile()
	
	--From client
	util.AddNetworkString( "Chess ClientRequestMove" )
	util.AddNetworkString( "Chess ClientWager" )
	util.AddNetworkString( "Chess ClientCallDraw" )
	util.AddNetworkString( "Chess ClientResign" )
	util.AddNetworkString( "Chess DrawOffer" )
	util.AddNetworkString( "Chess.WagerRespond" )

	--From server
	util.AddNetworkString( "Chess Update" )
	util.AddNetworkString( "Chess.WagerOffer" )

	--2-way
	util.AddNetworkString( "Chess PromotionSelection" )
	util.AddNetworkString( "Chess.PickGame" )
	util.AddNetworkString( "Chess.PickSide" )
end

ENT.Type = "anim"

ENT.Models = {
	["board"] = Model("models/props_phx/games/chess/board.mdl"),
	["table"] = Model("models/props/de_tides/restaurant_table.mdl"),
	["hl2table"] = Model( "models/props_c17/furnituretable001a.mdl" ),

	["WhitePawn"] = Model("models/props_phx/games/chess/white_pawn.mdl"),
	["WhiteRook"] = Model("models/props_phx/games/chess/white_rook.mdl"),
	["WhiteKnight"] = Model("models/props_phx/games/chess/white_knight.mdl"),
	["WhiteBishop"] = Model("models/props_phx/games/chess/white_bishop.mdl"),
	["WhiteQueen"] = Model("models/props_phx/games/chess/white_queen.mdl"),
	["WhiteKing"] = Model("models/props_phx/games/chess/white_king.mdl"),
}

-- Board position (Offset from ground)
ENT.BoardHeight = Vector(0, 0, 30)

-- Table position
ENT.TableOffset = Vector(0, 0, 0)

-- Table phys box
ENT.PhysBox = {
	mins = Vector(-30, -30, -0),
	maxs = Vector(30, 30, 33)
}

ENT.PrintName		= "Chess"
ENT.Author			= "my_hat_stinks"
ENT.Information		= "A chess board"
ENT.Category		= "Game boards"

ENT.Game = "Chess"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.IsChessBoard = true


ENT.TopLeft = Vector(2.5,-15.5,-16) --Local pos of the board's corner (Used for alignment)
ENT.SquareH = 78.5 ENT.SquareW = 80.2 --For drawing square highlights
ENT.RealH = 4 ENT.RealW = 3.9 --For vector positions

ENT.MoveTime = 0.3 --Time it takes to complete a move
ENT.TimeOptions = { 600, 1200, 1800 }
ENT.MoveSound = Sound( "physics/wood/wood_solid_impact_soft1.wav" )
ENT.CheckSound = Sound( "physics/concrete/rock_impact_hard1.wav" )

local NumToLetter = {"a", "b", "c", "d", "e", "f", "g", "h", ["a"]=1, ["b"]=2, ["c"]=3, ["d"]=4, ["e"]=5, ["f"]=6, ["g"]=7, ["h"]=8} --Used extensively for conversions
local PassantFlags = {1,2,4,8,16,32,64,128} --Bitflags, translate to board positions 1-8. For En Passant rule

--Status
local CHESS_INACTIVE = 0
local CHESS_WHITEMOVE = 1
local CHESS_BLACKMOVE = 2
local CHESS_WHITEPROMO = 3
local CHESS_BLACKPROMO = 4
local CHESS_WAGER = 5

--Captured piece squares
local CHESS_WCAP1 = 10
local CHESS_WCAP2 = 11
local CHESS_BCAP1 = 12
local CHESS_BCAP2 = 13

-- Draw Offer
local PLAYER_NONE  = 0 -- Nobody offering to draw
local PLAYER_WHITE = 1 -- White offering to draw
local PLAYER_BLACK = 2 -- Black offering to draw

--Draws
local CHESS_DRAW_50 = 0
local CHESS_DRAW_3 = 1

ENT.StartState = CHESS_WHITEMOVE

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "BlackPassant" )
	self:NetworkVar( "Int", 1, "WhitePassant" )
	
	self:NetworkVar( "Int", 2, "ChessState" )
	self:NetworkVar( "Bool", 0, "Playing" )
	self:NetworkVar( "Int", 3, "DrawOffer" )
	
	self:NetworkVar( "Float", 0, "WhiteWager" )
	self:NetworkVar( "Float", 1, "BlackWager" )
	
	self:NetworkVar( "Entity", 0, "WhitePlayer" )
	self:NetworkVar( "Entity", 1, "BlackPlayer" )
	self:NetworkVar( "Entity", 2, "TableEnt" )
	self:NetworkVar( "Entity", 3, "WagerHost" )

	self:NetworkVar( "Int", 4, "MoveCount" )
	self:NetworkVar( "Bool", 1, "Repetition" )

	self:NetworkVar( "Float", 2, "WhiteTime" )
	self:NetworkVar( "Float", 3, "BlackTime" )
end
local ChessScale = Matrix({
	{0.1225,0,0,0},
	{0,0.1225,0,0},
	{0,0,0.1225,0},
	{0,0,0,0},
})

function ENT:SpawnFunction( ply, tr, ClassName )
	if (not tr.Hit) then return end

	local SpawnPos = tr.HitPos

	local board = (IsValid(self) and self) or ents.Create( ClassName )
	board:SetPos( SpawnPos )
	board:Spawn()

	return board
end
function ENT:Initialize()
	if SERVER then
		local pos,ang = self:GetPos(),self:GetAngles()
		self.SpawnPos = pos
		self.SpawnAng = Angle( ang )

		local tbl = ents.Create( "prop_physics" )
		tbl:SetModel(self.Models["table"])
		tbl:SetPos(pos + self.TableOffset)
		tbl:Spawn()
		tbl:SetCollisionGroup(COLLISION_GROUP_PLAYER)
		tbl:PhysicsInitBox(self.PhysBox.mins - self.TableOffset, self.PhysBox.maxs - self.TableOffset)
		tbl:SetMoveType(MOVETYPE_NONE)
		tbl:SetMaxHealth(1000000)
		tbl.IsChessEntity = true
		tbl.ChessBoard = self

		local BlackSeat = ents.Create( "prop_vehicle_prisoner_pod" )
		BlackSeat:SetModel( "models/nova/chair_plastic01.mdl" )
		BlackSeat:SetPos( pos+ (self:GetRight()*60) )
		BlackSeat:SetAngles( ang )
		BlackSeat:Spawn()
		BlackSeat:SetMoveType( MOVETYPE_NONE )
		BlackSeat:SetCollisionGroup( COLLISION_GROUP_WORLD )
		BlackSeat:SetNotSolid( true )
		BlackSeat.IsChessEntity = true

		self.BlackSeat = BlackSeat
		BlackSeat:SetNWBool("IsChessSeat", true)
		BlackSeat:SetNWEntity( "ChessBoard", self )

		BlackSeat.DoorData = {NonOwnable = true}
		if BlackSeat.setKeysNonOwnable then BlackSeat:setKeysNonOwnable( true ) end

		local WhiteSeat = ents.Create( "prop_vehicle_prisoner_pod" )
		WhiteSeat:SetModel( "models/nova/chair_plastic01.mdl" )
		WhiteSeat:SetPos( pos+ (self:GetRight()*-60) )
		ang:RotateAroundAxis( self:GetUp(),180 )
			WhiteSeat:SetAngles( ang )
		ang:RotateAroundAxis( self:GetUp(),180 )
		WhiteSeat:Spawn()
		WhiteSeat:SetMoveType( MOVETYPE_NONE )
		WhiteSeat:SetCollisionGroup( COLLISION_GROUP_WORLD )
		WhiteSeat:SetNotSolid( true )
		WhiteSeat.IsChessEntity = true

		--Set some stuff up so we can see it's for chess
		self.WhiteSeat = WhiteSeat
		WhiteSeat:SetNWBool("IsChessSeat", true)
		WhiteSeat:SetNWEntity( "ChessBoard", self )

		--Darkrp lets people steal seats...
		WhiteSeat.DoorData = {NonOwnable = true}
		if WhiteSeat.setKeysNonOwnable then WhiteSeat:setKeysNonOwnable( true ) end

		WhiteSeat.PhysgunDisabled = true
		BlackSeat.PhysgunDisabled = true
		self.PhysgunDisabled = true

		WhiteSeat.NoPhysgun = true
		BlackSeat.NoPhysgun = true
		self.NoPhysgun = true

		self.WhiteSeatLocalPos = tbl:WorldToLocal( WhiteSeat:GetPos() )
		self.WhiteSeatLocalAng = tbl:WorldToLocalAngles( WhiteSeat:GetAngles() )
		self.BlackSeatLocalPos = tbl:WorldToLocal( BlackSeat:GetPos() )
		self.BlackSeatLocalAng = tbl:WorldToLocalAngles( BlackSeat:GetAngles() )

		BlackSeat:SetParent( tbl )
		WhiteSeat:SetParent( tbl )
		self.SpawnAngBase = Angle( self.SpawnAng )

		self.IsChessEntity = true
		
		ang:RotateAroundAxis(self:GetRight(), 90)
		self:SetPos(pos + self.BoardHeight + self.TableOffset)
		self:SetAngles(ang)
		
		self.TableEnt = tbl self:SetTableEnt( tbl )
		self:SetParent( tbl )
		
		self:SetChessState( CHESS_INACTIVE )
		self:SetPlaying( false )
		
	
		timer.Simple( 1, function()
			if not IsValid(self) then return end
			
			local phys = self:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:Sleep()
			end
			
			local phys = IsValid(tbl) and tbl:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:Sleep()
			end
		end)
	end

	self:SetModel( self.Models["board"] )

	self:DrawShadow( false )

	self:PhysicsInit(SOLID_NONE)
	if CLIENT then
		self:EnableMatrix( "RenderMultiply", ChessScale )
		hook.Add( "KeyPress", self, self.GetSpectateUse )
	end
	
	self:ResetBoard()
end
function ENT:OnRemove()
	if SERVER then
		self.Removing = true

		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )
		
		if IsValid(WhitePly) then
			WhitePly:SetNWBool( "IsInChess", false )
			WhitePly:SetNWEntity( "ActiveChessBoard", NULL )
		end
		if IsValid(BlackPly) then
			BlackPly:SetNWBool( "IsInChess", false )
			BlackPly:SetNWEntity( "ActiveChessBoard", NULL )
		end
		
		if self:GetPlaying() then
			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
			Cloud.Message.SendAll( "Board removed! "..WhiteName.." vs "..BlackName.." ended prematurely!", Chess.MessageID )
			self:EndGame( "Error", true )
		end
		
		if IsValid( self.WhiteSeat ) then self.WhiteSeat:Remove() end
		if IsValid( self.BlackSeat ) then self.BlackSeat:Remove() end
		if IsValid( self.TableEnt ) then self.TableEnt:Remove() end
	end
	if CLIENT then
		if self.PiecesEnts then
			for _,piece in pairs( self.PiecesEnts ) do
				if IsValid( piece ) then piece:Remove() end
			end
			self.PiecesEnts = nil
		end
		if IsValid( self:GetTableEnt() ) and IsValid( self:GetTableEnt().ClientChessTable ) then
			self:GetTableEnt().ClientChessTable:Remove()
		end
	end
end
if SERVER then
	hook.Add( "ShutDown", "Chess Server Shutdown", function()
		local Ents = ents.FindByClass( "ent_chess_board" )
		for _,v in pairs( Ents ) do
			if IsValid(v) then
				v:EndGame( "Error" )
			end
		end
		local Ents = ents.FindByClass( "ent_draughts_board" )
		for _,v in pairs( Ents ) do
			if IsValid(v) then
				v:EndGame( "Error" )
			end
		end
	end)
end

function ENT:GetTableGrid( tbl, key1, key2 )
	if type(key1)=="number" then key1=NumToLetter[key1+1] end
	return tbl and tbl[key1] and tbl[key1][8-key2]
end
function ENT:GetTableKey( tbl, key1, key2 )
	if type(key1)=="string" then key1=NumToLetter[key1]-1 end
	return tbl and tbl[key1] and tbl[key1][8-key2]
end

function ENT:GetSquare( GridLet, GridNum, tbl )
	tbl = tbl or self.Pieces
	return tbl[GridLet] and tbl[GridLet][GridNum]
end
function ENT:SquareTeam( square )
	return square.Team
end
function ENT:SquareMoved( square )
	return square.Moved
end
function ENT:SquareClass( square )
	return square.Class
end
function ENT:SquareColor( GridLet, GridNum )
	local NumEven = ((GridNum/2) == math.floor(GridNum/2))
	local LetEven = ((NumToLetter[GridLet]/2) == math.floor(NumToLetter[GridLet]/2))
	
	return (NumEven==LetEven) and "Black" or "White"
end

function ENT:GetRookMoves( tbl, GridLet, GridNum, IsWhite, limit, CheckTable )
	limit = limit or 8
	local count = 0
	for TargetRow = GridNum+1,8 do
		local target = self:GetSquare( GridLet, TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[GridLet][TargetRow] = true
			end
			break
		end
		tbl[GridLet][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	count = 0
	for TargetRow = GridNum-1,1,-1 do
		local target = self:GetSquare( GridLet, TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[GridLet][TargetRow] = true
			end
			break
		end
		tbl[GridLet][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	count = 0
	for TargetColumn = NumToLetter[GridLet]+1,8 do
		local target = self:GetSquare( NumToLetter[TargetColumn], GridNum, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[NumToLetter[TargetColumn]][GridNum] = true
			end
			break
		end
		tbl[NumToLetter[TargetColumn]][GridNum] = true
		count = count+1 if count>=limit then break end
	end
	count = 0
	for TargetColumn = NumToLetter[GridLet]-1,1,-1 do
		local target = self:GetSquare( NumToLetter[TargetColumn], GridNum, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then
				tbl[NumToLetter[TargetColumn]][GridNum] = true
			end
			break
		end
		tbl[NumToLetter[TargetColumn]][GridNum] = true
		count = count+1 if count>=limit then break end
	end
end
function ENT:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, limit, CheckTable )
	limit = limit or 8
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum+1,8 do
		TargetColumn = TargetColumn+1 if TargetColumn>8 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum+1,8 do
		TargetColumn = TargetColumn-1 if TargetColumn<1 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum-1,1,-1 do
		TargetColumn = TargetColumn+1 if TargetColumn>8 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
	local TargetColumn, count = NumToLetter[GridLet], 0
	for TargetRow = GridNum-1,1,-1 do
		TargetColumn = TargetColumn-1 if TargetColumn<1 then break end
		local target = self:GetSquare( NumToLetter[TargetColumn], TargetRow, CheckTable )
		if target then
			if ((self:SquareTeam(target)=="White")~=IsWhite) then tbl[NumToLetter[TargetColumn]][TargetRow] = true end
			break
		end
		tbl[NumToLetter[TargetColumn]][TargetRow] = true
		count = count+1 if count>=limit then break end
	end
end
function ENT:GetMove( GridLet, GridNum, IgnoreCheck, CheckTable )
	if not (GridLet and GridNum) then return {} end
	if not NumToLetter[GridLet] then return {} end
	if NumToLetter[GridLet]<1 or NumToLetter[GridLet]>8 then return {} end
	if GridNum<1 or GridNum>8 then return {} end
	
	local square = self:GetSquare( GridLet, GridNum, CheckTable )
	if not square then return {} end
	
	local class = square.Class
	if not class then return {} end

	local IsWhite = self:SquareTeam(square)=="White"
	local Moved = self:SquareMoved(square)

	local tbl = { ["a"] = {}, ["b"] = {}, ["c"] = {}, ["d"] = {}, ["e"] = {}, ["f"] = {}, ["g"] = {}, ["h"] = {} }
	if class=="Pawn" then
		local TargetRow = IsWhite and GridNum+1 or GridNum-1
		
		local CapOne = self:GetSquare( NumToLetter[NumToLetter[GridLet]-1], TargetRow, CheckTable )
		if CapOne then --There's a unit here
			local TargetWhite = self:SquareTeam(CapOne)=="White"
			if TargetWhite~=IsWhite then
				tbl[NumToLetter[NumToLetter[GridLet]-1]][TargetRow] = true
			end
		elseif (IsWhite and TargetRow==6) or ((not IsWhite) and TargetRow==3) then --Clear, EnPasse check
			local PassantCheck = IsWhite and self:GetBlackPassant() or self:GetWhitePassant()
			if (NumToLetter[GridLet]>1) and bit.band(PassantCheck, PassantFlags[ NumToLetter[GridLet]-1 ])==PassantFlags[NumToLetter[GridLet]-1]  then
				tbl[NumToLetter[NumToLetter[GridLet]-1]][TargetRow] = "ENPASSANT"
			end
		end
		
		local CapTwo = self:GetSquare( NumToLetter[NumToLetter[GridLet]+1], TargetRow, CheckTable )
		if CapTwo then
			local TargetWhite = self:SquareTeam(CapTwo)=="White"
			if TargetWhite~=IsWhite then
				tbl[NumToLetter[NumToLetter[GridLet]+1]][TargetRow] = true
			end
		elseif (IsWhite and TargetRow==6) or ((not IsWhite) and TargetRow==3) then --Clear, EnPasse check
			local PassantCheck = IsWhite and self:GetBlackPassant() or self:GetWhitePassant()
			if (NumToLetter[GridLet]<8) and bit.band(PassantCheck, PassantFlags[ NumToLetter[GridLet]+1 ])==PassantFlags[NumToLetter[GridLet]+1] then
				tbl[NumToLetter[NumToLetter[GridLet]+1]][TargetRow] = "ENPASSANT"
			end
		end
		
		local FrontOne = self:GetSquare( GridLet, TargetRow, CheckTable )
		if (not FrontOne) then --It's clear, we can move
			tbl[GridLet][TargetRow] = true
			if not Moved then
				TargetRow = IsWhite and TargetRow+1 or TargetRow-1
				if (TargetRow>0 and TargetRow<9) and (not self:GetSquare( GridLet, TargetRow, CheckTable )) then tbl[GridLet][TargetRow] = "PAWNDOUBLE" end
			end
		end
	elseif class=="Rook" then
		self:GetRookMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
	elseif class=="Bishop" then
		self:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
	elseif class=="Queen" then
		self:GetRookMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
		self:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, 8, CheckTable )
	elseif class=="King" then
		self:GetRookMoves( tbl, GridLet, GridNum, IsWhite, 1, CheckTable )
		self:GetBishopMoves( tbl, GridLet, GridNum, IsWhite, 1, CheckTable )

		local InCheck = true
		if not IgnoreCheck then
			InCheck = self:CheckForCheck( self.Pieces, IsWhite )
		end
		
		if (not Moved) and (not InCheck) then --Castling
			local Kingside = self:GetSquare( "h", GridNum, CheckTable )
			local Queenside = self:GetSquare( "a", GridNum, CheckTable )
			if Kingside and not self:SquareMoved(Kingside) then
				if not (self:GetSquare( "f", GridNum, CheckTable ) or self:GetSquare( "g", GridNum, CheckTable )) then
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["f"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local FSafe = not self:CheckForCheck( Positions, IsWhite )
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["g"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local GSafe = not self:CheckForCheck( Positions, IsWhite )
					if FSafe and GSafe then
						tbl["g"][GridNum] = "CASTLEKINGSIDE"
					end
				end
			end
			if Queenside and not self:SquareMoved(Queenside) then
				if not (self:GetSquare( "b", GridNum, CheckTable ) or self:GetSquare( "c", GridNum, CheckTable ) or self:GetSquare( "d", GridNum, CheckTable )) then
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["c"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local CSafe = not self:CheckForCheck( Positions, IsWhite )
					local Positions = table.Copy( self.Pieces ) Positions[GridLet][GridNum] = nil Positions["d"][GridNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
					local DSafe = not self:CheckForCheck( Positions, IsWhite )
					if CSafe and DSafe then
						tbl["c"][GridNum] = "CASTLEQUEENSIDE"
					end
				end
			end
		end
	elseif class=="Knight" then
		local Up = NumToLetter[GridLet] + 2
		if Up and Up >=1 and Up<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Up], GridNum-1, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Up], GridNum+1, CheckTable )
			if (GridNum-1>=1) and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Up]][GridNum-1] = true
			end
			if (GridNum+1<=8) and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Up]][GridNum+1] = true
			end
		end
		
		local Down = NumToLetter[GridLet] - 2
		if Down and Down>=1 and Down<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Down], GridNum-1, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Down], GridNum+1, CheckTable )
			if (GridNum-1>=1) and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Down]][GridNum-1] = true
			end
			if (GridNum+1<=8) and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Down]][GridNum+1] = true
			end
		end
		
		local Let = NumToLetter[GridLet]
		
		local Left = GridNum - 2
		if Left and Left>=1 and Left<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Let-1], Left, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Let+1], Left, CheckTable )
			if Let>1 and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let-1]][Left] = true
			end
			if Let<8 and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let+1]][Left] = true
			end
		end
		
		local Right = GridNum + 2
		if Right and Right>=1 and Right<=8 then
			local Pos1 = self:GetSquare( NumToLetter[Let-1], Right, CheckTable )
			local Pos2 = self:GetSquare( NumToLetter[Let+1], Right, CheckTable )
			if Let>1 and ((not Pos1) or (self:SquareTeam(Pos1)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let-1]][Right] = true
			end
			if Let<8 and ((not Pos2) or (self:SquareTeam(Pos2)==(IsWhite and "Black" or "White"))) then
				tbl[NumToLetter[Let+1]][Right] = true
			end
		end
	end
	
	if not IgnoreCheck then
		for CheckLet,File in pairs(tbl) do
			for CheckNum,v in pairs(File) do
				local Positions = table.Copy( self.Pieces )
				Positions[GridLet][GridNum] = nil
				Positions[CheckLet][CheckNum] = {Team = IsWhite and "White" or "Black", Class = class, Moved = true}
				if self:CheckForCheck( Positions, IsWhite ) then
					tbl[CheckLet][CheckNum] = nil --Puts us in check, remove it
				end
			end
		end
	end
	
	return tbl
end

function ENT:RefreshSquares()
	self.Squares = {}
	self.LastSquaresUpdatePos = self:GetPos()
	
	local pos = self:LocalToWorld( self.TopLeft )
	
	local forward = -self:GetRight() * self.RealH
	local right = self:GetUp() * self.RealW
	
	for i=0,7 do
		self.Squares[i] = {}
		for n=0,7 do
			local offsetX = ((right*i)+(right*0.5))
			local offsetY = ((forward*n)+(forward*0.5))
			
			self.Squares[i][n] = pos + (offsetX + offsetY)
		end
	end
	local HalfW = (self:GetRight() * self.RealW/2)
	self.Squares[CHESS_WCAP1] = {}
	self.Squares[CHESS_WCAP2] = {}
	self.Squares[CHESS_BCAP1] = {}
	self.Squares[CHESS_BCAP2] = {}
	for n=0,7 do
		local offsetXOne = ((right*8.5)+(right*0.5))
		local offsetXTwo = ((right*9.3)+(right*0.5))
		local offsetY = ((HalfW*-(7+n))+(forward*0.5))
		
		self.Squares[CHESS_WCAP1][n] = pos + (offsetXOne + offsetY)
		self.Squares[CHESS_WCAP2][n] = pos + (offsetXTwo + offsetY)
	end
	for n=0,7 do
		local offsetXOne = ((right*-1.4)+(right*0.5))
		local offsetXTwo = ((right*-2.2)+(right*0.5))
		local offsetY = ((HalfW*(n-7))+(forward*0.5))
		
		self.Squares[CHESS_BCAP1][n] = pos + (offsetXOne + offsetY)
		self.Squares[CHESS_BCAP2][n] = pos + (offsetXTwo + offsetY)
	end
end
function ENT:GetSquarePos( GridLetter, GridNumber)
	return self:GetTableKey( self.Squares, GridLetter, GridNumber )
end
function ENT:ResetBoard()
	if SERVER then
		self:SetDrawOffer( PLAYER_NONE )
		
		self:SetWhiteWager( -1 )
		self:SetBlackWager( -1 )
		
		self:SetWhitePassant( 0 )
		self:SetBlackPassant( 0 )
		
		self:SetWhiteTime( 600 )
		self:SetBlackTime( 600 )
		
		self:SetMoveCount( 0 )
		self:SetRepetition( false )
		self.RepetitionTable = {}
		self.WagerValue = nil
		self.PendingWager = nil
		self.PendingTime = nil
		self:SetWagerHost( NULL )
	end
	self:RefreshSquares()

	self.Pieces = {
		["a"] = {
			[1] = {Team="White",Class="Rook",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Rook",Moved=false},
		},
		["b"] = {
			[1] = {Team="White",Class="Knight",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Knight",Moved=false},
		},
		["c"] = {
			[1] = {Team="White",Class="Bishop",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Bishop",Moved=false},
		},
		["d"] = {
			[1] = {Team="White",Class="Queen",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Queen",Moved=false},
		},
		["e"] = {
			[1] = {Team="White",Class="King",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="King",Moved=false},
		},
		["f"] = {
			[1] = {Team="White",Class="Bishop",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Bishop",Moved=false},
		},
		["g"] = {
			[1] = {Team="White",Class="Knight",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Knight",Moved=false},
		},
		["h"] = {
			[1] = {Team="White",Class="Rook",Moved=false}, [2] = {Team="White",Class="Pawn",Moved=false}, [7] = {Team="Black",Class="Pawn",Moved=false}, [8] = {Team="Black",Class="Rook",Moved=false},
		},
		[CHESS_WCAP1] = {}, [CHESS_WCAP2] = {}, [CHESS_BCAP1] = {}, [CHESS_BCAP2] = {},
	}
	self:Update()
end

function ENT:Update( Move1, Move2 )
	if CLIENT then return end
	Move1,Move2 = Move1 or {},Move2 or {}
	net.Start( "Chess Update" )
		net.WriteEntity( self )
		net.WriteTable( self.Pieces )
		net.WriteTable( Move1 )
		net.WriteTable( Move2 )
	net.Broadcast()
end

ENT.LastTick = 0
ENT.LastTickTeam = ""
function ENT:KeepSeatLocked( seat, localPos, localAng, tbl )
	if not (IsValid(seat) and localPos) then return end
	if seat:GetParent()==tbl then return end

	seat:SetParent( nil )
	seat:SetPos( tbl:LocalToWorld( localPos ) )
	seat:SetAngles( tbl:LocalToWorldAngles( localAng ) )
	seat:SetMoveType( MOVETYPE_NONE )
	seat:SetNotSolid( true )
	seat:SetParent( tbl )
end
function ENT:Think()
	if SERVER then
		if self.Removing then return end
		if not (IsValid(self.TableEnt)) then -- Make sure entities exist
			self.Removing = true
			self:Remove()
			return
		end
		
		self.TableEnt:SetHealth( 1000000 ) -- If the table's a breakable model this should prevent destruction.
		self.TableEnt:SetVelocity( Vector(0,0,0) )

		local tbl = self.TableEnt
		local tp, ta = tbl:GetPos(), tbl:GetAngles()
		if tp~=self.LastTablePos or ta~=self.LastTableAng then
			self.LastTablePos = tp
			self.LastTableAng = ta

			self.SpawnPos = tp - self.TableOffset
			if self.SpawnAngBase then
				self.SpawnAng = Angle( self.SpawnAngBase.p, self.SpawnAngBase.y + ta.y, self.SpawnAngBase.r )
			end
		end

		local occupied = self:GetPlaying()
			or IsValid(self:GetWhitePlayer()) or IsValid(self:GetBlackPlayer())
			or (IsValid(self.WhiteSeat) and IsValid(self.WhiteSeat:GetDriver()))
			or (IsValid(self.BlackSeat) and IsValid(self.BlackSeat:GetDriver()))
		tbl.NoPhysgun = occupied
		if occupied then
			tbl:ForcePlayerDrop()
			tbl.ChessHeld = nil
		end

		if tbl:GetMoveType()==MOVETYPE_VPHYSICS and not tbl.ChessHeld then
			tbl:SetMoveType( MOVETYPE_NONE )
			local phys = tbl:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:EnableMotion( false )
				phys:Sleep()
			end
		end

		self:KeepSeatLocked( self.WhiteSeat, self.WhiteSeatLocalPos, self.WhiteSeatLocalAng, tbl )
		self:KeepSeatLocked( self.BlackSeat, self.BlackSeatLocalPos, self.BlackSeatLocalAng, tbl )

		if (not self.NextUnlock) or (CurTime()>self.NextUnlock) then -- Force unlock seats
			if IsValid(self.WhiteSeat) then self.WhiteSeat:Fire( "Unlock", "", 0 ) end
			if IsValid(self.BlackSeat) then self.BlackSeat:Fire( "Unlock", "", 0 ) end
			
			self.NextUnlock = CurTime()+10
			
			if self:GetChessState()~=CHESS_WAGER then
				self:SetWhiteWager( -1 )
				self:SetBlackWager( -1 )
			end
		end
		
		if self:GetChessState()==CHESS_WHITEMOVE or self:GetChessState()==CHESS_WHITEPROMO then
			if self.LastTickTeam=="White" then self:SetWhiteTime( math.max(0,self:GetWhiteTime()-(CurTime()-self.LastTick)) ) end
			self.LastTickTeam = "White"
			
			if self:GetWhiteTime()<=0 then
				local WhitePly = self:GetPlayer( "White" )
				local BlackPly = self:GetPlayer( "Black" )

				local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
				local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"

				self:EndGame( "Black", true )
				Cloud.Message.SendAll( "Time's up! "..BlackName..self:GetElo(BlackPly).." won against "..WhiteName..self:GetElo(WhitePly)..".", Chess.MessageID )
			end
		elseif self:GetChessState()==CHESS_BLACKMOVE or self:GetChessState()==CHESS_BLACKPROMO then
			if self.LastTickTeam=="Black" then self:SetBlackTime( math.max(0,self:GetBlackTime()-(CurTime()-self.LastTick)) ) end
			self.LastTickTeam = "Black"
			
			if self:GetBlackTime()<=0 then
				local WhitePly = self:GetPlayer( "White" )
				local BlackPly = self:GetPlayer( "Black" )

				local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
				local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"

				self:EndGame( "White", true )
				Cloud.Message.SendAll( "Time's up! "..WhiteName..self:GetElo(WhitePly).." won against "..BlackName..self:GetElo(BlackPly)..".", Chess.MessageID )
			end
		else
			self.LastTickTeam = ""
		end
		self.LastTick = CurTime()
	else --if CLIENT then
		local tbl = self:GetTableEnt()
		if IsValid(tbl) then
			if tbl.ChessIsErrorModel or tbl:GetModel()=="models/error.mdl" then --Much cheaper than a file.Find
				tbl.ChessIsErrorModel = true
				self:SetParent( nil )
				tbl:SetNoDraw( true )
				
				tbl.ClientChessTable = IsValid(tbl.ClientChessTable) and tbl.ClientChessTable or ClientsideModel( self.Models["hl2table"] )
				local ent = tbl.ClientChessTable
				
				if not tbl.PerformedChessTableSetup then
					ent:SetPos( tbl:GetPos()+Vector(0,0,13) )
					
					tbl:SetMoveType( MOVETYPE_NONE )
					tbl:PhysicsInit( SOLID_NONE )
					tbl:SetCollisionGroup( COLLISION_GROUP_WORLD )
					
					ent:SetMoveType( MOVETYPE_NONE )
					ent:PhysicsInit( SOLID_VPHYSICS )
					ent:SetCollisionGroup( COLLISION_GROUP_WEAPON )
					
					self:SetMoveType( MOVETYPE_NONE )
					self:PhysicsInit( SOLID_NONE )
					self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
					
					tbl.PerformedChessTableSetup = true
				end
				
				tbl:SetModel( self.Models["hl2table"] )
				tbl:SetPos( ent:GetPos() )
				tbl:SetNoDraw( true )
				self:SetPos( ent:GetPos()+Vector(0,0,17) )
			elseif IsValid( tbl.ClientChessTable ) then
				tbl.ClientChessTable:Remove()
				tbl.PerformedChessTableSetup = nil
			end
		end
	end
end

function ENT:GetPlayer( team )
	if (team=="White" or team==true) then
		return (self:GetWhitePlayer())
	else
		return (self:GetBlackPlayer())
	end
end
function ENT:EndGame( winner )
	self:SetChessState( CHESS_INACTIVE )
	self:SetPlaying( false )

	local White = self:GetPlayer( "White" )
	local Black = self:GetPlayer( "Black" )
	timer.Simple( 0.5, function()
		if IsValid(White) and White:GetNWEntity( "ActiveChessBoard" )==self then
			White:SetNWBool( "IsInChess", false )
			White:SetNWEntity( "ActiveChessBoard", NULL )

			if IsValid(self) and White:GetVehicle()==self.WhiteSeat then White:ExitVehicle() end
		end
		if IsValid(Black) and Black:GetNWEntity( "ActiveChessBoard" )==self then
			Black:SetNWBool( "IsInChess", false )
			Black:SetNWEntity( "ActiveChessBoard", NULL )

			if IsValid(self) and Black:GetVehicle()==self.BlackSeat then Black:ExitVehicle() end
		end
	end)

	self:SetWhitePlayer( NULL )
	self:SetBlackPlayer( NULL )
	self:SetWagerHost( NULL )
	self.PendingWager = nil

	local wager = self.WagerValue
	self.WagerValue = nil
	if wager then
		if winner=="White" then
			if IsValid(White) then White:addMoney( wager*2 ) end
		elseif winner=="Black" then
			if IsValid(Black) then Black:addMoney( wager*2 ) end
		else
			if IsValid(White) then White:addMoney( wager ) end
			if IsValid(Black) then Black:addMoney( wager ) end
		end
	end

	if winner=="White" then
		if IsValid(White) and IsValid(Black) then pcall( White.ChessWin, White, Black ) end
	elseif winner=="Black" then
		if IsValid(White) and IsValid(Black) then pcall( Black.ChessWin, Black, White ) end
	elseif winner~="Error" then
		if IsValid(White) and IsValid(Black) then pcall( White.ChessDraw, White, Black ) end
	end
end
function ENT:DoCapture( square, EndLet, EndNum )
	if not square then return end
	
	table.Empty( self.RepetitionTable ) --When it's gone, it's gone for good
	self:SetRepetition( false )
	
	self:SetMoveCount( 0 )
	
	local class = square.Class
	
	local made = false
	local CapLet,CapNum
	if square.Team=="White" then --Black captured
		for i=CHESS_BCAP1,CHESS_BCAP2 do
			for n=1,8 do
				if not self:GetSquare( i, n ) then
					self.Pieces[i][n] = {Team="White", Class=class, Moved=false}

					made = true
					CapLet,CapNum = i,n
					break
				end
			end
			if made then break end
		end
	else
		for i=CHESS_WCAP1,CHESS_WCAP2 do
			for n=1,8 do
				if not self:GetSquare( i, n ) then
					self.Pieces[i][n] = {Team="Black", Class=class, Moved=false}

					made = true
					CapLet,CapNum = i,n
					break
				end
			end
			if made then break end
		end
	end

	return {From={EndLet,EndNum}, To={CapLet,CapNum}}
end

function ENT:CheckForCheck( tbl, CheckWhite )
	if not tbl then return true end --Assume invalid move
	
	local king, KingLet, KingNum
	for GridLet,File in pairs(tbl) do
		for GridNum,square in pairs(File) do
			if square and self:SquareClass(square)=="King" and ((CheckWhite and self:SquareTeam(square)=="White") or ((not CheckWhite) and self:SquareTeam(square)=="Black")) then
				king = square
				KingLet = GridLet
				KingNum = GridNum
				break
			end
		end
		if king then break end
	end
	if not king then return true end --Assume invalid
	
	for GridLet,File in pairs(tbl) do
		for GridNum,square in pairs(File) do
			if square and ((CheckWhite and self:SquareTeam(square)=="Black") or ((not CheckWhite) and self:SquareTeam(square)=="White")) then
				local Moves = self:GetMove( GridLet, GridNum, true, tbl )
				if Moves[KingLet] and Moves[KingLet][KingNum] then return true end --Something can take the king
			end
		end
	end
	
	return false --King is safe
end
function ENT:IsCheckmate( CheckWhite )
	for GridLet,File in pairs(self.Pieces) do
		for GridNum,square in pairs(File) do
			if square and ((CheckWhite and self:SquareTeam(square)=="White") or ((not CheckWhite) and self:SquareTeam(square)=="Black")) then
				local Moves = self:GetMove( GridLet, GridNum, false )
				for MoveLet,File in pairs(Moves) do
					if table.Count(File)>0 then return false end --There's a valid move, it's fine
				end
			end
		end
	end
	
	return true
end
function ENT:NoMaterialCheck()
	local BlackMat = {}
	local WhiteMat = {}
	
	for GridLet,File in pairs(self.Pieces) do
		if GridLet==CHESS_WCAP1 or GridLet==CHESS_WCAP2 or GridLet==CHESS_BCAP1 or GridLet==CHESS_BCAP2 then continue end
		for GridNum,square in pairs(File) do
			if square then
				local IsWhite = self:SquareTeam(square)=="White"
				local Class = self:SquareClass(square)
				if Class=="Queen" or Class=="Rook" or Class=="Pawn" then return false end --Always sufficient material
				if Class=="King" then continue end --Don't count king
				
				if IsWhite then
					table.insert( WhiteMat, {Square=square, Class=Class, GridLet=GridLet, GridNum=GridNum} )
				else
					table.insert( BlackMat, {square=square, Class=Class, GridLet=GridLet, GridNum=GridNum} )
				end
			end
		end
	end
	
	if #BlackMat==0 and #WhiteMat==0 then return true end --Kings only, draw
	if #BlackMat==1 and #WhiteMat==0 and (BlackMat[1].Class=="Bishop" or BlackMat[1].Class=="Knight") then return true end --King versus King+Bishop/Knight
	if #BlackMat==0 and #WhiteMat==1 and (WhiteMat[1].Class=="Bishop" or WhiteMat[1].Class=="Knight") then return true end --King versus King+Bishop/Knight
	
	local BishopCol
	for i=1,#BlackMat do
		if BlackMat[i].Class~="Bishop" then return false end --Has non-bishops, it's fine
		if not BishopCol then BishopCol = self:SquareColor(BlackMat[i].GridLet,BlackMat[i].GridNum) end
		if BishopCol~=self:SquareColor(BlackMat[i].GridLet,BlackMat[i].GridNum) then return false end --Bishops are on different colours, it's fine
	end
	for i=1,#WhiteMat do
		if WhiteMat[i].Class~="Bishop" then return false end
		if not BishopCol then BishopCol = self:SquareColor(WhiteMat[i].GridLet,WhiteMat[i].GridNum) end
		if BishopCol~=self:SquareColor(WhiteMat[i].GridLet,WhiteMat[i].GridNum) then return false end --Even if it's the enemy on a different colour, checkmate is possible
	end
	
	return true
end

local function TablesEqual( CheckTable, MatchTable, depth )
	if not (CheckTable and MatchTable) then return false end
	depth = depth or 1
	if depth>=15 then error("Unable to match tables: Tables too deep!") end

	if table.Count( CheckTable ) ~= table.Count( MatchTable ) then return false end
	for k,v in pairs( CheckTable ) do
		if type(v)=="table" then
			if type(MatchTable[k])~="table" then return false end
			if not TablesEqual( v, MatchTable[k], depth+1 ) then return false end
		elseif MatchTable[k]~=v then
			return false
		end
	end
	return true
end
function ENT:DoRepetition()
	local Pieces = self.Pieces
	for _,Saved in pairs( self.RepetitionTable ) do
		if TablesEqual( Saved.Pieces, Pieces ) then
			Saved.Count = Saved.Count+1
			if Saved.Count>=3 then self:SetRepetition( true ) end
			return
		end
	end
	self:SetRepetition( false )
	--No match
	table.insert( self.RepetitionTable, {
		Pieces = table.Copy( Pieces ), Count = 1
	})
end

function ENT:DoMove( StartLet, StartNum, EndLet, EndNum )
	if CLIENT then return end
	if not (StartLet and EndLet and StartNum and EndNum) then return end
	if (StartLet==EndLet) and (StartNum==EndNum) then return end
	
	local Start = self:GetSquare( StartLet, StartNum )
	if not Start then return end
	
	local Moves = self:GetMove( StartLet, StartNum )
	if not (Moves[EndLet] and Moves[EndLet][EndNum]) then return end
	local Move = Moves[EndLet][EndNum]
	
	self:SetWhitePassant( 0 ) --Reset after the move verified
	self:SetBlackPassant( 0 )
	self:SetRepetition( false )
	
	self:SetMoveCount( ((Start.Class=="Pawn") and 0) or self:GetMoveCount()+1 )
	local IgnoreRepetition
	
	local CapMove
	if Move=="PAWNDOUBLE" then
		if Start.Team=="White" then
			self:SetWhitePassant( PassantFlags[NumToLetter[StartLet]] )
		else
			self:SetBlackPassant( PassantFlags[NumToLetter[StartLet]] )
		end
	elseif Move=="ENPASSANT" then
		local Take = self:GetSquare( EndLet, StartNum )
		if Take and Take.Class then
			CapMove = self:DoCapture( Take, EndLet, StartNum )
		end
		self.Pieces[EndLet][StartNum] = nil
		IgnoreRepetition = true --Passant state is counted, and is never the same
	elseif Move=="CASTLEKINGSIDE" then
		CapMove = self:DoMove( "h", StartNum, "f", StartNum )
	elseif Move=="CASTLEQUEENSIDE" then
		CapMove = self:DoMove( "a", StartNum, "d", StartNum )
	end
	
	local End = self:GetSquare( EndLet, EndNum )
	if not End then
		self.Pieces[EndLet] = self.Pieces[EndLet] or {}
		self.Pieces[EndLet][EndNum] = self.Pieces[EndLet][EndNum] or {}
		End = self.Pieces[EndLet][EndNum]
	end
	if End.Class then
		CapMove = self:DoCapture( End, EndLet, EndNum )
	end
	
	End.Team=Start.Team
	End.Class=Start.Class
	End.Moved=true
	
	self.Pieces[StartLet][StartNum] = nil
	
	local ply = self:GetPlayer( End.Team )
	if (EndNum==1 or EndNum==8) and End.Class=="Pawn" and IsValid(ply) then --End of the board
		net.Start( "Chess PromotionSelection" )
			net.WriteInt( NumToLetter[EndLet], 5 )
		net.Send( ply )
		self:SetChessState( End.Team=="White" and CHESS_WHITEPROMO or CHESS_BLACKPROMO )
	else
		self:SetChessState( End.Team=="White" and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
	end
	
	local move = {From={StartLet,StartNum},To={EndLet,EndNum}}
	self:Update( move, CapMove )
	
	local IsCheck = self:CheckForCheck( self.Pieces, End.Team~="White" )
	local Checkmate = self:IsCheckmate( End.Team~="White" )
	if IsCheck and Checkmate then
		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )

		local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
		local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
		self:EndGame( End.Team, true )
		if End.Team=="White" then
			Cloud.Message.SendAll( WhiteName..self:GetElo(WhitePly).." has checkmated "..BlackName..self:GetElo(BlackPly).."!", Chess.MessageID )
		else
			Cloud.Message.SendAll( BlackName..self:GetElo(BlackPly).." has checkmated "..WhiteName..self:GetElo(WhitePly).."!", Chess.MessageID )
		end

		return
	elseif Checkmate then
		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )

		local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
		local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
		self:EndGame( nil, true )
		Cloud.Message.SendAll( "Stalemate! "..WhiteName..self:GetElo(WhitePly).." drew with "..BlackName..self:GetElo(BlackPly).."!", Chess.MessageID )

		return
	end

	local NoMaterial = self:NoMaterialCheck()
	if NoMaterial then
		local WhitePly = self:GetPlayer( "White" )
		local BlackPly = self:GetPlayer( "Black" )

		local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
		local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
		self:EndGame( nil, true )
		Cloud.Message.SendAll( "Insufficient material! "..WhiteName.." drew with "..BlackName.."!", Chess.MessageID )

		return
	end
	
	if IgnoreRepetition then
		self:SetRepetition( false )
	else
		self:DoRepetition()
	end
	return move
end
function ENT:GetElo( ply )
	return IsValid(ply) and " ("..ply:GetChessElo()..")" or ""
end
function ENT:GameName()
	return self.Game or "a board game"
end

if CLIENT then
	-- Stop spectating --
	local function EndSpec(board)
		if IsValid(LocalPlayer()) then
			if LocalPlayer().Chess_Spectating==board then
				LocalPlayer().Chess_Spectating = nil
			end
		end

		if Chess and IsValid(Chess._SpectateCursor) then
			Chess._SpectateCursor:Remove()
		end

		if not IsValid(board) then return end
		
		if board.SpectatingTable then Cloud.Message.Show( Chess.MessageID, "You are no longer spectating this game." ) end
		board.SpectatingTable = false
	end
	function ENT:EndSpectating()
		EndSpec(self)
	end
	
	local ChessPanel, WagerPanel, WagerOfferPanel, SidePickPanel, SidePickQueued
	local SidePickQueuedAt = 0
	local SideChosen = false
	local OpenSidePick

	local function HostWagerSet( board )
		if LocalPlayer()==board:GetWhitePlayer() then
			return board:GetWhiteWager()>=0
		end
		return board:GetBlackWager()>=0
	end

	-- Do Move --
	function ENT:RequestMove( StartLet, StartNum, EndLet, EndNum)
		if not (StartLet and StartNum and EndLet and EndNum) then return end
		
		net.Start( "Chess ClientRequestMove" )
			net.WriteInt( StartLet+1, 5 )
			net.WriteInt( 8-StartNum, 5 )
			net.WriteInt( EndLet+1, 5 )
			net.WriteInt( 8-EndNum, 5 )
		net.SendToServer()
	end
	
	-- In-Game VGUI --
	local PanelCol = {
		Main = Color(38,38,38,255), ToMove = DankUI and DankUI.Panel or Color(46,46,46), Text = DankUI and DankUI.TextColor or Color(230,230,230,245),
		White = Color(255,255,255), Black = Color(150,150,150),
	}
	local function PaintThemedBox( x, y, w, h, col )
		draw.RoundedBox( 0, x, y, w, h, col )
		surface.SetDrawColor( DankUI.Outline )
		surface.DrawOutlinedRect( x, y, w, h )
	end
	function ENT:CreateChessPanel()
		EndSpec(self)

		local frame = vgui.Create( "DFrame" )
		frame:SetSkin( "material_dark" )
		frame:SetSize(400,195)
		frame:SetPos( (ScrW()/2)-200, ScrH()-210 )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDeleteOnClose( true )
		frame.Paint = function( s,w,h )
			if not (IsValid(self) and LocalPlayer():Alive() and LocalPlayer():GetNWBool( "IsInChess", false )) then
				s:Remove()
				gui.EnableScreenClicker( false )

				return
			end

			PaintThemedBox( 0, 0, w, h, PanelCol.Main )
		end
		frame:DockMargin( 0,0,0,0 )
		frame:DockPadding( 5,6,5,5 )

		-- Panels --
		local TimePnl = vgui.Create( "DPanel", frame )
		TimePnl:Dock( RIGHT )
		TimePnl:SetWide( 90 )
		TimePnl:DockMargin( 2,2,2,2 )
		TimePnl.Paint = function(s,w,h)
			if not IsValid(self) then return end

			PaintThemedBox( 0, 0, w, (h/2)-1, PanelCol.ToMove )
			PaintThemedBox( 0, (h/2)+1, w, (h/2)-1, PanelCol.ToMove )

			draw.SimpleText( "White", "dank_ui.small", 5, 2, PanelCol.Text )
			draw.SimpleText( "Black", "dank_ui.small", 5, (h/2)+3, PanelCol.Text )

			draw.SimpleText( string.FormattedTime( math.Round(self:GetWhiteTime() or 300,1), "%02i:%02i" ), "dank_ui.medium", w/2, h/4+8, PanelCol.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.FormattedTime( math.Round(self:GetBlackTime() or 300,1), "%02i:%02i" ), "dank_ui.medium", w/2, (h/4)+(h/2)+8, PanelCol.Black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		local ButtonPanel = vgui.Create( "DPanel", frame )
		ButtonPanel:SetSize( 100, 20 )
		ButtonPanel:Dock( LEFT )
		ButtonPanel:DockMargin( 4,4,4,4 )
		ButtonPanel.Paint = function() end
		
		local MidPanel = vgui.Create("DPanel", frame)
		MidPanel:SetSize(200,125)
		MidPanel:Dock( FILL )
		MidPanel:DockMargin( 4,4,4,4 )
		MidPanel.Paint = function() end
		
		-- Playing As --
		local PlayingAs = vgui.Create( "DPanel", MidPanel )
		PlayingAs:SetTall( 55 )
		PlayingAs:Dock( BOTTOM )
		PlayingAs:DockMargin( 0,0,0,0 )
		PlayingAs.Paint = function( s,w,h )
			PaintThemedBox( 0, 0, w, h, PanelCol.ToMove )
			draw.SimpleText( "Playing as", "dank_ui.small", 5, 0, PanelCol.Text )
			
			if not IsValid(self) then return end
			
			local p = LocalPlayer()
			if p==self:GetWhitePlayer() then
				draw.SimpleText( "White", "dank_ui.medium", w/2, h/2+5, PanelCol.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			elseif p==self:GetBlackPlayer() then
				draw.SimpleText( "Black", "dank_ui.medium", w/2, h/2+5, PanelCol.Black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			else
				draw.SimpleText( "Spectator", "dank_ui.medium", w/2, h/2+5, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
		end
		
		-- Current Move --
		local ToMove = vgui.Create( "DPanel", MidPanel )
		ToMove:SetSize(200,125)
		ToMove:Dock( FILL )
		ToMove:DockMargin( 0,0,0,5 )
		ToMove.Paint = function( s,w,h )
			PaintThemedBox( 0, 0, w, h, PanelCol.ToMove )
			draw.SimpleText( "To move", "dank_ui.small", 5, 0, PanelCol.Text )
			local state = IsValid(self) and self:GetChessState()
			if not (IsValid( self ) and state) then
				draw.SimpleText( "[N/A]", "dank_ui.small", w/2, h/2, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			else
				local str = (state==CHESS_WAGER and "Wagers") or (state==CHESS_INACTIVE and "Waiting") or ((state==CHESS_WHITEMOVE or state==CHESS_WHITEPROMO) and "White") or ((state==CHESS_BLACKMOVE or state==CHESS_BLACKPROMO) and "Black") or "N/A"
				local col = (str=="White" and PanelCol.White) or (str=="Black" and PanelCol.Black) or PanelCol.Text
				draw.SimpleText( str, "dank_ui.30", w/2, h/2-5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

				local selText = "Selected: none"
				local sel = self.Selected
				if sel and sel[1] and sel[1]>=0 then
					local square = self:GetTableGrid( self.Pieces, sel[1], sel[2] )
					if square and square.Class then
						selText = "Selected: " .. (square.Team or "") .. " " .. square.Class
					end
				end
				draw.SimpleText( selText, "dank_ui.small", 5, h-20, PanelCol.Text )
			end
		end
		
		-- Buttons Sidebar --
		---------------------
		
		frame.OfferDraw = vgui.Create( "DButton", ButtonPanel)
		frame.OfferDraw:SetSize(94,25)
		frame.OfferDraw:Dock( TOP )
		frame.OfferDraw:SetText( "Offer Draw" )
		frame.OfferDraw.DoClick = function( s )
			if (IsValid(self)) and not (self:GetPlaying()) then
				Cloud.Message.Show( Chess.MessageID, "You can't offer a draw before the game starts!" )
				return
			end
			net.Start( "Chess DrawOffer" ) net.SendToServer()
		end
		frame.OfferDraw.Think = function(s)
			if IsValid(self) and self:GetDrawOffer()~=PLAYER_NONE then
				if s.TextChanged then return end
				s.TextChanged = true
				
				if LocalPlayer()==self:GetWhitePlayer() then
					if self:GetDrawOffer()==PLAYER_WHITE then
						s:SetText( "Draw Offered" )
					elseif self:GetDrawOffer()==PLAYER_BLACK then
						s:SetText( "Accept Draw Offer" )
					end
				elseif LocalPlayer()==self:GetBlackPlayer() then
					if self:GetDrawOffer()==PLAYER_WHITE then
						s:SetText( "Accept Draw Offer" )
					elseif self:GetDrawOffer()==PLAYER_BLACK then
						s:SetText( "Draw Offered" )
					end
				end
			elseif s.TextChanged then
				s.TextChanged = false
				s:SetText( "Offer Draw" )
			end
		end
		
		local Resign = vgui.Create( "DButton", ButtonPanel)
		Resign:SetSize(94,25)
		Resign:Dock( TOP )
		Resign:SetText( "Resign" )
		Resign.DoClick = function( s )
			net.Start( "Chess ClientResign" ) net.SendToServer()
		end
		
		
		local MoveLimit = vgui.Create( "DButton", ButtonPanel)
		MoveLimit:SetSize(94,25)
		MoveLimit:Dock( TOP )
		MoveLimit:SetText( "Draw (50 moves)" )
		MoveLimit.DoClick = function( s )
			net.Start( "Chess ClientCallDraw" )
				net.WriteUInt( CHESS_DRAW_50, 2 )
			net.SendToServer()
		end
		MoveLimit:SetEnabled( false )
		MoveLimit.Think = function( s )
			MoveLimit:SetEnabled( IsValid(self) and self:GetMoveCount()>=50 )
		end
		
		local Repetition = vgui.Create( "DButton", ButtonPanel)
		Repetition:SetSize(94,25)
		Repetition:Dock( TOP )
		Repetition:SetText( "Draw (Repetition)" )
		Repetition.DoClick = function( s )
			net.Start( "Chess ClientCallDraw" )
				net.WriteUInt( CHESS_DRAW_3, 2 )
			net.SendToServer()
		end
		Repetition:SetEnabled( false )
		Repetition.Think = function( s )
			Repetition:SetEnabled( IsValid(self) and self:GetRepetition() )
		end
		
		local RotateView = vgui.Create( "DButton", ButtonPanel)
		RotateView:SetSize(94,25)
		RotateView:Dock( TOP )
		RotateView:SetText( "Rotate View" )
		RotateView.DoClick = function( s )
			self.FlipView = not self.FlipView
		end

		local Coordinates = vgui.Create( "DButton", ButtonPanel)
		Coordinates:SetSize(94,25)
		Coordinates:Dock( TOP )
		Coordinates:SetText( "Coordinates" )
		Coordinates.DoClick = function( s )
			RunConsoleCommand( "chess_gridletters", cvars.Bool( "chess_gridletters" ) and "0" or "1" )
		end

		local ExitTable = vgui.Create( "DButton", ButtonPanel)
		ExitTable:SetSize(94,25)
		ExitTable:Dock( TOP )
		ExitTable:SetText( "Exit" )
		ExitTable.DoClick = function( s )
			net.Start( "Chess ClientResign" ) net.SendToServer()
		end

		return frame
	end
	local function CreateWagerPanel( board )
		local frame = vgui.Create( "DFrame" )
		frame:SetSkin( "material_dark" )
		frame:SetSize(320,134)
		frame:SetPos( (ScrW()/2)-160, (ScrH()/2)-120 )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDeleteOnClose( true )
		frame.Paint = function( s,w,h )
			PaintThemedBox( 0, 0, w, h, PanelCol.Main )
			draw.SimpleText( s.PickingTime and "Pick a time for this game" or "Set a wager for this game", "dank_ui.small", 6, 4, PanelCol.Text )
			if s.PickingTime then
				draw.SimpleText( "Each player gets the full time on their clock.", "dank_ui.small", 6, 44, PanelCol.Text )
			end
		end
		frame.Think = function( s )
			if not IsValid(board) or board:GetChessState()~=CHESS_WAGER or board:GetPlaying() or LocalPlayer()~=board:GetWagerHost() or HostWagerSet(board) or not LocalPlayer():Alive() or not LocalPlayer():GetNWBool( "IsInChess", false ) then
				s:Remove()
			end
		end
		frame:DockMargin( 0,0,0,0 )
		frame:DockPadding( 5,24,5,5 )

		local function MaxWager()
			return math.Clamp( LocalPlayer():getDarkRPVar( "money" ) or 0, 0, 50000000 )
		end

		local EntryPanel = vgui.Create( "DPanel", frame )
		EntryPanel:SetTall( 26 )
		EntryPanel:Dock( TOP )
		EntryPanel:DockPadding( 3,3,3,3 )
		EntryPanel.Paint = function( s,w,h )
			PaintThemedBox( 0, 0, w, h, PanelCol.ToMove )
		end

		local WagerEntry = vgui.Create( "DTextEntry", EntryPanel )
		WagerEntry:Dock( FILL )
		WagerEntry:SetNumeric( true )
		WagerEntry:SetUpdateOnType( true )
		WagerEntry:SetPlaceholderText( "Type your wager..." )

		local function CurrentWager()
			return math.Clamp( math.floor( tonumber( WagerEntry:GetValue() ) or 0 ), 0, MaxWager() )
		end

		local ReadoutPanel = vgui.Create( "DPanel", frame )
		ReadoutPanel:SetTall( 40 )
		ReadoutPanel:Dock( TOP )
		ReadoutPanel.Paint = function( s,w,h )
			local typed = math.floor( tonumber( WagerEntry:GetValue() ) or 0 )
			local str = "Wager: " .. DarkRP.formatMoney( CurrentWager() ) .. (typed>MaxWager() and " (max)" or "")
			draw.SimpleText( str, "dank_ui.small", 2, 10, PanelCol.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( "You have " .. DarkRP.formatMoney( LocalPlayer():getDarkRPVar( "money" ) or 0 ), "dank_ui.small", 2, 30, PanelCol.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end

		local ButtonPanel = vgui.Create( "DPanel", frame )
		ButtonPanel:SetTall( 30 )
		ButtonPanel:Dock( BOTTOM )
		ButtonPanel.Paint = function() end

		local ExitButton = vgui.Create( "DButton", ButtonPanel )
		ExitButton:SetWide( 60 )
		ExitButton:SetText( "Exit" )
		ExitButton:Dock( RIGHT )
		ExitButton.DoClick = function( s )
			net.Start( "Chess ClientResign" ) net.SendToServer()
		end

		local function ShowTimePick( wager )
			EntryPanel:Remove()
			ReadoutPanel:Remove()
			ButtonPanel:Remove()
			frame.PickingTime = true

			local TimeRow = vgui.Create( "DPanel", frame )
			TimeRow:SetTall( 30 )
			TimeRow:Dock( BOTTOM )
			TimeRow.Paint = function() end

			for index = #board.TimeOptions, 1, -1 do
				local minutes = math.Round( board.TimeOptions[index]/60 )
				local TimeButton = vgui.Create( "DButton", TimeRow )
				TimeButton:SetWide( 98 )
				TimeButton:SetText( minutes .. " min" )
				TimeButton:Dock( RIGHT )
				TimeButton:DockMargin( 5,0,0,0 )
				TimeButton.DoClick = function( s )
					net.Start( "Chess ClientWager" )
						net.WriteUInt( wager, 32 )
						net.WriteUInt( index, 2 )
					net.SendToServer()
					frame:Remove()
				end
			end
		end

		local NoWagerButton = vgui.Create( "DButton", ButtonPanel )
		NoWagerButton:SetWide( 90 )
		NoWagerButton:SetText( "No Wager" )
		NoWagerButton:Dock( RIGHT )
		NoWagerButton:DockMargin(0,0,5,0)
		NoWagerButton.DoClick = function( s )
			ShowTimePick( 0 )
		end

		local WagerButton = vgui.Create( "DButton", ButtonPanel )
		WagerButton:SetText( "Set Wager" )
		WagerButton:Dock( FILL )
		WagerButton:DockMargin(0,0,5,0)
		WagerButton.DoClick = function( s )
			ShowTimePick( CurrentWager() )
		end
		WagerEntry.OnEnter = function( s )
			WagerButton:DoClick()
		end
		frame:MakePopup()

		return frame
	end

	function OpenSidePick( board )
		if not IsValid(board) then return end
		if SideChosen then return end

		if IsValid(SidePickPanel) then SidePickPanel:Remove() end

		local frame = vgui.Create( "DFrame" )
		SidePickPanel = frame
		frame:SetSkin( "material_dark" )
		frame:SetSize( 280, 96 )
		frame:SetPos( (ScrW()/2)-140, (ScrH()/2)-170 )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDeleteOnClose( true )
		frame.Paint = function( s,w,h )
			PaintThemedBox( 0, 0, w, h, PanelCol.Main )
			draw.SimpleText( "Which side do you want to play?", "dank_ui.small", w/2, 14, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			local cur = "White"
			if IsValid(board) and LocalPlayer()==board:GetBlackPlayer() then cur = "Black" end
			draw.SimpleText( "You are currently on " .. cur .. ".", "dank_ui.small", w/2, 34, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		frame.Think = function( s )
			if not IsValid(board) or board:GetPlaying() or not LocalPlayer():GetNWBool( "IsInChess", false )
				or (IsValid(board:GetWhitePlayer()) and IsValid(board:GetBlackPlayer())) or not LocalPlayer():Alive() then
				s:Remove()
			end
		end
		frame:DockPadding( 8,50,8,8 )
		frame:MakePopup()

		local BlackBtn = vgui.Create( "DButton", frame )
		BlackBtn:SetWide( 128 )
		BlackBtn:SetText( "Play as Black" )
		BlackBtn:Dock( RIGHT )
		BlackBtn.DoClick = function( s )
			SideChosen = true
			net.Start( "Chess.PickSide" )
				net.WriteBool( false )
			net.SendToServer()
			frame:Remove()
		end

		local WhiteBtn = vgui.Create( "DButton", frame )
		WhiteBtn:SetText( "Play as White" )
		WhiteBtn:Dock( FILL )
		WhiteBtn:DockMargin(0,0,6,0)
		WhiteBtn.DoClick = function( s )
			SideChosen = true
			net.Start( "Chess.PickSide" )
				net.WriteBool( true )
			net.SendToServer()
			frame:Remove()
		end
	end

	net.Receive( "Chess.PickSide", function()
		local board = net.ReadEntity()
		if not IsValid(board) then return end
		if SideChosen then return end

		SidePickQueued = board
		SidePickQueuedAt = CurTime()
	end)

	net.Receive( "Chess.WagerOffer", function()
		local board = net.ReadEntity()
		local amount = net.ReadUInt( 32 )
		local timeIndex = net.ReadUInt( 2 )
		if not IsValid(board) then return end
		timeIndex = math.Clamp( timeIndex, 1, #board.TimeOptions )
		local minutes = math.Round( board.TimeOptions[timeIndex]/60 )

		if IsValid(WagerOfferPanel) then WagerOfferPanel:Remove() end

		local frame = vgui.Create( "DFrame" )
		WagerOfferPanel = frame
		frame:SetSkin( "material_dark" )
		frame:SetSize(360,116)
		frame:SetPos( (ScrW()/2)-180, (ScrH()/2)-100 )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDeleteOnClose( true )
		frame.Paint = function( s,w,h )
			PaintThemedBox( 0, 0, w, h, PanelCol.Main )

			local host = IsValid(board) and board:GetWagerHost()
			local hostName = IsValid(host) and host:Nick() or "Your opponent"
			local wagerText = amount>0 and DarkRP.formatMoney( amount ) or "nothing (free game)"
			draw.SimpleText( hostName .. " wagers " .. wagerText, "dank_ui.small", w/2, 14, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( minutes .. " minute game", "dank_ui.small", w/2, 34, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( "Declining will remove you from the game.", "dank_ui.small", w/2, 54, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		frame.Think = function( s )
			if not IsValid(board) or board:GetChessState()~=CHESS_WAGER or board:GetPlaying() or LocalPlayer()==board:GetWagerHost() or not LocalPlayer():GetNWBool( "IsInChess", false ) or not LocalPlayer():Alive() then
				s:Remove()
			end
		end
		frame:DockPadding( 8,70,8,8 )
		frame:MakePopup()

		local Decline = vgui.Create( "DButton", frame )
		Decline:SetWide( 128 )
		Decline:SetText( "Decline" )
		Decline:Dock( RIGHT )
		Decline.DoClick = function( s )
			net.Start( "Chess.WagerRespond" )
				net.WriteBool( false )
				net.WriteUInt( amount, 32 )
				net.WriteUInt( timeIndex, 2 )
			net.SendToServer()
			frame:Remove()
		end

		local Accept = vgui.Create( "DButton", frame )
		Accept:SetText( "Accept" )
		Accept:Dock( FILL )
		Accept:DockMargin(0,0,6,0)
		Accept.DoClick = function( s )
			net.Start( "Chess.WagerRespond" )
				net.WriteBool( true )
				net.WriteUInt( amount, 32 )
				net.WriteUInt( timeIndex, 2 )
			net.SendToServer()
			frame:Remove()
		end
	end)
	
	-- Camera control --
	local IsInChess, ScreenPos, ScreenAng, ActiveBoard
	local function ChessSeatCam( ply, pos, ang, fov, nearz, farz )
		if ply:GetNWBool( "IsInChess", false ) or IsValid(ply.Chess_Spectating) then
			ActiveBoard = nil
			if ply:GetNWBool( "IsInChess", false ) then
				ActiveBoard = ply:GetNWEntity( "ActiveChessBoard", nil )
			else
				ActiveBoard = ply.Chess_Spectating
			end
			if not IsValid(ActiveBoard) then return end
			
			if ply:GetNWBool( "IsInChess", false ) then
				if not IsValid(ChessPanel) then
					ChessPanel = IsValid(ActiveBoard.ChessPanel) and ActiveBoard.ChessPanel or ActiveBoard:CreateChessPanel() --Autorefresh fix
					ActiveBoard.ChessPanel = ChessPanel
				end
				if IsValid(SidePickQueued) and (not IsValid(SidePickPanel)) and CurTime() > SidePickQueuedAt + 0.3 then
					local queued = SidePickQueued
					local host = queued:GetWagerHost()
					local ready
					if queued:GetChessState()==CHESS_WAGER then
						ready = IsValid(host) and (host~=LocalPlayer() or HostWagerSet( queued ))
					else
						ready = not queued:GetPlaying()
					end
					if ready then
						SidePickQueued = nil
						OpenSidePick( queued )
					elseif queued:GetPlaying() then
						SidePickQueued = nil
					end
				end
				if ActiveBoard:GetChessState()==CHESS_WAGER and LocalPlayer()==ActiveBoard:GetWagerHost() and not HostWagerSet(ActiveBoard) then
					if not IsValid(WagerPanel) then
						WagerPanel = IsValid(ActiveBoard.WagerPanel) and ActiveBoard.WagerPanel or CreateWagerPanel( ActiveBoard ) --Autorefresh fix
						ActiveBoard.WagerPanel = WagerPanel
					end
				elseif IsValid( WagerPanel ) then
					WagerPanel:Remove()
				end
			end
			
			local ViewPos = ActiveBoard:GetPos() + Vector(0,0,30)
			if ply.Chess_Spectating then
				ply.Chess_ViewAngle = ply.Chess_ViewAngle or ActiveBoard:GetRight()*-20
				
				local ctime = RealTime()
				local delta = math.min( ctime - (ActiveBoard.LastCameraUpdate or ctime), 0.1 )
				ActiveBoard.LastCameraUpdate = ctime

				ply.Chess_ViewMomentum = ply.Chess_ViewMomentum or 0
				
				
				ply.Chess_ViewAngle:Rotate( Angle(0,ply.Chess_ViewMomentum*delta,0) )
				ply.Chess_ViewMomentum = math.Approach( ply.Chess_ViewMomentum, 0, delta*150 )
				
				local IsMouseDown = input.IsMouseDown( MOUSE_LEFT )
				local MouseClick = IsMouseDown and (not ActiveBoard.WasMouseDown)
				
				local mouseX = gui.MouseX()
				
				if IsMouseDown and not MouseClick and delta>0 then
					ply.Chess_ViewMomentum = math.Clamp( ((ActiveBoard.LastX or mouseX) - mouseX) / delta * 0.25, -300, 300 )
				end
				
				ActiveBoard.LastX = mouseX
				ActiveBoard.WasMouseDown = IsMouseDown
				
				ViewPos = ViewPos + ply.Chess_ViewAngle
			elseif ply==ActiveBoard:GetBlackPlayer() then
				ViewPos = ViewPos + ActiveBoard:GetRight() * (ActiveBoard.FlipView and (-20) or 20)
			else
				ViewPos = ViewPos + ActiveBoard:GetRight() * (ActiveBoard.FlipView and 20 or (-20))
			end
			
			local ViewAng = (ActiveBoard:GetPos()-ViewPos):Angle()
			if input.IsKeyDown( KEY_LALT ) and not ply.Chess_Spectating then
				ViewAng = ang
				gui.EnableScreenClicker(false)
			else
				gui.EnableScreenClicker(true)
			end
			local view = {
				origin = ViewPos,
				angles = ViewAng,
				fov = fov,
				znear = nearz,
				zfar = farz,
				drawviewer = true,
			}
			
			IsInChess = true
			ScreenPos = ViewPos
			ScreenAng = ViewAng
			
			return view
		elseif IsInChess then --Exit
			gui.EnableScreenClicker(false)
			
			IsInChess = false
			ScreenPos = nil
			ScreenAng = nil
			ActiveBoard = nil
		else --Not in seat, and not just exited. Don't disable mouse here
			if IsValid( ChessPanel ) then ChessPanel:Remove() end
			if IsValid( WagerPanel ) then WagerPanel:Remove() end
			if IsValid( WagerOfferPanel ) then WagerOfferPanel:Remove() end
			if IsValid( SidePickPanel ) then SidePickPanel:Remove() end
			SidePickQueued = nil
			SideChosen = false
			IsInChess = false
			ScreenPos = nil
			ScreenAng = nil
			ActiveBoard = nil
		end
	end
	hook.Add( "CalcView", "ChessBoardSeatCam", ChessSeatCam )
	
	function ENT:ResetHighlights()
		self.Highlight = {-1,-1}
		self.Selected = {-1,-1}
		self.Moves = {}
	end
	
	function ENT:GetTraceFilter()
		return player.GetAll()
	end
	
	local ColHover,ColText,ColSel = Color(0,255,0,50),Color(50,50,50,200),Color(150,50,50,150)
	local ColBlack,ColWhite,ColMove = Color(0,0,0,120),Color(255,255,255,10),Color(50,50,150,150)
	function ENT:Draw()
		if self.IsInCheck then
			if not self.PlayedCheckSound then
				sound.Play( self.CheckSound, self:GetPos() )
				self.PlayedCheckSound = true
			end
		else
			self.PlayedCheckSound = nil
		end
		
		local ctime = CurTime()
		
		-- Scale model
		if (self.LastReScaleTime or 0)+10<ctime then self:EnableMatrix("RenderMultiply", ChessScale) self.LastReScaleTime=ctime end
		
		-- Scale pieces
		if not self.PiecesEnts then
			self.PiecesEnts = {}
			for i=1,16 do
				self.PiecesEnts[i] = ClientsideModel( self.Models["WhitePawn"] )
				self.PiecesEnts[i]:SetNoDraw( true )
				self.PiecesEnts[i]:EnableMatrix( "RenderMultiply", ChessScale )
			end
		end
		
		-- Track framerate so we can skip during lag
		if FrameTime()>=0.33 and not self.SpectatingTable then --Less than 30 fps
			if self.FPSFailTimeout and self.FPSFailTimeout<ctime then
				self.FPSFailCount = 0
			end
			
			if (not self.FPSNextCheck) or self.FPSNextCheck<=ctime then
				self.FPSNextCheck = ctime+0.1
				self.FPSFailTimeout = ctime+2
				self.FPSFailCount = (self.FPSFailCount or 0)+1
				if self.FPSFailCount>=30 then
					self.LowFPSCheck = ctime+5
				end
			end
		end
		local InChessGame = LocalPlayer():GetNWBool("IsInChess",false)
		
		if self:GetPos()~=self.LastSquaresUpdatePos then
			self:RefreshSquares()
		end
		
		-- Draw pieces if in game, spectating, or high enough FPS
		if InChessGame or self.SpectatingTable or (not (self.LowFPSCheck and self.LowFPSCheck>ctime)) then
			local i=0
			for let,column in pairs( self.Pieces ) do
				for num,square in pairs( column ) do
					if not (square.Team and square.Class) then continue end
					i = i+1
					local pos = self:GetSquarePos( let, num )
					
					if square.Moving and square.MoveStart then
						local delta = math.Clamp( (RealTime()-square.MoveStart)/self.MoveTime, 0,1 )
						if delta==1 or (not delta) then
							square.Moving = false
							sound.Play( self.MoveSound, pos )
						else
							local Height = (delta*6)>=3 and (6-(delta*6)) or (delta*6)
							pos = Vector(
								square.MoveFrom[1] + (pos[1]-square.MoveFrom[1])*delta,
								square.MoveFrom[2] + (pos[2]-square.MoveFrom[2])*delta,
								pos[3] + Height
							)
						end
					end
					
					local mdl = self.Models[ "White" .. square.Class ]
					if not IsValid( self.PiecesEnts[i] ) then
						self.PiecesEnts[i] = ClientsideModel( self.Models["WhitePawn"] )
						self.PiecesEnts[i]:SetNoDraw( true )
						self.PiecesEnts[i]:EnableMatrix( "RenderMultiply", ChessScale )
					end
					if self.PiecesEnts[i]:GetPos()~=pos then self.PiecesEnts[i]:SetPos( pos ) end
					if self.PiecesEnts[i]:GetModel()~=mdl then
						self.PiecesEnts[i]:SetModel( mdl )
					end
					if square.Team=="Black" then
						render.SetColorModulation( 0.18, 0.18, 0.20 )
					end
					self.PiecesEnts[i]:DrawModel()
					if self.DrawDouble and self.DrawDouble[ square.Class ] then
						self.PiecesEnts[i]:SetModel( self.Models[ "WhitePawn" ] ) --Prevents invisible pieces
						self.PiecesEnts[i]:SetModel( mdl )
						self.PiecesEnts[i]:SetPos( pos + Vector(0,0,(self.PiecesEnts[i]:OBBMaxs()[3]-self.PiecesEnts[i]:OBBMins()[3])*0.1225) )
						self.PiecesEnts[i]:DrawModel()
					end
					render.SetColorModulation( 1, 1, 1 )
				end
			end
		end
		self:DrawModel()
		
		-- Remove highlights
		if not InChessGame then
			self.Highlight = nil
			self.Selected = nil
			self.Moves = nil

			self.FlipView = false

			return
		end
		
		self.Highlight = self.Highlight or {-1,-1}
		self.Selected = self.Selected or {-1,-1}
		self.Moves = self.Moves or {}
		local IsMouseDown = input.IsMouseDown( MOUSE_LEFT )
		local MouseClick = IsMouseDown and (not self.WasMouseDown)
		if ActiveBoard==self then
			self.Highlight[1]=(-1) self.Highlight[2]=(-1)
			local x,y = gui.MouseX(), gui.MouseY()
			
			local Target = ScreenPos + (gui.ScreenToVector( x, y )*10000)
			
			local tr = util.TraceLine( {start=ScreenPos, endpos=Target, filter=self:GetTraceFilter()} )
			
			local pos = self:WorldToLocal( tr.HitPos )
			local x,y = -1,-1
			if pos[2]>self.TopLeft[2] and pos[3]>self.TopLeft[3] then
				for i=0,8 do --Fall off the top
					if pos[2]<(self.TopLeft[2]+(self.RealW*i)) then break end
					y = i
				end
				for i=0,8 do
					if pos[3]<(self.TopLeft[3]+(self.RealH*i)) then break end
					x = i
				end
			end
			self.Highlight = {x,y}
			if self.Highlight[1]==8 then self.Highlight[1] = -1 end
			if self.Highlight[2]==8 then self.Highlight[2] = -1 end
			
			if MouseClick then
				if self.Selected and self:GetTableGrid( self.Moves, x, y ) then
					self:RequestMove( self.Selected[1], self.Selected[2], x, y )
					self:ResetHighlights()
				else
					self:ResetHighlights()
					self.Selected = {x,y}
					self.Moves = self:GetMove( NumToLetter[x+1], 8-y )
				end
			end
		else
			self.Selected[1]=(-1) self.Selected[2]=(-1)
			self.Highlight[1]=(-1) self.Highlight[2]=(-1)
			self.Moves = {}

			return
		end
		
		local pos = self:LocalToWorld( self.TopLeft )
		local ang = self:GetUp():Angle()
		
		cam.Start3D2D( pos, ang, 0.05 )
			for i=0,7 do
				for n=0,7 do
					local xpos = self.SquareW*i
					local ypos = self.SquareH*n
					
					if self.Highlight[1]==i and self.Highlight[2]==n then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, ColHover )
					end
					if self:GetTableGrid( self.Moves, i, n ) then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, ColMove )
					end
					if self.Selected[1]==i and self.Selected[2]==n then
						draw.RoundedBox( 0, xpos, ypos, self.SquareW, self.SquareH, ColSel )
					end

					if cvars.Bool("chess_gridletters") then
						ypos = ypos + self.SquareH - 20
						local str = NumToLetter[i+1]..tostring(8-n)
						draw.SimpleText( str, "dank_ui.small", xpos+6, ypos+1, PanelCol.Black )
						draw.SimpleText( str, "dank_ui.small", xpos+5, ypos,   PanelCol.White )
					end
				end
			end
		cam.End3D2D()
		
		self.WasMouseDown = input.IsMouseDown( MOUSE_LEFT )
	end
	
	-- Start Spectating --
	function ENT:GetSpectateUse(ply,key)
		if ply~=LocalPlayer() then return end
		if key~=IN_USE then return end
		if input.IsMouseDown( MOUSE_LEFT ) then return end
		
		if CurTime()<(self.Spec_LastPoll or 0)+1 then return end
		self.Spec_LastPoll = CurTime()
		
		if ply==self:GetWhitePlayer() or ply==self:GetBlackPlayer() then
			EndSpec(self)
			return
		end
		
		local tr = util.TraceLine( {start=ply:EyePos(), endpos=ply:EyePos()+(ply:GetAimVector()*90), filter=ply} )
		if not (tr.Hit and IsValid(tr.Entity)) then EndSpec(self) return end
		if (tr.Entity~=self:GetTableEnt()) then EndSpec(self) return end
		if not self:GetPlaying() then EndSpec(self) return end
		
		if not self.SpectatingTable then
			Cloud.Message.Show( Chess.MessageID, "You are now spectating this game." )
		end
		self.SpectatingTable = true
		ply.Chess_Spectating = self

		Chess = Chess or {}
		if not IsValid(Chess._SpectateCursor) then
			local cursor = vgui.Create( "DPanel" )
			cursor:SetSize( ScrW(), ScrH() )
			cursor:SetCursor( "hand" )
			cursor.Paint = function() end
			cursor:MoveToBack()
			Chess._SpectateCursor = cursor
		end

		if IsValid( self.SpectateFrame ) then return end

		local frame = vgui.Create( "DFrame" )
		self.SpectateFrame = frame
		frame:SetSkin( "material_dark" )
		frame:SetSize(300,135)
		frame:SetPos( (ScrW()/2)-100, ScrH()-150 )
		frame:SetTitle( "" )
		frame:ShowCloseButton( false )
		frame:SetDeleteOnClose( true )
		frame.Paint = function( s,w,h )
			if (not (IsValid(self) and self.SpectatingTable)) or (not self:GetPlaying()) or (not LocalPlayer():Alive()) then
				EndSpec(self)
				s:Remove()
				gui.EnableScreenClicker( false )

				return
			end

			PaintThemedBox( 0, 0, w, h, PanelCol.Main )
		end
		frame:DockMargin( 0,0,0,0 )
		frame:DockPadding( 5,6,5,5 )

		-- Turn Timer --
		local TimePnl = vgui.Create( "DPanel", frame )
		TimePnl:Dock( RIGHT )
		TimePnl:SetWide( 100 )
		TimePnl:DockMargin( 2,2,2,2 )
		TimePnl.Paint = function(s,w,h)
			if not IsValid(self) then return end

			PaintThemedBox( 0, 0, w, (h/2)-1, PanelCol.ToMove )
			PaintThemedBox( 0, (h/2)+1, w, (h/2)-1, PanelCol.ToMove )

			draw.SimpleText( string.FormattedTime( math.Round(self:GetWhiteTime() or 300,1), "%02i:%02i" ), "dank_ui.medium", w/2, h/4, PanelCol.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.FormattedTime( math.Round(self:GetBlackTime() or 300,1), "%02i:%02i" ), "dank_ui.medium", w/2, (h/4)+(h/2), PanelCol.Black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		-- Layout --
		local ButtonPanel = vgui.Create( "DPanel", frame )
		ButtonPanel:SetSize( 100, 20 )
		ButtonPanel:Dock( BOTTOM )
		ButtonPanel.Paint = function() end
		
		-- Move Info --
		local ToMove = vgui.Create( "DPanel", frame )
		ToMove:SetSize(200,80)
		ToMove:Dock( FILL )
		ToMove.Paint = function( s,w,h )
			PaintThemedBox( 0, 0, w, h, PanelCol.ToMove )
			draw.SimpleText( "To move", "dank_ui.small", 5, 0, PanelCol.Text )
			local state = IsValid(self) and self:GetChessState()
			if not (IsValid( self ) and state) then
				draw.SimpleText( "[N/A]", "dank_ui.small", w/2, h/2, PanelCol.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			else
				local str = (state==CHESS_WAGER and "Wagers") or (state==CHESS_INACTIVE and "Waiting") or ((state==CHESS_WHITEMOVE or state==CHESS_WHITEPROMO) and "White") or ((state==CHESS_BLACKMOVE or state==CHESS_BLACKPROMO) and "Black") or "N/A"
				local col = (str=="White" and PanelCol.White) or (str=="Black" and PanelCol.Black) or PanelCol.Text
				draw.SimpleText( str, "dank_ui.30", w/2, h/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
		end
		
		-- Leave Spectating --
		local StopSpec = vgui.Create( "DButton", ButtonPanel)
		StopSpec:SetSize(94,20)
		StopSpec:Dock( RIGHT )
		StopSpec:SetText( "Stop Spectating" )
		StopSpec.DoClick = function( s )
			EndSpec(self)
		end
	end
	
	net.Receive( "Chess PromotionSelection", function()
		local File = net.ReadInt( 5 )
		local Frame = vgui.Create( "DFrame" )
		Frame:SetSkin( "material_dark" )
		Frame:SetSize( 100, 225 )
		Frame:SetPos( (ScrW()/2) - 50, (ScrH()/2)-112 )
		Frame:SetDraggable( false )
		Frame:ShowCloseButton( false )
		Frame:DockMargin( 5,5,5,5 )
		Frame:DockPadding( 5,5,5,5 )
		Frame:MakePopup()
		Frame:SetTitle( "" )
		Frame.Paint = function( s,w,h )
			draw.RoundedBox( 0, 0, 0, w, h, Color(38,38,38,255) )
			surface.SetDrawColor( DankUI.Outline )
			surface.DrawOutlinedRect( 0, 0, w, h )
		end
		
		local Queen = vgui.Create( "DButton", Frame )
		Queen.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Queen" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Queen:SetText( "Queen" )
		Queen:Dock( TOP )
		Queen:SetSize( 90, 50 )
		Queen:DockMargin( 0,0,0,0 )
		
		local Rook = vgui.Create( "DButton", Frame )
		Rook.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Rook" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Rook:SetText( "Rook" )
		Rook:Dock( TOP )
		Rook:SetSize( 90, 50 )
		Rook:DockMargin( 0,5,0,0 )
		
		local Bishop = vgui.Create( "DButton", Frame )
		Bishop.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Bishop" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Bishop:SetText( "Bishop" )
		Bishop:Dock( TOP )
		Bishop:SetSize( 90, 50 )
		Bishop:DockMargin( 0,5,0,0 )
		
		local Knight = vgui.Create( "DButton", Frame )
		Knight.DoClick = function( s )
			net.Start( "Chess PromotionSelection" )
				net.WriteString( "Knight" )
				net.WriteInt( File, 5 )
			net.SendToServer()
			Frame:Remove()
		end
		Knight:SetText( "Knight" )
		Knight:Dock( TOP )
		Knight:SetSize( 90, 50 )
		Knight:DockMargin( 0,5,0,0 )
	end)
	
	net.Receive( "Chess Update", function()
		local board = net.ReadEntity()
		local pieces = net.ReadTable()
		
		local Move1 = net.ReadTable()
		local Move2 = net.ReadTable()
		
		if IsValid(board) and pieces then
			board.Pieces = pieces
			if Move1.To then
				if Move1.From then
					board.Pieces[Move1.To[1]][Move1.To[2]].Moving = true
					board.Pieces[Move1.To[1]][Move1.To[2]].MoveStart = RealTime()
					board.Pieces[Move1.To[1]][Move1.To[2]].MoveFrom = board:GetSquarePos( Move1.From[1],Move1.From[2] )
				else
					sound.Play( board.MoveSound, board:GetSquarePos( Move1.To[1],Move1.To[2]) or board:GetPos() )
				end
			end
			if Move2.To then
				if Move2.From then
					board.Pieces[Move2.To[1]][Move2.To[2]].Moving = true
					board.Pieces[Move2.To[1]][Move2.To[2]].MoveStart = RealTime()
					board.Pieces[Move2.To[1]][Move2.To[2]].MoveFrom = board:GetSquarePos( Move2.From[1],Move2.From[2] )
				else
					sound.Play( board.MoveSound, board:GetSquarePos( Move2.To[1],Move2.To[2]) or board:GetPos()  )
				end
			end
			
			if Move1.To and board.Pieces and board.Pieces[Move1.To[1]] and board.Pieces[Move1.To[1]][Move1.To[2]] then
				board.IsInCheck = board:CheckForCheck( board.Pieces, Move1.To and board.Pieces[Move1.To[1]][Move1.To[2]].Team~="White" )
			else
				board.IsInCheck = false
			end
		end
	end)
end
if SERVER then
	local GameStart

	local function AcceptWager( board, joiner )
		if not IsValid(board) then return end

		local host = board:GetWagerHost()
		local wager = board.PendingWager
		if not (IsValid(host) and IsValid(joiner) and wager) then return end
		if host==joiner then return end
		if joiner~=board:GetWhitePlayer() and joiner~=board:GetBlackPlayer() then return end
		if board:GetPlaying() then return end

		if not (host:canAfford( wager ) and joiner:canAfford( wager )) then
			Cloud.Message.Send( host, "The wager is no longer affordable, set a new one.", Chess.MessageID )
			Cloud.Message.Send( joiner, "The wager is no longer affordable.", Chess.MessageID )
			board.PendingWager = nil
			board:SetWhiteWager( -1 )
			board:SetBlackWager( -1 )
			return
		end

		if wager>0 then
			host:addMoney( -wager )
			joiner:addMoney( -wager )
			board.WagerValue = wager
		end
		board.PendingWager = nil

		local gameSeconds = board.TimeOptions[ board.PendingTime or 1 ] or 600
		board.PendingTime = nil
		board:SetWhiteTime( gameSeconds )
		board:SetBlackTime( gameSeconds )

		board:SetPlaying( true )
		board:SetChessState( board.StartState )

		Cloud.Message.SendAll( host:Nick()..board:GetElo(host).." has challenged "..joiner:Nick()..board:GetElo(joiner).." to a "..math.Round( gameSeconds/60 ).." minute game of "..board:GameName().."!", Chess.MessageID )
	end

	local function SendWagerOffer( board, joiner )
		if not (IsValid(board) and IsValid(joiner)) then return end
		if not board.PendingWager then return end

		if joiner:IsBot() then
			AcceptWager( board, joiner )
			return
		end

		net.Start( "Chess.WagerOffer" )
			net.WriteEntity( board )
			net.WriteUInt( board.PendingWager, 32 )
			net.WriteUInt( board.PendingTime or 1, 2 )
		net.Send( joiner )
	end

	net.Receive( "Chess ClientRequestMove", function(len, ply)
		if not IsValid(ply) then return end
		if ply.NextChessMove and ply.NextChessMove > CurTime() then return end
		ply.NextChessMove = CurTime() + 0.2
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		
		if (not cvars.Bool( "chess_debug" )) and ((IsWhite and board:GetChessState()~=CHESS_WHITEMOVE) or ((not IsWhite) and board:GetChessState()~=CHESS_BLACKMOVE)) then return end
		
		local StartLet, StartNum =	NumToLetter[math.Clamp(net.ReadInt(5),1,8)], math.Clamp(net.ReadInt(5),1,8)
		local EndLet, EndNum =		NumToLetter[math.Clamp(net.ReadInt(5),1,8)], math.Clamp(net.ReadInt(5),1,8)
		
		local StartSquare = board:GetSquare( StartLet, StartNum )
		if not StartSquare then return end
		
		if (not cvars.Bool( "chess_debug" )) and ((IsWhite and board:SquareTeam(StartSquare)~="White") or ((not IsWhite) and board:SquareTeam(StartSquare)~="Black")) then return end
		
		if IsWhite and board:GetDrawOffer()==PLAYER_WHITE then
			board:SetDrawOffer( PLAYER_NONE )
		elseif (not IsWhite) and board:GetDrawOffer()==PLAYER_BLACK then
			board:SetDrawOffer( PLAYER_NONE )
		end
		
		board:DoMove( StartLet, StartNum, EndLet, EndNum )
	end)
	
	net.Receive( "Chess DrawOffer", function( len,ply )
		if not IsValid(ply) then return end
		if ply.NextChessCommand and ply.NextChessCommand > CurTime() then return end
		ply.NextChessCommand = CurTime() + 0.5
		if not (ply:GetNWBool( "IsInChess", false )) then return end

		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		if not board:GetPlaying() then return end

		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end

		if board:GetDrawOffer()==(IsWhite and PLAYER_BLACK or PLAYER_WHITE) then
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )

			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
			board:EndGame( nil, true )
			Cloud.Message.SendAll( WhiteName..board:GetElo(WhitePly).." and "..BlackName..board:GetElo(BlackPly).." have agreed to draw.", Chess.MessageID )
		else
			board:SetDrawOffer( IsWhite and PLAYER_WHITE or PLAYER_BLACK )
		end
	end)
	net.Receive( "Chess ClientCallDraw", function( len,ply )
		if not IsValid(ply) then return end
		if ply.NextChessCommand and ply.NextChessCommand > CurTime() then return end
		ply.NextChessCommand = CurTime() + 0.5
		if not (ply:GetNWBool( "IsInChess", false )) then return end

		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		if not board:GetPlaying() then return end

		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end

		local DrawType = net.ReadUInt( 2 )
		if DrawType==CHESS_DRAW_50 then
			if not cvars.Bool("chess_limitmoves") then Cloud.Message.Send( ply, "This option is disabled on this server.", Chess.MessageID ) return end
			if board:GetMoveCount()<50 then Cloud.Message.Send( ply, "This option is available when 50 moves pass without a pawn move or capture.", Chess.MessageID ) return end
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )

			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
			board:EndGame( nil, true )
			if IsWhite then
				Cloud.Message.SendAll( "50 moves! "..WhiteName..board:GetElo(WhitePly).." has called a draw against "..BlackName..board:GetElo(BlackPly).."!", Chess.MessageID )
			else
				Cloud.Message.SendAll( "50 moves! "..BlackName..board:GetElo(BlackPly).." has called a draw against "..WhiteName..board:GetElo(WhitePly).."!", Chess.MessageID )
			end
		elseif DrawType==CHESS_DRAW_3 then
			if not board:GetRepetition() then Cloud.Message.Send( ply, "This option is available when the board is in the same position three times.", Chess.MessageID ) return end
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )

			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
			board:EndGame( nil, true )
			if IsWhite then
				Cloud.Message.SendAll( "Threefold repetition! "..WhiteName..board:GetElo(WhitePly).." has called a draw against "..BlackName..board:GetElo(BlackPly).."!", Chess.MessageID )
			else
				Cloud.Message.SendAll( "Threefold repetition! "..BlackName..board:GetElo(BlackPly).." has called a draw against "..WhiteName..board:GetElo(WhitePly).."!", Chess.MessageID )
			end
		end
	end)
	net.Receive( "Chess ClientWager", function( len,ply )
		if not IsValid(ply) then return end
		if ply.NextChessWager and ply.NextChessWager > CurTime() then return end
		ply.NextChessWager = CurTime() + 2
		if not (ply:GetNWBool( "IsInChess", false )) then return end

		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end

		if board:GetChessState()~=CHESS_WAGER then return end
		if board:GetPlaying() then return end
		if ply~=board:GetWagerHost() then return end

		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end

		local wager = math.min( net.ReadUInt( 32 ), 50000000 )
		local timeIndex = math.Clamp( net.ReadUInt( 2 ), 1, #board.TimeOptions )
		if board.PendingWager==wager and board.PendingTime==timeIndex then
			if IsWhite then board:SetWhiteWager( wager ) board:SetBlackWager( -1 ) else board:SetBlackWager( wager ) board:SetWhiteWager( -1 ) end
			return
		end
		if not ply:canAfford( wager ) then
			Cloud.Message.Send( ply, "You can't afford that wager.", Chess.MessageID )
			return
		end

		board.PendingWager = wager
		board.PendingTime = timeIndex
		board:SetWhiteTime( board.TimeOptions[timeIndex] )
		board:SetBlackTime( board.TimeOptions[timeIndex] )
		if IsWhite then board:SetWhiteWager( wager ) board:SetBlackWager( -1 ) else board:SetBlackWager( wager ) board:SetWhiteWager( -1 ) end

		local wagerText = (wager>0 and DarkRP.formatMoney( wager ) or "nothing (free game)") .. " (" .. math.Round( board.TimeOptions[timeIndex]/60 ) .. " min)"
		local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()
		if IsValid(OtherPly) then
			Cloud.Message.Send( ply, "Wager of " .. wagerText .. " sent to your opponent to accept.", Chess.MessageID )
			SendWagerOffer( board, OtherPly )
		else
			Cloud.Message.Send( ply, "Wager set to " .. wagerText .. ". Waiting for an opponent to sit down.", Chess.MessageID )
		end
	end)
	net.Receive( "Chess.WagerRespond", function( len, ply )
		if not IsValid(ply) then return end
		if ply.NextChessCommand and ply.NextChessCommand > CurTime() then return end
		ply.NextChessCommand = CurTime() + 0.5
		if not (ply:GetNWBool( "IsInChess", false )) then return end

		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end

		if board:GetChessState()~=CHESS_WAGER then return end
		if board:GetPlaying() then return end
		if not board.PendingWager then return end

		local host = board:GetWagerHost()
		if not IsValid(host) or ply==host then return end
		if ply~=board:GetWhitePlayer() and ply~=board:GetBlackPlayer() then return end

		local accept = net.ReadBool()
		local seenAmount = net.ReadUInt( 32 )
		local seenTime = math.Clamp( net.ReadUInt( 2 ), 1, #board.TimeOptions )
		if accept then
			if seenAmount~=board.PendingWager or seenTime~=(board.PendingTime or 1) then
				Cloud.Message.Send( ply, "The wager changed, check the new offer.", Chess.MessageID )
				SendWagerOffer( board, ply )
				return
			end
			AcceptWager( board, ply )
		else
			Cloud.Message.Send( host, ply:Nick().." declined the wager.", Chess.MessageID )
			Cloud.Message.Send( ply, "Wager declined.", Chess.MessageID )
			ply.CanExitChess = true
			ply:ExitVehicle()
		end
	end)
	net.Receive( "Chess.PickSide", function( len, ply )
		if not IsValid(ply) then return end
		if ply.NextChessSide and ply.NextChessSide > CurTime() then return end
		ply.NextChessSide = CurTime() + 1
		if not (ply:GetNWBool( "IsInChess", false )) then return end

		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		if board:GetPlaying() then return end

		local wantWhite = net.ReadBool()

		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		if wantWhite==IsWhite then return end

		local other = wantWhite and board:GetWhitePlayer() or board:GetBlackPlayer()
		if IsValid(other) then
			Cloud.Message.Send( ply, "That side is already taken.", Chess.MessageID )
			return
		end

		local targetSeat = wantWhite and board.WhiteSeat or board.BlackSeat
		if not IsValid(targetSeat) then return end

		if IsWhite then board:SetWhitePlayer( NULL ) else board:SetBlackPlayer( NULL ) end

		ply.CanExitChess = true
		ply:ExitVehicle()
		ply.CanExitChess = false
		ply.ChessReturnPos = ply:GetPos()
		ply:EnterVehicle( targetSeat )

		if ply==board:GetWagerHost() and board.PendingWager then
			if wantWhite then
				board:SetWhiteWager( board.PendingWager )
				board:SetBlackWager( -1 )
			else
				board:SetBlackWager( board.PendingWager )
				board:SetWhiteWager( -1 )
			end
		end
	end)
	
	local PromotionClass = {["Queen"] = true, ["Bishop"] = true, ["Rook"] = true, ["Knight"] = true}
	net.Receive( "Chess PromotionSelection", function( len, ply )
		if not IsValid(ply) then return end
		if ply.NextChessCommand and ply.NextChessCommand > CurTime() then return end
		ply.NextChessCommand = CurTime() + 0.5
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		if (IsWhite and board:GetChessState()~=CHESS_WHITEPROMO) or ((not IsWhite) and board:GetChessState()~=CHESS_BLACKPROMO) then return end
		
		local GridNum = (IsWhite and 8) or 1
		
		local Class = net.ReadString()
		local GridLetter = NumToLetter[net.ReadInt(5)]
		if not (GridLetter and Class) then return end
		if not PromotionClass[Class] then return end
		
		local square = board:GetSquare( GridLetter, GridNum )
		if not square then return end
		if (IsWhite and board:SquareTeam( square )~="White") or ((not IsWhite) and board:SquareTeam( square )~="Black") then return end
		if square.Class~="Pawn" then return end

		square.Class = Class

		board:Update( {To={GridLetter,GridNum}} )
		
		local IsCheck = board:CheckForCheck( board.Pieces, square.Team~="White" )
		local Checkmate = board:IsCheckmate( square.Team~="White" )
		if IsCheck and Checkmate then
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )

			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
			board:EndGame( square.Team, true )
			if square.Team=="White" then
				Cloud.Message.SendAll( WhiteName..board:GetElo(WhitePly).." has checkmated "..BlackName..board:GetElo(BlackPly).."!", Chess.MessageID )
			else
				Cloud.Message.SendAll( BlackName..board:GetElo(BlackPly).." has checkmated "..WhiteName..board:GetElo(WhitePly).."!", Chess.MessageID )
			end
		elseif Checkmate then
			local WhitePly = board:GetPlayer( "White" )
			local BlackPly = board:GetPlayer( "Black" )

			local WhiteName = IsValid(WhitePly) and WhitePly:Nick() or "[Anonymous White]"
			local BlackName = IsValid(BlackPly) and BlackPly:Nick() or "[Anonymous Black]"
			board:EndGame( nil, true )
			Cloud.Message.SendAll( "Stalemate! "..WhiteName..board:GetElo(WhitePly).." drew with "..BlackName..board:GetElo(BlackPly).."!", Chess.MessageID )
		else
			board:SetChessState( IsWhite and CHESS_BLACKMOVE or CHESS_WHITEMOVE )
		end
	end)
	
	----------------
	-- Start Game --
	----------------
	
	function GameStart( ply, board )
		if board:GetPlaying() and not cvars.Bool( "chess_debug" ) then return end

		local IsWhite = (ply==board:GetWhitePlayer())
		local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()

		if (not cvars.Bool( "chess_debug" )) and cvars.Bool( "chess_wagers" ) then
			local host = board:GetWagerHost()
			local hostSeated = IsValid(host) and (host==board:GetWhitePlayer() or host==board:GetBlackPlayer())

			if not hostSeated then
				board:ResetBoard()
				board:SetWagerHost( ply )
				if ply:IsBot() then
					board.PendingWager = 0
					if IsValid(OtherPly) then SendWagerOffer( board, OtherPly ) end
				else
					Cloud.Message.Send( ply, "Set a wager for this game, your opponent has to accept it.", Chess.MessageID )
				end
			elseif ply~=host then
				if board.PendingWager then
					SendWagerOffer( board, ply )
				else
					Cloud.Message.Send( ply, "Waiting for "..(host:Nick() or "the host").." to set the wager.", Chess.MessageID )
				end
			end

			if not board:GetPlaying() then board:SetChessState( CHESS_WAGER ) end
		else
			if not IsValid(OtherPly) then return end

			board:ResetBoard()
			board:SetPlaying( true )
			board:SetChessState( board.StartState )
			board.WagerValue = nil

			local PlyName = ply:Nick() or "[N/A]"
			local OtherName = IsValid(OtherPly) and OtherPly:Nick() or "[N/A]"
			Cloud.Message.SendAll( PlyName..board:GetElo(ply).." has challenged "..OtherName..board:GetElo(OtherPly).." to "..board:GameName().."!", Chess.MessageID )
		end
	end
	
	hook.Add( "PlayerEnteredVehicle", "Chess PlayerEnter BeginGame", function( ply, seat )
		if not seat:GetNWBool("IsChessSeat", false) then return end

		local board = seat:GetNWEntity( "ChessBoard" )
		if not IsValid(board) then return end

		local tbl = board.TableEnt
		if IsValid(tbl) then
			tbl:ForcePlayerDrop()
			tbl.ChessHeld = nil
			tbl:SetMoveType( MOVETYPE_NONE )
			local phys = tbl:GetPhysicsObject()
			if IsValid(phys) then
				phys:EnableCollisions( false )
				phys:EnableMotion( false )
				phys:Sleep()
			end
		end

		ply.CanExitChess = false

		ply:SetCollisionGroup( COLLISION_GROUP_PLAYER )
		timer.Simple( 0, function()
			if IsValid(ply) and IsValid(ply:GetVehicle()) then
				ply:SetCollisionGroup( COLLISION_GROUP_PLAYER )
			end
		end)

		ply:SetNWBool( "IsInChess", true )
		ply:SetNWEntity( "ActiveChessBoard", board )
		
		local IsWhite = (seat==board.WhiteSeat)
		if (not IsWhite) and seat~=board.BlackSeat then return end
		if IsWhite then board:SetWhitePlayer( ply ) else board:SetBlackPlayer( ply ) end

		GameStart( ply, board )

		local other = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()
		if not (IsValid(other) or ply:IsBot()) then
			net.Start( "Chess.PickSide" )
				net.WriteEntity( board )
			net.Send( ply )
		end
	end)

	--------------
	-- End Game --
	--------------
	
	hook.Add( "CanExitVehicle", "Chess CanExitVehicle Anti-minge", function( seat, ply )
		if not (IsValid(ply) and IsValid(seat)) then return end
		if not (ply:GetNWBool( "IsInChess", false )) then return end
		if not seat:GetNWBool("IsChessSeat", false) then return end
		
		local board = ply:GetNWEntity( "ActiveChessBoard", nil )
		if not IsValid(board) then return end
		
		if board:GetPlaying() and (not ply.CanExitChess) then return false end
	end)
	local function LeaveGame( ply, board )
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		
		ply:SetNWBool( "IsInChess", false )
		ply:SetNWEntity( "ActiveChessBoard", NULL )
		
		local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()
		
		board:SetChessState( CHESS_INACTIVE )
		if not board:GetPlaying() then
			if IsWhite then
				board:SetWhitePlayer( NULL )
			else
				board:SetBlackPlayer( NULL )
			end

			if ply==board:GetWagerHost() then
				board.PendingWager = nil
				board:SetWagerHost( NULL )
				board:SetWhiteWager( -1 )
				board:SetBlackWager( -1 )
			end
			if IsValid(OtherPly) and not board.Removing then GameStart( OtherPly, board ) end
			return
		end
		board:SetPlaying( false )
		
		local PlyName = IsValid(ply) and ply:Nick() or "[N/A]"
		local OtherName = IsValid(OtherPly) and OtherPly:Nick() or (IsWhite and "[Anonymous Black]" or "[Anonymous White]")
		
		board:EndGame( IsWhite and "Black" or "White", true )
		Cloud.Message.SendAll( PlyName..board:GetElo(ply).." has surrendered to "..OtherName..board:GetElo(OtherPly).."!", Chess.MessageID )

		if IsValid(OtherPly) then
			OtherPly:ExitVehicle()

			OtherPly:SetNWBool( "IsInChess", false )
			OtherPly:SetNWEntity( "ActiveChessBoard", NULL )
		end
	end
	hook.Add( "PlayerLeaveVehicle", "Chess PlayerLeave ResignGame", function( ply, seat )
		if not (IsValid(ply) and IsValid(seat)) then return end
		if not seat:GetNWBool("IsChessSeat", false) then return end

		ply:SetCollisionGroup( COLLISION_GROUP_PLAYER )
		
		if ply:Alive() then
			if ply.ChessReturnPos then
				ply:SetPos( ply.ChessReturnPos )
			else
				ply:SetPos( seat:GetPos() - (seat:GetForward()*10) )
			end
		end

		ply:SetNWBool( "IsInChess", false )
		ply:SetNWEntity( "ActiveChessBoard", nil )

		local board = seat:GetNWEntity( "ChessBoard" )
		if not IsValid(board) then
			ply.ChessReturnPos = nil
			return
		end

		if board:GetPlaying() and (not ply.CanExitChess) then
			timer.Simple(0, function()
				if not (IsValid(ply) and ply:Alive() and IsValid(seat)) then return end
				if ply:isArrested() then
					if IsValid(board) and board:GetPlaying() then
						local IsWhite = (ply==board:GetWhitePlayer())
						local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()
						local OtherName = IsValid(OtherPly) and OtherPly:Nick() or (IsWhite and "[Anonymous Black]" or "[Anonymous White]")
						board:EndGame( "Error", true )
						Cloud.Message.SendAll( ply:Nick().." was arrested! The game against "..OtherName.." ends in a draw, wagers refunded.", Chess.MessageID )
					end
					return
				end
				ply:EnterVehicle(seat)
			end)
			return
		end

		ply.ChessReturnPos = nil
		LeaveGame( ply, board )
	end)
	net.Receive( "Chess ClientResign", function( len,ply )
		if not IsValid(ply) then return end
		if ply.NextChessCommand and ply.NextChessCommand > CurTime() then return end
		ply.NextChessCommand = CurTime() + 0.5
		if not ply:GetNWBool( "IsInChess", false ) then return end

		local board = ply:GetNWEntity( "ActiveChessBoard" )
		if not IsValid(board) then return end

		LeaveGame( ply, board )

		local seat = ply:GetVehicle()
		if IsValid(seat) then
			ply.CanExitChess = true
			ply:ExitVehicle()
		end
	end)
	
	hook.Add( "PlayerDisconnected", "Chess PlayerDisconnect ResignGame", function( ply )
		if not (IsValid(ply)) then return end

		if not ply:GetNWBool( "IsInChess", false ) then return end
		local board = ply:GetNWEntity( "ActiveChessBoard" )
		
		ply:SetNWBool( "IsInChess", false )
		ply:SetNWEntity( "ActiveChessBoard", nil )
		
		if not IsValid(board) then return end
		
		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end
		if IsWhite then board:SetWhitePlayer( NULL ) else board:SetBlackPlayer( NULL ) end

		board:SetChessState( CHESS_INACTIVE )
		if not board:GetPlaying() then
			local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()
			if ply==board:GetWagerHost() then
				board.PendingWager = nil
				board:SetWagerHost( NULL )
				board:SetWhiteWager( -1 )
				board:SetBlackWager( -1 )
			end
			if IsValid(OtherPly) and not board.Removing then GameStart( OtherPly, board ) end
			return
		end
		board:SetPlaying( false )

		local OtherPly
		if IsWhite then OtherPly = board:GetBlackPlayer() else OtherPly = board:GetWhitePlayer() end
		
		local PlyName = IsValid(ply) and ply:Nick() or "[N/A]"
		local OtherName = IsValid(OtherPly) and OtherPly:Nick() or (IsWhite and "[Anonymous Black]" or "[Anonymous White]")
		
		board:EndGame( IsWhite and "Black" or "White", true )
		Cloud.Message.SendAll( PlyName..board:GetElo(ply).." rage quit against "..OtherName..board:GetElo(OtherPly).."!", Chess.MessageID )

		if IsValid( OtherPly ) then OtherPly:ExitVehicle() end
	end)
	hook.Add( "CanPlayerSuicide", "Chess PlayerSuicide Prevention", function( ply )
		if not (IsValid(ply)) then return end

		if not ply:GetNWBool( "IsInChess", false ) then return end

		return false
	end)
	hook.Add( "PhysgunPickup", "Chess PhysgunRules", function( ply, ent )
		if not IsValid(ent) then return end

		if ent.IsChessBoard then return false end
		if ent:GetNWBool( "IsChessSeat", false ) then return false end

		local board = ent.ChessBoard
		if not (ent.IsChessEntity and IsValid(board)) then return end

		if board:GetPlaying() then return false end
		if IsValid(board:GetWhitePlayer()) or IsValid(board:GetBlackPlayer()) then return false end
		if IsValid(board.WhiteSeat) and IsValid(board.WhiteSeat:GetDriver()) then return false end
		if IsValid(board.BlackSeat) and IsValid(board.BlackSeat:GetDriver()) then return false end
	end)
	hook.Add( "PlayerPhysgunEntity", "Chess PhysgunUnfreeze", function( ply, ent )
		if not IsValid(ent) then return end

		local board = ent.ChessBoard
		if not (ent.IsChessEntity and IsValid(board)) then return end

		if board:GetPlaying() then return end
		if IsValid(board:GetWhitePlayer()) or IsValid(board:GetBlackPlayer()) then return end
		if IsValid(board.WhiteSeat) and IsValid(board.WhiteSeat:GetDriver()) then return end
		if IsValid(board.BlackSeat) and IsValid(board.BlackSeat:GetDriver()) then return end

		ent.ChessHeld = true
		ent:SetMoveType( MOVETYPE_VPHYSICS )
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableCollisions( true )
			phys:Wake()
		end
	end)
	hook.Add( "PhysgunDrop", "Chess PhysgunFreeze", function( ply, ent )
		if not (IsValid(ent) and ent.IsChessEntity and IsValid(ent.ChessBoard)) then return end

		ent.ChessHeld = nil

		local tr = util.TraceLine( {
			start = ent:GetPos() + Vector( 0, 0, 8 ),
			endpos = ent:GetPos() - Vector( 0, 0, 4096 ),
			mask = MASK_SOLID_BRUSHONLY,
		} )
		if tr.Hit then
			ent:SetPos( tr.HitPos )
		end

		ent:SetMoveType( MOVETYPE_NONE )
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableCollisions( false )
			phys:EnableMotion( false )
			phys:Sleep()
		end
	end)
	hook.Add( "CanPlayerEnterVehicle", "Chess StoreReturnPos", function( ply, vehicle )
		if not (IsValid(ply) and IsValid(vehicle)) then return end
		if not vehicle:GetNWBool( "IsChessSeat", false ) then return end

		ply.ChessReturnPos = ply:GetPos()
	end)
	hook.Add( "KeyPress", "Chess SeatUse", function( ply, key )
		if key~=IN_USE then return end
		if not (IsValid(ply) and ply:Alive()) then return end
		if IsValid(ply:GetVehicle()) then return end
		if ply:GetNWBool( "IsInChess", false ) then return end
		if ply.NextChessSeatUse and ply.NextChessSeatUse > CurTime() then return end
		ply.NextChessSeatUse = CurTime() + 0.5

		local eye = ply:EyePos()
		local aim = ply:GetAimVector()

		local tr = util.TraceLine( { start = eye, endpos = eye + aim*100, filter = ply } )
		if IsValid(tr.Entity) and tr.Entity.ChessBoard then return end

		local best, bestDot
		for _, seat in ipairs( ents.FindInSphere( eye, 100 ) ) do
			if seat:GetNWBool( "IsChessSeat", false ) and not IsValid(seat:GetDriver()) then
				local toSeat = seat:WorldSpaceCenter() - eye
				local dot = aim:Dot( toSeat:GetNormalized() )
				if dot > 0.85 and (not bestDot or dot > bestDot) then
					best, bestDot = seat, dot
				end
			end
		end
		if not IsValid(best) then return end

		local board = best:GetNWEntity( "ChessBoard" )
		if not IsValid(board) then return end

		timer.Simple( 0.2, function()
			if not (IsValid(ply) and ply:Alive() and IsValid(best)) then return end
			if IsValid(ply:GetVehicle()) then return end
			if IsValid(best:GetDriver()) then return end
			if hook.Run( "CanPlayerEnterVehicle", ply, best, 0 )==false then return end

			ply:EnterVehicle( best )
		end)
	end)
	hook.Add( "PlayerDeath", "Chess PlayerDeath EndGame", function( ply )
		if not IsValid(ply) then return end
		if not ply:GetNWBool( "IsInChess", false ) then return end

		ply.CanExitChess = true

		local board = ply:GetNWEntity( "ActiveChessBoard" )

		ply:SetNWBool( "IsInChess", false )
		ply:SetNWEntity( "ActiveChessBoard", NULL )

		if not IsValid(board) then return end

		local IsWhite = (ply==board:GetWhitePlayer())
		if (not IsWhite) and ply~=board:GetBlackPlayer() then return end

		local OtherPly = IsWhite and board:GetBlackPlayer() or board:GetWhitePlayer()

		if board:GetPlaying() then
			local PlyName = ply:Nick() or "[N/A]"
			local OtherName = IsValid(OtherPly) and OtherPly:Nick() or (IsWhite and "[Anonymous Black]" or "[Anonymous White]")

			board:EndGame( "Error", true )
			Cloud.Message.SendAll( PlyName.." was killed! The game against "..OtherName.." ends in a draw, wagers refunded.", Chess.MessageID )
			return
		end

		if IsWhite then board:SetWhitePlayer( NULL ) else board:SetBlackPlayer( NULL ) end
		board:SetChessState( CHESS_INACTIVE )
		if ply==board:GetWagerHost() then
			board.PendingWager = nil
			board:SetWagerHost( NULL )
			board:SetWhiteWager( -1 )
			board:SetBlackWager( -1 )
		end
		if IsValid(OtherPly) then GameStart( OtherPly, board ) end
	end)

	--------------------------
	-- Chess/Checkers Pick  --
	--------------------------

	local function SendGamePick( ply, board )
		net.Start( "Chess.PickGame" )
			net.WriteEntity( board )
		net.Send( ply )
	end

	local function IsBoardOwner( board, ply )
		if board.SID==nil then return false end
		return board.SID==ply.SID or board.SID==ply:SteamID64()
	end

	local function SetBoardSetOwner( board, ply )
		local parts = { board.TableEnt, board.WhiteSeat, board.BlackSeat }
		for i = 1, 3 do
			local part = parts[i]
			if IsValid(part) then
				if part.CPPISetOwner then part:CPPISetOwner( ply ) end
				part.SID = ply.SID
			end
		end
	end

	hook.Add( "playerBoughtCustomEntity", "Chess.OfferGamePick", function( ply, tblEnt, ent, cost )
		if not (IsValid(ply) and IsValid(ent)) then return end
		if ent:GetClass()~="ent_chess_board" then return end

		ent.CountClass = "ent_chess_board"
		SetBoardSetOwner( ent, ply )

		timer.Simple( 0.5, function()
			if not (IsValid(ply) and IsValid(ent)) then return end
			SendGamePick( ply, ent )
		end)
	end)

	hook.Add( "PlayerUse", "Chess.RepickGame", function( ply, ent )
		if not (IsValid(ply) and IsValid(ent)) then return end

		local board = ent.ChessBoard
		if not IsValid(board) then return end
		if board:GetPlaying() then return end
		if not IsBoardOwner( board, ply ) then return end

		if ply.NextChessPick and ply.NextChessPick > CurTime() then return end
		ply.NextChessPick = CurTime() + 1

		SendGamePick( ply, board )
	end)

	net.Receive( "Chess.PickGame", function( len, ply )
		if not IsValid(ply) then return end
		if ply.NextChessSwap and ply.NextChessSwap > CurTime() then return end
		ply.NextChessSwap = CurTime() + 2

		local board = net.ReadEntity()
		local wantDraughts = net.ReadBool()
		if not (IsValid(board) and board.IsChessBoard) then return end
		if board:GetPlaying() then return end
		if not IsBoardOwner( board, ply ) then return end

		local isDraughts = board:GetClass()=="ent_draughts_board"
		if wantDraughts==isDraughts then return end

		local newBoard = ents.Create( wantDraughts and "ent_draughts_board" or "ent_chess_board" )
		if not IsValid(newBoard) then return end

		newBoard:SetPos( board.SpawnPos or board:GetPos() )
		newBoard:SetAngles( board.SpawnAng or angle_zero )
		newBoard.dt = newBoard.dt or {}
		newBoard.dt.owning_ent = ply
		if newBoard.CPPISetOwner then newBoard:CPPISetOwner( ply ) end
		newBoard.SID = board.SID
		newBoard.allowed = board.allowed
		newBoard.customCheck = board.customCheck
		newBoard.DarkRPItem = board.DarkRPItem
		newBoard.CountClass = "ent_chess_board"
		newBoard.onlyremover = true
		newBoard:Spawn()

		newBoard.OnRemoveCount = board.OnRemoveCount
		board.OnRemoveCount = nil
		board:Remove()

		SetBoardSetOwner( newBoard, ply )

		Cloud.Message.Send( ply, "Board set to " .. (wantDraughts and "Checkers" or "Chess") .. ".", Chess.MessageID )
	end)
end

hook.Add( "GravGunPickupAllowed", "Chess PreventGrav", function( ply, ent )
	if IsValid(ent) and ent.IsChessEntity then return false end
end)


-- Override Movement --

local function CancelMovement( ply, mvData )
	if (not IsValid(ply)) or not (ply:GetNWBool("IsInChess", false) or IsValid(ply.Chess_Spectating)) then return end -- Not in chess
	
	local board = ply:GetNWEntity( "ActiveChessBoard", nil )
	if (not IsValid(board)) or (ply~=board:GetWhitePlayer() and ply~=board:GetBlackPlayer()) then -- Invalid board
		if SERVER or (not IsValid(ply.Chess_Spectating)) then -- Not a client in spectate mode
			return
		end
	end
	
	local zero = Vector()
	mvData:SetButtons( 0 )
	mvData:SetVelocity( zero )
	mvData:SetMaxSpeed( 0 )
	mvData:SetMaxClientSpeed( 0 )
	mvData:SetForwardSpeed( 0 )
	mvData:SetSideSpeed( 0 )
	
	return mvData
end
hook.Add( "SetupMove",  "Chess_CancelMovement", CancelMovement )
hook.Add( "Move",       "Chess_CancelMovement", CancelMovement )
hook.Add( "FinishMove", "Chess_CancelMovement", CancelMovement )

if CLIENT then
	-- Prevent movement while spectating
	-- This is clientside only so easily overridden,
	-- but that's not a big deal in this case
	local function CancelCommands( ply, cUserCmd )
		if not (IsValid(ply) and IsValid(ply.Chess_Spectating)) then return end

		cUserCmd:ClearMovement()
	end
	hook.Add( "CreateMove", "Chess_CancelMovement", function(cUserCmd) CancelCommands(LocalPlayer(), cUserCmd) end)
end

