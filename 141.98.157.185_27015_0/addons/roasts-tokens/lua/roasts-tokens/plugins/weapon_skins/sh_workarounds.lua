-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_workarounds.lua
-- [[ CREATED BY ZOMBIE EXTINGUISHER ]]

/* 
	Some packs use cuckoo ways when dealing with viewmodel and worldmodels.
*/

local workarounds = {}
local workaroundCache = {} -- cache

function SH_EASYSKINS.GetWorkarounds()
	return workarounds
end

function SH_EASYSKINS.WeaponNeedsWorkaround(regWep)

	local class = regWep.ClassName
	
	if workaroundCache[class] ~= nil then
		return workaroundCache[class]
	end
	
	-- try to find a workaround if possible
	for _, workaround in pairs(workarounds) do
		
		-- found a workaround
		if workaround.IsWorkaroundForWeapon(regWep) then
			workaroundCache[class] = workaround
			return workaround
		end
	
	end
	
	workaroundCache[class] = false
	
	return workaroundCache[class]
	
end

function SH_EASYSKINS.WeaponWorkaroundModels(class)

	local workaround = workaroundCache[class]
	
	if !workaround then return end
	
	return workaround.GetModels(class)
	
end

function SH_EASYSKINS.WeaponWorkaroundViewModel(vm, wep)
	
	local class = wep:GetClass()
	local workaround = workaroundCache[class]
	
	if !workaround then return end
	
	return workaround.GetViewModel(vm, wep)
	
end

function SH_EASYSKINS.WeaponWorkaroundMaterials(class)
	
	/* NOT GONNA HAPPEN
	* The idea was to make those external weapon renders skinnable with the blacklist 
	* Hurdles:
	*	- You would have to get a reference to every external model and loop their materials
	*	- Can only get materials by creating a clientside modal
	*/
	
	local workaround = nil

	if !workaround then return end 
	
	return workaround.GetMaterials(class)
	
end

function SH_EASYSKINS.WeaponWorkaroundWorldModel(wep, material)

	local class = wep:GetClass()
	local workaround = workaroundCache[class]

	if !workaround then return end

	return workaround.GetWorldModel(wep, material)

end

local function IsWorkaroundForWeapon(regWep,startsWith, match)
	
	-- faster then match
	for i=1, #startsWith do
		if string.StartWith(regWep.Category, startsWith[i]) then
			return true
		end
	end
	
	for i=1, #match do
		if string.match(regWep.Category, match[i]) then
			return true
		end
	end
	
	return false
	
end



/* 
	M9K using external weapon rendering
	-> challenge: getting reference to those models
	-> found solution:
		- M9K also uses WElements, override it
*/

workarounds.M9K_EXTERNAL = {}
workarounds.M9K_EXTERNAL.categories = {
	startsWith = {
		"Resurrections Custom Weapons"
	},
	match = {}
}
workarounds.M9K_EXTERNAL.modelCache = {}

workarounds.M9K_EXTERNAL.IsWorkaroundForWeapon = function(regWep)
	
	local startsWith = workarounds.M9K_EXTERNAL.categories.startsWith
	local match = workarounds.M9K_EXTERNAL.categories.match
	
	return IsWorkaroundForWeapon(regWep,startsWith, match)
	
end

workarounds.M9K_EXTERNAL.GetModels = function(class)
	
	
	local modelCache = workarounds.M9K_EXTERNAL.modelCache[class]
	
	if modelCache ~= nil then
		return modelCache.viewModel, modelCache.worldModel
	end
	
	local weapon = weapons.Get(class)
	
	-- for the tested weapon base the creator set both models correctly
	local viewModel, worldModel = weapon.ViewModel, weapon.WorldModel
	
	-- save result in cache
	workarounds.M9K_EXTERNAL.modelCache[class] = {
		viewModel = viewModel,
		worldModel = worldModel
	}
	
	return viewModel, worldModel
	
end

workarounds.M9K_EXTERNAL.GetViewModel = function( vm, wep )
	-- use default method
end

workarounds.M9K_EXTERNAL.GetWorldModel = function(wep,material)

	-- use TFA_STARWARS method of applying skin
	workarounds.TFA_STARWARS.SetSkin(wep,"WElements",material)
	
	return wep

end

/* 
	Ballistic Shields 🛡️
	-> challenge: getting reference to shield entities
	-> found solution:
		- Shield entities are linked to player object
*/

workarounds.BALLISTIC_SHIELDS = {}
workarounds.BALLISTIC_SHIELDS.categories = {
	startsWith = {
		"Ballistic shields",
	}
}

workarounds.BALLISTIC_SHIELDS.IsWorkaroundForWeapon = function(regWep)
	
	local startsWith = workarounds.BALLISTIC_SHIELDS.categories.startsWith
	local isWorkaroundForWeapon = IsWorkaroundForWeapon(regWep,startsWith, {})
	
	if isWorkaroundForWeapon then

		local weapon = weapons.GetStored(regWep.ClassName)
		weapon.isBalisticShield = true
		
	end
	
	return isWorkaroundForWeapon
	
end

workarounds.BALLISTIC_SHIELDS.GetModels = function(class)
	-- use default method
end

workarounds.BALLISTIC_SHIELDS.GetViewModel = function( vm, wep )
	-- use default method
end

workarounds.BALLISTIC_SHIELDS.GetWorldModel = function(wep,material)

	local ply = wep:GetOwner() or LocalPlayer()
	
	local function ApplySkinToShield(shieldEnt)
					
		-- apply skin to shield
		SH_EASYSKINS.ApplySkinToModel( shieldEnt, material, wep, false )
	
	end
	
	if CLIENT then
		
		local shieldIndex= ply.bs_shieldIndex
		
		if shieldIndex ~= nil then
		
			local shieldEnt = Entity(shieldIndex)
			
			if shieldEnt:IsValid() then
				ApplySkinToShield(shieldEnt)
			end
			
		end
	
	else
	
		local shieldEnt = ply.bs_shield
	
		if IsValid(shieldEnt) then
			ApplySkinToShield(shieldEnt)
		end
		
	end

	-- fallback to prevent errors
	return wep

end

if SERVER then

	workarounds.BALLISTIC_SHIELDS.hookWep = function(ply,wep,material)
	
		if wep.__alreadyHooked then return end
	
		wep.__alreadyHooked = true
	
		-- shield ent is recreated on deploy
		local __oldDeploy = wep.Deploy
		wep.Deploy = function(self)
		
			-- create shield ent
			__oldDeploy(self)
			
			timer.Simple(0,function()
				if IsValid(ply, self) then
					-- apply skin
					SV_EASYSKINS.ApplySkin( ply, self )
				end
			end)
			
		end
		
		local __oldPrimaryAttack = wep.PrimaryAttack 
		wep.PrimaryAttack = function(self)

			local ply = self:GetOwner() or ply
		
			-- create deployed shield ent
			__oldPrimaryAttack(self)
			
			timer.Simple(0,function()
		
				if !IsValid(ply, self) then return end
				
				local entTbl = ply.bs_shields
				
				for i=1, #entTbl do
					
					local ent = entTbl[i]
					
					if ent.hasSkin == material then continue end
					
					ent.hasSkin = material
					
					-- set material serverside
					SH_EASYSKINS.ApplySkinToModel( ent, material )
				
				end
				
			end)
		
		end

	end

	
end


