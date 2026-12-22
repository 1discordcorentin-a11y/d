-- oink.industries
-- lua source: addons/mcases/lua/mcases/meta/rarity.lua
mCases.Rarity = mCases.Rarity or {}
mCases.Rarity.Stored = mCases.Rarity.Stored or {}

local meta = {}
meta.__index = meta

do
	function meta:GetID()
		return self.Id
	end

	function meta:SetName(sName)
		self.Name = sName
		return self
	end

	function meta:GetName()
		return self.Name
	end

	function meta:SetColor(cColor)
		self.Color = cColor
		return self
	end

	function meta:GetColor()
		return self.Color
	end
end

function mCases.Rarity:Add(sName)
	-- do not duplicate
	local iCurIndex = #mCases.Rarity.Stored + 1
	for tRarityIndex, tRarityData in ipairs(self.Stored) do
		if tRarityData:GetName() == sName then
			iCurIndex = tRarityIndex
		end
	end

	local tRarity = {
		Index = iCurIndex,
		Name = sName,
		Color = color_white
	}

	setmetatable(tRarity, meta)
	mCases.Rarity.Stored[iCurIndex] = tRarity

	return tRarity
end
