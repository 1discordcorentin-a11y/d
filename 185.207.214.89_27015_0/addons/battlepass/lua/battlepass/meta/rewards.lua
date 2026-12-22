-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/meta/rewards.lua
BATTLEPASS.Rewards = BATTLEPASS.Rewards or {}
BATTLEPASS.Rewards.Stored = BATTLEPASS.Rewards.Stored or {}

local meta = {}
meta.__index = meta

do
	function meta:SetSimple(tbl)
		self[1] = tbl
		return self
	end

	function meta:GetSimple()
		return self[1]
	end

	function meta:SetPremium(tbl)
		self[2] = tbl
		return self
	end

	function meta:GetPremium()
		return self[2]
	end
end

function BATTLEPASS.Rewards:Add(id)
	local reward = {
		{},
		{}
	}

	setmetatable(reward, meta)
	BATTLEPASS.Rewards.Stored[id] = reward

	return reward
end
