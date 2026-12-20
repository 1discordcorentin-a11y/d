-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_arc.lua
if CLIENT then
	killicon.Add( "sent_she_arc", "HUD/killicons/arcpylon", Color( 255, 255, 255, 255 ) )
end

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_arc"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424 (Fixed & Optimized)"
ENT.Spawnable 		= true
ENT.AdminOnly 		= false
ENT.Editable 		= true
ENT.Base 			= "base_gmodentity"
ENT.XDE_NextUse 	= 0
ENT.XDE_NextFire 	= 0
ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_OW" )
	self:NetworkVar( "Entity", 1, "XDE_US" )
	self:NetworkVar( "Bool", 0, "XDE_ON" )
	self:NetworkVar( "Int", 0, "XDE_RA" )
	self:NetworkVar( "Float", 0, "XDE_CH" )
	
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_ON", function( self, name, old, new )
		if old == new then return end 
		self:SetXDE_CH( 0 )
		self:EmitSound( new and "Weapon_PhysCannon.Charge" or "Weapon_PhysCannon.Drop" )
		if self.XDE_Snd then self.XDE_Snd:Stop() end
	end )
end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:SetXDE_OW( ply )
	xdeshe_HelperNote( ply, "sent_arc", { self.PrintName, "#xdeshe.Editable" } )

	return ent
end

function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/props_c17/substation_transformer01d.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetMass( 150 )
		phys:AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
		phys:AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
		phys:EnableMotion( false )
	end
	
	self:SetXDE_ON( false ) 
	self:SetXDE_RA( 512 ) 
	self:SetXDE_CH( 0 ) 
	
	if WireLib and WireLib.CreateInputs then
		self.Inputs = WireLib.CreateSpecialInputs(self, {"Enable","Disable"}, {"NORMAL","NORMAL"})
		self.Outputs = WireLib.CreateSpecialOutputs(self, {"Zap"}, {"NORMAL"})
	end
end

function ENT:TriggerInput( iname, value )
	local ent = self.Entity
	if not ent or not IsValid(ent) then return end
	
	if iname == "Disable" and value > 0 then
		self:SetXDE_ON(false)
	elseif iname == "Enable" and value > 0 then
		self:SetXDE_ON(true)
	end
end

function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_NextFire = 0
	self:SetXDE_CH( 0 )
	self:SetXDE_US( nil )
end

function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end

function ENT:GetOverlayText()
	local status = IsValid( self:GetXDE_US() ) and "Manned" or "Disabled"
	return self.PrintName .. "\nStatus: " .. status
end

function ENT:Use( act )
	if self.XDE_NextUse > CurTime() then return end 
	if !act:IsPlayer() or !act:Alive() then return end

	if IsValid( self:GetXDE_US() ) then
		if self:GetXDE_US() == act then
			act:SetNWEntity( "XDE_ArcPylon", nil )
			self:SetXDE_US( nil )
			self:SetXDE_ON( false )
			self.XDE_NextUse = CurTime() + 0.5
		end
	elseif !IsValid( act:GetNWEntity( "XDE_ArcPylon" ) ) then
		if act:GetPos():DistToSqr( self:GetPos() ) > 16384 then return end
		self:SetXDE_US( act )
		self:SetXDE_OW( act )
		self:SetXDE_ON( true )
		act:SetNWEntity( "XDE_ArcPylon", self )
		self.XDE_NextUse = CurTime() + 0.5
	end
end

