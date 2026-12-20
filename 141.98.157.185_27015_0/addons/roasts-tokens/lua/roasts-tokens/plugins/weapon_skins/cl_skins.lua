-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/cl_skins.lua
-- [[ CREATED BY ZOMBIE EXTINGUISHER ]]

/*
	Handling skin requests on viewmodel and worldmodel
	- finding the correct vm and wm
	- applying skins
*/

local cache = {}

function Tokens.Skins.IsEquipped(class, material)
	local data = cache[LocalPlayer()] && cache[LocalPlayer()][class]
	return data && data.material == material
end

local ApplyWorldModelSkin

-- weps that don't work with submaterials
local noSubmaterialSWEPS = {
	["weapon_ttt_ksg"] = true
}

// View Model
local function GetCustomBaseVM( vm, wep )

	-- Workaround weapons
	local workaroundVM = SH_EASYSKINS.WeaponWorkaroundViewModel( vm, wep )
	if workaroundVM ~= nil then
		return workaroundVM
	end

	-- CW2.0
	if wep.CW_VM ~= nil then
		return wep.CW_VM
	end
	
	-- FAS2.0
	if wep.Wep ~= nil then
		return wep.Wep
	end
	
	-- TFA
	if wep.OwnerViewModel ~= nil and wep.MaterialTable_V ~= nil then
	
		local indexes = SH_EASYSKINS.GetAllowedIndexesForMaterialChange(wep.OwnerViewModel)
		
		-- save the old material values
		if wep.MaterialTable_V_COPY == nil then
			wep.MaterialTable_V_COPY = table.Copy(wep.MaterialTable_V)
		end
		
		-- reset any material changes
		wep.MaterialTable_V = table.Copy(wep.MaterialTable_V_COPY)

		return wep.OwnerViewModel		
		
	end
	
	-- Modern Warfare --> they removed compatibility
	-- if wep.VModel ~= nil then
		-- return wep.VModel
	-- end
	//print(weapons.IsBasedOn(wep:GetClass(), "mg_base"))

	-- ARC9
	if wep.ARC9 ~= nil then
		return wep:GetVM()
	end

	return vm
	
end

local arc9_dev_benchgun = GetConVar("arc9_dev_benchgun")

function CL_EASYSKINS.ApplyMaterialToVM(vm, wep, material, whitelist)

	-- Sleek Weapon Base -> calcs zoom in predraw func
	if !wep.SWBWeapon and !wep.ArcCW then
	
		-- override predraw func ( some weapons have custom submaterials set every call )
		wep.PreDrawViewModel = function() end
		
	end
	
	-- ARC9 expects cam.Start3D to be set up in PreDrawViewModel
	if wep.ARC9 then
		wep.PreDrawViewModel = function() 
			if !arc9_dev_benchgun:GetBool() then
				cam.Start3D()
			end
		end
	end
	
	-- SWSC -> clears sub materials every frame
	if wep.IsSWCSWeapon then
		//wep.ApplyWeaponSkin = function() print("called") end
		wep.RemoveWeaponSkin = function() end
	end
	
	-- TFA
	if wep.OwnerViewModel ~= nil and wep.MaterialTable_V ~= nil then
		
		local indexes = SH_EASYSKINS.GetAllowedIndexesForMaterialChange(wep.OwnerViewModel)
		
		for i=1, #indexes do
		
			local index = indexes[i]
			
			-- add the materials in the MaterialTable_V tbl so that TFA will reapply the materials on equip
			wep.MaterialTable_V[index+1] = material
		
		end
		
	end
	
	

	local class = wep:GetClass() or ""

	SH_EASYSKINS.ApplySkinToModel(vm, material, wep, true, class, whitelist)
end

