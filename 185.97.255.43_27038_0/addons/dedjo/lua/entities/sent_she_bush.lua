-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_bush.lua
if CLIENT then
	xdebs_lerp = 0  xdebs_on = false
	xdebs_hide = 0  xdebs_o2 = false
end
AddCSLuaFile()
ENT.PrintName 		= "#xdeshe.sent_bush"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT
ENT.Base 			= "base_gmodentity"
ENT.XDE_Dead 		= false
ENT.XDE_Bush 		= nil
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos -tr.HitNormal )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize() self:DrawShadow( false )
	if CLIENT then return end
	self:SetModel( "models/props_phx/construct/plastic/plastic_panel3x3.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetCollisionGroup( COLLISION_GROUP_WORLD )
	self:SetTrigger( true ) self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false ) self:SetRenderMode( RENDERMODE_TRANSCOLOR )

	self.XDE_Bush = ents.Create( "prop_dynamic" ) local bush = self.XDE_Bush
	bush:SetModel( "models/props/de_inferno/bushgreenbig.mdl" )
	bush:SetPos( self:GetPos() ) bush:SetAngles( self:LocalToWorldAngles( Angle( 0, math.random( 0, 360 ), 0 ) ) )
	bush:SetOwner( self ) bush:SetParent( self ) bush:SetModelScale( math.Rand( 1.25, 1.5 ), 0.01 )
	bush:Spawn() bush:Activate() bush:SetNotSolid( true ) self:DeleteOnRemove( bush )
	bush:SetColor( Color( math.random( 216, 255 ), math.random( 216, 255 ), math.random( 216, 255 ) ) )
	bush:SetRenderMode( RENDERMODE_TRANSALPHA )
end
function ENT:RefreshData()
	if self.XDE_Dead then self:Remove() return end
	self.XDE_Bush = nil
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Touch( ent )
	if ent:IsPlayer() and ent:Alive() and !self.XDE_Dead and ent:GetMoveType() == MOVETYPE_WALK and !ent:IsVehicle() then
		local hid = ent:GetNWFloat( "XDESHE_Hide" )
		if hid <= CurTime() +0.5 then ent:SetNWFloat( "XDESHE_Hide", CurTime() +1 ) end
	end
end
function ENT:OnTakeDamage( dmg )
	local bush = self.XDE_Bush
	if IsValid( bush ) and xdeshe_IsFireDmg( dmg ) and !dmg:IsDamageType( DMG_BULLET ) and !bush:IsOnFire() and !self.XDE_Dead then
		bush:Ignite( 360 )
	end
end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( math.random( 0, 1 ) == 1 and "Grass.StepLeft" or "Grass.StepRight" )
	end
end
if CLIENT then function ENT:Draw() end return end
function ENT:Think()
	if IsValid( self.XDE_Bush ) and self.XDE_Bush:IsOnFire() and !self.XDE_Dead then
		self:NextThink( CurTime() ) local bush = self.XDE_Bush
		local col, blk = bush:GetColor(), math.Rand( 0, 1 )
		if col != Color( 0, 0, 0 ) then
			bush:SetColor( Color( math.max( 0, col.r-blk ), math.max( 0, col.g-blk ), math.max( 0, col.b-blk ) ) )
			if bush:GetColor() == Color( 0, 0, 0 ) then self.XDE_Dead = true
				local num = math.Rand( 3, 6 )
				bush:SetModelScale( bush:GetModelScale()*math.Rand( 0.75, 0.9 ), num )
				timer.Simple( num*1.5, function() if IsValid( self ) and IsValid( bush ) and self.XDE_Dead then
					bush:SetRenderFX( 5 ) bush:Extinguish()
					SafeRemoveEntityDelayed( bush, 2 )
				end end )
			end
		end
		return true
	end
end
