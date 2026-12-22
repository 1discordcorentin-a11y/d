-- oink.industries
-- lua source: addons/script_wos/lua/wos/anim_extension/core/sh_holdtypes.lua
--[[-------------------------------------------------------------------
	wiltOS Hold Type Register:
		The core files needed to make your own hold types
			Powered by
						  _ _ _    ___  ____  
				__      _(_) | |_ / _ \/ ___| 
				\ \ /\ / / | | __| | | \___ \ 
				 \ V  V /| | | |_| |_| |___) |
				  \_/\_/ |_|_|\__|\___/|____/ 
											  
 _____         _                 _             _           
|_   _|__  ___| |__  _ __   ___ | | ___   __ _(_) ___  ___ 
  | |/ _ \/ __| '_ \| '_ \ / _ \| |/ _ \ / _` | |/ _ \/ __|
  | |  __/ (__| | | | | | | (_) | | (_) | (_| | |  __/\__ \
  |_|\___|\___|_| |_|_| |_|\___/|_|\___/ \__, |_|\___||___/
                                         |___/             
-------------------------------------------------------------------]]--[[
							  
	Lua Developer: King David
	Contact: http://steamcommunity.com/groups/wiltostech
		
----------------------------------------]]--

wOS.AnimExtension.HoldTypes = wOS.AnimExtension.HoldTypes or {}
wOS.AnimExtension.TranslateHoldType = wOS.AnimExtension.TranslateHoldType or {}

wOS.AnimExtension.ActIndex = {
	[ "pistol" ] 		= ACT_HL2MP_IDLE_PISTOL,
	[ "smg" ] 			= ACT_HL2MP_IDLE_SMG1,
	[ "grenade" ] 		= ACT_HL2MP_IDLE_GRENADE,
	[ "ar2" ] 			= ACT_HL2MP_IDLE_AR2,
	[ "shotgun" ] 		= ACT_HL2MP_IDLE_SHOTGUN,
	[ "rpg" ]	 		= ACT_HL2MP_IDLE_RPG,
	[ "physgun" ] 		= ACT_HL2MP_IDLE_PHYSGUN,
	[ "crossbow" ] 		= ACT_HL2MP_IDLE_CROSSBOW,
	[ "melee" ] 		= ACT_HL2MP_IDLE_MELEE,
	[ "slam" ] 			= ACT_HL2MP_IDLE_SLAM,
	[ "normal" ]		= ACT_HL2MP_IDLE,
	[ "fist" ]			= ACT_HL2MP_IDLE_FIST,
	[ "melee2" ]		= ACT_HL2MP_IDLE_MELEE2,
	[ "passive" ]		= ACT_HL2MP_IDLE_PASSIVE,
	[ "knife" ]			= ACT_HL2MP_IDLE_KNIFE,
	[ "duel" ]			= ACT_HL2MP_IDLE_DUEL,
	[ "camera" ]		= ACT_HL2MP_IDLE_CAMERA,
	[ "gmodrp" ]			= ACT_HL2MP_IDLE_MAGIC,
	[ "revolver" ]		= ACT_HL2MP_IDLE_REVOLVER
}

function wOS.AnimExtension:RegisterHoldtype( data )

	self.TranslateHoldType[ data.HoldType ] = data
    self.HoldTypeMeta:CreateMetaType( self.TranslateHoldType[ data.HoldType ] )
	
	if data.BaseHoldType then
		if prone then
			if prone.animations then
				if prone.animations.WeaponAnims then
					prone.animations.WeaponAnims.moving[ data.HoldType ] = prone.animations.WeaponAnims.moving[ data.BaseHoldType ]
					prone.animations.WeaponAnims.idle[ data.HoldType ] = prone.animations.WeaponAnims.idle[ data.BaseHoldType ]
				end
			end
		end
	end

	print( "[wOS] Registered new Hold Type: " .. data.Name )
	
end

local meta = FindMetaTable( "Player" )
local ENTITY = FindMetaTable( "Entity" )

local AttackTable = {
[ ACT_MP_ATTACK_STAND_PRIMARYFIRE  ] = true,
[ ACT_MP_ATTACK_CROUCH_PRIMARYFIRE  ] = true,
[ ACT_MP_ATTACK_STAND_SECONDARYFIRE  ] = true,
[ ACT_MP_ATTACK_CROUCH_SECONDARYFIRE  ] = true,
}

local _TranslateWeaponActivity = meta.TranslateWeaponActivity
if _TranslateWeaponActivity == wOS.AnimExtension.TranslateWeaponActivity then
	_TranslateWeaponActivity = wOS.AnimExtension.BaseTranslateWeaponActivity
end
wOS.AnimExtension.BaseTranslateWeaponActivity = _TranslateWeaponActivity

function meta:TranslateWeaponActivity( act )

	if AttackTable[ act ] then
		local wep = self:GetActiveWeapon()
		if IsValid( wep ) then  
			local holdtype = wep:GetHoldType()
			if wOS.AnimExtension.TranslateHoldType[ holdtype ] then
				local ATTACK_DATA = wOS.AnimExtension.TranslateHoldType[ holdtype ]:GetActData( act )
				if ATTACK_DATA then
					local anim = self:LookupSequence( ATTACK_DATA.Sequence )
					if anim and anim > 0 then
						self:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, anim, 0, true )
						self:AnimSetGestureWeight( GESTURE_SLOT_VCD, ATTACK_DATA.Weight or 1 )
					end
				end
			end
		end
	end
	
	return _TranslateWeaponActivity( self, act )

end
wOS.AnimExtension.TranslateWeaponActivity = meta.TranslateWeaponActivity


-- local _DoAnimationEvent = meta.DoAnimationEvent
-- function meta:DoAnimationEvent( ply, event, data )

-- 	local act = _DoAnimationEvent( self, ply, event, data )
-- 	print( act )
-- 	local wep = self:GetActiveWeapon()
-- 	if IsValid( wep ) then  
-- 		local holdtype = wep:GetHoldType()
-- 		if wOS.AnimExtension.TranslateHoldType[ holdtype ] then
-- 			local result = wOS.AnimExtension.TranslateHoldType[ holdtype ][ act ]
-- 			if result then
-- 				if istable( result ) then
-- 					result = table.Random( result )
-- 				end
-- 				if isstring( result ) then
-- 					local anim = ply:LookupSequence( result )	
-- 					ply.ActOverrider = act
-- 					ply.SequenceTime = CurTime() + ply:SequenceDuration( anim )
-- 				end
-- 			end
-- 		end
-- 	end
	
-- 	return act
-- end

hook.Add( "DoAnimationEvent", "wOS.AnimExtension.CustomTriggers", function( ply, event, data ) 

	local wep = ply:GetActiveWeapon()
	if !IsValid( wep ) then return end
	local holdtype = wep:GetHoldType()
	if !wOS.AnimExtension.TranslateHoldType[ holdtype ] then return end

	local act = 9999
	local crouch = ply:Crouching()
	if event == PLAYERANIMEVENT_RELOAD then
		act = ( crouch and ACT_MP_RELOAD_CROUCH ) or ACT_MP_RELOAD_STAND
	elseif event == PLAYERANIMEVENT_ATTACK_SECONDARY then
		act = ( crouch and ACT_MP_ATTACK_CROUCH_SECONDARYFIRE ) or ACT_MP_ATTACK_STAND_SECONDARYFIRE
	end

	local ATTACK_DATA = wOS.AnimExtension.TranslateHoldType[ holdtype ]:GetActData( act )
	if !ATTACK_DATA then return end

	local anim = ply:LookupSequence( ATTACK_DATA.Sequence )
	if not anim or anim <= 0 then return end
	ply:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, anim, 0, true ) //Figure out weight to make it balanced!
	ply:AnimSetGestureWeight( GESTURE_SLOT_VCD, ATTACK_DATA.Weight or 1 )

	return ACT_INVALID
end )

local extension = wOS.AnimExtension
local WEAPON = FindMetaTable( "Weapon" )
local Ent_GetTable = ENTITY.GetTable
local Ent_IsValid = ENTITY.IsValid
local Ent_GetModel = ENTITY.GetModel
local Ent_SetCycle = ENTITY.SetCycle
local Ent_LookupSequence = ENTITY.LookupSequence
local Ent_GetSequenceName = ENTITY.GetSequenceName
local Ent_SelectWeightedSequence = ENTITY.SelectWeightedSequence
local Ply_GetActiveWeapon = meta.GetActiveWeapon
local Ply_KeyDown = meta.KeyDown
local Wep_GetHoldType = WEAPON.GetHoldType
local ACT_MP_RUN, ACT_MP_SPRINT, IN_SPEED = ACT_MP_RUN, ACT_MP_SPRINT, IN_SPEED

local sequenceIdsByModel = {}

function extension.GetMovementSequenceID( ply, name )
	if isnumber( name ) then return Ent_SelectWeightedSequence( ply, name ) end

	local model = Ent_GetModel( ply )
	local ids = sequenceIdsByModel[ model ]
	if ids then
		local cached = ids[ name ]
		if cached then return cached end
	end

	local id = Ent_LookupSequence( ply, name )
	if model and id >= 0 and Ent_GetSequenceName( ply, id ) == name then
		if not ids then
			ids = {}
			sequenceIdsByModel[ model ] = ids
		end
		ids[ name ] = id
	end
	return id
end

local function installAnimationHook()
	if not GAMEMODE or not GAMEMODE.CalcMainActivity then return end
	local baseActivity = GAMEMODE.CalcMainActivity
	if baseActivity == extension.CalcMainActivity then
		baseActivity = extension.BaseCalcMainActivity
		if not baseActivity then return end
	end
	extension.BaseCalcMainActivity = baseActivity
	local translate = extension.TranslateHoldType
	function GAMEMODE:CalcMainActivity( ply, vel )
		local act, seq = baseActivity( self, ply, vel )
		local tab = Ent_GetTable( ply )
		local changed = tab.LastAct ~= act
		local isProne = prone and ply.IsProne
		if isProne and isProne( ply ) then
			if changed then tab.LastAct = act end
			return act, seq
		end

		local wep = Ply_GetActiveWeapon( ply )
		local holdtype = wep and Ent_IsValid( wep ) and translate[ Wep_GetHoldType( wep ) ]
		if holdtype then
			local getSequence = extension.HoldTypeMeta.GetMovementSequence
			local name = getSequence( holdtype, act )
			if act == ACT_MP_RUN and Ply_KeyDown( ply, IN_SPEED ) then
				name = getSequence( holdtype, ACT_MP_SPRINT ) or name
			end
			if name then
				local sequence = extension.GetMovementSequenceID( ply, name )
				if sequence and sequence > 0 then seq = sequence end
			end
		end

		if changed then
			Ent_SetCycle( ply, 0 )
			tab.LastAct = act
		end
		return act, seq
	end
	extension.CalcMainActivity = GAMEMODE.CalcMainActivity
end

hook.Add('Initialize', 'wOS.AnimExtension.CustomSequenceHoldtypes', installAnimationHook)
hook.Add('OnReloaded', 'wOS.AnimExtension.Reload', function()
	sequenceIdsByModel = {}
	timer.Create('wOS.AnimExtension.Reload', 0.1, 1, function()
		installAnimationHook()
		for _, data in pairs(wOS.AnimExtension.TranslateHoldType) do
			wOS.AnimExtension.HoldTypeMeta:CreateMetaType(data)
		end

		for _, ply in ipairs(player.GetAll()) do
			for _, weapon in ipairs(ply:GetWeapons()) do
				if weapon.SetWeaponHoldType then
					weapon:SetWeaponHoldType(weapon:GetHoldType())
				end
			end

			ply.LastAct = nil
			ply:AnimRestartMainSequence()
		end
	end)
end)

if SERVER then return end

concommand.Add( "wos_base_help", function( ply, cmd, args )
	MsgC( Color( 255, 255, 255 ), "------------------ ", Color( 133, 173, 219 ), "wiltOS HELP PRINT", Color( 255, 255, 255 ), " ----------------------\n" )
	MsgC( Color( 255, 255, 255 ), "Addon Path Check: " )
	LocalPlayer():ConCommand( "whereis models/m_anm.mdl" )
	timer.Simple( 0.01, function()
	
		MsgC( color_white, "\nPlease ensure the addon path above points to ", Color( 0, 255, 0 ), "'[wOS] Animation Extension - Base'\n")
		MsgC( color_white, "If it does not, unsubscribe to the addon it does point to and get the Animation Base\n")
		print("\n")

		local seq = LocalPlayer():LookupSequence( "_base_wiltos_enabled_" )
		local resp = ( seq >= 0 and Color( 0, 255, 0 ) ) or Color( 255, 0, 0 )
		MsgC( color_white, "Sequence Check: ", resp, "\t", seq, "\n" )
		MsgC( color_white, "If the above sequence check is ", Color( 255, 0, 0 ), -1, color_white, " and the addon above points to the correct location,\nensure your model is a ", Color( 0, 255, 0 ), "PLAYER MODEL", color_white, " and not an ", Color( 255, 0, 0 ), "NPC MODEL\n" )
		MsgC( color_white, "Run this commmand again as a default GMod player model. If it still prints ", Color( 255, 0, 0 ), -1, color_white, " your Animation Base may be outdated\n" )

		print( "\n" )
		MsgC( color_white, "You can find the link here: https://steamcommunity.com/sharedfiles/filedetails/?id=757604550\n")
		MsgC( Color( 255, 255, 255 ), "-----------------------------------------------------------\n" )
	end )
end )

