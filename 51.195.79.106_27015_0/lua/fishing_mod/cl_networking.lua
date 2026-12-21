-- oink.industries
-- lua source: lua/fishing_mod/cl_networking.lua
fishingmod.InfoTable = fishingmod.InfoTable or {}
fishingmod.InfoTable.Catch = fishingmod.InfoTable.Catch or {}

fishingmod.PlayerData = fishingmod.PlayerData or {}

function fishingmod.RequestBuyBait(name)
	local rod = LocalPlayer():GetFishingRod()
	if not rod or not rod:GetHook() then return end
	local bait = rod:GetBait()
	if bait and bait:GetNWString("Fishingmod:BaitName") == name then return end

	net.Start("Fishingmod:BuyBait")
	net.WriteString(name)
	net.SendToServer()
end

local function friedToPhrase(number)
	if number == 0 then
		return "cooking_none"
	elseif number < 200 then
		return "cooking_rare"
	elseif number < 300 then
		return "cooking_medium_rare"
	elseif number < 500 then
		return "cooking_medium"
	elseif number < 600 then
		return "cooking_medium_well"
	elseif number < 700 then
		return "cooking_well_done"
	elseif number < 900 then
		return "cooking_almost_burnt"
	end

	return "cooking_burnt"
end

function fishingmod.getCatchTime(caught)
	local locale = fishingmod.getLocale()
	if caught == 0 then return locale.unknown_date end

	local age = math.max(0, os.time() - caught)
	if age < 60 then return string.format(locale.caught_seconds, age) end
	if age < 3600 then return string.format(locale.caught_minutes, math.floor(age / 60)) end
	if age < 86400 then return string.format(locale.caught_hours, math.floor(age / 3600)) end
	return string.format(locale.caught_days, math.floor(age / 86400))
end

function fishingmod.getCatchText(data)
	local locale = fishingmod.getLocale()
	local time = fishingmod.getCatchTime(data.caught)
	if data.locale == locale and data.catchTime == time then return data.text end

	data.cooked = locale[friedToPhrase(data.fried or 0)]
	local owner = data.owner ~= "" and data.owner or locale.unknown_owner
	local value = isnumber(data.value) and data.value ~= 0 and fishingmod.formatMoney(data.value) or "????"
	data.text = string.format(locale.catch_info, fishingmod.getCatchName(data.friendly), data.cooked, owner, time)
	data.saleText = string.format(locale.sell_catch, value)
	data.catchTime = time
	data.locale = locale
	return data.text
end

net.Receive("Fishingmod:BaitPrices", function()
	local name = net.ReadString()
	local multiplier = net.ReadFloat()
	if not fishingmod.BaitTable[name] then return end
	fishingmod.BaitTable[name].multiplier = multiplier
	if fishingmod.UpdateSales then fishingmod.UpdateSales() end
end)


local FishingPlayerData = {}
FishingPlayerData.__index = FishingPlayerData
function FishingPlayerData:Update(data, init)
	table.Merge(self, data)

	local level = fishingmod.ExpToLevel(data.exp)
	if level ~= 0 and level ~= self.level and not init then
		local pl = Player(self.id)
		if pl:IsValid() then
			pl:EmitSound("ambient/levels/canals/windchime2.wav", 100, 200)
		end
	end
	self.level = level

	self.percent = fishingmod.PercentToNextLevel(data.exp)
	self.expleft = fishingmod.ExpLeft(data.exp)
end

local PLAYER = FindMetaTable("Player")
function PLAYER:FishingData()
	return fishingmod.PlayerData[self:UserID()]
end

net.Receive("Fishingmod:Player", function()
	local id = net.ReadUInt(16)

	local init = net.ReadBool()

	local data = fishingmod.PlayerData[id]
	if not data then
		data = setmetatable({id = id}, FishingPlayerData)
		fishingmod.PlayerData[id] = data
	end

	data:Update({
		exp = net.ReadInt(32),
		catches = net.ReadInt(32),
		money = net.ReadInt(32),
		length = net.ReadInt(8),
		reel_speed = net.ReadInt(8),
		string_length = net.ReadInt(16),
		force = net.ReadInt(16),
	}, init)
end)


net.Receive("Fishingmod:Catch", function()
	local catchid = net.ReadUInt(16)

	local friendly = net.ReadString()
	local caught = net.ReadUInt(32)
	local ownerid = net.ReadUInt(32)
	local owner = net.ReadString()
	local fried = net.ReadInt(16)
	local value = net.ReadInt(32)
	local size = net.ReadFloat()
	local scale = net.ReadFloat()

	local data = {
		friendly = friendly,
		caught = caught,
		ownerid = ownerid,
		owner = owner,
		fried = fried,
		value = value,
		size = size ~= 0 and size or nil,
		scale = scale ~= 1 and scale or nil,
	}

	fishingmod.getCatchText(data)
	fishingmod.InfoTable.Catch[catchid] = data
end)

net.Receive("Fishingmod:CatchKeep", function()
	local keep = {}

	while true do
		local catchid = net.ReadUInt(16)
		if catchid == 0 then break end
		keep[catchid] = true
	end

	local registry = fishingmod.InfoTable.Catch
	for catchid, data in pairs(registry) do
		if not keep[catchid] then
			registry[catchid] = nil
		end
	end
end)

local ENTITY = FindMetaTable("Entity")
function ENTITY:CatchData()
	local catchid = self:GetNWInt("fishingmod catch", 0)
	if catchid ~= 0 then
		return fishingmod.InfoTable.Catch[catchid]
	end
end

