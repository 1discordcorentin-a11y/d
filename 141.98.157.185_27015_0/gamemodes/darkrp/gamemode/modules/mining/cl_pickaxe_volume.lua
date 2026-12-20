-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mining/cl_pickaxe_volume.lua
local volume = CreateClientConVar("cg_pickaxe_volume", "1", true, true, "Pickaxe hit sound volume", 0, 1)

local function IsPickaxe(wep)
	if !IsValid(wep) then return false end
	local class = wep:GetClass()
	return class == "pickaxe" or weapons.IsBasedOn(class, "pickaxe")
end

hook.Add("EntityEmitSound", "Mining.PickaxeVolume", function(data)
	if data.OriginalSoundName != "Weapon_Crowbar.Melee_HitWorld" then return end
	if !IsPickaxe(LocalPlayer():GetActiveWeapon()) then return end

	data.Volume = data.Volume * volume:GetFloat()
	return true
end)

local function IsJackhammer(wep)
	if !IsValid(wep) then return false end
	local class = wep:GetClass()
	return class == "weapon_jackhammer_sd" or class == "weapon_jackhammer_gold"
end

local JACKHAMMER_SOUNDS = {
	["cg/mining_drill/drill_loop.wav"] = true,
	["cg/mining_drill/drill_stop.wav"] = true,
	["cg/mining_drill/drill_rev.wav"] = true,
	["sd_sounds/jackhammer/idle.wav"] = true,
	["sd_sounds/jackhammer/hit.wav"] = true,
}

hook.Add("EntityEmitSound", "Mining.JackhammerVolume", function(data)
	if !JACKHAMMER_SOUNDS[data.OriginalSoundName] then return end
	if !IsJackhammer(LocalPlayer():GetActiveWeapon()) then return end

	data.Volume = data.Volume * volume:GetFloat()
	return true
end)

hook.Add("EntityEmitSound", "Mining.JackhammerImpactVolume", function(data)
	if !string.EndsWith(string.lower(data.OriginalSoundName), ".bulletimpact") then return end

	if !data.Pos then return end

	for _, ent in ipairs(ents.FindInSphere(data.Pos, 200)) do
		if ent:IsPlayer() and IsJackhammer(ent:GetActiveWeapon()) and data.Pos:Distance(ent:GetShootPos()) <= 100 then
			data.Volume = data.Volume * volume:GetFloat()
			return true
		end
	end
end)

