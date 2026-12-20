-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_target.lua
AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_target"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.ShootAcc 		= {}
ENT.AimLerp 		= 0
ENT.XDE_NextUse 	= 0
function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "XDE_CLK" )
	self:NetworkVar( "Float", 0, "XDE_DMG" )
	self:NetworkVar( "Float", 1, "XDE_ACC" )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	return ent
end
function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/props/cs_militia/haybale_target_02.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false )
	self:SetXDE_CLK( 0 ) self:SetXDE_DMG( 0 ) self:SetXDE_ACC( 0 ) self.ShootAcc = {}
end
function ENT:RefreshData()
	self.XDE_NextUse = 0  self.ShootAcc = {}
	self:SetXDE_CLK( 0 ) self:SetXDE_DMG( 0 ) self:SetXDE_ACC( 0 )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.5
	if !act:IsPlayer() or !act:Alive() then return end self:RemoveAllDecals()
	self:SetXDE_CLK( 0 ) self:SetXDE_DMG( 0 ) self:SetXDE_ACC( 0 ) self.ShootAcc = {}
	self:EmitSound( "Bounce.ShotgunShell" )
end
function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg )
	local atk, pos = dmg:GetAttacker(), dmg:GetDamagePosition()
	if !IsValid( atk ) or ( !atk:IsNPC() and !atk:IsPlayer() ) then return end
	local p2, _ = self:WorldToLocal( pos )
	local p3, _ = LocalToWorld( Vector( 20.4, 6.5, 23.3 ), Angle( 0, 0, 0 ), p2, Angle( 0, 0, 0 ) )
	if math.abs( p3.x ) >= 30 or math.abs( p3.x ) <= 26 then return end
	p3.y = p3.y +14  p3.z = p3.z -46.5
	local per = math.Clamp( 100 -math.Round( math.sqrt( p3.y^2 +p3.z^2 )/20*100, 5 ), 0, 100 )
	table.insert( self.ShootAcc, per )
	if #self.ShootAcc > 10 then table.remove( self.ShootAcc, 1 ) end
	self:SetXDE_CLK( self:GetXDE_CLK() +1 )
	self:SetXDE_DMG( self:GetXDE_DMG() +dmg:GetDamage() )
	local num = 0  for k, v in pairs( self.ShootAcc ) do num = num +v end
	self:SetXDE_ACC( num/#self.ShootAcc )
	if per <= 0 then return end
	timer.Create( "["..atk:EntIndex().."]xdeshe_tsnd", 0.01, 1, function()
		if !IsValid( atk ) or per <= 0 then return end
		if per >= 90 then
			atk:EmitSound( "buttons/button14.wav", 60, 80 +per/100*20, 0.75 )
		else
			atk:EmitSound( "buttons/button17.wav", 60, 80 +per/100*20, 0.75 )
		end
	end )
end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( "Sand.BulletImpact" )
	end
end
function ENT:Draw()
	self:DrawModel() local ply = LocalPlayer()
	if IsValid( ply ) and ply:Alive() and ply:GetEyeTrace().Entity == self then
		if self.AimLerp <= 0 then self.AimLerp = SysTime() +0.25 end
		local ler = 1 -math.Clamp( ( self.AimLerp -SysTime() )/0.25, 0, 1 )
		local xx, yy = ScrW(), ScrH()
		cam.IgnoreZ( true )
		cam.Start2D()
		draw.RoundedBox( 0, xx/2 -128*ler +2, yy*0.4 +2, 256*ler, 3, Color( 32, 32, 32, ler*255 ) )
		draw.RoundedBox( 0, xx/2 -128*ler, yy*0.4, 256*ler, 3, Color( 255, 255, 255, ler*255 ) )
		draw.TextShadow( {
			text = language.GetPhrase( "xdeshe.Target1" ),
			pos = { xx/2 -84*ler, yy*0.4 -12 },
			font = "TargetIDSmall",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255, ler*255 )
		}, 1, ler*255 )
		draw.TextShadow( {
			text = language.GetPhrase( "xdeshe.Target2" ),
			pos = { xx/2, yy*0.4 -12 },
			font = "TargetIDSmall",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255, ler*255 )
		}, 1, ler*255 )
		draw.TextShadow( {
			text = language.GetPhrase( "xdeshe.Target3" ),
			pos = { xx/2 +84*ler, yy*0.4 -12 },
			font = "TargetIDSmall",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255, ler*255 )
		}, 1, ler*255 )
		draw.TextShadow( {
			text = self:GetXDE_CLK(),
			pos = { xx/2 -84*ler, yy*0.4 +16 },
			font = "TargetIDSmall",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255, ler*255 )
		}, 1, ler*255 )
		draw.TextShadow( {
			text = math.Round( self:GetXDE_DMG(), 1 ),
			pos = { xx/2, yy*0.4 +16 },
			font = "TargetIDSmall",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255, ler*255 )
		}, 1, ler*255 )
		draw.TextShadow( {
			text = math.Round( self:GetXDE_ACC(), 2 ).."%",
			pos = { xx/2 +84*ler, yy*0.4 +16 },
			font = "TargetIDSmall",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255, ler*255 )
		}, 1, ler*255 )
		local p1, _ = LocalToWorld( Vector( 20.4, 6.5, 23.3 ), Angle( 0, 0, 0 ), self:GetPos(), Angle( 0, 0, 0 ) )
		draw.TextShadow( {
			text = language.GetPhrase( "xdeshe.Range2" )..language.GetPhrase( "xdeshe.Symbol1" ).." "..math.Round( ply:GetShootPos():Distance( p1 )*0.01905, 1 )..language.GetPhrase( "xdeshe.Meter" ),
			pos = { xx/2, yy*0.4 -36 -( 1-ler )*36 },
			font = "TargetIDSmall",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 255, ler*255 )
		}, 1, ler*255 )
		cam.End2D()
		cam.IgnoreZ( false )
	elseif self.AimLerp > 0 then self.AimLerp = 0 end
end
