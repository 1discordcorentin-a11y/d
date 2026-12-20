-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_supply.lua
local types = {
	[ "#xdeshe.SS1" ] = 0,
	[ "#xdeshe.SS2" ] = 1,
	[ "#xdeshe.SS3" ] = 2,
	[ "#xdeshe.SS4" ] = 3,
	[ "#xdeshe.SS5" ] = 4,
	[ "#xdeshe.SS6" ] = 5,
	[ "#xdeshe.SS7" ] = 6,
	[ "#xdeshe.SS8" ] = 7,
}
local Usages = {
	{
		Name = "#xdeshe.SS1",
		Mdl = "models/healthvial.mdl",
		Snd = "HealthKit.Touch",
		Func = function( _, ent, num )
			if ent:Health() < ent:GetMaxHealth() then
				ent:SetHealth( math.min( ent:Health() +10*num, ent:GetMaxHealth() ) )
				return true
			end
		end
	},
	{
		Name = "#xdeshe.SS2",
		Mdl = "models/items/healthkit.mdl",
		Snd = "WallHealth.Start",
		Func = function( _, ent, num )
			if ent:Health() < ent:GetMaxHealth() then
				ent:SetHealth( math.min( ent:Health() +25*num, ent:GetMaxHealth() ) )
				return true
			end
		end
	},
	{
		Name = "#xdeshe.SS3",
		Mdl = "models/Items/battery.mdl",
		Snd = "ItemBattery.Touch",
		Func = function( _, ent, num )
			if ent:Armor() < ent:GetMaxArmor() then
				ent:SetArmor( math.min( ent:Armor() +15*num, ent:GetMaxArmor() ) )
				return true
			end
		end
	},
	{
		Name = "#xdeshe.SS4",
		Mdl = "models/Items/BoxMRounds.mdl",
		Snd = "PropJeep.AmmoOpen",
		Func = function( _, ent, num )
			local wep = ent:GetActiveWeapon()
			if IsValid( wep ) and ( wep:GetPrimaryAmmoType() != -1 or wep:GetSecondaryAmmoType() != -1 ) then
				local t1, t2 = wep:GetPrimaryAmmoType(), wep:GetSecondaryAmmoType()
				if t1 then
					ent:GiveAmmo( ( wep:GetMaxClip1() > 0 and wep:GetMaxClip1() or 1 )*num, t1 )
				end
				if t2 then
					ent:GiveAmmo( ( wep:GetMaxClip2() > 0 and wep:GetMaxClip2() or 1 )*num, t1 )
				end
				return true
			end
		end
	},
	{
		Name = "#xdeshe.SS5",
		Mdl = "models/Items/car_battery01.mdl",
		Snd = "SuitRecharge.Start",
		Func = function( _, ent, num )
			if ent:Health() < ent:GetMaxHealth() or ent:Armor() < ent:GetMaxArmor() then
				ent:SetHealth( math.max( ent:Health(), ent:GetMaxHealth() ) )
				ent:SetArmor( math.max( ent:Armor(), ent:GetMaxArmor() ) )
				return true
			end
		end
	},
	{
		Name = "#xdeshe.SS6",
		Mdl = "models/Roller.mdl",
		Snd = "explode_4",
		Func = function( _, ent, num, own )
			local pos = own:GetPos()
			timer.Simple( 0, function()
				local ef = EffectData()
				ef:SetOrigin( pos )
				util.Effect( "HelicopterMegaBomb", ef )
			end )
			local dmg = DamageInfo()
			dmg:SetDamageType( bit.bor( DMG_AIRBOAT, DMG_BLAST ) )
			dmg:SetDamage( 100*num )
			dmg:SetAttacker( ent )
			dmg:SetInflictor( ent )
			for k, v in pairs( ents.FindInSphere( own:GetPos(), 2048 ) ) do
				if IsValid( v ) and ( v:IsNPC() or v:IsPlayer() or v:IsNextBot() ) and !v:GetNWBool( "XDESC" ) and v != ent then
					v:TakeDamageInfo( dmg )
				end
			end
			local exp = ents.Create( "env_ar2explosion" )
			exp:SetPos( pos )
			exp:Spawn()
			exp:Fire( "Explode" )
			SafeRemoveEntityDelayed( exp, 1 )
			return true
		end
	},
	{
		Name = "#xdeshe.SS7",
		Mdl = "models/props_c17/clock01.mdl",
		Snd = "NPC_RollerMine.JoltVehicle",
		Func = function( _, ent, num, own )
			local pos = own:GetPos()
			local amo = ent:GetNWFloat( "XDESHE_Inv" )
			ent:SetNWFloat( "XDESHE_Inv", amo <= CurTime() and CurTime() +num*5 or amo +num*5 )
			timer.Simple( 0, function()
				local ef = EffectData()
				ef:SetOrigin( pos )
				util.Effect( "HelicopterMegaBomb", ef )
				local ef = EffectData()
				ef:SetEntity( ent )
				ef:SetScale( ent:GetNWFloat( "XDESHE_Inv" ) -CurTime() )
				util.Effect( "xdeshe_invin", ef )
			end )
			return true
		end
	},
	{
		Name = "#xdeshe.SS8",
		Mdl = "models/dav0r/camera.mdl",
		Snd = "NPC_CScanner.Alert",
		Func = function( _, ent, num, own )
			local pos = own:GetPos()
			timer.Simple( 0, function()
				local ef = EffectData()
				ef:SetOrigin( pos )
				util.Effect( "HelicopterMegaBomb", ef )
			end )
			local amo = ent:GetNWFloat( "XDESHE_Rev" )
			ent:SetNWFloat( "XDESHE_Rev", amo <= CurTime() and CurTime() +num*5 or amo +num*5 )
			return true
		end
	},
}

