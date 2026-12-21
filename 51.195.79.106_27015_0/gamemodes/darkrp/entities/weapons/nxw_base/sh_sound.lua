-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/sh_sound.lua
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

--Sounds

local function PatchSound( path, kind )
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

local function AddFireSound( id, path, wrap, kindv )
	kindv = kindv or ")"
	if isstring(path) then
		sound.Add({
			name = id,
			channel = wrap and SoundChannels.shootwrap or SoundChannels.shoot,
			volume = 1.0,
			level = 120,
			pitch = { 97, 103 },
			sound = PatchSound( path, kindv )
		})
	elseif istable(path) then
		local tb = table.Copy( path )
		for k,v in pairs(tb) do
			tb[k] = PatchSound( v, kindv )
		end
		sound.Add({
			name = id,
			channel = wrap and SoundChannels.shootwrap or SoundChannels.shoot,
			volume = 1.0,
			level = 120,
			pitch = { 97, 103 },
			sound = tb
		})
	end
end

local function AddWeaponSound( id, path, kindv )
	kindv = kindv or ")"
	if isstring(path) then
		sound.Add({
			name = id,
			channel = SoundChannels.misc,
			volume = 1.0,
			level = 80,
			pitch = { 97, 103 },
			sound = PatchSound( path, kindv )
		})
	elseif istable(path) then
		local tb = table.Copy( path )
		for k,v in pairs(tb) do
			tb[k] = PatchSound( v, kindv )
		end
		sound.Add({
			name = id,
			channel = SoundChannels.misc,
			volume = 1.0,
			level = 80,
			pitch = { 97, 103 },
			sound = tb
		})
	end
end

------------------------------------------------------------------------------------------------------------

AddFireSound( "NXW_AWP_FIRE", "weapons/m24/m24_fire1.wav", true )
AddFireSound( "NXW_SILENCE", "fire_suppressed.wav", true )
AddFireSound( "TFA_CSGO_M249.1", "weapons/tfa_csgo/m249/m249-1.wav", true )

------------------------------------------------------------------------------------------------------------

-- Rifles
AddFireSound("FAS2_SKS", "weapons/sks/sks_fire1.wav", true)
AddFireSound("FAS2_G3", "weapons/g3a3/g3_fire1.wav", true)
AddFireSound("FAS2_AK74", "weapons/ak74/ak74_fire1.wav", true)
AddFireSound("FAS2_AK47", "weapons/ak47/ak47_fire1.wav", true)
AddFireSound("FAS2_RK95", "weapons/sako95/sako95_fire1.wav", true)
AddFireSound("FAS2_M4A1", "weapons/m4a1/m4_fire1.wav", true)
AddFireSound("FAS2_SG550", "weapons/sg55x/sg550_fire1.wav", true)
AddFireSound("FAS2_SG552", "weapons/sg55x/sg552_fire1.wav", true)
AddFireSound("FAS2_M21", "weapons/m21/m21_fire1.wav", true)
AddFireSound("FAS2_M14", "weapons/m14/m14_fire1.wav", true)
AddFireSound("FAS2_M24", "weapons/m24/m24_fire1.wav", true)
AddFireSound("FAS2_G36C", "weapons/g36c/g36c_fire1.wav", true)
AddFireSound("FAS2_RPK", "weapons/rpk47/rpk47_fire1.wav", true)
AddFireSound("FAS2_SR25", "weapons/sr25/sr25_fire1.wav", true)
AddFireSound("FAS2_FAMAS", "weapons/famas/famas_fire1.wav", true)
AddFireSound("FAS2_M82", "weapons/m82/m82_fire1.wav", true)
AddFireSound("FAS2_SVD", "weapons/svd/svd_fire1.wav", true)

-- LMGs
AddFireSound("FAS2_M60", "weapons/m60/m60_fire1.wav", true)

-- Shotguns
AddFireSound("FAS2_M3S90", "weapons/m3s90p/m3s90_fire1.wav", true)
AddFireSound("FAS2_REM870", "weapons/rem870/rem870_fire1.wav", true)
AddFireSound("FAS2_KS23", "weapons/ks23/ks23_fire1.wav", true)

-- Pistols
AddFireSound("FAS2_RAGINGBULL", "weapons/ragingbull/ragingbull_fire1.wav", true)
AddFireSound("FAS2_P226", "weapons/p226/p226_fire1.wav", true)
AddFireSound("FAS2_M1911", "weapons/1911/1911_fire1.wav", true)
AddFireSound("FAS2_GLOCK20", "weapons/glock20/glock20_fire1.wav", true)
AddFireSound("FAS2_DEAGLE", "weapons/deserteagle/de_fire1.wav", true)
AddFireSound("FAS2_OTS33", "weapons/ots33/ots33_fire1.wav", true)

-- Explosives/etc
AddFireSound("FAS2_M79", "weapons/explosive_m79/m79_fire1.wav", true)

-- Sub-machine guns
AddFireSound("FAS2_MAC11", "weapons/mac11/mac11_fire1.wav", true)
AddFireSound("FAS2_PP19", "weapons/bizon/bizon_fire1.wav", true)
AddFireSound("FAS2_MP5A5", "weapons/mp5/mp5_fire1.wav", true)
AddFireSound("FAS2_MP5K", "weapons/mp5/mp5k_fire1.wav", true)
AddFireSound("FAS2_UZI", "weapons/uzi/uzi_fire1.wav", true)

------------------------------------------------------------------------------------------------------------

