-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_load.lua
Tokens.Skins = Tokens.Skins || {Exists={}, Invalid={}}

SH_EASYSKINS = {}
CL_EASYSKINS = {}

Tokens.Skins.All = {}
local function AddSkin(class, tbl)
	if !Tokens.Skins.All[class] then
		Tokens.Skins.All[class] = {}
	end

	for k, v in pairs(Tokens.Skins.All[class]) do
		if v.id == tbl.id then 
			return 
		end
	end

	table.insert(Tokens.Skins.All[class], tbl)
end
Tokens.Skins.Add = AddSkin

Tokens.Skins.Rarities = {
	'blue',
	'purple',
	'pink',
	'red',
	'yellow'
}

Tokens.Skins.NameToRarities = {
	['Metal'] = 'blue',
	['Grass'] = 'blue',
	['Stainless Wood'] = 'blue',
	['Wood'] = 'blue',
	['Woodstock'] = 'blue',
	['Brick'] = 'blue',

	['Hazard'] = 'purple',
	['Desert Storm'] = 'purple',
	['Rust'] = 'purple',
	['Minimalist'] = 'purple',
	['Money Shot'] = 'purple',
	['News'] = 'purple',
	['Blue'] = 'purple',
	['Green'] = 'purple',
	['Red'] = 'purple',
	['Checkerboard'] = 'purple',
	['Boreal Forest'] = 'purple',

	['Wireframe'] = 'pink',
	['Construction'] = 'pink',
	['Flora'] = 'pink',
	['Ghost'] = 'pink',
	['Blood'] = 'pink',
	['Crimson'] = 'pink',
	['Craze'] = 'pink',
	['Bacon'] = 'pink',
	['Graffiti'] = 'pink',
	['Comic'] = 'pink',
	['Mosaic'] = 'pink',

	['Skullz'] = 'red',
	['Cosmic'] = 'red',
	['Jedi'] = 'red',
	['Rainbow Safari'] = 'red',
	['Weed'] = 'red',
	['Cyborg'] = 'red',
	['Blitz'] = 'red',
	['UwU'] = 'red',

	['Dragon'] = 'yellow',
	['404'] = 'yellow',
	['Dark Pulse'] = 'yellow',
	['Black Hole'] = 'yellow',
	['Blue Wave'] = 'yellow',
	['Burn'] = 'yellow',
	['Dark Matter'] = 'yellow',
}

Tokens.Skins.IDToRarity = {}

Tokens.IncludeSH("sh_cfg_skins.lua")
Tokens.IncludeSH("sh_cfg.lua")
Tokens.IncludeSH("sh_cases.lua")

Dev.Command('count_skins', function()
	local count = 0
	for k, v in pairs(Tokens.Skins.All) do
		count = count + table.Count(v)
	end
	print('Skins: ', count)
	print('Classes: ', table.Count(Tokens.Skins.All))
end)

//Tokens.CFG.AddCategory("Skins")

Tokens.Skins.Items = {}
local function Create(tbl)
	tbl.save = true
	tbl.canSell = false
	tbl.IsWeaponSkin = true
    tbl.category = "Skins"
	tbl.noSale = true
	tbl.hidden = true
	tbl.description = "A permanent weapon skin that can be applied to its respective weapon."

	if SERVER then
		tbl.onSell = function(ply) 
			Tokens.Skins.Remove(ply, tbl.id)
		end
	end

	Tokens.Skins.Exists[tbl.id] = true

	local ITEM = Tokens.CFG.CreateItem(tbl)
	function ITEM:GetSwep()
		return tbl.class
	end
	return ITEM
end

local function Buy(data, class)
	return function(ply) 
		local class_id = Tokens.Skins.GetClassID(class)
		local skin_id = Tokens.Skins.GetIDByName(class, data.id)

		if !ply.WeaponSkins then
			ply.WeaponSkins = {}
		end

		if !ply.WeaponSkins[class_id] then
			ply.WeaponSkins[class_id] = {}
		end

		table.insert(ply.WeaponSkins[class_id], skin_id)
	end
end

local function Load()
	for class, skins in pairs(Tokens.Skins.All) do
		local wep = weapons.Get(class)
		for id, data in pairs(skins) do
			local tbl = {
				id = data.id,
				name = wep.PrintName .. ' | ' .. data.name,
				price = data.price || 100,
				class = class,
				model = wep && wep.WorldModel || 'models/props_borealis/bluebarrel001.mdl',
				canSell = false,
				only_rp_cash = data.only_rp_cash
			}

			if data.caseItem then
				tbl.hidden = true
				tbl.noSale = true
			end

			table.insert(Tokens.Skins.Items, Create(tbl))

			if CLIENT then
				local mat = Material(data.material)
				if !mat || mat:IsError() then
					Tokens.Skins.Invalid[data.material] = true
				end
			end
		end
	end

	for _, item in pairs(Tokens.Skins.Items) do
		Tokens.CFG.AddItem(item)
		if SERVER then
			Tokens.DefineItem(item) 
		end
	end
end
hook.Add('InitPostEntity', 'Skins.LoadItems', Load) 


Tokens.IncludeSH("sh_settings.lua")

Tokens.IncludeSH("sh_net.lua")
Tokens.IncludeSH("sh_weapons.lua")
Tokens.IncludeSH("sh_skins.lua")
Tokens.IncludeSH("sh_materials.lua")
Tokens.IncludeSH("sh_workarounds.lua")
Tokens.IncludeSH("sh_skins.lua")

Tokens.IncludeCL("cl_skins.lua")
Tokens.IncludeCL("cl_verify.lua")

if Cloud.TestMode then
	Tokens.IncludeCL("cl_creator.lua")
end

Tokens.IncludeSH("sh_custom_case.lua")
Tokens.IncludeCL("cl_case_creator.lua")
Tokens.IncludeSV("sv_custom_case.lua")

Tokens.IncludeSV("sv_skins.lua")
Tokens.IncludeSV("sv_verify.lua")
