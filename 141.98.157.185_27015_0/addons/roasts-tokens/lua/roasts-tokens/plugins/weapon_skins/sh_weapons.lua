-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_weapons.lua
-- [[ CREATED BY ZOMBIE EXTINGUISHER ]]
local precachedWeapons = {}

function CL_EASYSKINS.PrecacheWeaponModels(weaponList)
	
	for cat, weps in pairs(weaponList) do

		for i=1, #weps do
			
			local wep = weps[i]
			
			if precachedWeapons[wep.class] then continue end 
			
			local vm, wm = SH_EASYSKINS.GetWeaponModels(wep.class)
					
			if isstring(vm) and util.IsValidModel(vm) then
			
				local vmEnt = ClientsideModel( vm, RENDERGROUP_BOTH )	
			
				SafeRemoveEntity(vmEnt)
				
			end
			
			if isstring(wm) and util.IsValidModel(wm) then
									
				local wmEnt = ClientsideModel( wm, RENDERGROUP_BOTH )
				
				SafeRemoveEntity(wmEnt)
				
			end
			
			precachedWeapons[wep.class] = true
			
		end
	
	end
	
end

local weaponList = nil

local function FillWeaponList()
	
	local regWeps = list.Get("Weapon") -- regWep: Category, ClassName, PrintName, Spawnable
	table.Add(regWeps,SH_EASYSKINS.EXTRASELECTABLEWEAPONS)
	
	weaponList = {}
	
	for _,regWep in pairs(regWeps) do
	
		-- don't add bases to the list
		if !regWep.ForceInList and string.find( regWep.ClassName, "base" ) ~= nil or #regWep.Category == 0 then
			continue
		end
		
		weaponList[regWep.Category] = weaponList[regWep.Category] or {}
		
		-- some weapons like #GMOD_Toolgun need to be translated
		local translatedName = CLIENT and language.GetPhrase(regWep.PrintName) or regWep.PrintName
		
		-- for TTT weapons
		if LANG ~= nil and istable(LANG) and LANG.GetTranslation ~= nil then

			-- bug where TTT lang isn't loaded yet
			if !LANG.__initialized then 
				LANG.Init()
				LANG.__initialized = true
			end
		
			local tttTranslation = LANG.GetRawTranslation(translatedName)
			if tttTranslation ~= nil then
				translatedName = tttTranslation
			end
			
		end
		
		-- mark if weapon needs workaround or not
		if SH_EASYSKINS.WeaponNeedsWorkaround(regWep) then
			-- cache result
			SH_EASYSKINS.WeaponWorkaroundModels(regWep.ClassName)
		end
		
		table.insert( weaponList[regWep.Category], { class = regWep.ClassName, name = translatedName } )
		
		-- precache weapon models serverside 
		if SERVER then
			local vm, wm = SH_EASYSKINS.GetWeaponModels(regWep.ClassName)
			
			if vm ~= nil and isstring(vm) then
				util.PrecacheModel(vm)
			end
			
			if vm ~= nil and isstring(wm) then
				util.PrecacheModel(wm)
			end  
		end  
	end
	
	-- precache weapon models clientside 
	if CLIENT then
		CL_EASYSKINS.PrecacheWeaponModels(weaponList)
	end
	 
end 
hook.Add("Initialize","sh_easyskins_FillWeaponList",FillWeaponList)

function SH_EASYSKINS.GetWeaponList()
	
	if weaponList == nil then 
		FillWeaponList()
	end
	
	return weaponList
	
end

function SH_EASYSKINS.GetWeaponInfo(class)

	if weaponList == nil then 
		FillWeaponList()
	end
	
	for cat,weaponTbl in pairs(weaponList) do 
		
		for i=1,#weaponTbl do
		
			local weaponInfo = weaponTbl[i]
			
			if weaponInfo.class == class then
				return weaponInfo
			end
		
		end
	
	end
	
	-- error("Weapon info for class <"..class.."> not found!")
	
end

local weaponModelCache = {}

function SH_EASYSKINS.GetWeaponModels(class)

	local modelCache = weaponModelCache[class]

	-- check cache
	if modelCache ~= nil then
		return modelCache.vm, modelCache.wm
	end

	local weapon = weapons.Get(class)
	local viewModel,worldModel = "", ""
	
	if weapon ~= nil then
		
		-- workaround weapons
		local workaroundVM, workaroundWM = SH_EASYSKINS.WeaponWorkaroundModels(class)
		if workaroundVM ~= nil then
		
			-- save in cache
			weaponModelCache[class] = {
				vm = workaroundVM,
				wm = workaroundWM
			} 
	
			return workaroundVM, workaroundWM
			
		end
		
		if weapon.WM ~= nil then 
			worldModel = weapon.WM
		elseif weapon.WorldModel ~= nil then
			worldModel = weapon.WorldModel
		end
		
		if weapon.VM ~= nil then
			viewModel = weapon.VM
		elseif weapon.ViewModel ~= nil then
			viewModel = weapon.ViewModel
		end
		
	elseif SH_EASYSKINS.NONLINKEDMODELS[class] ~= nil then
		
		local nonLinkedModel = SH_EASYSKINS.NONLINKEDMODELS[class]
		
		worldModel = nonLinkedModel.WorldModel
		viewModel = nonLinkedModel.ViewModel
		
	end
	
	-- save in cache
	weaponModelCache[class] = {
		vm = viewModel,
		wm = worldModel
	}
	
	return viewModel,worldModel

end
