-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/chess/sh_player_ext.lua
local PLAYER = FindMetaTable( "Player" )
if not PLAYER then return end

function PLAYER:GetChessElo()
	return self:GetNWInt( "ChessElo", 1400 ) or 1400
end
function PLAYER:GetDraughtsElo()
	return self:GetNWInt( "DraughtsElo", 1400 ) or 1400
end
if CLIENT then return end

function PLAYER:SetChessElo( num )
	num = math.Clamp( math.floor( tonumber(num) or 1400 ), 0, 4000 )
	self:SetNWInt( "ChessElo", num )
	self.ChessRankCache = nil
	Chess_SetElo( self:SteamID64(), num, false )
end
function PLAYER:SetDraughtsElo( num )
	num = math.Clamp( math.floor( tonumber(num) or 1400 ), 0, 4000 )
	self:SetNWInt( "DraughtsElo", num )
	self.ChessRankCache = nil
	Chess_SetElo( self:SteamID64(), num, true )
end

function PLAYER:RefreshChessElo()
	Chess_GetElo( self:SteamID64(), function( elo, draughtsElo )
		if not IsValid(self) then return end
		self:SetNWInt( "ChessElo", elo )
		self:SetNWInt( "DraughtsElo", draughtsElo )
	end)
end
hook.Add( "PlayerInitialSpawn", "Chess InitialSpawn InitElo", function(ply)
	ply:RefreshChessElo()
end)

function PLAYER:ExpectedChessWin( against )
	return (1/ (1+( 10^( (against:GetChessElo() - self:GetChessElo())/400 ) )) )
end
function PLAYER:ExpectedDraughtsWin( against )
	return (1/ (1+( 10^( (against:GetDraughtsElo() - self:GetDraughtsElo())/400 ) )) )
end

function PLAYER:GetChessKFactor()
	return 30
end
function PLAYER:GetDraughtsKFactor()
	return 30
end

local function NotifyEloChange( ply, label, typ, mod, elo )
	Chess_GetRank( ply, typ, function( pos, total )
		if not IsValid(ply) then return end
		if pos and total then
			ply.ChessRankCache = ply.ChessRankCache or {}
			ply.ChessRankCache[typ] = { str = pos .. " of " .. total, expires = CurTime() + 60 }
		end
		local modStr = (mod>=0 and "+" or "") .. mod
		Cloud.Message.Send( ply, "Your " .. label .. " Elo rating changed by " .. modStr .. " to " .. elo .. "!" .. (pos and (" You are #" .. pos .. " on this server.") or ""), Chess.MessageID )
	end)
end

function PLAYER:DoChessElo( score, against )
	if not IsValid(against) then return end

	local mod = math.ceil( self:GetChessKFactor() * (score - self:ExpectedChessWin(against)) )
	local NewElo = math.floor( self:GetChessElo() + mod )
	local AgainstElo = math.floor( against:GetChessElo() - mod )

	self:SetChessElo( NewElo )
	against:SetChessElo( AgainstElo )

	NotifyEloChange( self, "chess", "Chess", mod, NewElo )
	NotifyEloChange( against, "chess", "Chess", -mod, AgainstElo )
end
function PLAYER:ChessWin( against ) self:DoChessElo(1, against) end
function PLAYER:ChessDraw( against ) self:DoChessElo(0.5, against) end

function PLAYER:DoDraughtsElo( score, against )
	if not IsValid(against) then return end

	local mod = math.ceil( self:GetDraughtsKFactor() * (score - self:ExpectedDraughtsWin(against)) )
	local NewElo = math.floor( self:GetDraughtsElo() + mod )
	local AgainstElo = math.floor( against:GetDraughtsElo() - mod )

	self:SetDraughtsElo( NewElo )
	against:SetDraughtsElo( AgainstElo )

	NotifyEloChange( self, "checkers", "Draughts", mod, NewElo )
	NotifyEloChange( against, "checkers", "Draughts", -mod, AgainstElo )
end
function PLAYER:DraughtsWin( against ) self:DoDraughtsElo(1, against) end
function PLAYER:DraughtsDraw( against ) self:DoDraughtsElo(0.5, against) end

