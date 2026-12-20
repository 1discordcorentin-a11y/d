-- oink.industries
-- lua source: addons/dedjo/lua/entities/xdesc_dummy.lua
AddCSLuaFile()
ENT.PrintName 	= ""
ENT.Author 		= "LemonCola3424"
ENT.Base 		= "base_nextbot"
ENT.Spawnable 	= false
ENT.RenderGroup = RENDERGROUP_OTHER
if CLIENT then return end
function ENT:Initialize()
	self:SetModel( "models/props_lab/huladoll.mdl" )
	self:SetSolid( SOLID_BBOX )
	self:SetCollisionGroup( COLLISION_GROUP_WORLD )
	self:PhysicsInitShadow()
	self:SetMaxHealth( 0 )
	self:SetHealth( 0 )
	self:SetNoDraw( true )
	self.Follower = Path( "Follow" )
	self.Follower:SetMinLookAheadDistance( 256 )
	self.Follower:SetGoalTolerance( 0 )
	self.loco:SetStepHeight( 32 )
	self.loco:SetJumpHeight( 64 )
	self.loco:SetDeathDropHeight( 8192 )
end
function ENT:OnInjured( dmg ) end
function ENT:OnKilled( dmg ) end
function ENT:RunBehaviour()
	while true do coroutine.wait( 0.1 ) end
end
