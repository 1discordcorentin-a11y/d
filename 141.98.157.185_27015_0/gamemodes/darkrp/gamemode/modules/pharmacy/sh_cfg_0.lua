-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/pharmacy/sh_cfg.lua
--[[
	Pharmacy facility — economy + optional map-placed machines.
	Pharmacists buy grow beds from F4 only; strain mixer (pharmacy_processor) and packager are map / admin spawn — use AutoSpawn or hammer.
]]
Pharmacy = Pharmacy or {}

Pharmacy.LegalSellMult = 0.75
Pharmacy.RaidDuration = 300
Pharmacy.RaidProcessBonus = 1.35
Pharmacy.SupplyDecayInterval = 60
Pharmacy.SupplyDecayFactor = 0.96
Pharmacy.SupplyPerMedicOunce = 2.2
Pharmacy.MaxBlackMarketDiscount = 0.22

-- Weed sell: (dynamic legal unit * strain mult + matching plant seed price) * (1 + this). Plant $ from Farming.Plants via PlantToStrain.
Pharmacy.WeedPlantSellBonus = 0.1

-- Output strain id (matches PHARMACY_STRAINS / weed item Variations in _weed.lua) from farming plant class
Pharmacy.PlantToStrain = {
	wheat_plant = "dust_bowl",
	potato_plant = "mash_crash",
	rice_plant = "white_static",
	sugar_plant = "caramel_kush",
	cranberries = "red_bite",
	raspberries = "pink_riot",
	mutated_plant = "glitchleaf",
	goji_berries = "dragon_vein",
	acai_berries = "midnight_pulse",
}

function Pharmacy.IsUnpackagedWeedClass(class)
	if !class then return false end
	if class == "weed" then return true end
	return Pharmacy.StrainVariations and Pharmacy.StrainVariations[class] ~= nil
end

-- Loose oz only (inventory entity weed). Bags/bricks reuse strain class strings — do not count as unpackaged.
function Pharmacy.IsUnpackagedWeedOunceItem(it)
	if !it or it:GetAmount() <= 0 then return false end
	if it:GetEntity() != "weed" then return false end
	return Pharmacy.IsUnpackagedWeedClass(it:GetClass())
end

-- Strain mixer: plain pharmacy oz only (not already-strained loose weed, not mis-keyed rows).
function Pharmacy.IsPlainWeedOunceItem(it)
	if !it or it:GetAmount() <= 0 then return false end
	if it:GetEntity() != "weed" then return false end
	return it:GetClass() == "weed"
end

-- Inventory rows may be keyed by slot number or string (e.g. JSON); always resolve both.
function Pharmacy.GetInvSlotItem(inv, slotNum)
	if !inv or slotNum == nil then return nil end
	return inv[slotNum] or inv[tostring(slotNum)]
end

--[[
	Pharmacist sells plain weed at a map-spawned npc_collector — Pharmacy.SellPlainWeedOunces.
	Raids: non-CP using pharmacy_processor or pharmacy_packager triggers Pharmacy.TriggerRaid.
	Optional AutoSpawn for mixer + packager (grow bed from F4):
	{ class = "pharmacy_processor", pos = Vector(...), ang = Angle(...) },
	{ class = "pharmacy_packager", pos = Vector(...), ang = Angle(...) },
	{ class = "npc_collector", pos = Vector(...), ang = Angle(...), model = "models/player/police.mdl", pharmacy_collector = true },
]]
Pharmacy.AutoSpawn = {
	{
		class = "pharmacy_processor",
		pos = Vector(7232.770996, -6468.267090, -279.488373),
		ang = Angle(0.326, 90.694, -0.429),
		frozen = true,
		no_physgun = true,
		non_pharmacy = true,
	},
	{
		class = "pharmacy_packager",
		pos = Vector(7286.886230, -6584.840332, -303.359344),
		ang = Angle(0.000, -40.597, 0.000),
		frozen = true,
		no_physgun = true,
		non_pharmacy = true,
	},
	{
		class = "pharmacy_processor",
		pos = Vector(2036.093750, 3712.062500, -161.000000),
		ang = Angle(0.000, -70.334, 0.000),
		frozen = true,
		no_physgun = true,
	},
	{
		class = "pharmacy_plastic_machine",
		pos = Vector(2061.281250, 3601.406250, -178.750000),
		ang = Angle(0.000, 165.833, 0.000),
		frozen = true,
		no_physgun = true,
	},
	{
		class = "npc_collector",
		pos = Vector(2520.500000, 4192.250000, -195.968750),
		ang = Angle(0.000, -91.307, 0.000),
		pharmacy_collector = true,
		frozen = true,
		no_physgun = true,
	},
}

function Pharmacy.NormalizeSellWeedKey(class)
	if !class or class == "" then return "weed" end
	if class == "weed" or class == "weed_pack" or class == "weed_brick" then return "weed" end
	return class
end

function Pharmacy.GetDispensaryDynamicBaseUnits()
	local legal = Pharmacy.LegalSellMult or 0.75
	local packedUnit = Prices.CPEffectedPrice("weed") * legal
	local looseUnit = packedUnit * 0.85
	return packedUnit, looseUnit
end

-- Strained weed pricing does not use a per-strain mult; spread vs plain weed is from linked Farming.Plants price + WeedPlantSellBonus only.
-- Kept for mayor vault helpers (always 1) so call sites stay obvious.
function Pharmacy.GetStrainMultiplier(strainKey)
	return 1
end

function Pharmacy.GetStrainPlantPriceByNormalizedKey(normKey)
	if normKey == "weed" or !normKey then return 0 end
	if !Pharmacy.PlantToStrain or !Farming or !Farming.Plants then return 0 end
	for plantClass, sid in pairs(Pharmacy.PlantToStrain) do
		if sid == normKey then
			local p = Farming.Plants[plantClass]
			if p and isnumber(p.price) then return p.price end
			return 0
		end
	end
	return 0
end

function Pharmacy.ComputeWeedSellWithPlantBonus(oldPerOzUnit, normStrainKey)
	local plant = Pharmacy.GetStrainPlantPriceByNormalizedKey(normStrainKey)
	local b = Pharmacy.WeedPlantSellBonus or 0.1
	return math.Round((oldPerOzUnit + plant) * (1 + b))
end

-- Per-oz loose/packed from given dynamic bases (dispensary uses GetDispensaryDynamicBaseUnits; street uses CP weed * dealer preset).
function Pharmacy.GetStrainUnitPricesFromBase(weedKey, packedBasePerOz, looseBasePerOz)
	local k = Pharmacy.NormalizeSellWeedKey(weedKey)
	return Pharmacy.ComputeWeedSellWithPlantBonus(looseBasePerOz, k), Pharmacy.ComputeWeedSellWithPlantBonus(packedBasePerOz, k)
end

-- Dispensary $/oz (client + server).
function Pharmacy.GetStrainUnitPrices(weedKey)
	local packedUnit, looseUnit = Pharmacy.GetDispensaryDynamicBaseUnits()
	return Pharmacy.GetStrainUnitPricesFromBase(weedKey, packedUnit, looseUnit)
end

