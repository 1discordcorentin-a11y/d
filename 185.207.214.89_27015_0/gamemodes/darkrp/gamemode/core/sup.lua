-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/sup.lua
local rp = rp

local PLAYER = FindMetaTable( 'Player' )
local ENTITY = FindMetaTable( 'Entity' )

DarkRP = DarkRP or {}

CustomShipments = rp.shipments
RPExtraTeams = rp.teams
DarkRPEntities = rp.entities
GM.AmmoTypes = rp.ammoTypes
DarkRP.formatMoney = rp.FormatMoney
DarkRP.defineChatCommand = rp.AddCommand

function DarkRP.declareChatCommand()
end

function DarkRP.notify( ply, msgtype, _, message )
	rp.Notify( ply, msgtype, message )
end

local function charWrap( text, pxWidth )
	local Total = 0

	text = text:gsub( '.', function( char )
		Total = Total + surface.GetTextSize( char )

		if ( Total >= pxWidth ) then
			Total = 0

			return '\n' .. char
		end

		return char
	end )

	return text, Total
end

function DarkRP.textWrap( text, font, pxWidth )
	local Total = 0

	surface.SetFont( font )

	local SpaceSize = surface.GetTextSize( ' ' )

	text = text:gsub( '(%s?[%S]+)', function( word )
			local Char = string.sub( word, 1, 1 )

			if ( Char == '\n' or char == '\t' ) then
				Total = 0
			end

			local WordLen = surface.GetTextSize( word )

			Total = Total + WordLen

			if ( WordLen >= pxWidth ) then
				local SplitWord, SplitPoint = charWrap( word, pxWidth - ( Total - WordLen ) )

				Total = SplitPoint

				return SplitWord
			elseif ( Total < pxWidth ) then
				return word
			end

			if ( Char == ' ' ) then
				Total = WordLen - SpaceSize

				return '\n' .. string.sub( word, 2 )
			end

			Total = WordLen

			return '\n' .. word
		end )

	return text
end

function ENTITY:isDoor()
	return self:IsDoor()
end

function PLAYER:getDarkRPVar( var )
	if ( var == 'money' ) then
		return self:GetMoney()
	end

	if ( var == 'job' ) then
		return self:GetJobName()
	end

	if ( var == 'salary' ) then
		return self:GetSalary()
	end

	if ( var == 'Energy' ) then
		return self:GetHunger()
	end

	if ( var == 'Arrested' ) then
		return self:IsArrested()
	end

	if ( var == 'wantedReason' ) then
		return self:GetWantedReason()
	end

	if ( var == 'HasGunlicense' ) then
		return self:HasLicense()
	end

	if ( var == 'wanted' ) then
		return self:IsWanted()
	end

	if ( var == 'agenda' ) then
		return nw.GetGlobal( 'Agenda' .. self:Team() )
	end

	if ( var == 'channelID' ) then
		return self:GetNWFloat( 'channelID', 0 )
	end

	if ( var == 'channelName' ) then
		return self:GetNWString( 'channelName', '' )
	end
end

function PLAYER:setDarkRPVar( var, ... )
	if ( var == 'money' ) then
		self:SetMoney( ... )

		return
	end
end

function PLAYER:getJobTable()
	for k, v in pairs( rp.teams ) do
		if ( self:GetJob() == k ) then
			return v
		end
	end
end

function PLAYER:setDarkRPVar( var, ... )
	if ( var == 'money' ) then
		self:SetMoney( ... )

		return
	end
end

function DarkRP.formatMoney( t )
	return rp.FormatMoney( t )
end

function isArrested( p )
	return p:IsArrested()
end

function DarkRP.textWrap( gs, f, s )
	return string.Wrap( f, gs, s )
end

function PLAYER:isArrested()
	return self:IsArrested()
end

function PLAYER:isCP()
	return self:IsCP()
end

function PLAYER:isWanted()
	return self:IsWanted()
end

function PLAYER:isMayor()
	return self:IsMayor()
end

function PLAYER:GetAgendaText()
	return nw.GetGlobal( 'Agenda;' .. self:Team() )
end

function PLAYER:canAfford( var )
	if ( tonumber( self:GetMoney() ) >= tonumber( var ) ) then
		return true
	else
		return false
	end
end

function PLAYER:IsVIP()
	return self:GetUserGroup() != 'user'
end