function ENT:Think()
	if CLIENT then
		self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()  
		if !IsValid( ply ) or !ply:Alive() then return end
		if self:BeingLookedAtByLocalPlayer() then
			halo.Add( { self }, IsValid( self:GetXDE_US() ) and Color( 0, 255, 255 ) or Color( 255, 0, 0 ), 2, 2, 2 )
			AddWorldTip( self:EntIndex(), self:GetOverlayText(), 0.5, self:WorldSpaceCenter(), self )
		end
	else
		self:NextThink( CurTime() +0.05 )
		local act = self:GetXDE_US()

		if IsValid( act ) then
			if !act:Alive() or act:GetNWEntity( "XDE_ArcPylon" ) != self or act:GetPos():DistToSqr( self:GetPos() ) > 16384 then
				act:SetNWEntity( "XDE_ArcPylon", nil )
				self:SetXDE_US( nil )
				self:SetXDE_ON( false )
				if self.XDE_Snd then self.XDE_Snd:Stop() end
				return true
			end

			if act:KeyDown( IN_ATTACK ) then
				local myPos = self:GetPos()
				local ep = myPos + self:GetUp()*30 + self:GetForward()*8.5 + self:GetRight()*4
				local range = self:GetXDE_RA() > 0 and self:GetXDE_RA() or 512
				local aimDir = act:GetAimVector()
				
				local trc = util.TraceHull( {
					start = ep,
					endpos = ep + aimDir * range,
					filter = { self, act },
					mask = MASK_SHOT,
					mins = Vector( -2, -2, -2 ),
					maxs = Vector( 2, 2, 2 )
				} )

				if self:GetXDE_CH() <= 0 then
					if self.XDE_Snd then self.XDE_Snd:Stop() end
					self.XDE_Snd = CreateSound( self, "train_forcefield" )
					self.XDE_Snd:Play()
					self.XDE_Snd:ChangeVolume( 0, 0 )
					self.XDE_Snd:ChangeVolume( 1, 1 )
					self.XDE_Snd:ChangePitch( 80, 0 )
					self.XDE_Snd:ChangePitch( 120, 1 )
					self:SetXDE_CH( CurTime() + 0.2 )
				elseif self:GetXDE_CH() <= CurTime() then
					self:SetXDE_CH( CurTime() + 0.15 )
					
					local dmgVal = math.random( 15, 20 )
					local dmg = DamageInfo()
					dmg:SetDamage( dmgVal )
					dmg:SetDamagePosition( trc.HitPos )
					dmg:SetDamageForce( aimDir * 8192 )
					dmg:SetDamageType( bit.bor( DMG_AIRBOAT, DMG_BLAST ) )
					dmg:SetAttacker( act )
					dmg:SetInflictor( self )
					
					if IsValid( trc.Entity ) then
						trc.Entity:DispatchTraceAttack( dmg, trc )
					else
						util.BlastDamageInfo( dmg, trc.HitPos, 32 )
					end
					
					util.ScreenShake( trc.HitPos, 5, 5, 0.5, 128 )
					sound.Play( "xdeshe.VGoatFire", trc.HitPos )
					
					local ef = EffectData()
					ef:SetStart( ep - Vector( 0, 0, 2 ) )
					ef:SetOrigin( trc.HitPos )
					util.Effect( "xdeshe_arclaser", ef )
					
					if WireLib then
						WireLib.TriggerOutput(self, "Zap", 1)
						timer.Simple(0.1, function()
							if !IsValid(self) then return end
							WireLib.TriggerOutput(self, "Zap", 0)
						end)
					end
				end
			else
				if self:GetXDE_CH() > 0 then
					self:SetXDE_CH( 0 )
					if self.XDE_Snd then
						self.XDE_Snd:FadeOut( 0.3 )
						self.XDE_Snd:ChangePitch( 80, 0.3 )
					end
				end
			end
		else
			if self:GetXDE_ON() then self:SetXDE_ON( false ) end
			if self:GetXDE_CH() > 0 then self:SetXDE_CH( 0 ) end
			if self.XDE_Snd then self.XDE_Snd:Stop() end
		end
	end
	return true
end

function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end

function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed >= 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft" )
	end
end

function ENT:OnRemove()
	if self.XDE_Snd then self.XDE_Snd:Stop() end
end

if SERVER then return end

local Mat = xdeshe_OnceMat( "effects/laser_citadel1" )
local Ma2 = xdeshe_OnceMat( "particle/particle_glow_04" )

