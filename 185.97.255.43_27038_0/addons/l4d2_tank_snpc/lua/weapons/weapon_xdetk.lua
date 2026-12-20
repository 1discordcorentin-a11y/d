-- oink.industries
-- lua source: addons/l4d2_tank_snpc/lua/weapons/weapon_xdetk.lua
AddCSLuaFile() -- 不是给你用的，|

SWEP.PrintName		= ""
SWEP.Base 			= "weapon_base"
SWEP.ViewModel		= "models/weapons/c_arms.mdl"
SWEP.WorldModel		= "models/weapons/c_arms.mdl"
SWEP.Spawnable		= false
SWEP.AdminOnly		= true
SWEP.RenderGroup 	= RENDERGROUP_OTHER

local SchedMove = {
	[ 2 ] = ACT_WALK,
	[ 3 ] = ACT_WALK,
	[ 10 ] = ACT_WALK,
	[ 16 ] = ACT_WALK,
	[ 74 ] = ACT_WALK,
	[ 76 ] = ACT_RUN,
}
local Anims = { ACT_RUN, ACT_RUN_ANGRY, ACT_RUN_AGITATED, ACT_RUN_STIMULATED }

function SWEP:ValidOwner()
	local own = self:GetOwner()
	return IsValid( own ) and own.XDETK
end

function SWEP:TranslateActivity( act )
	if !self:ValidOwner() then
		return -1
	end
	local sched = SchedMove[ self:GetOwner():GetCurrentSchedule() ]
	if act == ACT_RESET or act == ACT_IDLE and scred then
		act = scred
	end
	if self.ActivityTranslateAI[ act ] != nil then
		return self.ActivityTranslateAI[ act ]
	end
	return -1
end

function SWEP:SetupWeaponHoldTypeForAI( t, flinch )
	self.ActivityTranslateAI = {}

	local run = ACT_RUN
	if self:ValidOwner() and self.Owner.GetRunAnim then
		run = Anims[ self.Owner:GetRunAnim() ] or run
	end

	self.ActivityTranslateAI[ ACT_CLIMB_UP ]				= ACT_CLIMB_UP
	self.ActivityTranslateAI[ ACT_CLIMB_DOWN ]				= ACT_CLIMB_DOWN
	self.ActivityTranslateAI[ ACT_CLIMB_DISMOUNT ]			= ACT_CLIMB_DISMOUNT
	self.ActivityTranslateAI[ ACT_GLIDE ]					= ACT_JUMP
	self.ActivityTranslateAI[ ACT_JUMP ]					= ACT_JUMP
	self.ActivityTranslateAI[ ACT_LAND ]					= ACT_IDLE

	self.ActivityTranslateAI[ ACT_IDLE ]					= ACT_IDLE_STIMULATED
	self.ActivityTranslateAI[ ACT_WALK ]					= run
	self.ActivityTranslateAI[ ACT_RUN ]						= run

	if flinch then
		self.ActivityTranslateAI[ ACT_SPECIAL_ATTACK1 ] 		= ACT_FLINCH_CHEST
		self.ActivityTranslateAI[ ACT_SPECIAL_ATTACK2 ] 		= ACT_FLINCH_HEAD

		self.ActivityTranslateAI[ ACT_RANGE_ATTACK1 ] 			= ACT_FLINCH_LEFTARM
		self.ActivityTranslateAI[ ACT_RANGE_ATTACK2 ] 			= ACT_FLINCH_RIGHTARM
	else
		self.ActivityTranslateAI[ ACT_SPECIAL_ATTACK1 ] 		= ACT_BUSY_QUEUE
		self.ActivityTranslateAI[ ACT_SPECIAL_ATTACK2 ] 		= ACT_BUSY_STAND
		self.ActivityTranslateAI[ ACT_RANGE_ATTACK1 ] 			= ACT_RANGE_ATTACK_PISTOL
		self.ActivityTranslateAI[ ACT_RANGE_ATTACK2 ] 			= ACT_RANGE_ATTACK_SHOTGUN

		self.ActivityTranslateAI[ ACT_MELEE_ATTACK1 ] 			= ACT_IDLE_HURT
		self.ActivityTranslateAI[ ACT_MELEE_ATTACK2 ] 			= ACT_IDLE_ANGRY
	end
end

if CLIENT then return end

function SWEP:Initialize()
	if !self:ValidOwner() then self:Remove() return end
    self:SetHoldType( "normal" )
end
function SWEP:OnDrop() self:Remove() end
function SWEP:OnDuplicated() self:Remove() end
function SWEP:OnRestore() self:Remove() end
function SWEP:CanBePickedUpByNPCs() return false end
function SWEP:GetCapabilities() return nil end