-- Suppressed rifles
AddFireSound("FAS2_SKS_S", "weapons/sks/sks_suppressed_fire1.wav", true)
AddFireSound("FAS2_G3_S", "weapons/g3a3/g3_suppressed_fire1.wav", true)
AddFireSound("FAS2_AK74_S", "weapons/ak74/ak74_suppressed_fire1.wav", true)
AddFireSound("FAS2_AK47_S", "weapons/ak47/ak47_suppressed_fire1.wav", true)
AddFireSound("FAS2_RK95_S", "weapons/sako95/sako95_suppressed_fire1.wav", true)
AddFireSound("FAS2_M4A1_S", "weapons/m4a1/m4_suppressed_fire1.wav", true)
AddFireSound("FAS2_SG550_S", "weapons/sg55x/sg550_suppressed_fire1.wav", true)
AddFireSound("FAS2_SG552_S", "weapons/sg55x/sg552_suppressed_fire1.wav", true)
AddFireSound("FAS2_M21_S", "weapons/m21/m21_suppressed_fire1.wav", true)
AddFireSound("FAS2_M14_S", "weapons/m14/m14_suppressed_fire1.wav", true)
AddFireSound("FAS2_M24_S", "weapons/m24/m24_suppressed_fire1.wav", true)
AddFireSound("FAS2_G36C_S", "weapons/g36c/g36c_suppressed_fire1.wav", true)
AddFireSound("FAS2_RPK_S", "weapons/rpk47/rpk47_suppressed_fire1.wav", true)
AddFireSound("FAS2_SR25_S", "weapons/sr25/sr25_suppressed_fire1.wav", true)
AddFireSound("FAS2_FAMAS_S", "weapons/famas/famas_suppressed_fire1.wav", true)
AddFireSound("FAS2_SVD_S", "weapons/svd/svd_suppressed_fire1.wav", true)

-- Suppressed LMGs
AddFireSound("FAS2_M60_S", "weapons/m60/m60_suppressed_fire1.wav", true)

-- Suppressed sub-machine guns
AddFireSound("FAS2_MAC11_S", "weapons/mac11/mac11_suppressed_fire1.wav", true)
AddFireSound("FAS2_PP19_S", "weapons/bizon/bizon_suppressed_fire1.wav", true)
AddFireSound("FAS2_MP5A5_S", "weapons/mp5/mp5k_suppressed_fire1.wav", true)
AddFireSound("FAS2_MP5K_S", "weapons/mp5/mp5k_suppressed_fire1.wav", true)
AddFireSound("FAS2_UZI_S", "weapons/uzi/uzi_suppressed_fire1.wav", true)
AddFireSound("FAS2_MP5SD6", "weapons/mp5/mp5sd_fire1.wav", true)

-- Suppressed pistols
AddFireSound("FAS2_P226_S", "weapons/p226/p226_suppressed_fire1.wav", true)
AddFireSound("FAS2_M1911_S", "weapons/1911/1911_suppressed_fire1.wav", true)
AddFireSound("FAS2_GLOCK20_S", "weapons/glock20/glock20_suppressed_fire1.wav", true)

------------------------------------------------------------------------------------------------------------

AddWeaponSound("MagPouch_Pistol", "weapons/handling/generic_magpouch_pistol1.wav")
AddWeaponSound("MagPouch_SMG", "weapons/handling/generic_magpouch_smg1.wav")
AddWeaponSound("MagPouch_Shotgun", "weapons/handling/generic_magpouch_shotgun1.wav")
AddWeaponSound("MagPouch_AR", "weapons/handling/generic_magpouch1.wav")
AddWeaponSound("MagPouch_MG", "weapons/handling/generic_magpouch_mg1.wav")
AddWeaponSound("Generic_Cloth", {"weapons/handling/generic_cloth_movement1.wav", "weapons/handling/generic_cloth_movement2.wav", "weapons/handling/generic_cloth_movement3.wav", "weapons/handling/generic_cloth_movement4.wav", "weapons/handling/generic_cloth_movement5.wav", "weapons/handling/generic_cloth_movement6.wav", "weapons/handling/generic_cloth_movement7.wav", "weapons/handling/generic_cloth_movement8.wav", "weapons/handling/generic_cloth_movement9.wav", "weapons/handling/generic_cloth_movement10.wav", "weapons/handling/generic_cloth_movement11.wav", "weapons/handling/generic_cloth_movement12.wav", "weapons/handling/generic_cloth_movement13.wav", "weapons/handling/generic_cloth_movement14.wav", "weapons/handling/generic_cloth_movement15.wav", "weapons/handling/generic_cloth_movement16.wav"})
--[[!]]AddWeaponSound("Generic.Cloth_Movement", {"weapons/handling/generic_cloth_movement1.wav", "weapons/handling/generic_cloth_movement2.wav", "weapons/handling/generic_cloth_movement3.wav", "weapons/handling/generic_cloth_movement4.wav", "weapons/handling/generic_cloth_movement5.wav", "weapons/handling/generic_cloth_movement6.wav", "weapons/handling/generic_cloth_movement7.wav", "weapons/handling/generic_cloth_movement8.wav", "weapons/handling/generic_cloth_movement9.wav", "weapons/handling/generic_cloth_movement10.wav", "weapons/handling/generic_cloth_movement11.wav", "weapons/handling/generic_cloth_movement12.wav", "weapons/handling/generic_cloth_movement13.wav", "weapons/handling/generic_cloth_movement14.wav", "weapons/handling/generic_cloth_movement15.wav", "weapons/handling/generic_cloth_movement16.wav"})
--[[!]]AddWeaponSound("Generic.Magpouch", "weapons/handling/generic_magpouch1.wav")
--[[!]]AddWeaponSound("Generic.Magpouch_SMG", "weapons/handling/generic_magpouch_smg1.wav")

AddWeaponSound("Bipod_Down", {"weapons/accessories/harrisbipod_down1.wav", "weapons/accessories/harrisbipod_down2.wav"})
AddWeaponSound("Bipod_Up", {"weapons/accessories/harrisbipod_up1.wav", "weapons/accessories/harrisbipod_up2.wav"})
AddWeaponSound("MagPouch_MG", "weapons/handling/generic_magpouch_mg1.wav")

AddWeaponSound("FAS2_Switch", {"weapons/switch1.wav", "weapons/switch2.wav", "weapons/switch3.wav", "weapons/switch4.wav", "weapons/switch5.wav", "weapons/switch6.wav"})
--[[!]]AddWeaponSound("Weapon_Misc.Switch", {"weapons/switch1.wav", "weapons/switch2.wav", "weapons/switch3.wav", "weapons/switch4.wav", "weapons/switch5.wav", "weapons/switch6.wav"})

AddWeaponSound("Grip_Light", {"weapons/handling/generic_grip_light1.wav", "weapons/handling/generic_grip_light2.wav"})
AddWeaponSound("Grip_Medium", {"weapons/handling/generic_grip_medium1.wav", "weapons/handling/generic_grip_medium2.wav"})
AddWeaponSound("Grip_Heavy", {"weapons/handling/generic_grip_heavy1.wav", "weapons/handling/generic_grip_heavy2.wav"})

