-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/vehicles/sh_gokart.lua
Cloud.Vehicles.KartModel = "models/cg/gokart/gokart.mdl"
Cloud.Vehicles.KartBodygroups = {"front", "rear", "roof", "sides"}
Cloud.Vehicles.KartParts = {
	{id = "race", name = "Race Wings", price = 10000000, bodygroups = {front = 1, rear = 1}},
	{id = "sky", name = "Sky Wing", price = 10000000, bodygroups = {roof = 1}},
	{id = "brawler", name = "Brawler Bars", price = 10000000, bodygroups = {front = 2, sides = 1}},
	{id = "passenger", name = "Passenger Seat", price = 25000000, bodygroups = {rear = 2}},
}

local partsById = {}
for _, part in ipairs(Cloud.Vehicles.KartParts) do
	partsById[part.id] = part
end

function Cloud.Vehicles.GetKartPart(id)
	return partsById[id]
end

function Cloud.Vehicles.KartPartsClash(a, b)
	local partA, partB = partsById[a], partsById[b]
	if a == b or not partA or not partB then return false end
	for group in pairs(partA.bodygroups) do
		if partB.bodygroups[group] then return true end
	end
	return false
end

local function setBodygroup(ent, group, value)
	local index = ent:FindBodygroupByName(group)
	if index >= 0 then
		ent:SetBodygroup(index, value)
	end
end

function Cloud.Vehicles.ApplyKartBodygroups(ent, parts)
	for _, group in ipairs(Cloud.Vehicles.KartBodygroups) do
		setBodygroup(ent, group, 0)
	end
	for id, equipped in pairs(parts or {}) do
		local part = partsById[id]
		if equipped and part then
			for group, value in pairs(part.bodygroups) do
				setBodygroup(ent, group, value)
			end
		end
	end
end

sound.Add({name = "Cloud.Gokart.EngineStart", channel = CHAN_STATIC, volume = 1, level = 80, sound = "vehicles/airboat/fan_motor_start1.wav"})
sound.Add({name = "Cloud.Gokart.EngineStop", channel = CHAN_STATIC, volume = 1, level = 80, sound = "vehicles/airboat/fan_motor_shut_off1.wav"})

list.Set("Vehicles", "cg_gokart", {
	Name = "Go-Kart",
	Class = "prop_vehicle_jeep",
	Category = "Cloud Gaming",
	Model = Cloud.Vehicles.KartModel,
	KeyValues = {vehiclescript = "scripts/vehicles/cg_gokart.txt"},
})

