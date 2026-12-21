-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/game_table/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Game Table"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.maxhp = 200

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "GameID")
	self:NetworkVar("Bool", 0, "BotsEnabled")
	self:NetworkVar("Int", 0, "GameSession")
end

function ENT:IsBotSeat(seatNum)
	local definition = TableGames[self:GetGameID()]
	return self:GetBotsEnabled() and definition and table.iHasValue(definition.botSeats, seatNum) or false
end

function ENT:GetPlayerSeat(pl)
	local seat = pl:GetVehicle()
	if not IsValid(seat) or seat.GameTable ~= self then return end
	local seatNum = seat.GameTableNum
	if self.seats[seatNum] == seat and seat:GetDriver() == pl then return seatNum end
end