AddWeaponSound("Weapon_G3.BoltBack", "weapons/g3a3/g3_boltback.wav")
AddWeaponSound("Weapon_G3.BoltForward", "weapons/g3a3/g3_boltforward.wav")
AddWeaponSound("Weapon_G3.BoltPullNomen", "weapons/g3a3/g3_boltpull_nomen.wav")
AddWeaponSound("Weapon_G3.Handle", "weapons/g3a3/g3_handle.wav")
AddWeaponSound("Weapon_G3.MagOutEmpty", "weapons/g3a3/g3_magout_empty.wav")
AddWeaponSound("Weapon_G3.MagOut", "weapons/g3a3/g3_magout.wav")
AddWeaponSound("Weapon_G3.MagIn", "weapons/g3a3/g3_magin.wav")

AddWeaponSound("Weapon_p226.MagInPartial", "weapons/p226/p226_magin_partial.wav")
AddWeaponSound("Weapon_p226.MagIn", "weapons/p226/p226_magin.wav")
AddWeaponSound("Weapon_p226.MagOut", "weapons/p226/p226_magout.wav")
AddWeaponSound("Weapon_p226.MagOutEmpty", "weapons/p226/p226_magout_empty.wav")
AddWeaponSound("Weapon_p226.SlideBack", "weapons/p226/p226_slideback.wav")
AddWeaponSound("Weapon_p226.SlideForward", "weapons/p226/p226_slideforward.wav")
AddWeaponSound("Weapon_p226.SlideStop", "weapons/p226/p226_slidestop.wav")

AddWeaponSound("Weapon_M1911.MagInPartial", "weapons/1911/1911_magin_partial.wav")
AddWeaponSound("Weapon_M1911.MagIn", "weapons/1911/1911_magin.wav")
AddWeaponSound("Weapon_M1911.MagOut", "weapons/1911/1911_magout.wav")
AddWeaponSound("Weapon_M1911.MagOutEmpty", "weapons/1911/1911_magout_empty.wav")
AddWeaponSound("Weapon_M1911.SlideRelease", "weapons/1911/1911_sliderelease.wav")

--[[!]]AddWeaponSound("Weapon_1911.MagInPartial", "weapons/1911/1911_magin_partial.wav")
--[[!]]AddWeaponSound("Weapon_1911.MagIn", "weapons/1911/1911_magin.wav")
--[[!]]AddWeaponSound("Weapon_1911.MagOut", "weapons/1911/1911_magout.wav")
--[[!]]AddWeaponSound("Weapon_1911.MagOutEmpty", "weapons/1911/1911_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_1911.SlideRelease", "weapons/1911/1911_sliderelease.wav")

AddWeaponSound("Weapon_M4A1.StockPull", "weapons/m4a1/m4_stock.wav")
AddWeaponSound("Weapon_M4A1.ChargeBack", "weapons/m4a1/m4_chargeback.wav")
AddWeaponSound("Weapon_M4A1.ReleaseHandle", "weapons/m4a1/m4_releasehandle.wav")
AddWeaponSound("Weapon_M4A1.Check", "weapons/m4a1/m4_check.wav")
AddWeaponSound("Weapon_M4A1.Forwardassist", "weapons/m4a1/m4_forwardassist.wav")
AddWeaponSound("Weapon_M4A1.DustCover", "weapons/m4a1/m4_dustcover.wav")
AddWeaponSound("Weapon_M4A1.Switch", "weapons/m4a1/m4_selector.wav")
AddWeaponSound("Weapon_M4A1.Magout", "weapons/m4a1/m4_magout.wav")
AddWeaponSound("Weapon_M4A1.MagoutEmpty", "weapons/m4a1/m4_magout_empty.wav")
AddWeaponSound("Weapon_M4A1.Magin", "weapons/m4a1/m4_magin.wav")
AddWeaponSound("Weapon_M4A1.Boltcatch", "weapons/m4a1/m4_boltcatch.wav")

AddWeaponSound("FAS2_SKS.BoltBack", "weapons/sks/sks_boltback.wav")
AddWeaponSound("FAS2_SKS.BoltForward", "weapons/sks/sks_boltforward.wav")
AddWeaponSound("FAS2_SKS.BoltRelease", "weapons/sks/sks_boltrelease.wav")
AddWeaponSound("FAS2_SKS.ClipIn", "weapons/sks/sks_clipin.wav")
AddWeaponSound("FAS2_SKS.InsertNomen", "weapons/sks/sks_insert_nomen.wav")
AddWeaponSound("FAS2_SKS.Insert1", "weapons/sks/sks_insert1.wav")
AddWeaponSound("FAS2_SKS.Insert2", "weapons/sks/sks_insert2.wav")
AddWeaponSound("FAS2_SKS.Insert3", "weapons/sks/sks_insertlast.wav")
AddWeaponSound("FAS2_SKS.LatchOpen", "weapons/sks/sks_latchopen.wav")
AddWeaponSound("FAS2_SKS.LatchClose", "weapons/sks/sks_latchclose.wav")
AddWeaponSound("FAS2_SKS.MagOut", "weapons/sks/sks_magout.wav")
AddWeaponSound("FAS2_SKS.MagOutEmpty", "weapons/sks/sks_magout_empty.wav")
AddWeaponSound("FAS2_SKS.MagIn", "weapons/sks/sks_magin.wav")
AddWeaponSound("FAS2_SKS.RemoveClip", "weapons/sks/sks_removeclip.wav")

--[[!]]AddWeaponSound("Weapon_SKS.BoltBack", "weapons/sks/sks_boltback.wav")
--[[!]]AddWeaponSound("Weapon_SKS.BoltForward", "weapons/sks/sks_boltforward.wav")
--[[!]]AddWeaponSound("Weapon_SKS.BoltRelease", "weapons/sks/sks_boltrelease.wav")
--[[!]]AddWeaponSound("Weapon_SKS.ClipIn", "weapons/sks/sks_clipin.wav")
--[[!]]AddWeaponSound("Weapon_SKS.InsertNomen", "weapons/sks/sks_insert_nomen.wav")
--[[!]]AddWeaponSound("Weapon_SKS.Insert1", "weapons/sks/sks_insert1.wav")
--[[!]]AddWeaponSound("Weapon_SKS.Insert2", "weapons/sks/sks_insert2.wav")
--[[!]]AddWeaponSound("Weapon_SKS.Insert3", "weapons/sks/sks_insertlast.wav")
--[[!]]AddWeaponSound("Weapon_SKS.LatchOpen", "weapons/sks/sks_latchopen.wav")
--[[!]]AddWeaponSound("Weapon_SKS.LatchClose", "weapons/sks/sks_latchclose.wav")
--[[!]]AddWeaponSound("Weapon_SKS.MagOut", "weapons/sks/sks_magout.wav")
--[[!]]AddWeaponSound("Weapon_SKS.MagOutEmpty", "weapons/sks/sks_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_SKS.MagIn", "weapons/sks/sks_magin.wav")
--[[!]]AddWeaponSound("Weapon_SKS.RemoveClip", "weapons/sks/sks_removeclip.wav")

