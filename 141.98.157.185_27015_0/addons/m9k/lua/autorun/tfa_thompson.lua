-- oink.industries
-- lua source: addons/m9k/lua/autorun/tfa_thompson.lua
local path = "weapons/thompson/"
local pref = "Weapon_RS2TommySon"

if CLIENT then
	local hudcolor = Color(255, 255, 255, 255)
	killicon.Add("m9k_thompson_shook", "vgui/hud/shook_thompson", hudcolor)
end

local SoundChars = {
	["*"] = "STREAM",--Streams from the disc and rapidly flushed; good on memory, useful for music or one-off sounds
	["#"] = "DRYMIX",--Skip DSP, affected by music volume rather than sound volume
	["@"] = "OMNI",--Play the sound audible everywhere, like a radio voiceover or surface.PlaySound
	[">"] = "DOPPLER",--Left channel for heading towards the listener, Right channel for heading away
	["<"] = "DIRECTIONAL",--Left channel = front facing, Right channel = read facing
	["^"] = "DISTVARIANT",--Left channel = close, Right channel = far
	["("] = "SPATIALSTEREO_LOOP",--Position a stereo sound in 3D space; broken
	[")"] = "SPATIALSTEREO",--Same as above but actually useful
	["}"] = "FASTPITCH",--Low quality pitch shift
	["$"] = "CRITICAL",--Keep it around in memory
	["!"] = "SENTENCE",--NPC dialogue
	["?"] = "USERVOX"--Fake VOIP data; not that useful
}
local DefaultSoundChar = ")"

local SoundChannels = {
	["shoot"] = CHAN_WEAPON,
	["shootwrap"] = CHAN_STATIC,
	["misc"] = CHAN_AUTO
}

function TFA.PatchSound( path, kind )
	local pathv
	local c = string.sub(path,1,1)

	if SoundChars[c] then
		pathv = string.sub( path, 2, string.len(path) )
	else
		pathv = path
	end

	local kindstr = kind
	if not kindstr then
		kindstr = DefaultSoundChar
	end
	if string.len(kindstr) > 1 then
		local found = false
		for k,v in pairs( SoundChars ) do
			if v == kind then
				kindstr = k
				found = true
				break
			end
		end
		if not found then
			kindstr = DefaultSoundChar
		end
	end

	return kindstr .. pathv
end

function TFA.AddSound( name, channel, volume, level, pitch, wave, char )
	char = char or ""

	local SoundData = {
		name = name,
		channel = channel or CHAN_AUTO,
		volume = volume or 1,
		level = level or 75,
		pitch = pitch or 100
	}

	if char ~= "" then
		if type(wave) == "string" then
			wave = TFA.PatchSound(wave, char)
		elseif type(wave) == "table" then
			local patchWave = table.Copy(wave)

			for k, v in pairs(patchWave) do
				patchWave[k] = TFA.PatchSound(v, char)
			end

			wave = patchWave
		end
	end

	SoundData.sound = wave

	sound.Add(SoundData)
end

function TFA.AddFireSound( id, path, wrap, kindv )
	kindv = kindv or ")"

	TFA.AddSound(id, CHAN_USER_BASE+10, 1, 80, {97, 103}, path, kindv)
end

function TFA.AddWeaponSound( id, path, kindv )
	kindv = kindv or ")"

	TFA.AddSound(id, SoundChannels.misc, 1, 80, {97, 103}, path, kindv)
end

TFA.AddFireSound(pref .. ".Fp", path .. "ThompsonM1A1_fp.wav", ")")

//Thompson
sound.Add({
	name = 			"Weapon_m1928a1.Magout",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/thompson/m1928a1_magout.wav"
})

sound.Add({
	name = 			"Weapon_m1928a1.Magrelease",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/thompson/m1928a1_magrelease.wav"
})

sound.Add({
	name = 			"Weapon_m1928a1.Magin",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/thompson/m1928a1_magin.wav"
})

sound.Add({
	name = 			"Weapon_m1928a1.magoutRattle",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/thompson/m1928a1_magout_rattle.wav"
})

sound.Add({
	name = 			"Weapon_m1928a1.boltrelease",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/thompson/m1928a1_boltrelease.wav"
})

sound.Add({
	name = 			"Weapon_m1928a1.hit",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/thompson/m1928a1_maghit.wav"
})

sound.Add({
	name = 			"universal.draw",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/thompson/uni_weapon_draw_01.wav"
})

TFA.AddFireSound("Weapon_m3grease.1","weapons/greasegun/m3_fp2.wav", false, ")")

local path = "weapons/tfa_doi/garand/"
local pref = "TFA_DOI_GARAND"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", path .. "garand_fp.wav", true, ")")

TFA.AddWeaponSound(pref .. ".Draw", path .. "uni_weapon_draw_03.wav")
TFA.AddWeaponSound(pref .. ".Holster", path .. "uni_weapon_holster_04.wav")

TFA.AddWeaponSound(pref .. ".Ping", path .. "garand_ping_01.wav")
TFA.AddWeaponSound(pref .. ".Empty", path .. "garand_empty.wav")

TFA.AddWeaponSound(pref .. ".BayonetHitFlesh", {path .. "bayonet_hitflesh_01.wav", path .. "bayonet_hitflesh_02.wav", path .. "bayonet_hitflesh_03.wav"} )
TFA.AddWeaponSound(pref .. ".BayonetHitWorld", {path .. "bayonet_hitworld_01.wav", path .. "bayonet_hitworld_02.wav", path .. "bayonet_hitworld_03.wav"} )

TFA.AddWeaponSound(pref .. ".Boltback", path .. "Garand-BoltBack.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "Garand-BoltForward.wav")

TFA.AddWeaponSound(pref .. ".Magrelease", path .. "garand_magrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "Garand-Ping.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "garand_magin.wav")
TFA.AddWeaponSound(pref .. ".MagHit", path .. "Garand-In.wav")

TFA.AddWeaponSound(pref .. ".DamageMajor", {path .. "pl_damage_major_05.wav", path .. "pl_damage_major_14.wav"} )
TFA.AddWeaponSound(pref .. ".BeginADS", path .. "uni_ads_in_01.wav")
TFA.AddWeaponSound(pref .. ".DamageMinor", {path .. "pl_damage_minor_05.wav", path .. "pl_damage_minor_14.wav"} )
TFA.AddWeaponSound(pref .. ".SprintWeaponLower", path .. "uni_weapon_lower_03.wav")

TFA.AddWeaponSound(pref .. ".IronIn", path .. "uni_ads_in_05.wav")
TFA.AddWeaponSound(pref .. ".IronOut", path .. "uni_ads_out_06.wav")

--TFA.AddWeaponSound(pref .. ".", path .. ".wav")

if killicon and killicon.Add then
	killicon.Add("m9k_doi_garand", "vgui/killicons/tfa_doi_garand", hudcolor)
end

