-- oink.industries
-- lua source: addons/m9k/lua/autorun/blunderbuss.lua
if CLIENT then
	local hudcolor = Color(255, 255, 255, 255)
	killicon.Add("m9k_blunderbuss", "vgui/hud/bunderbuss", hudcolor)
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

TFA = TFA || {Enum={}}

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

TFA.AddFireSound("TFA_CODWW2_BLUNDER.Lyr1", {"weapons/tfa_codww2/blunderbuss/wpn_blunder_plr_lyr_1.wav"}, true, ")")
TFA.AddFireSound("TFA_CODWW2_BLUNDER.Lyr2", {"weapons/tfa_codww2/blunderbuss/wpn_blunder_plr_lyr_2.wav"}, true, ")")
TFA.AddFireSound("TFA_CODWW2_BLUNDER.Lyr3", {"weapons/tfa_codww2/blunderbuss/wpn_blunder_plr_lyr_3.wav"}, true, ")")
TFA.AddFireSound("TFA_CODWW2_BLUNDER.Ext", {"weapons/tfa_codww2/blunderbuss/wpn_blunder_tail_01.wav"}, false, ")")

sound.Add( {
	name = "TFA_CODWW2_BLUNDER.Mech",
	channel = CHAN_STATIC,
	volume = 0.15,
	level = 75,
	pitch = {95, 105},
	sound = {"weapons/tfa_codww2/blunderbuss/wpn_ptrs_plr_last_shot.wav"}
} )

TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.FPO", "weapons/tfa_codww2/blunderbuss/wpn_blunder_fpo_charge.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.DgnPack", "weapons/tfa_codww2/blunderbuss/wpn_blunder_dgn_pack.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.DgnPushrod", "weapons/tfa_codww2/blunderbuss/wpn_blunder_dgn_pushrod_charge.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.Open", "weapons/tfa_codww2/blunderbuss/wpn_blunder_open.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.Pack", "weapons/tfa_codww2/blunderbuss/wpn_blunder_pack.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.Pushrod", "weapons/tfa_codww2/blunderbuss/wpn_blunder_pushrod_charge.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.Inspect1", "weapons/tfa_codww2/blunderbuss/wpn_blunder_inspect_stndrd_pt_01.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.Inspect2", "weapons/tfa_codww2/blunderbuss/wpn_blunder_inspect_stndrd_pt_02.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.EpicInspect1", "weapons/tfa_codww2/blunderbuss/wpn_blunder_inspect_epic_pt_01.wav")
TFA.AddWeaponSound("TFA_CODWW2_BLUNDER.EpicInspect2", "weapons/tfa_codww2/blunderbuss/wpn_blunder_inspect_epic_pt_02.wav")