AddWeaponSound("Weapon_ak74.BoltPull", "weapons/ak74/ak74_cock.wav")
AddWeaponSound("Weapon_ak74.MagOutEmpty", "weapons/ak74/ak74_magout_empty.wav")
AddWeaponSound("Weapon_ak74.MagOutEmptyNomen", "weapons/ak74/ak74_magout_empty_nomen.wav")
AddWeaponSound("Weapon_ak74.MagOut", "weapons/ak74/ak74_magout.wav")
AddWeaponSound("Weapon_ak74.MagIn", "weapons/ak74/ak74_magin.wav")

AddWeaponSound("Weapon_Sako95.BoltBack", "weapons/sako95/sako95_boltback.wav")
AddWeaponSound("Weapon_Sako95.BoltForward", "weapons/sako95/sako95_boltforward.wav")
AddWeaponSound("Weapon_Sako95.MagOutEmpty", "weapons/sako95/sako95_magout_empty.wav")
AddWeaponSound("Weapon_Sako95.MagOut", "weapons/sako95/sako95_magout.wav")
AddWeaponSound("Weapon_Sako95.MagIn", "weapons/sako95/sako95_magin.wav")

AddWeaponSound("Weapon_SG550.BoltBack", "weapons/sg55x/sg550_boltback.wav")
AddWeaponSound("Weapon_SG550.BoltForward", "weapons/sg55x/sg550_boltforward.wav")
AddWeaponSound("Weapon_SG550.MagOutEmpty", "weapons/sg55x/sg550_magout_empty.wav")
AddWeaponSound("Weapon_SG550.MagOut", "weapons/sg55x/sg550_magout.wav")
AddWeaponSound("Weapon_SG550.MagIn", "weapons/sg55x/sg550_magin.wav")

AddWeaponSound("Weapon_AK47.BoltPull", "weapons/ak47/ak47_cock.wav")
AddWeaponSound("Weapon_AK47.MagOutEmpty", "weapons/ak47/ak47_magout_empty.wav")
AddWeaponSound("Weapon_AK47.MagOutEmptyNomen", "weapons/ak47/ak47_magout_empty_nomen.wav")
AddWeaponSound("Weapon_AK47.MagOut", "weapons/ak47/ak47_magout.wav")
AddWeaponSound("Weapon_AK47.MagIn", "weapons/ak47/ak47_magin.wav")

AddWeaponSound("Weapon_RBULL.CylinderOpen", "weapons/ragingbull/ragingbull_open.wav")
AddWeaponSound("Weapon_RBULL.Remove", {"weapons/ragingbull/ragingbull_remove1.wav", "weapons/ragingbull/ragingbull_remove2.wav", "weapons/ragingbull/ragingbull_remove3.wav", "weapons/ragingbull/ragingbull_remove4.wav", "weapons/ragingbull/ragingbull_remove5.wav"})
AddWeaponSound("Weapon_RBULL.Insert", {"weapons/ragingbull/ragingbull_insert1.wav", "weapons/ragingbull/ragingbull_insert2.wav", "weapons/ragingbull/ragingbull_insert3.wav", "weapons/ragingbull/ragingbull_insert4.wav", "weapons/ragingbull/ragingbull_insert5.wav"})
AddWeaponSound("Weapon_RBULL.CylinderClose", "weapons/ragingbull/ragingbull_close.wav")
AddWeaponSound("Weapon_RBULL.Jiggle", {"weapons/ragingbull/ragingbull_jiggle1.wav", "weapons/ragingbull/ragingbull_jiggle2.wav", "weapons/ragingbull/ragingbull_jiggle3.wav", "weapons/ragingbull/ragingbull_jiggle4.wav"})
AddWeaponSound("Weapon_RBULL.Extractor", "weapons/ragingbull/ragingbull_extractor.wav")

AddWeaponSound("FAS2_GLOCK20.MagOut", "weapons/glock20/glock20_magout.wav")
AddWeaponSound("FAS2_GLOCK20.MagOutEmpty", "weapons/glock20/glock20_magout_empty.wav")
AddWeaponSound("FAS2_GLOCK20.MagIn", "weapons/glock20/glock20_magin.wav")
AddWeaponSound("FAS2_GLOCK20.SlideRelease", "weapons/glock20/glock20_sliderelease.wav")

--[[!]]AddWeaponSound("Weapon_Glock20.MagOut", "weapons/glock20/glock20_magout.wav")
--[[!]]AddWeaponSound("Weapon_Glock20.MagOutEmpty", "weapons/glock20/glock20_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_Glock20.MagIn", "weapons/glock20/glock20_magin.wav")
--[[!]]AddWeaponSound("Weapon_Glock20.SlideRelease", "weapons/glock20/glock20_sliderelease.wav")

AddWeaponSound("FAS2_M14.Charge", "weapons/m14/m14_charge.wav")
AddWeaponSound("FAS2_M14.BoltRelease", "weapons/m14/m14_boltrelease.wav")
AddWeaponSound("FAS2_M14.MagOutEmpty", "weapons/m14/m14_magout_empty.wav")
AddWeaponSound("FAS2_M14.MagOut", "weapons/m14/m14_magout.wav")
AddWeaponSound("FAS2_M14.MagIn", "weapons/m14/m14_magin.wav")
AddWeaponSound("FAS2_M14.Check", "weapons/m14/m14_check.wav")

