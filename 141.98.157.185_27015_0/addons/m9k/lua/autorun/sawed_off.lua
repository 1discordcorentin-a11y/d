-- oink.industries
-- lua source: addons/m9k/lua/autorun/sawed_off.lua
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


local path = "weapons/tfa_custom/ranger/"
local pref = "TFA_CUSTOM_RANGER"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", {path .. "12g-1.wav", path .. "12g-2.wav", path .. "12g-3.wav"}, true, ")")

TFA.AddWeaponSound(pref .. ".Draw", path .. "uni_weapon_draw_05.wav")
TFA.AddWeaponSound(pref .. ".Holster", path .. "uni_pistol_holster_04.wav")

TFA.AddWeaponSound(pref .. ".Open", path .. "700N-Open.wav")
TFA.AddWeaponSound(pref .. ".Eject", path .. "700N-Eject.wav")
TFA.AddWeaponSound(pref .. ".Shell1", path .. "700N-Shell1.wav")
TFA.AddWeaponSound(pref .. ".Shell2", path .. "700N-Shell2.wav")
TFA.AddWeaponSound(pref .. ".Close", path .. "700N-Close.wav")

TFA.AddWeaponSound(pref .. ".Inspect", path .. "uni_lean_out_04.wav")

TFA.AddWeaponSound(pref .. ".IronIn", path .. "uni_lean_in_01.wav")
TFA.AddWeaponSound(pref .. ".IronOut", path .. "uni_lean_out_04.wav")

--TFA.AddWeaponSound(pref .. ".", path .. ".wav")

if killicon and killicon.Add then
	killicon.Add("m9k_ranger_sawed", "vgui/killicons/tfa_custom_ranger", hudcolor)
end