AddCSLuaFile()
ENT.PrintName 	= "#xdeshe.sent_supply"
ENT.Category 	= "#xdeshe.Category"
ENT.Author 		= "LemonCola3424"
ENT.Base 		= "base_gmodentity"
ENT.Spawnable 	= true
ENT.AdminOnly 	= true
ENT.Editable 	= true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.NextClick 	= 0
ENT.XDE_NextUse = 0

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, math.floor( ( ply:EyeAngles().yaw )/90 )*90, 0 ) )
	ent:Spawn()
	ent:Activate()
	xdeshe_HelperNote( ply, "sent_supply", { self.PrintName, "#xdeshe.Editable" } )

	return ent
end
function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "XDE_On", { KeyName = "xdeon", Edit = { title = "#xdeshe.Enable", category = "#xdeshe.Configs", type = "Boolean", order = 0 } } )
	self:NetworkVar( "Bool", 1, "XDE_SC" )
	self:NetworkVar( "Int", 0, "XDE_Type", { KeyName = "xdetype", Edit = { title = "#xdeshe.SS9", category = "#xdeshe.Configs", type = "Combo", values = types, order = 1 } } )
	self:NetworkVar( "Int", 1, "XDE_Pack", { KeyName = "xdepack", Edit = { title = "#xdeshe.SS10", category = "#xdeshe.Configs", type = "Int", min = 1, max = 20, order = 2 } } )
	self:NetworkVar( "Int", 2, "XDE_Delay", { KeyName = "xdedelay", Edit = { title = "#xdeshe.SS11", category = "#xdeshe.Configs", type = "Int", min = 1, max = 300, order = 3 } } )
	self:NetworkVar( "Float", 0, "XDE_Wait" )
	self:NetworkVar( "Float", 1, "XDE_Removal" )
	self:NetworkVar( "Entity", 0, "XDE_Prop" )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_On", function( self, name, old, new )
		if old == new then return end
		self:SetXDE_Wait( self:GetXDE_SC() and 0 or self:GetXDE_Delay() )
		if IsValid( self.Sprite ) then
			self.Sprite:SetColor( new and Color( 255, 155, 0 ) or Color( 255, 0, 0 ) )
		end
		if IsValid( self:GetXDE_Prop() ) then
			self:GetXDE_Prop():Remove()
		end
	end )
	self:NetworkVarNotify( "XDE_Type", function( self, name, old, new )
		if old == new then return end
		self:SetXDE_Wait( self:GetXDE_Delay() )
		if IsValid( self:GetXDE_Prop() ) then
			self:GetXDE_Prop():Remove()
		end
	end )
	self:NetworkVarNotify( "XDE_Delay", function( self, name, old, new )
		if old == new then return end
		self:SetXDE_Wait( self:GetXDE_Delay() )
	end )
	self:NetworkVarNotify( "XDE_SC", function( self, name, old, new )
		if old == new then return end --随便改RenderMode就给特效整没了啊
		if !new then self:Remove() return end
		self:SetColor( Color( 0, 0, 0, 1 ) )
		self:SetMaterial( "Models/effects/vol_light001" )
		self:SetNotSolid( true ) self:DrawShadow( false )
		self:SetXDE_On( true ) self:SetXDE_Delay( 0 ) self:SetXDE_Wait( 0 )
		self:NextThink( CurTime() ) self:SetXDE_Removal( CurTime() +15 )
		local ent = GetGlobal2Entity( "XDESC" )
		if IsValid( ent ) then ent:SetXDE_Supply( ent:GetXDE_Supply() +1 ) end
		self:CallOnRemove( "XDESC_SupplyOut", function( self )
			if IsValid( ent ) and ent:GetXDE_State() >= 2 then
				ent:SetXDE_Supply( ent:GetXDE_Supply() -1 )
			end
		end )
	end )
