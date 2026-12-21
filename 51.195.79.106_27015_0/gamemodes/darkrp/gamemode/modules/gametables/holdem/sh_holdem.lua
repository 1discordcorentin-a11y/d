-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/holdem/sh_holdem.lua
GameHoldem = class(BaseCardGame) -- sh

function GameHoldem:constructor(ent)
	BaseCardGame.methods.constructor(self, ent)
	self.players = {}
	for seat = 1, 6 do
		self.players[seat] = {
			stack = 0, bet = 0, contribution = 0, folded = false,
			allIn = false, inHand = false, occupied = false, bot = false, name = "", out = false,
		}
	end
	self.board = {}
	self.phase = "waiting"
	self.actor = 0
	self.button = 0
	self.smallBlindSeat = 0
	self.bigBlindSeat = 0
	self.smallBlind = 5
	self.bigBlind = 10
	self.pot = 0
	self.handID = 0
	self.betToCall = 0
	self.minRaise = 10
	self.results = {}
	self.pots = {}
	self.nextHandAt = 0
	self.deadline = 0
	if SERVER then self:initializeServer() end
	if CLIENT then self:initializeClient() end
end

