-- oink.industries
-- lua source: addons/dedjo/lua/entities/xdesc_throw.lua
AddCSLuaFile()

ENT.PrintName 	= ""
ENT.Author 		= "LemonCola3424"
ENT.Base 		= "base_anim"
ENT.Spawnable 	= false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ThrowCls 	= "!V"
ENT.PhysSnd 	= "Grenade.ImpactHard"
ENT.Triggered 	= false
if CLIENT then
	function ENT:Draw()
		self:DrawModel()
		if IsValid( LocalPlayer() ) and !LocalPlayer():ShouldDrawLocalPlayer() and LocalPlayer():GetPos():Distance( self:GetPos() ) <= 1556 then
			cam.Start2D()
			local pos = self:WorldSpaceCenter():ToScreen()
			local xx, yy = math.Round( pos.x ), math.Round( pos.y )
			xx = math.Clamp( xx, ScrW()*0.05, ScrW()*0.95 )
			yy = math.Clamp( yy, ScrH()*0.1, ScrH()*0.9 )
			local dis = LocalPlayer():GetPos():Distance( self:GetPos() )
			local alp = math.Clamp( ( 1024 -dis )/1024, 0, 1 )*200
			local per = math.Clamp( ( self:GetTimeout() -CurTime() )/self:GetTimer(), 0, 1 )
			local red = 255*per +math.abs( math.cos( SysTime()*5 ) )*255*( 1 -per )
			draw.TextShadow( {
				text = self:GetTimer() <= 0 and "C" or "h",
				pos = { xx, yy },
				font = "xdeshe_Font12",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, red, red, alp )
			}, 1, alp )
			local me = math.Round( self:GetPos():Distance( LocalPlayer():GetPos() )*0.01905, 1 )
			draw.TextShadow( {
				text = me.."M",
				pos = { xx, yy +8 },
				font = "xdeshe_Font4",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, red, red, alp )
			}, 1, alp )
			cam.End2D()
		end
	end
end
function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "Timer" )
	self:NetworkVar( "Int", 1, "Diffi" )
	self:NetworkVar( "String", 0, "Nick" )
	self:NetworkVar( "Float", 0, "Timeout" )
	if SERVER then
		self:NetworkVarNotify( "Timer", function( ent, nam, old, new )
			if old == new then return end
			self:SetTimeout( CurTime() +new )
		end )
	end
end
function ENT:OnDuplicated() SafeRemoveEntity( self ) end
function ENT:OnRestore() SafeRemoveEntity( self ) end
function ENT:Initialize()
	self:DrawShadow( false )
	if CLIENT then
		self:SetRenderBounds( Vector( -1024, -1024, -1024 ), Vector( 1024, 1024, 1024 ) )
		return
	end
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:SetUseType( SIMPLE_USE )
	self:SetTrigger( true )
	self:UseTriggerBounds( true, 8 )
	self:SetDiffi( 2 )
end
function ENT:OnTakeDamage( dmg )
	if IsValid( dmg:GetAttacker() ) then
		local atk = dmg:GetAttacker()
		if atk:GetClass() == "xdesc_throw" or atk:GetClass() == "xdesc_bot" then
			return true
		end
	end
	local spec = xdesc.GetSpec()
	if IsValid( spec ) and spec.OnHurt then
		spec:OnHurt( 2, self, dmg )
	end
	self:TakePhysicsDamage( dmg )
end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( self.PhysSnd )
	end
	if xdesc.ths[ self.ThrowCls ] and self:GetTimer() <= 0 and self:GetTimeout() > 0 then
		self:DoOn( phy.HitEntity )
	end
end
function ENT:Use( act )
	if IsValid( act ) and act:IsPlayer() and act:Alive() and !self:IsPlayerHolding() and self:GetPhysicsObject():IsMotionEnabled() then
		act:PickupObject( self )
		self:SetPhysicsAttacker( act, 30 )
	end
end
function ENT:StartTouch( ent )
	if xdesc.ths[ self.ThrowCls ] and self:GetTimer() <= 0 and self:GetTimeout() > 0 then
		self:DoOn( ent )
	end
end
function ENT:Think()
	if CLIENT then return end
	self:NextThink( CurTime() +0.1 )
	if xdesc.ths[ self.ThrowCls ] and self:GetTimer() > 0 and self:GetTimeout() < CurTime() then
		self:DoOn()
	end
end
function ENT:DoOn( ent )
	if !xdesc.ths[ self.ThrowCls ] or self.Triggered then return end
	local data = xdesc.ths[ self.ThrowCls ]
	data:FuncOn( self, ent )
	if data.Timer >= -1 then SafeRemoveEntityDelayed( self, 0.01 ) end
	self.Triggered = true
end
