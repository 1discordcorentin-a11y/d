-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_erchius.lua
CreateConVar("she_erchius_touch", 0, bit.bor(FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE))

if CLIENT then
	killicon.Add( "sent_she_erchius", "HUD/killicons/erchiusghost", Color( 255, 255, 255, 255 ) )
	xdeshe_ghost = {}
	xdeshe_ghost.note = false
	xdeshe_ghost.pos = nil
	xdeshe_ghost.lpos = nil
	xdeshe_ghost.frame = 1
	xdeshe_ghost.nextframe = 0
	xdeshe_ghost.emitter = nil
	xdeshe_ghost.nextemit = 0
	xdeshe_ghost.anims = {
		{
			Material( "xdeedited/a1.png" ),
			Material( "xdeedited/a2.png" ),
			Material( "xdeedited/a3.png" ),
			Material( "xdeedited/a4.png" ),
			Material( "xdeedited/a5.png" ),
			Material( "xdeedited/a6.png" ),
			Material( "xdeedited/a7.png" ),
			Material( "xdeedited/a8.png" ),
			Material( "xdeedited/a9.png" ),
			Material( "xdeedited/a10.png" ),
			Material( "xdeedited/a11.png" ),
			Material( "xdeedited/a12.png" ),
		}, {
			Material( "xdeedited/b1.png" ),
			Material( "xdeedited/b2.png" ),
			Material( "xdeedited/b3.png" ),
			Material( "xdeedited/b4.png" ),
			Material( "xdeedited/b5.png" ),
			Material( "xdeedited/b6.png" ),
			Material( "xdeedited/b7.png" ),
			Material( "xdeedited/b8.png" ),
			Material( "xdeedited/b9.png" ),
			Material( "xdeedited/b10.png" ),
			Material( "xdeedited/b11.png" ),
			Material( "xdeedited/b12.png" )
		}
	}
	xdeshe_ghost.snd1 = nil
	xdeshe_ghost.snd2 = nil
	xdeshe_ghost.snd3 = nil
	xdeshe_ghost.nextsnd = 0
	net.Receive( "xdeshe_S2C_MoveGhost", function()
		local v2 = net.ReadBool()  local v1 = net.ReadVector()
		if !isbool( v2 ) or !istable( xdeshe_ghost ) then return end
		if v2 == false then xdeshe_ghost.pos = nil  xdeshe_ghost.lpos = nil
		else xdeshe_ghost.pos = v1 end
	end )
else
	util.AddNetworkString( "xdeshe_S2C_MoveGhost" )
end

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_erchius"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly 		= true
ENT.Editable 		= true
ENT.Base 			= "base_gmodentity"
ENT.XDE_Used 		= false
ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
	self:NetworkVar( "Float", 0, "XDE_CA", { KeyName = "xdeca", Edit = { title = "#xdeshe.Amount", type = "Int", category = "#xdeshe.Configs", min = 1, max = 100, order = 0 } } )
	if SERVER then self:NetworkVarNotify( "XDE_CA", self.OnCrystalChanged ) end
end
function ENT:OnCrystalChanged( _, _, amo ) amo = tonumber( amo )
	if !isnumber( amo ) or amo <= 0 then return end amo = math.Clamp( math.Round( amo ), 1, 100 )
	local siz = ( 5 +math.Clamp( ( amo -1 )*0.1, 0, 9.9 ) )
	self:PhysicsInitSphere( siz, "glass" )
	self:SetCollisionBounds( Vector( -siz, -siz, -siz ), Vector( siz, siz, siz ) )
	self:GetPhysicsObject():SetDamping( 1, 1 )
	self:GetPhysicsObject():SetDamping( 2, 10 ) self:PhysWake()
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local tr2 = util.TraceHull( {
		start = tr.StartPos,
		endpos = tr.HitPos,
		filter = { ply, self },
		mins = Vector( -10, -10, -10 ),
		maxs = Vector( 10, 10, 10 ),
		mask = MASK_SHOT_HULL
	} )
	local ent = ents.Create( ClassName )
	ent:SetPos( tr2.HitPos + tr2.HitNormal )
	ent:Spawn()
	ent:Activate()
	ent:GetPhysicsObject():Wake()
	ent:SetXDE_CA( 1 )
	return ent