end
function ENT:Initialize()
	if CLIENT then
		self:SetRenderBounds( Vector( -128, -128, -128 ), Vector( 128, 128, 128 ) )
		return
	end
	self:SetModel( "models/maxofs2d/hover_plate.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetUseType( SIMPLE_USE )
	self:SetTrigger( true ) self:UseTriggerBounds( true, 4 )
	self:SetRenderMode( RENDERMODE_TRANSALPHA )
	self:SetCollisionGroup( COLLISION_GROUP_WORLD )
	self:SetXDE_Prop( nil ) self:SetXDE_Type( 0 ) self:SetXDE_Pack( 1 ) self:SetXDE_Delay( 30 )
	timer.Simple( 0, function() if IsValid( self ) and !self:GetXDE_SC() then self:ReSprite() end end )
end
function ENT:RefreshData() if self:GetXDE_SC() then self:Remove() return end
	self.XDE_NextUse = 0
	self.NextClick = 0
	self:SetXDE_Prop( nil )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:ReSprite()
	self.Sprite = ents.Create( "env_sprite" )  local spr = self.Sprite
	spr:SetPos( self:GetPos() +Vector( 0, 0, 1 ) )
	spr:SetAngles( self:GetAngles() +Angle( 180, 0, 0 ) )
	spr:SetParent( self )
	spr:SetOwner( self )
	spr:SetKeyValue( "model", "sprites/glow_test02.vmt" )
	spr:SetKeyValue( "scale", 0.5 )
	spr:Spawn()
	spr:Activate()
	self:DeleteOnRemove( spr )
	spr:Fire( "ShowSprite" )
	spr:SetRenderMode( RENDERMODE_TRANSADD )
	spr:SetColor( self:GetXDE_On() and Color( 255, 255, 0 ) or Color( 255, 0, 0 ) )
	self:SetXDE_Wait( self:GetXDE_Delay() )
end
function ENT:StartTouch( ent )
	if !IsValid( ent ) or !ent:IsPlayer() or !IsValid( self:GetXDE_Prop() ) or self.NextClick > CurTime() then return end
	if self:GetXDE_SC() and !ent:GetNWBool( "XDESC" ) then return end
	local use = Usages[ self:GetXDE_Type() +1 ]:Func( ent, self:GetXDE_Pack(), self:GetXDE_Prop() )
	self.NextClick = CurTime() +0.5
	if use != true then
		self:EmitSound( "HL2Player.UseDeny" )
	else
		self:EmitSound( Usages[ self:GetXDE_Type() +1 ].Snd )
		self:GetXDE_Prop():Remove()
		if self:GetXDE_SC() then self:Remove() else self:SetXDE_Wait( !self:GetXDE_On() and 0 or ( self:GetXDE_Delay() +1 ) ) end
		xdeshe_PickupNote( ent, ( Usages[ self:GetXDE_Type() +1 ].Name or "???" ), Vector( 0, 155, 255 ) )
		ent:ScreenFade( SCREENFADE.IN, Color( 55, 255, 255, 64 ), 0.5, 0 )
		if IsValid( self.Sprite ) then self.Sprite:SetColor( Color( 255, 155, 0 ) ) end
		local glo = GetGlobal2Entity( "XDESC" )
		if IsValid( glo ) and self:GetXDE_SC() and !ent:IsBot() and glo:GetXDE_State() >= 2 then
			glo:RecordResult( 5 ) glo:RecordResult( 3, ent:SteamID() )
		end
	end
end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.5
	if !act:IsPlayer() or !act:Alive() then return end
	self:SetXDE_On( !self:GetXDE_On() )
	self:EmitSound( "eli_lab.al_buttonmash" )
end
function ENT:Think()
	if CLIENT then
		self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()
		if !IsValid( ply ) then return true end
		if IsValid( self:GetXDE_Prop() ) and ply:GetPos():Distance( self:GetPos() ) <= 2048 then
			halo.Add( { self:GetXDE_Prop() }, Color( 0, 155, 255 ), 1, 1, 1, true, true )
		end
	else
		local ent = self:GetXDE_Prop()
		self:NextThink( CurTime() +( IsValid( ent ) and 0.1 or 1 ) )
		if !self:GetXDE_On() then return true end
		if !IsValid( ent ) and self:GetXDE_Wait() <= 0 then
			ent = ents.Create( "base_anim" )
			ent:SetAngles( Angle( 45, CurTime()*30 +self:EntIndex(), 0 ) )
			ent:SetPos( self:GetPos() -ent:GetAngles():Forward()*4 +Vector( 0, 0, 28 +math.sin( CurTime()*2 )*2 ) )
			ent:SetModel( Usages[ self:GetXDE_Type() +1 ].Mdl )
			ent:Spawn()
			ent:Activate()
			self:DeleteOnRemove( ent )
			self:SetXDE_Prop( ent )
			self:EmitSound( "AlyxEMP.Discharge" )
			local eff = EffectData()
			eff:SetOrigin( self:GetPos() +Vector( 0, 0, 28 ) )
			eff:SetMagnitude( 1 )
			eff:SetScale( 1 )
			eff:SetRadius( 1 )
			util.Effect( "CBall_Explode", eff )
			if IsValid( self.Sprite ) then
				self.Sprite:SetColor( Color( 0, 155, 255 ) )
			end
			self:NextThink( CurTime() )
		elseif !IsValid( ent ) then
			self:SetXDE_Wait( math.max( 0, self:GetXDE_Wait() -1 ) )
		else
			ent:SetAngles( Angle( 45, CurTime()*30 +self:EntIndex(), 0 ) )
			ent:SetPos( self:GetPos() -ent:GetAngles():Forward()*4 +Vector( 0, 0, 28 +math.sin( CurTime()*2 )*2 ) )
			if self:GetXDE_Removal() > 0 and self:GetXDE_Removal() <= CurTime() +5 then
				if self:GetXDE_Removal() <= CurTime() then ent:Remove()  self:Remove() end
			end
		end
	end
	return true
end
if SERVER then return end
local Mat, Ma2 = xdeshe_OnceMat( "sprites/rollermine_shock" ), xdeshe_OnceMat( "particle/particle_glow_04_additive" )
function ENT:Draw()
	if self:GetXDE_SC() and IsValid( LocalPlayer() ) and !LocalPlayer():GetNWBool( "XDESC" ) then return end
	self:DrawModel()
	if self:GetXDE_On() and !IsValid( self:GetXDE_Prop() ) then
		local sec = math.max( 0, self:GetXDE_Wait() )
		local min = math.floor( sec/60 )
		sec = sec -min*60
		local dis = LocalPlayer():GetPos():Distance( self:GetPos() )
		local alp = math.Clamp( ( 256 -dis )/256, 0, 1 )*200
		local pos = ( self:GetPos() +Vector( 0, 0, 28 ) ):ToScreen()
		local xx, yy = math.Round( pos.x ), math.Round( pos.y )
		local aaa = ( LocalPlayer():GetPos() -self:GetPos() ):Angle()
		cam.Start2D()
		local str, fix = "F", 8
		if self:GetXDE_Type() == 2 then str, fix = "p", 12
		elseif self:GetXDE_Type() == 3 then str, fix = "J", 4
		elseif self:GetXDE_Type() == 4 then str, fix = "E", 16
		elseif self:GetXDE_Type() == 5 then str, fix = "C", -10
		elseif self:GetXDE_Type() == 6 then str, fix = "D", -10
		elseif self:GetXDE_Type() == 7 then str, fix = "G", 12 end

		draw.TextShadow( {
			text = str,
			pos = { xx +fix, yy },
			font = "xdeshe_Font1",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 0, alp )
		}, 1, alp )
		draw.TextShadow( {
			text = xdeshe_SNum( min )..":"..xdeshe_SNum( sec ),
			pos = { xx, yy +16 },
			font = "xdeshe_Font3",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 255, 255, 0, alp )
		}, 1, alp )
		cam.End2D()
		return
	end
	if self:GetXDE_On() and IsValid( self:GetXDE_Prop() ) and IsValid( LocalPlayer() ) then
		cam.Start2D()
		local ler = 1  if ( self:GetXDE_Removal() > 0 and self:GetXDE_Removal() <= CurTime()+5 ) then ler = math.abs( math.sin( CurTime()*4 ) ) end
		local pos = ( self:GetPos() +Vector( 0, 0, 28 ) ):ToScreen()
		local xx, yy = math.Round( pos.x ), math.Round( pos.y )
		xx = math.Clamp( xx, ScrW()*0.05, ScrW()*0.95 )
		yy = math.Clamp( yy, ScrH()*0.1, ScrH()*0.9 )
		local dis = LocalPlayer():GetPos():Distance( self:GetPos() )
		local alp = math.Clamp( ( 2048 -dis )/2048, 0, 1 )*200
		local str, fix = "F", 8
		if self:GetXDE_Type() == 2 then str, fix = "p", 12
		elseif self:GetXDE_Type() == 3 then str, fix = "J", 4
		elseif self:GetXDE_Type() == 4 then str, fix = "E", 16
		elseif self:GetXDE_Type() == 5 then str, fix = "C", -10
		elseif self:GetXDE_Type() == 6 then str, fix = "D", -10
		elseif self:GetXDE_Type() == 7 then str, fix = "G", 12 end

		draw.TextShadow( {
			text = str,
			pos = { xx +fix, yy },
			font = "xdeshe_Font1",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 0, 255, 255, alp*ler )
		}, 1, alp )
		local me = math.Round( self:GetPos():Distance( LocalPlayer():GetPos() )*0.01905, 1 )
		draw.TextShadow( {
			text = me..language.GetPhrase( "xdeshe.Meter" ),
			pos = { xx, yy +16 },
			font = "xdeshe_Font3",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = Color( 0, 255, 255, alp*ler )
		}, 1, alp )
		cam.End2D()
		if LocalPlayer():GetPos():Distance( self:GetPos() ) > 1024 then return end
		local pfr, ran, wid, amo = self:GetPos(), 32, 10, 16
		render.SetMaterial( Mat )
		alp = ( alp -100 )/100
		render.StartBeam( amo )
			for i=0, amo do
				local per = i/amo
				local ext = Vector( -math.sin( SysTime()*5 +i/4 )*16, -math.cos( SysTime()*5 +i/4 )*16, 0 )
				local ex2 = Vector( 0, 0, ran*( i/amo ) )
				render.AddBeam( pfr +ext +ex2, wid, 0, Color( 128*per, 128*per, 128*per, 155*per*alp ) )
			end
		render.EndBeam()
		render.StartBeam( amo )
			for i=0, amo do
				local per = i/amo
				local ext = Vector( math.sin( SysTime()*5 +i/4 )*16, math.cos( SysTime()*5 +i/4 )*16, 0 )
				local ex2 = Vector( 0, 0, ran*( i/amo ) )
				render.AddBeam( pfr +ext +ex2, wid, SysTime() +i, Color( 128*per, 128*per, 128*per, 155*per*alp ) )
			end
		render.EndBeam()
		render.SetMaterial( Ma2 )
		local pe2 = math.abs( math.sin( SysTime()*5 ) )*4, math.abs( math.cos( SysTime()*5 ) )*4
		render.DrawSprite( pfr +Vector( -math.sin( SysTime()*5 +( amo -1 )/4 )*16, -math.cos( SysTime()*5 +( amo -1 )/4 )*16, ran*( amo -1 )/amo ), 2 +pe2, 2 +pe2, Color( 0, 255, 255, 155*alp ) )
		render.DrawSprite( pfr +Vector( math.sin( SysTime()*5 +( amo -1 )/4 )*16, math.cos( SysTime()*5 +( amo -1 )/4 )*16, ran*( amo -1 )/amo ), 2 +pe2, 2 +pe2, Color( 0, 255, 255, 155*alp ) )
	end