local prevWepSet = nil
local function PreDrawViewModel( vm, ply, wep )
	if IsValid(vm,ply,wep) and !wep.__skinSet then
	-- if IsValid(vm,ply,wep) then
		wep.__skinSet = true

		if ply.CLSkinsDetected then
			vm:SetSubMaterial()
			vm:SetMaterial()
			CL_EASYSKINS.ApplyMaterialToVM( vm, wep, 'models/rendertarget', 'error')
			return
		end
		
		-- make sure the skin can reapply the next time it is drawn
		if IsValid(prevWepSet) and prevWepSet ~= wep then
			prevWepSet.__skinSet = false
		end
		
		-- remember prev VM
		prevWepSet = wep
		
		local class = wep:GetClass()

		-- stop if weapon is blacklisted
		if SH_EASYSKINS.WEPBLACKLIST[class] then return end

		-- reset any prev set materials
		local vm = GetCustomBaseVM( vm, wep )
		vm:SetSubMaterial()
		vm:SetMaterial()
			
		local skin_data = wep.SkinData || (cache[LocalPlayer()] && cache[LocalPlayer()][class])
		if skin_data then
			local wepOwner = wep:GetOwner() or ply -- wepOwner != ply when spectating
			if Tokens.Skins.Invalid[skin_data.material] then return end
			
			-- apply skin
			CL_EASYSKINS.ApplyMaterialToVM( vm, wep, skin_data.material, skin_data.whitelist)
		end
		
	end
	
end
hook.Add("PreDrawViewModel","cl_easyskins_PreDrawViewModel",PreDrawViewModel)

// World Model
local function GetCustomBaseWM(wep, material)

	-- Workaround weapons
	local workaroundWM = SH_EASYSKINS.WeaponWorkaroundWorldModel(wep, material)
	if workaroundWM ~= nil then
		return workaroundWM
	end

	-- CW2.0
	if wep.WMEnt ~= nil then
		return wep.WMEnt
	end

	-- FAS2.0
	if wep.W_Wep ~= nil then
		return wep.W_Wep
	end
	
	-- Modern Warfare --> they removed compatibility
	-- if wep.m_WorldModel ~= nil then
		-- return wep.m_WorldModel
	-- end
	
	-- SWSC
	if wep.cl_wm ~= nil then
		return wep.cl_wm
	end
	
	-- ARC9
	if wep.ARC9 ~= nil then
		return wep:GetWM()
	end
	
	return wep

end

local entTries = {}

local function GetRetries(wepIndex)
	return entTries[wepIndex]
end

local function RetryApplyWorldModelSkin(wepIndex, material, whitelist)

	if entTries[wepIndex] == nil then
		entTries[wepIndex] = 1
	else
		entTries[wepIndex] = entTries[wepIndex] + 1
	end

	-- give up after 10 retries
	if entTries[wepIndex] > 10 then
		entTries[wepIndex] = 0
		return
	end
	
	-- try again after a slightly longer delay each time
	timer.Simple(0.1*entTries[wepIndex],function()

		local success = ApplyWorldModelSkin(wepIndex, material, whitelist)
		
		-- reset tries if it succeeded
		if success then
			entTries[wepIndex] = 0
		end
		
	end)
	
end

local function CustomBaseFix(wep)
	
	local class = wep:GetClass()
	
	-- Vape Sweps
	if string.StartWith( class, "weapon_vape" ) then
		wep.forceExtraDraw = true
	end
	
	-- ArcCW
	if wep.ArcCW ~= nil then
		wep.forceExtraDraw = true
	end
	
end

local function CustomEntityFix(wep, material)

	-- Ballistic Shields
	if wep.isBalisticShield then
		GetCustomBaseWM(wep, material)		
	end
	
end