AddWeaponSound("FAS2_M14.Charge", "weapons/m14/m14_charge.wav")
AddWeaponSound("FAS2_M14.BoltRelease", "weapons/m14/m14_boltrelease.wav")
AddWeaponSound("FAS2_M14.MagOutEmpty", "weapons/m14/m14_magout_empty.wav")
AddWeaponSound("FAS2_M14.MagOut", "weapons/m14/m14_magout.wav")
AddWeaponSound("FAS2_M14.MagIn", "weapons/m14/m14_magin.wav")
AddWeaponSound("FAS2_M14.Check", "weapons/m14/m14_check.wav")

AddWeaponSound("FAS2_M24.Back", "weapons/m24/m24_back.wav")
AddWeaponSound("FAS2_M24.BoltBack", "weapons/m24/m24_boltback.wav")
AddWeaponSound("FAS2_M24.BoltBackNomen", "weapons/m24/m24_boltback_nomen.wav")
AddWeaponSound("FAS2_M24.BoltDown", "weapons/m24/m24_boltdown.wav")
AddWeaponSound("FAS2_M24.BoltDownNomen", "weapons/m24/m24_boltdown_nomen.wav")
AddWeaponSound("FAS2_M24.BoltForward", "weapons/m24/m24_boltforward.wav")
AddWeaponSound("FAS2_M24.BoltForwardNomen", "weapons/m24/m24_boltforward_nomen.wav")
AddWeaponSound("FAS2_M24.BoltUp", "weapons/m24/m24_boltup.wav")
AddWeaponSound("FAS2_M24.BoltUpNomen", "weapons/m24/m24_boltup_nomen.wav")
AddWeaponSound("FAS2_M24.Butt", "weapons/m24/m24_butt.wav")
AddWeaponSound("FAS2_M24.Eject", "weapons/m24/m24_eject.wav")
AddWeaponSound("FAS2_M24.Forward", "weapons/m24/m24_forward.wav")
AddWeaponSound("FAS2_M24.Insert1", "weapons/m24/m24_insert1.wav")
AddWeaponSound("FAS2_M24.Insert2", "weapons/m24/m24_insert2.wav")
AddWeaponSound("FAS2_M24.Insert3", "weapons/m24/m24_insert3.wav")
AddWeaponSound("FAS2_M24.Insert4", "weapons/m24/m24_insert4.wav")
AddWeaponSound("FAS2_M24.Insert5", "weapons/m24/m24_insert5.wav")
AddWeaponSound("FAS2_M24.Insert5", "weapons/m24/m24_insert5.wav")

--[[!]]AddWeaponSound("Weapon_M24.Back", "weapons/m24/m24_back.wav")
--[[!]]AddWeaponSound("Weapon_M24.Boltback", "weapons/m24/m24_boltback.wav")
--[[!]]AddWeaponSound("Weapon_M24.BoltBackNomen", "weapons/m24/m24_boltback_nomen.wav")
--[[!]]AddWeaponSound("Weapon_M24.Boltdown", "weapons/m24/m24_boltdown.wav")
--[[!]]AddWeaponSound("Weapon_M24.BoltDownNomen", "weapons/m24/m24_boltdown_nomen.wav")
--[[!]]AddWeaponSound("Weapon_M24.Boltforward", "weapons/m24/m24_boltforward.wav")
--[[!]]AddWeaponSound("Weapon_M24.BoltForwardNomen", "weapons/m24/m24_boltforward_nomen.wav")
--[[!]]AddWeaponSound("Weapon_M24.Boltup", "weapons/m24/m24_boltup.wav")
--[[!]]AddWeaponSound("Weapon_M24.BoltUpNomen", "weapons/m24/m24_boltup_nomen.wav")
--[[!]]AddWeaponSound("Weapon_M24.Butt", "weapons/m24/m24_butt.wav")
--[[!]]AddWeaponSound("Weapon_M24.Eject", "weapons/m24/m24_eject.wav")
--[[!]]AddWeaponSound("Weapon_M24.Forward", "weapons/m24/m24_forward.wav")
--[[!]]AddWeaponSound("Weapon_M24.Insert1", "weapons/m24/m24_insert1.wav")
--[[!]]AddWeaponSound("Weapon_M24.Insert2", "weapons/m24/m24_insert2.wav")
--[[!]]AddWeaponSound("Weapon_M24.Insert3", "weapons/m24/m24_insert3.wav")
--[[!]]AddWeaponSound("Weapon_M24.Insert4", "weapons/m24/m24_insert4.wav")
--[[!]]AddWeaponSound("Weapon_M24.Insert5", "weapons/m24/m24_insert5.wav")
--[[!]]AddWeaponSound("Weapon_M24.Insert5", "weapons/m24/m24_insert5.wav")
--[[!]]AddWeaponSound("Weapon_M24.Insert", "weapons/m24/m24_insert1.wav")
--[[!]]AddWeaponSound("Weapon_M24.Safety", "weapons/m24/m24_boltdown.wav")

AddWeaponSound("FAS2_DEAGLE.MagOut", "weapons/deserteagle/de_magout.wav")
AddWeaponSound("FAS2_DEAGLE.MagOutEmpty", "weapons/deserteagle/de_magout_empty.wav")
AddWeaponSound("FAS2_DEAGLE.MagIn", "weapons/deserteagle/de_magin.wav")
AddWeaponSound("FAS2_DEAGLE.MagInPartial", "weapons/deserteagle/de_magin_partial.wav")
AddWeaponSound("FAS2_DEAGLE.MagInNomen", "weapons/deserteagle/de_magin_nomen.wav")
AddWeaponSound("FAS2_DEAGLE.SlideStop", "weapons/deserteagle/de_sliderelease.wav")

--[[!]]AddWeaponSound("Weapon_DEagle.MagOut", "weapons/deserteagle/de_magout.wav")
--[[!]]AddWeaponSound("Weapon_DEagle.MagOutEmpty", "weapons/deserteagle/de_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_DEagle.MagIn", "weapons/deserteagle/de_magin.wav")
--[[!]]AddWeaponSound("Weapon_DEagle.MagInPartial", "weapons/deserteagle/de_magin_partial.wav")
--[[!]]AddWeaponSound("Weapon_DEagle.MagInNomen", "weapons/deserteagle/de_magin_nomen.wav")
--[[!]]AddWeaponSound("Weapon_DEagle.SlideStop", "weapons/deserteagle/de_sliderelease.wav")

