-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/basecard/sh_basecard.lua
BaseCardGame = class(BaseTableGame) -- sh

BaseCardGame.cardGame = true

function BaseCardGame:constructor(ent)
	self.ent = ent
	self.session = ent:GetGameSession()
	self.myPlayer = 0
	self.myCards = {}
end

function BaseCardGame:isCurrent()
	return not self.removed and IsValid(self.ent) and self.ent.game == self
		and self.session == self.ent:GetGameSession()
end

