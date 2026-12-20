-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_skins.lua
local modelMatCache = {}

-- GetMaterials checks files (can cause small lag when many active weapons)
function SH_EASYSKINS.GetModelMaterials(model, class, isViewModel)

	-- for workarounds
	if class ~= nil then
		local vmMats, wmMats = SH_EASYSKINS.WeaponWorkaroundMaterials(class)
		if vmMats ~= nil and wmMats ~= nil then
			return isViewModel and vmMats or wmMats
		end
	end

	local modelPath = model:GetModel()

	if !modelMatCache[modelPath] then
		modelMatCache[modelPath] = model:GetMaterials()
	end

	return modelMatCache[modelPath]

end

function SH_EASYSKINS.GetAllowedIndexesForMaterialChange(model, wep, isViewModel, class, whitelist)
	
	local cacheID = isViewModel and 1 or 2

	-- setup a cache for performance + we want to be able to invalidate these indexes to show instant updates
	if wep and wep.__indexCache and wep.__indexCache[cacheID] and !wep.__invalidateIndexes[cacheID] then
		return wep.__indexCache[cacheID]
	end

	local modelMats = SH_EASYSKINS.GetModelMaterials(model)
	local indexes = {}

	for i=1, #modelMats do
		local mat = modelMats[i]
		if whitelist != 'error' && !whitelist[mat] then continue end
		table.insert(indexes,i-1)
	end
	
	if wep then
		wep.__indexCache = wep.__indexCache or {}
		wep.__indexCache[cacheID] = indexes
		wep.__invalidateIndexes = wep.__invalidateIndexes or {}
		wep.__invalidateIndexes[cacheID] = false
	end

	return indexes
	
end

function SH_EASYSKINS.ApplySkinToModel(model, material, wep, isViewModel, class, whitelist)
	if !whitelist then return end
	if !IsValid(model,wep) then return end

	local indexes = SH_EASYSKINS.GetAllowedIndexesForMaterialChange(model, wep, isViewModel, class, whitelist)

	-- reset any prev set materials
	model:SetSubMaterial()
	
	for i=1, #indexes do
		
		local index = indexes[i]
		model:SetSubMaterial(index,material)
	end
end
