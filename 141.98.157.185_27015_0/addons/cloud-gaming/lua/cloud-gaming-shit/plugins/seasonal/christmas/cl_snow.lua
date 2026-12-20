-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_snow.lua
Christmas = Christmas || {}

local SNOW = {
	[Cloud.MapName] = {
		["additionaldevtextures/dev_surface_yellow"] = "realworldtextures/newer/1/snow_1_01",
		["ajacks/ajacks_10"] = "realworldtextures/newer/1/snow_1_01",
		["blend/blend_conf_dirtgrass"] = "realworldtextures/newer/0/snow_0_01",
		["bloodgulchv3/metal_base/metal_floor_01"] = "realworldtextures/newer/1/snow_1_01",
		["brush/slasher/roof/slate_roof_tiles"] = "realworldtextures/newer/1/snow_1_01",
		["cloudsquare/quarry_ground"] = "realworldtextures/newer/0/snow_0_01",
		["concrete/concreteceiling001a"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concreteceiling003a"] = "realworldtextures/newer/0/snow_0_01",
		["concrete/concretefloor014a"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor023a"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor024a"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor036a"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/milwall005"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/prodflrb"] = "realworldtextures/newer/0/snow_0_01",
		["cs_havana/ground01grass"] = "concrete/offflrasnow",
		["cs_havana/white"] = "realworldtextures/newer/1/snow_1_01",
		["cs_havana/woodf01"] = "realworldtextures/newer/1/snow_1_01",
		["gm_construct/flatgrass"] = "realworldtextures/newer/0/snow_0_01",
		["gm_construct/grass-sand_13"] = "realworldtextures/newer/0/snow_0_01",
		["blend/blend_conf_dirtgrass_wvt_patch"] = "realworldtextures/newer/0/snow_0_01",
		["cliff3/bigsand1_-4084_-9753_-51"] = "realworldtextures/newer/0/snow_0_01",
		["cliff3/bigsand1_2896_-4667_-118"] = "realworldtextures/newer/0/snow_0_01",
		["cliff3/bigsand1_2914_-4814_10"] = "realworldtextures/newer/0/snow_0_01",
		["cliff3/bigsand1_4416_-1664_-96"] = "realworldtextures/newer/0/snow_0_01",
		["cliff3/bigsand1_6499_-5072_-259"] = "realworldtextures/newer/0/snow_0_01",
		["cliff3/bigsand1_wvt_patch"] = "realworldtextures/newer/0/snow_0_01",
		["concrete/concretefloor005a_-1205_656_-96"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor005a_-1905_-1568_102"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor005a_-196_928_-576"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor005a_-198_-580_-660"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor005a_-2053_703_120"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor005a_-2831_-1408_-125"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor005a_2656_3245_-136"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028a_-2000_-5152_120"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028a_2656_3245_-136"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028a_2706_-1563_-136"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028a_4416_-1664_-96"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028a_4976_1759_-136"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028c_-1205_656_-96"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_-1905_-1568_102"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_-2000_-5152_120"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_-2053_703_120"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_-3628_2919_-136"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_-4084_-9753_-51"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028c_1007_-926_-136"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_1152_7040_32"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_1280_6144_-136"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_2555_-5132_-158"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028c_2656_3245_-136"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_2706_-1563_-136"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_276_-6314_-89"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor028c_2896_-4667_-118"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028c_2914_-4814_10"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/concretefloor028c_4976_1759_-136"] = "concrete/concretefloor028c_snow",
		["concrete/concretefloor038c_2656_3245_-136"] = "realworldtextures/newer/1/snow_1_01",
		["concrete/roadparkinglot_276_-6314_-89"] = "realworldtextures/newer/1/snow_1_01",
		["contagion/roofing/roof_shingle01b_sheet_-4084_-9753_-51"] = "realworldtextures/newer/1/snow_1_01",
		["contagion/roofing/roof_shingle01b_sheet_2555_-5132_-158"] = "realworldtextures/newer/1/snow_1_01",
		["contagion/roofing/roof_shingle01b_sheet_276_-6314_-89"] = "realworldtextures/newer/1/snow_1_01",
		["cs_assault/pavement001a_-1905_-1568_102"] = "realworldtextures/newer/1/snow_1_01",
		["cs_assault/pavement001a_-2831_-1408_-125"] = "realworldtextures/newer/1/snow_1_01",
		["cs_assault/pavement001a_2914_-4814_10"] = "realworldtextures/newer/1/snow_1_01",
		["cs_assault/pavement001a_4976_1759_-136"] = "concrete/offflrasnow",
		["cs_assault/pavement001a_6499_-5072_-259"] = "realworldtextures/newer/1/snow_1_01",
		["cs_assault/pavement001a_9180_-6924_-238"] = "concrete/offflrasnow",
		["cs_assault/pavement001a_9344_-9728_-101"] = "realworldtextures/newer/1/snow_1_01",
		["cs_italy/cobble03_-1905_-1568_102"] = "realworldtextures/newer/1/snow_1_01",
		["cs_italy/cobble04_2656_3245_-136"] = "concrete/offflrasnow",
		["metal/metalroof005a_2706_-1563_-136"] = "realworldtextures/newer/1/snow_1_01",
		["metal/metalroof005a_276_-6314_-89"] = "realworldtextures/newer/1/snow_1_01",
		["metal/metalroof005a_4416_-1664_-96"] = "realworldtextures/newer/1/snow_1_01",
		["metal/metalroof006a_-1205_656_-96"] = "realworldtextures/newer/1/snow_1_01",
		["metal/metalroof006a_-1905_-1568_102"] = "realworldtextures/newer/1/snow_1_01",
		["metal/metalroof006a_-2831_-1408_-125"] = "realworldtextures/newer/1/snow_1_01",
		["metal/metalroof006a_2656_3245_-136"] = "realworldtextures/newer/1/snow_1_01",
		["metal/metalroof006a_6499_-5072_-259"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_-1205_656_-96"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_-1905_-1568_102"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_-2000_-5152_120"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_-2053_703_120"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_-2831_-1408_-125"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_-3628_2919_-136"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_-4084_-9753_-51"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_1007_-926_-136"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_1152_7040_32"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_1280_6144_-136"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_2555_-5132_-158"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_2656_3245_-136"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_2706_-1563_-136"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_276_-6314_-89"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_2896_-4667_-118"] = "realworldtextures/newer/1/snow_1_01",
		["nature3/road1_4976_1759_-136"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof002a_276_-6314_-89"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004a"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004a_-2000_-5152_120"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004a_-4084_-9753_-51"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004b_2656_3245_-136"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004b_4416_-1664_-96"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004b_4976_1759_-136"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004b_6633_2010_-133"] = "realworldtextures/newer/1/snow_1_01",
		["tile/tileroof004b_9180_-6924_-238"] = "realworldtextures/newer/1/snow_1_01",
		["wood/woodwall009a_276_-6314_-89"] = "realworldtextures/newer/1/snow_1_01",
		["xzertel/cliff2_-2000_-5152_120"] = "realworldtextures/newer/0/snow_0_01",
		["xzertel/cliff2_4976_1759_-136"] = "realworldtextures/newer/0/snow_0_01",
		["xzertel/cliff2_6499_-5072_-259"] = "realworldtextures/newer/0/snow_0_01",
		["xzertel/cliff2_6956_2057_-133"] = "realworldtextures/newer/0/snow_0_01",
		["xzertel/cliff2_9180_-6924_-238"] = "realworldtextures/newer/0/snow_0_01",
		["xzertel/cliff2_9344_-9728_-101"] = "realworldtextures/newer/0/snow_0_01",
		["mazur/gtatallgrassblend"] = "realworldtextures/newer/0/snow_0_01",
		["nature/blenddirtgrass001a"] = "realworldtextures/newer/0/snow_0_01",
		["nature/blendrockgrass004a"] = "realworldtextures/newer/0/snow_0_01",
		["nature/grassfloor002a"] = "concrete/offflrasnow",
		["nature/gravelfloor001a"] = "realworldtextures/newer/1/snow_1_01",
		["plaster/plasterceiling002b"] = "realworldtextures/newer/1/snow_1_01",
		["realworldtextures2/concrete/asphault_blacktop_01"] = "realworldtextures/newer/1/snow_1_01",
		["realworldtextures2/ground/brick_paver_05"] = "realworldtextures2/ground/brick_paver_05_snow",
		["realworldtextures2/roof/roof_02"] = "realworldtextures/newer/1/snow_1_01",
		["wood/milroof001"] = "realworldtextures/newer/1/snow_1_01",
		["wood/woodwall004c"] = "realworldtextures/newer/1/snow_1_01",
	},
}

local SNOW_TINT = Vector(0.72, 0.75, 0.82)

local swapped = {}
local snowed = {}

local function Restore()
	for _, entry in ipairs(swapped) do
		local mat, saved = entry[1], entry[2]
		mat:SetTexture("$basetexture", saved.base)
		if saved.base2 then
			mat:SetTexture("$basetexture2", saved.base2)
		end
		if saved.bump then
			mat:SetTexture("$bumpmap", saved.bump)
		end
		if saved.envTint then
			mat:SetVector("$envmaptint", saved.envTint)
		end
		mat:SetVector("$color", saved.color)
	end
	swapped = {}
	snowed = {}
end

local function Swap(mat, snow)
	local saved = {
		base = mat:GetTexture("$basetexture"),
		base2 = mat:GetString("$basetexture2") && mat:GetTexture("$basetexture2"),
		bump = mat:GetString("$bumpmap") && snow:GetString("$bumpmap") && mat:GetTexture("$bumpmap"),
		envTint = mat:GetString("$envmap") && (mat:GetVector("$envmaptint") || Vector(1, 1, 1)),
		color = mat:GetVector("$color") || Vector(1, 1, 1),
	}
	swapped[#swapped + 1] = {mat, saved}

	local texture = snow:GetTexture("$basetexture")
	mat:SetTexture("$basetexture", texture)
	if saved.base2 then
		mat:SetTexture("$basetexture2", texture)
	end
	if saved.bump then
		mat:SetTexture("$bumpmap", snow:GetTexture("$bumpmap"))
	end
	if saved.envTint then
		mat:SetVector("$envmaptint", vector_origin)
	end
	mat:SetVector("$color", SNOW_TINT)
end

function Christmas.MaterialKey(name)
	return (string.Replace(name:lower(), "\\", "/"):gsub("^maps/[^/]+/", ""))
end

local function ApplySnow()
	local snowMap = SNOW[game.GetMap()]
	if !snowMap then return end

	Restore()
	for _, name in ipairs(game.GetWorld():GetMaterials()) do
		local key = Christmas.MaterialKey(name)
		local target = snowMap[key]
		local snow = target && Material(target)
		if snow && !snow:IsError() then
			Swap(Material(name), snow)
			snowed[key] = true
		end
	end
end

function Christmas.Snowed(texture)
	return next(snowed) != nil && (texture == "**displacement**" || snowed[Christmas.MaterialKey(texture)] == true)
end

hook.Add("InitPostEntity", "Christmas.Snow", ApplySnow)
hook.Add("ShutDown", "Christmas.Snow", Restore)