AddWeaponSound("FAS2_OTS33.MagOut", "weapons/ots33/ots33_magout.wav")
AddWeaponSound("FAS2_OTS33.MagOutEmpty", "weapons/ots33/ots33_magout_empty.wav")
AddWeaponSound("FAS2_OTS33.MagIn", "weapons/ots33/ots33_magin.wav")
AddWeaponSound("FAS2_OTS33.MagInPartial", "weapons/ots33/ots33_magin_partial.wav")
AddWeaponSound("FAS2_OTS33.SlideBack", "weapons/ots33/ots33_slideback.wav")
AddWeaponSound("FAS2_OTS33.SlideRelease", "weapons/ots33/ots33_sliderelease.wav")

AddWeaponSound("FAS2_M3S90.BoltCatch", "weapons/m3s90p/m3s90_Boltcatch.wav")
AddWeaponSound("FAS2_M3S90.GetAmmo", {"weapons/m3s90p/m3s90_getammo1.wav", "weapons/m3s90p/m3s90_getammo2.wav", "weapons/m3s90p/m3s90_getammo3.wav"})
AddWeaponSound("FAS2_M3S90.LoadEjectorPort", "weapons/m3s90p/m3s90_load_ejectorport.wav")
AddWeaponSound("FAS2_M3S90.Load", {"weapons/m3s90p/m3s90_load1.wav", "weapons/m3s90p/m3s90_load2.wav", "weapons/m3s90p/m3s90_load3.wav", "weapons/m3s90p/m3s90_load4.wav", "weapons/m3s90p/m3s90_load5.wav", "weapons/m3s90p/m3s90_load6.wav", "weapons/m3s90p/m3s90_load7.wav", "weapons/m3s90p/m3s90_load8.wav"})
AddWeaponSound("FAS2_M3S90.Restock", "weapons/m3s90p/m3s90_restock.wav")

--[[!]]AddWeaponSound("Weapon_M3S90.BoltCatch", "weapons/m3s90p/m3s90_Boltcatch.wav")
--[[!]]AddWeaponSound("Weapon_M3S90.GetAmmo", {"weapons/m3s90p/m3s90_getammo1.wav", "weapons/m3s90p/m3s90_getammo2.wav", "weapons/m3s90p/m3s90_getammo3.wav"})
--[[!]]AddWeaponSound("Weapon_M3S90.LoadEjectorPort", "weapons/m3s90p/m3s90_load_ejectorport.wav")
--[[!]]AddWeaponSound("Weapon_M3S90.Load", {"weapons/m3s90p/m3s90_load1.wav", "weapons/m3s90p/m3s90_load2.wav", "weapons/m3s90p/m3s90_load3.wav", "weapons/m3s90p/m3s90_load4.wav", "weapons/m3s90p/m3s90_load5.wav", "weapons/m3s90p/m3s90_load6.wav", "weapons/m3s90p/m3s90_load7.wav", "weapons/m3s90p/m3s90_load8.wav"})
--[[!]]AddWeaponSound("Weapon_M3S90.Restock", "weapons/m3s90p/m3s90_restock.wav")

AddWeaponSound("FAS2_REM870.Insert", {"weapons/rem870/rem870_insert1.wav", "weapons/rem870/rem870_insert2.wav", "weapons/rem870/rem870_insert3.wav"})
AddWeaponSound("FAS2_REM870.PumpBack", {"weapons/rem870/rem870_pump_back.wav", "weapons/rem870/rem870_pump_back1.wav", "weapons/rem870/rem870_pump_back2.wav"})
AddWeaponSound("FAS2_REM870.PumpForward", {"weapons/rem870/rem870_pump_forward.wav", "weapons/rem870/rem870_pump_forward1.wav", "weapons/rem870/rem870_pump_forward2.wav"})

AddWeaponSound("FAS2_KS23.InsertPort", "weapons/ks23/ks23_insert_port.wav")
AddWeaponSound("FAS2_KS23.Insert", {"weapons/ks23/ks23_insert1.wav", "weapons/ks23/ks23_insert2.wav", "weapons/ks23/ks23_insert3.wav"})
AddWeaponSound("FAS2_KS23.PumpBack", "weapons/ks23/ks23_pump_back.wav")
AddWeaponSound("FAS2_KS23.PumpForward", "weapons/ks23/ks23_pump_forward.wav")

AddWeaponSound("FAS2_MAC11.MagOut", "weapons/mac11/mac11_magout.wav")
AddWeaponSound("FAS2_MAC11.MagOutEmpty", "weapons/mac11/mac11_magout_empty.wav")
AddWeaponSound("FAS2_MAC11.MagIn", "weapons/mac11/mac11_magin.wav")
AddWeaponSound("FAS2_MAC11.BoltBack", "weapons/mac11/mac11_boltback.wav")
AddWeaponSound("FAS2_MAC11.BoltForward", "weapons/mac11/mac11_boltforward.wav")

--[[!]]AddWeaponSound("Weapon_Mac11.MagOut", "weapons/mac11/mac11_magout.wav")
--[[!]]AddWeaponSound("Weapon_Mac11.MagOutEmpty", "weapons/mac11/mac11_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_Mac11.MagIn", "weapons/mac11/mac11_magin.wav")
--[[!]]AddWeaponSound("Weapon_Mac11.BoltBack", "weapons/mac11/mac11_boltback.wav")
--[[!]]AddWeaponSound("Weapon_Mac11.BoltForward", "weapons/mac11/mac11_boltforward.wav")

AddWeaponSound("FAS2_PP19.MagOut", "weapons/bizon/bizon_magout.wav")
AddWeaponSound("FAS2_PP19.MagOutEmpty", "weapons/bizon/bizon_magout_empty.wav")
AddWeaponSound("FAS2_PP19.MagLatch", "weapons/bizon/bizon_maglatch.wav")
AddWeaponSound("FAS2_PP19.MagIn", "weapons/bizon/bizon_magin.wav")
AddWeaponSound("FAS2_PP19.BoltPull", "weapons/bizon/bizon_boltpull.wav")

--[[!]]AddWeaponSound("Weapon_Bizon.MagOut", "weapons/bizon/bizon_magout.wav")
--[[!]]AddWeaponSound("Weapon_Bizon.MagOutEmpty", "weapons/bizon/bizon_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_Bizon.MagLatch", "weapons/bizon/bizon_maglatch.wav")
--[[!]]AddWeaponSound("Weapon_Bizon.MagIn", "weapons/bizon/bizon_magin.wav")
--[[!]]AddWeaponSound("Weapon_Bizon.BoltPull", "weapons/bizon/bizon_boltpull.wav")

