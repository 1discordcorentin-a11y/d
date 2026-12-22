-- oink.industries
-- lua source: addons/mcases/lua/mcases/meta/item.lua
mCases.Items = mCases.Items or {}
mCases.Items.Stored = mCases.Items.Stored or {}

local meta = {}
meta.__index = meta

do
	function meta:GetID()
		return self.Index
	end

	function meta:SetSortIndex(iIndex)
		self.SortIndex = iIndex
		return self
	end

	function meta:GetSortIndex()
		return self.SortIndex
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

	function meta:SetModel(sPath)
		self.Model = sPath
		return self
	end

	function meta:GetModel()
		return self.Model
	end

	function meta:SetWeapon(sClassName)
		self.WeaponClass = sClassName
		return self
	end

	function meta:GetWeapon()
		return self.WeaponClass
	end

	function meta:SetJob(iTeamIndex)
		self.JobIndex = iTeamIndex
		return self
	end

	function meta:GetJob()
		return self.JobIndex
	end

	function meta:SetRarity(iRarity)
		self.Rarity = iRarity
		return self
	end

	function meta:GetRarity()
		return self.Rarity
	end

	function meta:SetInfo(tInfo)
		self.Info = tInfo
		return self
	end

	function meta:GetInfo()
		return self.Info
	end

	function meta:SetDescription(sDesc)
		self.Description = sDesc
		return self
	end

	function meta:GetDescription()
		return self.Description
	end

	function meta:SetGiver(fGive)
		self.Giver = fGive
		return self
	end

	function meta:Give(pActivator)
		return self.Giver(pActivator, self.Info)
	end
end

function mCases.Items:Add(sIndex)
	local tItem = {
		Index = sIndex,
		SortIndex = 1,
		Name = sIndex,
		Rarity = 1,
		Info = {},
		Giver = function() end
	}

	setmetatable(tItem, meta)
	mCases.Items.Stored[sIndex] = tItem

	return tItem
end
