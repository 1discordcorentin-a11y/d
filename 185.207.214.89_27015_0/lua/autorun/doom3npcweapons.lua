-- oink.industries
-- lua source: lua/autorun/doom3npcweapons.lua
local weapons = {
	["weapon_doom3_rocketlauncher"] = "Rocket Launcher",
	["weapon_doom3_bfg"] = "BFG9000"
}

for wep, name in SortedPairs(weapons) do
	list.Add("NPCUsableWeapons", {class = wep, title = "DOOM3 "..name})
end

if CLIENT then return end
hook.Add("PlayerSwitchFlashlight", "Doom3Flashlight", function(ply, SwitchOn)
	if !cvars.Bool("doom3_onlydoomflashlight") or !ply:Alive() then return end
	local actwep = ply:GetActiveWeapon()
	local flashlight = "weapon_doom3_flashlight"
	if actwep == NULL or actwep:GetClass() != flashlight then
		ply.oldWeapon = IsValid(actwep) and actwep:GetClass()
		if ply:HasWeapon(flashlight) then
			ply:SelectWeapon(flashlight)
		else
			ply:Give(flashlight)
			ply:SelectWeapon(flashlight)
		end
		return false
	elseif ply:FlashlightIsOn() and !ply:CanUseFlashlight() and ply.oldWeapon then
		ply:SelectWeapon(ply.oldWeapon)
		return false
	end
end)