AddWeaponSound("FAS2_MP5A5.BoltBack", "weapons/mp5/mp5_boltback.wav")
AddWeaponSound("FAS2_MP5A5.BoltCatch", "weapons/mp5/mp5_boltcatch.wav")
AddWeaponSound("FAS2_MP5A5.BoltForward", "weapons/mp5/mp5_boltforward.wav")
AddWeaponSound("FAS2_MP5A5.BoltPull", "weapons/mp5/mp5_boltpull.wav")
AddWeaponSound("FAS2_MP5A5.MagOut", "weapons/mp5/mp5_magout.wav")
AddWeaponSound("FAS2_MP5A5.MagOutEmpty", "weapons/mp5/mp5_magout_empty.wav")
AddWeaponSound("FAS2_MP5A5.MagIn", "weapons/mp5/mp5_magin.wav")
AddWeaponSound("FAS2_MP5A5.SelectorSwitch", "weapons/mp5/mp5_selectorswitch.wav")
AddWeaponSound("FAS2_MP5A5.Stock", "weapons/mp5/mp5_stock.wav")

--[[!]]AddWeaponSound("Weapon_MP5.BoltBack", "weapons/mp5/mp5_boltback.wav")
--[[!]]AddWeaponSound("Weapon_MP5.BoltCatch", "weapons/mp5/mp5_boltcatch.wav")
--[[!]]AddWeaponSound("Weapon_MP5.BoltForward", "weapons/mp5/mp5_boltforward.wav")
--[[!]]AddWeaponSound("Weapon_MP5.BoltPull", "weapons/mp5/mp5_boltpull.wav")
--[[!]]AddWeaponSound("Weapon_MP5.MagOut", "weapons/mp5/mp5_magout.wav")
--[[!]]AddWeaponSound("Weapon_MP5.MagOutEmpty", "weapons/mp5/mp5_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_MP5.MagIn", "weapons/mp5/mp5_magin.wav")
--[[!]]AddWeaponSound("Weapon_MP5.SelectorSwitch", "weapons/mp5/mp5_selectorswitch.wav")
--[[!]]AddWeaponSound("Weapon_MP5.Stock", "weapons/mp5/mp5_stock.wav")

AddWeaponSound("FAS2_UZI.BoltBack", "weapons/uzi/uzi_boltback.wav")
AddWeaponSound("FAS2_UZI.BoltForward", "weapons/uzi/uzi_boltforward.wav")
AddWeaponSound("FAS2_UZI.MagInPartial", "weapons/uzi/uzi_magin_partial.wav")
AddWeaponSound("FAS2_UZI.MagRelease", "weapons/uzi/uzi_magrelease.wav")
AddWeaponSound("FAS2_UZI.MagOut", "weapons/uzi/uzi_magout.wav")
AddWeaponSound("FAS2_UZI.MagOutEmpty", "weapons/uzi/uzi_magout_empty.wav")
AddWeaponSound("FAS2_UZI.MagIn", "weapons/uzi/uzi_magin.wav")
AddWeaponSound("FAS2_UZI.StockUnfold", "weapons/uzi/uzi_stockunfold.wav")

AddWeaponSound("FAS2_MP5K.BoltBack", "weapons/mp5/mp5k_boltback.wav")
AddWeaponSound("FAS2_MP5K.BoltForward", "weapons/mp5/mp5k_boltforward.wav")

AddWeaponSound("FAS2_M21.MagOut", "weapons/m21/m21_magout.wav")
AddWeaponSound("FAS2_M21.MagOutEmpty", "weapons/m21/m21_magout_empty.wav")
AddWeaponSound("FAS2_M21.MagIn", "weapons/m21/m21_magin.wav")

AddWeaponSound("FAS2_G36C.BoltBack", "weapons/g36c/g36c_boltback.wav")
AddWeaponSound("FAS2_G36C.BoltForward", "weapons/g36c/g36c_boltforward.wav")
AddWeaponSound("FAS2_G36C.MagOut", "weapons/g36c/g36c_magout.wav")
AddWeaponSound("FAS2_G36C.MagOutEmpty", "weapons/g36c/g36c_magout_empty.wav")
AddWeaponSound("FAS2_G36C.MagIn", "weapons/g36c/g36c_magin.wav")
AddWeaponSound("FAS2_G36C.Handle", "weapons/g36c/g36c_handle.wav")
AddWeaponSound("FAS2_G36C.Stock", "weapons/g36c/g36c_stock.wav")

AddWeaponSound("FAS2_RPK.BoltBack", "weapons/rpk47/rpk47_boltback.wav")
AddWeaponSound("FAS2_RPK.BoltForward", "weapons/rpk47/rpk47_boltforward.wav")
AddWeaponSound("FAS2_RPK.MagOut", "weapons/rpk47/rpk47_magout.wav")
AddWeaponSound("FAS2_RPK.MagOutEmpty", "weapons/rpk47/rpk47_magout_empty.wav")
AddWeaponSound("FAS2_RPK.MagOutEmptyNomen", "weapons/rpk47/rpk47_magout_empty_nomen.wav")
AddWeaponSound("FAS2_RPK.MagIn", "weapons/rpk47/rpk47_magin.wav")
AddWeaponSound("FAS2_RPK.MagInPartial", "weapons/rpk47/rpk47_magin_partial.wav")