ApplyWorldModelSkin = function(wep, material, whitelist)
	if !wep:IsValid() then
		RetryApplyWorldModelSkin(wep, material, whitelist)
		return false
	end
	
	local class = wep:GetClass() or ""
	local wepOwner = wep:GetOwner() or LocalPlayer()
	
	-- for custom entities that aren't weapons
	if CustomEntityFix(wep,material) then return end
	
	-- these weapons have no DrawWorldModel function
	if SH_EASYSKINS.NONLINKEDMODELS[class] ~= nil then
		wep:SetMaterial(material)
		return
	end
	
	if wep.DrawWorldModel == nil then
		RetryApplyWorldModelSkin(wep, material, whitelist)
		return false
	end
	
	-- fixes for certain bases
	CustomBaseFix(wep)
	
	wep.__DrawWorldModel = wep.__DrawWorldModel or wep.DrawWorldModel
	
	local oldDrawWorldModelValid = isfunction(wep.__DrawWorldModel)

	
	wep.DrawWorldModel = function(self)
		if oldDrawWorldModelValid then
			self:__DrawWorldModel()
		end
	
		local model = GetCustomBaseWM(self, material)
	
		if noSubmaterialSWEPS[class] then
		
			-- non-submaterial weapons
			model:SetMaterial(material)
		
		else
			-- apply skin to worldmodel
			SH_EASYSKINS.ApplySkinToModel( model, material, wep, false, class, whitelist)
		end
		
		-- is needed in some instances
		if self.forceExtraDraw then
			
			-- check if ArcCW is using custom model drawing
			if self.ArcCW ~= nil then
				
				if istable(self.WM) and self.WM[1] then
				
					local model = self.WM[1].Model
					
					SH_EASYSKINS.ApplySkinToModel( model, material, wep, false, class, whitelist)
					
					-- self:DrawCustomModel(true)
				
					return
						
				end
							
			end
			
			self:DrawModel()
			
		end
		
	end
	return true
end

-- hook.Add('PostPlayerDraw', 'Skins.PostPlayerDraw', function(ply)
-- 	if cache[ply] then
-- 		local wep = ply:GetActiveWeapon()
-- 		if IsValid(wep) && cache[ply][wep:GetClass()] && wep.__DrawWorldModel then
-- 			ApplyWorldModelSkin(wep)
-- 		end
-- 	end
-- end)

hook.Add("OnEntityCreated", 'Weapon.Skins', function(wep)
	timer.Simple(1, function()
		if !IsValid(wep) then return end
		local skin_data = wep.SkinData || (cache[wep.Owner] && cache[wep.Owner][wep:GetClass()])
		if IsValid(wep) && wep:IsWeapon() && wep.Owner && IsValid(wep.Owner) && skin_data then
			if Tokens.Skins.Invalid[skin_data.material] then return end

			ApplyWorldModelSkin(wep, skin_data.material, skin_data.whitelist)
		end
	end)
end)

Dev.Command('w_mats', function(ply)
	local wep = ply:GetActiveWeapon()

	local tbl = SH_EASYSKINS.GetModelMaterials(ply:GetViewModel(), wep:GetClass(), true)
	PrintTable(tbl)

	print('\n WM \n')

	local model = GetCustomBaseWM(wep, "")
	local tbl = SH_EASYSKINS.GetModelMaterials(model, wep:GetClass(), false)
	PrintTable(tbl)
end)

function Tokens.Skins.Test(class, skin_data)
	if !cache[LocalPlayer()] then
		cache[LocalPlayer()] = {}
	end
	cache[LocalPlayer()][class] = skin_data
end

net.Receive('Weapon.Skins', function()
	local ply = net.ReadPlayer()
	cache[ply] = net.ReadSkins()
end)

local function UpdateModels(ply, class, data)
	for _, wep in pairs(ply:GetWeapons()) do
		if wep:GetClass() == class then
			if data then
				if Tokens.Skins.Invalid[data.material] then return end
				ApplyWorldModelSkin(wep, data.material, data.whitelist)
			else
				wep:SetSubMaterial()
				wep.DrawWorldModel = wep.__DrawWorldModel
			end
		end

		if ply == LocalPlayer() then
			wep.__skinSet = false
		end
	end
end
Tokens.Skins.UpdateModels = UpdateModels

net.Receive('Weapon.SkinsChange', function()
	local ply = net.ReadPlayer()
	
	if !cache[ply] then
		cache[ply] = {}
	end

	if net.ReadBit() == 1 then
		local class, data = net.ReadSkin()
		cache[ply][class] = data
		UpdateModels(ply, class, data)
	else
		local class = Tokens.Skins.GetClass(net.ReadUInt(8))
		cache[ply][class] = nil
		UpdateModels(ply, class, nil)
	end
end)