end
function ENT:Initialize()
	if !SERVER then return end  if self.XDE_Used then self:Remove() return end
	self:SetModel( "models/props_junk/rock001a.mdl" )
	self:PhysicsInitSphere( 5, "glass" )
	self:SetCollisionBounds( Vector( -5, -5, -5 ), Vector( 5, 5, 5 ) )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:GetPhysicsObject():SetMass( 10 )
	self:SetUseType( SIMPLE_USE )
	self:DrawShadow( true )
end
function ENT:RefreshData() if self.XDE_Used then self:Remove() return end end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act ) if !IsValid( act ) or !act:IsPlayer() or !act:Alive() or self.XDE_Used then return end
	local amo = act:GetNWInt( "xdeerchius" )
	if amo >= 1000 or act:KeyDown( IN_SPEED ) then act:PickupObject( self ) return end
	self.XDE_Used = true  self:Remove()
	act:SetNWInt( "xdeerchius", math.min( 1000, amo +math.Round( self:GetXDE_CA() ) ) )
	act:EmitSound( "GlassBottle.ImpactHard" )
end

function ENT:Touch( v )
	if tobool( GetConVar( "she_erchius_touch" ):GetInt() ) then
		self:Use( v )
	end
end

function ENT:OnTakeDamage( dmg )
	if self.XDE_Used then return end self:EmitSound( "Glass.BulletImpact" )
	dmg:SetDamageForce( dmg:GetDamageForce()/10 ) self:TakePhysicsDamage( dmg )
end
function ENT:PhysicsCollide( dat, phy )
	local LastSpeed = math.max( dat.OurOldVelocity:Length(), dat.Speed )
	local NewVelocity = phy:GetVelocity():GetNormalized()
	LastSpeed = math.max( NewVelocity:Length(), LastSpeed )
	local TargetVelocity = NewVelocity*LastSpeed/2
	phy:SetVelocity( TargetVelocity )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed >= 300 and "GlassBottle.ImpactHard" or "GlassBottle.ImpactSoft" )
	end
end
function ENT:Think()
	if CLIENT then
		self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
		if self:BeingLookedAtByLocalPlayer() then
			halo.Add( { self }, Color( 255, 64, 255 ), 2, 2, 2 )
		end
	end
	return true
end
if CLIENT then local Mat = Material( "xdeedited/fuel.png" )
	function ENT:Draw()
		if self:GetRenderMode() == RENDERMODE_NONE or self:GetNoDraw() then return end local dist = math.sqrt( self:GetPos():DistToSqr( LocalPlayer():GetPos() ) )
		if dist <= 4096 then local Col = self:GetColor()  Col = Color( Col.r, Col.g, Col.b, math.max( 0, ( 4096 -dist )/4096*250 ) )
			local siz = 12 +( math.Clamp( math.Round( self:GetXDE_CA() ) -1, 0, 99 )*0.2 )
			render.SetMaterial( Mat ) render.DrawSprite( self:GetPos() +Vector( 0, 0, 2 ), siz, siz, Col )
		end
	end
end
function xdeshe_MoveGhost( ply, pos ) if !SERVER or !IsValid( ply ) or !ply:IsPlayer() then return end
	ply.xdeshe_Ghost = pos
	local v1 = ( isvector( ply.xdeshe_Ghost ) and ply.xdeshe_Ghost or Vector( 0, 0, 0 ) )
	local v2 = ( isvector( pos ) and true or false )
	net.Start( "xdeshe_S2C_MoveGhost" )
	net.WriteBool( v2 )
	net.WriteVector( v1 )
	net.Send( ply )
end 
