-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/durak/sh_durak.lua
GameDurak = class(BaseCardGame) -- sh

function GameDurak:constructor(ent)
	BaseCardGame.methods.constructor(self, ent)
	self.board = {}
	self.players = {{}, {}}
	self.stack = {}
	self.discard = {}
	self.counts = {0, 0}
	self.attacker = 1
	self.defender = 2
	self.curPlayer = 0
	self.phase = "waiting"
	self.kozyr = 0
	self.stackNum = 0
	self.round = 0
	self.attackLimit = 0

	if SERVER and self.initializeServer then self:initializeServer() end
	if CLIENT and self.initializeClient then self:initializeClient() end
end

function GameDurak:decodeCard(card)
	if type(card) ~= "number" or card < 1 or card > 36 or card % 1 ~= 0 then return end
	return (card - 1) % 9 + 1, math.floor((card - 1) / 9) + 1
end

function GameDurak:getHand(seat)
	if seat ~= 1 and seat ~= 2 then return end
	if CLIENT then
		if seat == self.myPlayer then return self.myCards end
		return
	end

	return self.players[seat]
end

function GameDurak:beats(card, attack)
	local rank, suit = self:decodeCard(card)
	local attackRank, attackSuit = self:decodeCard(attack)
	local _, trumpSuit = self:decodeCard(self.kozyr)
	if not rank or not attackRank then return false end
	return suit == attackSuit and rank > attackRank or suit == trumpSuit and attackSuit ~= trumpSuit
end

function GameDurak:hasUncovered()
	for _, pair in ipairs(self.board) do
		if not pair.defense then return true end
	end
	return false
end

function GameDurak:canPlayCard(seat, card, target)
	local rank = self:decodeCard(card)
	local hand = self:getHand(seat)
	if not rank or not hand or not table.iHasValue(hand, card) then return false end
	if self.phase ~= "attack" and self.phase ~= "defend" and self.phase ~= "taking" then return false end

	if seat == self.attacker then
		if target ~= 0 or #self.board >= self.attackLimit then return false end
		if #self.board == 0 then return true end

		for _, pair in ipairs(self.board) do
			if self:decodeCard(pair.attack) == rank or self:decodeCard(pair.defense) == rank then return true end
		end

		return false
	end

	if seat ~= self.defender or self.phase ~= "defend" then return false end
	if type(target) ~= "number" or target % 1 ~= 0 then return false end

	local pair = self.board[target]
	return pair ~= nil and not pair.defense and self:beats(card, pair.attack) or false
end

function GameDurak:canAction(seat, action)
	if seat ~= 1 and seat ~= 2 then return false end
	if action == "restart" then return self.phase == "finished" end
	if action == "take" then return seat == self.defender and self.phase == "defend" and self:hasUncovered() end
	if action ~= "done" or seat ~= self.attacker or #self.board == 0 then return false end
	return self.phase == "taking" or self.phase == "attack" and not self:hasUncovered()
end

function GameDurak:getLegalActions(seat)
	local actions = {}
	local hand = self:getHand(seat)
	if not hand then return actions end

	for _, card in ipairs(hand) do
		if self:canPlayCard(seat, card, 0) then table.insert(actions, {card = card, target = 0}) end

		if seat == self.defender then
			for target = 1, #self.board do
				if self:canPlayCard(seat, card, target) then table.insert(actions, {card = card, target = target}) end
			end
		end
	end

	for _, action in ipairs({"take", "done", "restart"}) do
		if self:canAction(seat, action) then table.insert(actions, {action = action}) end
	end

	return actions
end

function GameDurak:isLegalMove(rank, suit, seat, target)
	if type(rank) ~= "number" or type(suit) ~= "number" then return false end
	if rank % 1 ~= 0 or suit % 1 ~= 0 or rank < 1 or rank > 9 or suit < 1 or suit > 4 then return false end
	seat = seat or (self.myPlayer ~= 0 and self.myPlayer or self.curPlayer)
	local card = (suit - 1) * 9 + rank
	if target ~= nil then return self:canPlayCard(seat, card, target) end

	for _, action in ipairs(self:getLegalActions(seat)) do
		if action.card == card then return true end
	end
	return false
end