end
if CLIENT then local nam = "xdeshe_invin"
	local EFFECT = {}
	function EFFECT:Init( data )
        local ent = data:GetEntity()
        if !IsValid( ent ) or ent:Health() <= 0 then return end
        if IsValid( ent.xdeba_EM ) then ent.xdeba_EM.Keep = 0  ent.xdeba_EM = nil end
		self:SetRenderBounds( ent:OBBMins(), ent:OBBMaxs() )
        self.EmitEntity = ent
        self.Keep = CurTime() +data:GetScale()
		ent.xdeba_EM = self
		self.Emitter = ParticleEmitter( ent:GetPos() )
        for i=1, 1 do
            local particle = self.Emitter:Add( "particle/warp2_warp", ent:WorldSpaceCenter() )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( 0.5 )
            particle:SetStartSize( 0 )
            particle:SetEndSize( 64 )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetLighting( false )
        end
        for i=1, 1 do
            local particle = self.Emitter:Add( "particle/particle_ring_wave_additive", ent:WorldSpaceCenter() )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( 0.5 )
            particle:SetStartSize( 0 )
            particle:SetEndSize( 64 )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetCollide( true )
            particle:SetBounce( 0.1 )
            particle:SetGravity( Vector( 0, 0, 16 ) )
            particle:SetAirResistance( 100 )
            particle:SetLighting( false )
        end
        for i=1, 16 do
            local particle = self.Emitter:Add( "particle/particle_smokegrenade1", ent:WorldSpaceCenter() +VectorRand():GetNormalized()*math.Rand( 0, 64 ) )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( math.Rand( 0.75, 1.5 ) )
            particle:SetStartSize( 24 )
            particle:SetEndSize( math.random( 36, 48 ) )
            particle:SetStartAlpha( 128 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetGravity( Vector( 0, 0, math.Rand( 32, 64 ) ) )
            particle:SetAirResistance( 32 )
            particle:SetLighting( false )
        end
		self.Emitter:Finish()
		local dlight = DynamicLight( 0 )
		if dlight then
			dlight.pos = ent:WorldSpaceCenter()
			dlight.r = 255
			dlight.g = 255
			dlight.b = 255
			dlight.brightness = 1
			dlight.decay = 512
			dlight.size = 256
			dlight.dietime = CurTime()+0.5
		end
    end
	function EFFECT:Think()
        local ent = self.EmitEntity
        if !IsValid( ent ) or !ent:Alive() or self.Keep <= CurTime() then return false end
        self:SetPos( ent:GetPos() )
        return true
    end
    local Mat = Material( "models/props_combine/stasisfield_beam" )
	function EFFECT:Render()
        local ent = self.EmitEntity
        if !IsValid( ent ) or !ent:Alive() or ent:GetNWFloat( "XDESHE_Inv" ) <= CurTime() or ( ent == LocalPlayer() and !ent:ShouldDrawLocalPlayer() ) then return end
		local ler = math.Clamp( ( ent:GetNWFloat( "XDESHE_Inv" ) -CurTime() ), 0, 1 )
        render.SetBlend( ler )
        render.MaterialOverride( Mat )
		local col = HSVToColor( SysTime()%360*100, 1, 1 )
        render.SetColorModulation( col.r/255, col.g/255, col.b/255 )
		ent:DrawModel()
        render.SetBlend( 1 )
        render.MaterialOverride()
        render.SetColorModulation( 1, 1, 1 )
    end
	effects.Register( EFFECT, nam )
end
