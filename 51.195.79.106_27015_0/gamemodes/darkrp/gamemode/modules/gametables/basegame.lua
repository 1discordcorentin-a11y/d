-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/basegame.lua
TableGames = {
	durak = {
		name = "Дурак",
		className = "GameDurak",
		playerCount = 2,
		botSeats = {2},
	},
	holdem = {
		name = "Техасский холдем",
		className = "GameHoldem",
		playerCount = 6,
		botSeats = {2, 3, 4, 5, 6},
	},
	chess = {
		name = "Шахматы",
		className = "GameChess",
		playerCount = 2,
		botSeats = {2},
	},
	riichi = {
		name = "Риичи-маджонг",
		className = "GameRiichi",
		playerCount = 4,
		botSeats = {2, 3, 4},
		model = "models/nxrp/mahjong/table.mdl",
		seatRadius = 64,
	},
}

BaseTableGame = class()

function BaseTableGame:constructor(...)
end

if CLIENT then
	function BaseTableGame:keyPress(key)
	end
end

if SERVER then
	function BaseTableGame:canPlayerSit(pl, num, ent)
		return true
	end

	function BaseTableGame:afterPlayerSit(pl, num, ent)
	end

	util.AddNetworkString("TableGameRPC")
end

function BaseTableGame:RPC(name)
	net.Start("TableGameRPC")
		net.WriteString(name)
		net.WriteEntity(self.ent)
		net.WriteUInt(self.session, 32)
end

function BaseTableGame:EndRPC(target)
	if CLIENT then
		net.SendToServer()
	else
		if IsValid(target) then
			if target:GetPos():DistToSqr(self.ent:GetPos()) <= 1024 ^ 2 and target:TestPVS(self.ent) then
				net.Send(target)
			else
				net.Abort()
			end

			return
		end

		local recipients = {}
		for _, pl in ipairs(target or player.GetAll()) do
			if IsValid(pl) and pl:GetPos():DistToSqr(self.ent:GetPos()) <= 1024 ^ 2 and pl:TestPVS(self.ent) then
				table.insert(recipients, pl)
			end
		end
		net.Send(recipients)
	end
end

net.Receive("TableGameRPC", function(len, pl)
	local method = net.ReadString()
	local ent = net.ReadEntity()
	local session = net.ReadUInt(32)

	if not IsValid(ent) or ent:GetClass() ~= "game_table" then return end

	if not ent.game or ent.game.session ~= session then
		if CLIENT then ent:RequestGameSync() end
		return
	end

	if SERVER then
		local seat = ent:GetPlayerSeat(pl)
		if not seat or ent:IsBotSeat(seat) or session ~= ent:GetGameSession() then return end
	end

	local fn = ent.game[("RPC_%s"):format(method)]
	if isfunction(fn) then fn(ent.game, pl) end
end)

