-- oink.industries
-- lua source: addons/mcases/lua/mcases/meta/case.lua
mCases.Cases = mCases.Cases or {}
mCases.Cases.Stored = mCases.Cases.Stored or {}

local meta = {}
meta.__index = meta

do
	function meta:GetID()
		return self.Index
	end

	function meta:SetName(sName)
		self.Name = sName
		return self
	end

	function meta:GetName()
		return self.Name
	end

	function meta:SetIcon(sIcon)
		self.Icon = sIcon
		return self
	end

	function meta:GetIcon()
		return self.Icon
	end

	function meta:SetFilledIcons(bFilled)
		self.FilledIcons = bFilled
		return self
	end

	function meta:GetFilledIcons()
		return self.FilledIcons
	end

	function meta:AddItem(sId, iChance)
		self.Items[sId] = iChance
		return self
	end

	function meta:GetItems()
		return self.Items
	end

	function meta:SetPremium(bPremium)
		self.Premium = bPremium
		return self
	end

	function meta:GetPremium()
		return self.Premium
	end

	function meta:SetPrice(iPrice)
		self.Price = iPrice
		return self
	end

	function meta:GetPrice()
		return self.Price
	end

	function meta:SetOnOpen(fOnOpen)
		self.OnOpen = fOnOpen
		return self
	end

	function meta:GetOnOpen()
		return self.OnOpen
	end

	function meta:SetOnInit(fInit)
		self.OnInit = fInit
		return self
	end

	function meta:GetOnInit()
		return self.OnInit
	end

	function meta:SetCustomCheck(fCheck)
		self.CustomCheck = fCheck
		return self
	end

	function meta:GetCustomCheck()
		return self.CustomCheck
	end

	function meta:SetCustomUpdater(fUpdater)
		self.CustomUpdater = fUpdater
		return self
	end

	function meta:GetCustomUpdater()
		return self.CustomUpdater
	end

	function meta:SetDonate(bDonate)
		self.Donate = bDonate
		return self
	end

	function meta:GetDonate()
		return self.Donate
	end
end

function mCases.Cases:Add(sIndex)
	-- do not duplicate
	local iCurIndex = #mCases.Cases.Stored + 1
	for tCaseIndex, tCaseData in ipairs(self.Stored) do
		if tCaseData.StringIndex == sIndex then
			iCurIndex = tCaseIndex
		end
	end

	local tCase = {
		Index = iCurIndex,
		StringIndex = sIndex,
		Name = sIndex,
		Icon = "icon16/gun.png",
		FilledIcons = false,
		Premium = false,
		Donate = true,
		Items = {},
		Price = 0,
		CustomCheck = function()
			return true
		end
	}

	setmetatable(tCase, meta)
	mCases.Cases.Stored[iCurIndex] = tCase

	return tCase
end

hook.Add("Initialize", "mCases_Cases_RunInit", function()
	for _, tCaseData in ipairs(mCases.Cases.Stored) do
		local fOnInit = tCaseData:GetOnInit()
		if fOnInit then
			fOnInit()
		end
	end
end)
