-- oink.industries
-- lua source: addons/script_wos/lua/weapons/weapon_base/sh_anim.lua
local ActIndex = {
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

local ENTITY = FindMetaTable( "Entity" )
local GetTable = ENTITY.GetTable
local GetOwner = ENTITY.GetOwner
local IsNPC = ENTITY.IsNPC

local function FieldTable( self )
	if type( self ) == "table" then return self end
	return GetTable( self )
end

local baseSetupAI = SWEP.SetupWeaponHoldTypeForAI
local aiTemplates = {}

local function SetupAI( self, tab, t )
	if not baseSetupAI or tab.SetupWeaponHoldTypeForAI ~= baseSetupAI then
		return self:SetupWeaponHoldTypeForAI( t )
	end

	local template = aiTemplates[ t ]
	if not template then
		local proxy = {}
		baseSetupAI( proxy, t )
		template = proxy.ActivityTranslateAI or {}
		aiTemplates[ t ] = template
	end

	local copy = {}
	for act, translated in pairs( template ) do copy[ act ] = translated end
	tab.ActivityTranslateAI = copy
end

--[[---------------------------------------------------------
   Name: SetWeaponHoldType
   Desc: Sets up the translation table, to translate from normal 
			standing idle pose, to holding weapon pose.
-----------------------------------------------------------]]
function SWEP:SetWeaponHoldType( t )

	t = string.lower( t )
	local index = ActIndex[ t ]
	local custom = wOS.AnimExtension.TranslateHoldType[ t ]

	if ( index == nil ) and !custom then
		Msg( "SWEP:SetWeaponHoldType - ActIndex[ \""..t.."\" ] isn't set! (defaulting to normal)\n" )
		t = "normal"
		index = ActIndex[ t ]
		custom = wOS.AnimExtension.TranslateHoldType[ t ]
	end

	local translate
	if custom then
		translate = custom:GetActivityList()
	else
		translate = {
			[ ACT_MP_STAND_IDLE ] 				= index,
			[ ACT_MP_WALK ] 					= index+1,
			[ ACT_MP_RUN ] 						= index+2,
			[ ACT_MP_CROUCH_IDLE ] 				= index+3,
			[ ACT_MP_CROUCHWALK ] 				= index+4,
			[ ACT_MP_ATTACK_STAND_PRIMARYFIRE ] = index+5,
			[ ACT_MP_ATTACK_CROUCH_PRIMARYFIRE ] = index+5,
			[ ACT_MP_RELOAD_STAND ]		 		= index+6,
			[ ACT_MP_RELOAD_CROUCH ]		 	= index+6,
			[ ACT_MP_JUMP ] 					= index+7,
			[ ACT_RANGE_ATTACK1 ] 				= index+8,
			[ ACT_MP_SWIM ] 					= index+9,
		}
	end

	-- "normal" jump animation doesn't exist
	if t == "normal" then
		translate[ ACT_MP_JUMP ] = ACT_HL2MP_JUMP_SLAM
	end

	local tab = FieldTable( self )
	tab.ActivityTranslate = translate

	SetupAI( self, tab, t )

end

-- Default hold pos is the pistol
SWEP:SetWeaponHoldType( "pistol" )

--[[---------------------------------------------------------
   Name: weapon:TranslateActivity( )
   Desc: Translate a player's Activity into a weapon's activity
		 So for example, ACT_HL2MP_RUN becomes ACT_HL2MP_RUN_PISTOL
		 Depending on how you want the player to be holding the weapon
-----------------------------------------------------------]]
function SWEP:TranslateActivity( act )

	local tab = FieldTable( self )

	local owner = tab.Owner
	if owner == nil then owner = GetOwner( self ) end

	if ( IsValid( owner ) and IsNPC( owner ) ) then
		local activities = tab.ActivityTranslateAI or self.ActivityTranslateAI
		local translated = activities and activities[ act ]
		if ( translated ) then
			return translated
		end
		return -1
	end

	local activities = tab.ActivityTranslate or self.ActivityTranslate
	local translated = activities and activities[ act ]
	if ( translated != nil ) then
		return translated
	end

	return -1

end

