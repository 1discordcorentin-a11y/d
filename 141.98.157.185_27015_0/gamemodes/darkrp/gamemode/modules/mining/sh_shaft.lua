-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mining/sh_shaft.lua
Mining.Shaft = {
	States = {Idle = 0, Opening = 1, Down = 2, Mining = 3, Up = 4},
	OpenSeconds = 1.5,
	DownSeconds = 5,
	MineSeconds = 65,
	UpSeconds = 5,
	RetrySeconds = 25,
	OresPerTrip = 3,
	MaxItems = 25,
	MaxPerPlayer = 1,
	RockRange = 400,
	FuelItem = "coal_ore",
	MaxFuel = 20,
	TripsPerCoal = 1,
	Scale = 0.75,
	HullMins = Vector(-136, -53, 0),
	HullMaxs = Vector(53, 53, 142),
	BinOffset = Vector(125, 0, 0),
	TipSeconds = 1.4,
	TipDegrees = 110,
	TipPivot = 15,
	BoilerOffset = Vector(57, 124, 0),
	BoilerAngle = Angle(0, 0, 0),
	BoilerStack = Vector(-52, 99, 155),
	BoilerFire = Vector(-6, 31, 22),
	BinPieces = 36,
	BinFullOre = 750,
	BinPieceScale = 0.4,
	BinContentsVar = "Mining.Bin.Contents",
	TripVar = "Mining.Shaft.Trip",
	CartSkins = {
		[Loot.COMMON] = 2,
		[Loot.UNCOMMON] = 3,
		[Loot.RARE] = 4,
		[Loot.EPIC] = 4,
	},
}

Fishing.Power.HackableClasses.mining_shaft = true

function Mining.Shaft.IsNearRock(pos)
	local range = Mining.Shaft.RockRange * Mining.Shaft.RockRange
	for _, rock in ipairs(ents.FindByClass("mining_rock")) do
		if rock:GetPos():DistToSqr(pos) <= range then
			return true
		end
	end
	return false
end

function Mining.Shaft.GetDropPos(ply)
	local tr = util.TraceLine({
		start = ply:EyePos(),
		endpos = ply:EyePos() + ply:GetAimVector() * 150,
		filter = ply,
	})
	return tr.HitPos + Vector(0, 0, 10)
end

function Mining.Shaft.EncodeContents(storedItems)
	local totals = {}
	for _, item in pairs(storedItems) do
		local class = item:GetClass()
		totals[class] = (totals[class] or 0) + item:GetAmount()
	end

	local classes = table.GetKeys(totals)
	table.sort(classes)
	local parts = {}
	for _, class in ipairs(classes) do
		table.insert(parts, class .. "=" .. totals[class])
	end
	return table.concat(parts, ",")
end

function Mining.Shaft.DecodeContents(str)
	local entries = {}
	for class, amount in string.gmatch(str or "", "([%w_]+)=(%d+)") do
		if Mining.OreItems[class] then
			table.insert(entries, {class = class, amount = tonumber(amount)})
		end
	end
	return entries
end

function Mining.Shaft.GetBinPieces(entries)
	local total = 0
	for _, entry in ipairs(entries) do
		total = total + entry.amount
	end
	if total <= 0 then return {} end

	local maxPieces = Mining.Shaft.BinPieces
	local pieces = math.Clamp(math.ceil(maxPieces * math.sqrt(math.min(total, Mining.Shaft.BinFullOre) / Mining.Shaft.BinFullOre)), #entries, maxPieces)

	local allocated, remainders = {}, {}
	local used = 0
	for i, entry in ipairs(entries) do
		local share = (pieces - #entries) * entry.amount / total
		allocated[i] = 1 + math.floor(share)
		remainders[i] = share - math.floor(share)
		used = used + allocated[i]
	end

	local order = {}
	for i in ipairs(entries) do order[i] = i end
	table.sort(order, function(a, b) return remainders[a] > remainders[b] end)
	for k = 1, pieces - used do
		local i = order[(k - 1) % #order + 1]
		allocated[i] = allocated[i] + 1
	end

	local placed = {}
	for i, entry in ipairs(entries) do
		for k = 1, allocated[i] do
			table.insert(placed, {class = entry.class, key = (k - 0.5) / allocated[i], index = i})
		end
	end
	table.sort(placed, function(a, b)
		if a.key == b.key then return a.index < b.index end
		return a.key < b.key
	end)

	local classes = {}
	for i, piece in ipairs(placed) do
		classes[i] = piece.class
	end
	return classes
end

Inventory.RegisterItem({
	Name = "Mine Shaft",
	Description = "A deployable mine shaft that mines ore over time. Place it near mining rocks. Requires Mining Level " .. Mining.Levels.ShaftLevel .. ".",
	Class = "mining_shaft",
	Model = "models/cg/mine_shaft/mine_shaft.mdl",
	Stackable = false,
	Entity = "mining_shaft",
	Rarity = Loot.EPIC,
	Base = "base_commodity",
	CountClass = "mining_shaft",
	BlockRemove = true,
	ShouldSave = true,
	CanDrop = function(self, ply)
		local maxShafts = Mining.Shaft.MaxPerPlayer
		if SERVER then
			if ply:GetCount("mining_shaft") >= maxShafts then
				Cloud.Message.Send(ply, "You can only have " .. maxShafts .. " mine shaft deployed.", Mining.MessageID)
				return false
			end
			if not Mining.Shaft.IsNearRock(Mining.Shaft.GetDropPos(ply)) then
				Cloud.Message.Send(ply, "Your mine shaft needs to be placed near mining rocks.", Mining.MessageID)
				net.Start("Inventory.FailDrop")
				net.Send(ply)
				return false
			end
			return true
		end
		for _, ent in ipairs(ents.FindByClass("mining_shaft")) do
			if IsValid(ent) and ent.CPPIGetOwner and ent:CPPIGetOwner() == ply then
				return false
			end
		end
		return true
	end,
	Spawn = function(self, ply)
		local ent = ents.Create(self.Entity)
		if not IsValid(ent) then return end
		ent:SetPos(Mining.Shaft.GetDropPos(ply))
		ent:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
		ent:Spawn()
		ent.ItemClass = self.Class
		ent.CountClass = self.CountClass
		ent.CreatedAt = self.CreatedAt
		return ent
	end,
})

Crafting.RegisterRecipe("mining_shaft", {
	["junk"] = 20,
	["microchip"] = 2,
	["bronze_ore"] = 25,
	["copper_ore"] = 20,
	["silver_ore"] = 10,
	["gold_ore"] = 5,
}, "Mine Shaft", "Mines ore automatically over time. Needs mining rocks nearby. Requires Mining Level " .. Mining.Levels.ShaftLevel .. ".", "mining_shaft", "mining_shaft", "models/cg/mine_shaft/mine_shaft.mdl", "Entities", {
	Text = "Requires Mining Level " .. Mining.Levels.ShaftLevel,
	Message = "You need Mining Level " .. Mining.Levels.ShaftLevel .. " to craft this.",
	CanCraft = function(ply)
		return Mining.Levels.GetLevel(ply) >= Mining.Levels.ShaftLevel
	end,
})