AddWeaponSound("FAS2_SR25.BoltCatch", "weapons/sr25/sr25_boltcatch.wav")
AddWeaponSound("FAS2_SR25.BoltCatchSlap", "weapons/sr25/sr25_boltcatchslap.wav")
AddWeaponSound("FAS2_SR25.ChargingHandle_Back", "weapons/sr25/sr25_charginghandle_back.wav")
AddWeaponSound("FAS2_SR25.ChargingHandle_Forward", "weapons/sr25/sr25_charginghandle_forward.wav")
AddWeaponSound("FAS2_SR25.DustCover", "weapons/sr25/sr25_dustcover.wav")
AddWeaponSound("FAS2_SR25.MagIn", "weapons/sr25/sr25_magin.wav")
AddWeaponSound("FAS2_SR25.MagOut", "weapons/sr25/sr25_magout.wav")
AddWeaponSound("FAS2_SR25.MagOut_Empty", "weapons/sr25/sr25_magout_empty.wav")
AddWeaponSound("FAS2_SR25.MagSlap", "weapons/sr25/sr25_magslap.wav")
AddWeaponSound("FAS2_SR25.Safety", "weapons/sr25/sr25_safety.wav")
AddWeaponSound("FAS2_SR25.StockLock", "weapons/sr25/sr25_stocklock.wav")
AddWeaponSound("FAS2_SR25.StockPull", "weapons/sr25/sr25_stockpull.wav")
AddWeaponSound("FAS2_SR25.StockUnlock", "weapons/sr25/sr25_stockunlock.wav")
AddWeaponSound("FAS2_SR25.SuppressorUnlock", "weapons/sr25/sr25_supressorlock.wav")
AddWeaponSound("FAS2_SR25.SuppressorOn", "weapons/sr25/sr25_supressoron.wav")

AddWeaponSound("FAS2_FAMAS.Cock", "weapons/famas/famas_cock.wav")
AddWeaponSound("FAS2_FAMAS.MagIn", "weapons/famas/famas_magin.wav")
AddWeaponSound("FAS2_FAMAS.MagOut", "weapons/famas/famas_magout.wav")
AddWeaponSound("FAS2_FAMAS.MagOutEmpty", "weapons/famas/famas_magout_empty.wav")
AddWeaponSound("FAS2_FAMAS.Selector", "weapons/famas/famas_selector.wav")
AddWeaponSound("FAS2_FAMAS.SightFlip", "weapons/famas/famas_sight_flip.wav")

--[[!]]AddWeaponSound("Weapon_FAMAS.Cock", "weapons/famas/famas_cock.wav")
--[[!]]AddWeaponSound("Weapon_FAMAS.MagIn", "weapons/famas/famas_magin.wav")
--[[!]]AddWeaponSound("Weapon_FAMAS.MagOut", "weapons/famas/famas_magout.wav")
--[[!]]AddWeaponSound("Weapon_FAMAS.MagOutEmpty", "weapons/famas/famas_magout_empty.wav")
--[[!]]AddWeaponSound("Weapon_FAMAS.Selector", "weapons/famas/famas_selector.wav")
--[[!]]AddWeaponSound("Weapon_FAMAS.SightFlip", "weapons/famas/famas_sight_flip.wav")

AddWeaponSound("FAS2_M82.BoltBack", "weapons/m82/m82_boltback.wav")
AddWeaponSound("FAS2_M82.BoltForward", "weapons/m82/m82_boltforward.wav")
AddWeaponSound("FAS2_M82.MagIn", "weapons/m82/m82_magin.wav")
AddWeaponSound("FAS2_M82.MagOut", "weapons/m82/m82_magout.wav")
AddWeaponSound("FAS2_M82.MagOutEmpty", "weapons/m82/m82_magout_empty.wav")
AddWeaponSound("FAS2_M82.MagRelease", "weapons/m82/m82_magrelease.wav")

AddWeaponSound("FAS2_M67.PinPull", "weapons/explosive_m67/m67_pinpull.wav")
AddWeaponSound("FAS2_M67.Spoon", "weapons/explosive_m67/m67_spoon1.wav")

AddWeaponSound("FAS2_M79.Open", "weapons/explosive_m79/m79_open.wav")
AddWeaponSound("FAS2_M79.Close", "weapons/explosive_m79/m79_close.wav")
AddWeaponSound("FAS2_M79.Remove", "weapons/explosive_m79/m79_remove.wav")
AddWeaponSound("FAS2_M79.Insert", "weapons/explosive_m79/m79_insert.wav")

AddWeaponSound("FAS2_M67.Ring", "weapons/explosive_m67/m67_pinpull.wav")
AddWeaponSound("FAS2_M67.Spoon", "weapons/explosive_m67/m67_spoon1.wav")
AddWeaponSound("FAS2_M67.Safety", "weapons/explosive_m67/m67_safety.wav")

AddWeaponSound("FAS2_M60.BeltInsert", "weapons/m60/m60_belt_insert.wav")
AddWeaponSound("FAS2_M60.BeltRemove", "weapons/m60/m60_belt_remove.wav")
AddWeaponSound("FAS2_M60.Belt", {"weapons/m60/m60_belt1.wav", "weapons/m60/m60_belt2.wav", "weapons/m60/m60_belt3.wav", "weapons/m60/m60_belt4.wav"})
AddWeaponSound("FAS2_M60.Bipod", "weapons/m60/m60_bipod.wav")
AddWeaponSound("FAS2_M60.CardboardInsert", "weapons/m60/m60_cardboard_insert.wav")
AddWeaponSound("FAS2_M60.CardboardRemove", "weapons/m60/m60_cardboard_remove.wav")
AddWeaponSound("FAS2_M60.CardboardRemove_Full", "weapons/m60/m60_cardboard_remove_full.wav")
AddWeaponSound("FAS2_M60.CardboardRip", {"weapons/m60/m60_cardboard_rip1.wav", "weapons/m60/m60_cardboard_rip2.wav"})
AddWeaponSound("FAS2_M60.CarryingHandle", "weapons/m60/m60_carryinghandle.wav")
AddWeaponSound("FAS2_M60.Charge", "weapons/m60/m60_charge.wav")
AddWeaponSound("FAS2_M60.Close", "weapons/m60/m60_close.wav")
AddWeaponSound("FAS2_M60.FeedingMechanism", "weapons/m60/m60_feeding_mechanism.wav")
AddWeaponSound("FAS2_M60.FeedingTray", "weapons/m60/m60_feeding_tray.wav")
AddWeaponSound("FAS2_M60.Flipsights", "weapons/m60/m60_flipsights.wav")
AddWeaponSound("FAS2_M60.Open", "weapons/m60/m60_open.wav")
AddWeaponSound("FAS2_M60.ShoulderRest", "weapons/m60/m60_shoulderrest.wav")
AddWeaponSound("FAS2_M60.StarterTab", "weapons/m60/m60_startertab.wav")
AddWeaponSound("FAS2_M60.VelcroClose", "weapons/m60/m60_velcro_close.wav")
AddWeaponSound("FAS2_M60.VelcroRip", {"weapons/m60/m60_velcro_rip1.wav", "weapons/m60/m60_velcro_rip2.wav"})
