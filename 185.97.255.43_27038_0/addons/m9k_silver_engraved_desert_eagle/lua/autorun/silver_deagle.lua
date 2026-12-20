-- oink.industries
-- lua source: addons/m9k_silver_engraved_desert_eagle/lua/autorun/silver_deagle.lua

local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then
	killicon.Add( "m9k_silver_deagle", "vgui/hud/m9k_silver_deagle", icol  )
end
	
//these are some variables we need to keep for stuff to work
//that means don't delete them

if GetConVar("DebugM9K") == nil then
	CreateConVar("DebugM9K", "0", { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Debugging for some m9k stuff, turning it on won't change much.")
end

if GetConVar("M9KWeaponStrip") == nil then
	CreateConVar("M9KWeaponStrip", "0", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "Allow empty weapon stripping? 1 for true, 0 for false")
	print("Weapon Strip con var created")
end
	
if GetConVar("M9KDisablePenetration") == nil then
	CreateConVar("M9KDisablePenetration", "0", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "Disable Penetration and Ricochets? 1 for true, 0 for false")
	print("Penetration/ricochet con var created")
end
	
if GetConVar("M9KDynamicRecoil") == nil then
	CreateConVar("M9KDynamicRecoil", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "Use Aim-modifying recoil? 1 for true, 0 for false")
	print("Recoil con var created")
end
	
if GetConVar("M9KAmmoDetonation") == nil then
	CreateConVar("M9KAmmoDetonation", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "Enable detonatable M9K Ammo crates? 1 for true, 0 for false.")
	print("Ammo crate detonation con var created")
end

if GetConVar("M9KDamageMultiplier") == nil then
	CreateConVar("M9KDamageMultiplier", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "Multiplier for M9K bullet damage.")
	print("Damage Multiplier con var created")
end

if GetConVar("M9KDefaultClip") == nil then
	CreateConVar("M9KDefaultClip", "-1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "How many clips will a weapon spawn with? Negative reverts to default values.")
	print("Default Clip con var created")
end
	
if GetConVar("M9KUniqueSlots") == nil then
	CreateConVar("M9KUniqueSlots", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "Give M9K Weapons unique slots? 1 for true, 2 for false. A map change may be required.")
	print("Unique Slots con var created")
end
	
if !game.SinglePlayer() then

	if CLIENT then
		if GetConVar("M9KGasEffect") == nil then
			CreateClientConVar("M9KGasEffect", "1", true, true)
			print("Client-side Gas Effect Con Var created")
		end
	end

else
	if GetConVar("M9KGasEffect") == nil then
		CreateConVar("M9KGasEffect", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE }, "Use gas effect when shooting? 1 for true, 0 for false")
		print("Gas effect con var created")
	end
end

//SILVER DEAGLE
sound.Add({
	name = "silver_deagle.Single",
	channel = CHAN_WEAPON,
	volume = 1.0,
	pitch = {95, 105},
	sound = "weapons/silver_deagle/deagle-1.wav"
})

sound.Add({
	name = "Weapon_OSHIT.Magout",
	channel = CHAN_WEAPON,
	volume = 1.0,
	sound = "weapons/silver_deagle/magout.wav"
})

sound.Add({
	name = "Weapon_OSHIT.Magin",
	channel = CHAN_WEAPON,
	volume = 1.0,
	sound = "weapons/silver_deagle/magin.wav"
})

sound.Add({
	name = "Weapon_OSHIT.Sliderelease",
	channel = CHAN_WEAPON,
	volume = 1.0,
	sound = "weapons/silver_deagle/sliderelease.wav"
})

sound.Add({
	name = "Weapon_OSHIT.SlideBack",
	channel = CHAN_WEAPON,
	volume = 1.0,
	sound = "weapons/silver_deagle/slideback.wav"
})

sound.Add({
	name = "Weapon_OSHIT.SlideForward",
	channel = CHAN_WEAPON,
	volume = 1.0,
	sound = "weapons/silver_deagle/slideforward.wav"
})

function PocketM9KWeapons(ply, wep)

	if not IsValid(wep) then return end
	class = wep:GetClass()
	m9knopocket = false
	
	for k, v in pairs(m9knpw) do
		if v == class then
			m9knopocket = true
			break
		end
	end
	
	if m9knopocket then
		return false
	end
end
hook.Add("canPocket", "PocketM9KWeapons", PocketM9KWeapons )