function ENT:Draw()
	self:DrawModel()
	if !self:GetXDE_ON() then return end
	local amo = 1 -( self:GetXDE_CH() > 0 and math.Clamp( ( self:GetXDE_CH() -CurTime() )/0.5, 0, 1 ) or 1 )
	local sp = self:GetPos() +self:GetUp()*11 +self:GetForward()*8.5 +self:GetRight()*4
	local ep = self:GetPos() +self:GetUp()*30 +self:GetForward()*8.5 +self:GetRight()*4
	render.SetMaterial( Mat )
	render.StartBeam( 8 )
		render.AddBeam( sp, 8*amo, SysTime()*10, Color( 128 +amo*128, 128 +amo*128, 128 +amo*128 ) )
		for i=1, 8 -1 do
			local ext = ( ep -sp )*( i/8 )
			local ran = VectorRand():GetNormalized()*math.Rand( 0, 4 )
			render.AddBeam( sp +ext +Vector( ran.x, ran.y, 0 ), 8*amo, SysTime()*10, Color( 64 +amo*128, 128 +amo*128, 128 +amo*128 ) )
		end
		render.AddBeam( ep, 8*amo, SysTime()*10, Color( 64 +amo*128, 128 +amo*128, 128 +amo*128 ) )
	render.EndBeam()
	
	local dlight = DynamicLight( self:EntIndex() )
	if dlight then
		dlight.pos = ep
		dlight.r = 192
		dlight.g = 255
		dlight.b = 255
		dlight.brightness = 2
		dlight.decay = 1000
		dlight.size = 256*amo
		dlight.dietime = CurTime() +1
	end
	render.SetMaterial( Ma2 )
	render.DrawSprite( ep -self:GetUp()*4, 20*amo, 20*amo, Color( 192*amo, 255*amo, 255*amo, 155*amo ) )
end

if CLIENT then 
	local nam = "xdeshe_arclaser"
	local EFFECT = {}
	function EFFECT:Init( data )
		self.StartPos = data:GetStart()
		self.EndPos = data:GetOrigin()
		self.Parts = {}  
		self.Size = math.Rand( 8, 16 )
		local par = math.random( 8, 12 )
		for i=0, par-1 do
			table.insert( self.Parts, self.StartPos +( self.EndPos -self.StartPos )*( i/par ) +VectorRand():GetNormalized() )
		end
		table.insert( self.Parts, self.EndPos )
		self:SetRenderBoundsWS( self.StartPos, self.EndPos )
		self.MaxLife = 0.5
		self.Life = CurTime() +self.MaxLife
		
		local dlight = DynamicLight( 0 )
		if dlight then
			dlight.pos = self.EndPos
			dlight.r = 192
			dlight.g = 255
			dlight.b = 255
			dlight.brightness = 4
			dlight.decay = 1024
			dlight.size = 512
			dlight.dietime = CurTime()+0.5
		end
		
		self.Emitter = ParticleEmitter( self.EndPos )
        for i=1, math.random( 16, 24 ) do
            local particle = self.Emitter:Add( "effects/spark", self.EndPos )
			particle:SetVelocity( VectorRand():GetNormalized()*math.random( 64, 128 ) )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( 0.5 )
			local Siz = math.Rand( 4, 8 )
            particle:SetStartSize( Siz )
            particle:SetEndSize( 0 )
			particle:SetStartLength( Siz*2 )
			particle:SetEndLength( Siz )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetColor( 192, 255, 255 )
            particle:SetLighting( false )
			particle:SetCollide( true )
			particle:SetGravity( Vector( 0, 0, -128 ) )
			particle:SetBounce( 1 )
        end
        for i=1, 1 do
            local particle = self.Emitter:Add( "xdeedited/flare2", self.EndPos )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( 0.25 )
			local Siz = math.Rand( 4, 8 )
            particle:SetStartSize( Siz )
            particle:SetEndSize( Siz*10 )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetColor( 192, 255, 255 )
            particle:SetLighting( false )
        end
		self.Emitter:Finish()
	end
	function EFFECT:Think() return self.Life > CurTime() end
	
	local MatLaser = xdeshe_OnceMat( "effects/laser_citadel1" )
	function EFFECT:Render()
		local per = math.Clamp( ( self.Life -CurTime() )/self.MaxLife, 0, 1 )
		render.SetMaterial( MatLaser )
		render.StartBeam( #self.Parts )
			for i=1, #self.Parts do
				self.Parts[ i ] = self.Parts[ i ] +( i == 1 and Vector( 0, 0, 0 ) or ( Vector( 0, 0, 0.1 ) +VectorRand():GetNormalized() ) )
				render.AddBeam( self.Parts[ i ], math.max( 2, self.Size*per*( 1 -i/#self.Parts ) ), 2, Color( 192*per, 255*per, 255*per, 255*per ) )
			end
		render.EndBeam()
	end
	effects.Register( EFFECT, nam )
end
