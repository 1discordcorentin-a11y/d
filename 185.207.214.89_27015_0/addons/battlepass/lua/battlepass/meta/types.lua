-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/meta/types.lua
BATTLEPASS.Types = BATTLEPASS.Types or {}
BATTLEPASS.Types.Stored = BATTLEPASS.Types.Stored or {}

local meta = {}
meta.__index = meta

do
	function meta:SetName(str)
		self.Name = str
		return self
	end

	function meta:GetName()
		return self.Name
	end

	function meta:SetIcon(url)
		self.Icon = url
		return self
	end

	function meta:GetIcon()
		return self.Icon
	end

	function meta:SetNameParam(str)
		self.NameParam = str
		return self
	end

	function meta:GetNameParam()
		return self.NameParam
	end

	function meta:SetComma(bool)
		self.Comma = bool
		return self
	end

	function meta:GetComma()
		return tobool(self.Comma)
	end

	function meta:SetThousands(bool)
		self.Thousands = true
		return self
	end

	function meta:GetThousands()
		return tobool(self.Thousands)
	end

	function meta:SetCurrency(bool)
		self.Currency = true
		return self
	end

	function meta:GetCurrency()
		return tobool(self.Currency)
	end

	function meta:SetFormat(str)
		self.ItemFormat = str
		return self
	end

	function meta:Format(value)
		local param = self:GetNameParam()

		local _, itemData = self:Retrieve(value)

		if param then
			if not itemData then
				return string.format(self.ItemFormat, value)
			end

			return string.format(self.ItemFormat, itemData[param])
		end

		return string.format(self.ItemFormat, self:GetComma() and
			string.Comma(value) or
			value
		)
	end

	function meta:SetRetriever(func)
		self.Retriever = func
		return self
	end

	function meta:Retrieve(item)
		return self.Retriever(item)
	end

	function meta:SetGiver(func)
		self.Giver = func
		return self
	end

	function meta:Give(pl, item)
		return self.Giver(pl, item)
	end
end

function BATTLEPASS.Types:AddType(name)
	local _type = {
		Name = name,
		Icon = "",
		ItemFormat = "%s",
		Thousands = false,
		Currency = false,
		Retriever = function()
			return nil
		end,
		Giver = function() end
	}

	setmetatable(_type, meta)
	BATTLEPASS.Types.Stored[name] = _type

	return _type
end
