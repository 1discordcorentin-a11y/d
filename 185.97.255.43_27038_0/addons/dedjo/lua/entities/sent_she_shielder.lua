-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_shielder.lua
sound.Add( { name = "xdeshe.ShieldNova", channel = CHAN_STATIC, volume = 1, level = 90, pitch = { 95, 105 }, sound = "npc/advisor/advisorheadvx01.wav" } )
sound.Add( { name = "xdeshe.ShieldSpike", channel = CHAN_STATIC, volume = 0.5, level = 80, pitch = { 140, 160 }, sound = "npc/roller/blade_out.wav" } )
sound.Add( { name = "xdeshe.ShieldStriker", channel = CHAN_STATIC, volume = 0.75, level = 90, pitch = { 95, 105 }, sound = { "ambient/energy/ion_cannon_shot1.wav", "ambient/energy/ion_cannon_shot2.wav", "ambient/energy/ion_cannon_shot3.wav" } } )
sound.Add( { name = "xdeshe.ShieldCharge", channel = CHAN_STATIC, volume = 0.75, level = 75, pitch = { 125, 130 }, sound = { "weapons/stunstick/spark1.wav", "weapons/stunstick/spark2.wav", "weapons/stunstick/spark3.wav" } } )
sound.Add( { name = "xdeshe.ShieldScatter", channel = CHAN_STATIC, volume = 0.75, level = 80, pitch = { 95, 105 }, sound = "npc/roller/remote_yes.wav" } )

if SERVER then
	util.AddNetworkString( "xdeshe_S2C_Shield" )
else
	net.Receive( "xdeshe_S2C_Shield", function( len, ply )
		local tab = util.JSONToTable( net.ReadString() )
		LocalPlayer().xdeshield = ( istable( tab ) and tab or nil )
		xdesh_lerp = SysTime() +0.5  xdesh_amount = 0
	end )
	xdesh_lerp = 0  xdesh_amount = 0  xdesh_full = 0  xdesh_update = 0
end
xdesh_langs = { "#xdeshe.ES6", "#xdeshe.ES7", "#xdeshe.ES8", "#xdeshe.ES9", "#xdeshe.ES10", "#xdeshe.ES11", "#xdeshe.ES12", "#xdeshe.ES13" }
xdesh_infos = { "", "",
    "#xdeshe.ES14",
    "#xdeshe.ES15",
    "#xdeshe.ES16",
    "#xdeshe.ES17",
    "#xdeshe.ES18",
    "#xdeshe.ES19",
}
xdesh_users = {}
local types = {
	[ "#xdeshe.ES6" ] = 0,
	[ "#xdeshe.ES7" ] = 1,
	[ "#xdeshe.ES8" ] = 2,
	[ "#xdeshe.ES9" ] = 3,
	[ "#xdeshe.ES10" ] = 4,
	[ "#xdeshe.ES11" ] = 5,
	[ "#xdeshe.ES12" ] = 6,
    [ "#xdeshe.ES13" ] = 7,
}

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_shielder"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly       = false
ENT.Editable 		= true
ENT.RenderGroup     = RENDERGROUP_BOTH
ENT.Base 			= "base_gmodentity"
ENT.XDE_NextUse 	= 0
ENT.XDE_Used 		= false
ENT.XDE_Seen        = false
ENT.XDE_Lerp        = 0

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "XDE_TP", { KeyName = "xdetp", Edit = { category = "#xdeshe.Configs", title = "#xdeshe.ES1", type = "Combo", values = types, order = 0 } } )
    self:NetworkVar( "Float", 0, "XDE_TC", { KeyName = "xdetc", Edit = { category = "#xdeshe.Configs", title = "#xdeshe.ES2", type = "Float", min = 0, max = 1, order = 1 } } )
	self:NetworkVar( "Int", 1, "XDE_SC", { KeyName = "xdesc", Edit = { category = "#xdeshe.Configs", title = "#xdeshe.ES3", type = "Int", min = 1, max = 5000, order = 2 } } )
	self:NetworkVar( "Float", 1, "XDE_RD", { KeyName = "xderd", Edit = { category = "#xdeshe.Configs", title = "#xdeshe.ES4", type = "Float", min = 0, max = 10, order = 3 } } )
	self:NetworkVar( "Int", 2, "XDE_RS", { KeyName = "xders", Edit = { category = "#xdeshe.Configs", title = "#xdeshe.ES5", type = "Int", min = 1, max = 500, order = 4 } } )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_TP", function( self, name, old, new )
		if old == new then return end
		if new == 0 then self:SetXDE_TC( 0 ) elseif new == 1 then self:SetXDE_TC( 0 )
		elseif new == 2 then self:SetXDE_TC( 1 ) elseif new == 3 then self:SetXDE_TC( 0.5 )
		elseif new == 4 then self:SetXDE_TC( 1 ) elseif new == 5 then self:SetXDE_TC( 0.25 )
        elseif new == 6 then self:SetXDE_TC( 0.25 ) elseif new == 7 then self:SetXDE_TC( 0.75 ) end
	end )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	xdeshe_HelperNote( ply, "sent_shielder", { self.PrintName, "#xdeshe.Editable" } )

	return ent
end
function ENT:GetOverlayText()
	local t1 = "<font=xdeshe_Font2>"..language.GetPhrase( xdesh_langs[ self:GetXDE_TP() +1 ] or "???" ).."</font>"
	if self:GetXDE_TP() != 0 then
		t1 = t1.."\n"..language.GetPhrase( "#xdeshe.ES3" ).." - "..self:GetXDE_SC()
		t1 = t1.."\n"..language.GetPhrase( "#xdeshe.ES4" ).." - "..math.Round( self:GetXDE_RD(), 1 )..language.GetPhrase( "xdeshe.Sec" )
		t1 = t1.."\n"..language.GetPhrase( "#xdeshe.ES5" ).." - "..self:GetXDE_RS()..language.GetPhrase( "xdeshe.PerSec" )
        if self:GetXDE_TP() > 1 then
            t1 = t1.."\n"..language.GetPhrase( "#xdeshe.ES2" ).." - "..math.Round( self:GetXDE_TC()*100 ).."%"
        end
	end
    if self:GetXDE_TP() > 1 then
        t1 = t1.."\n<color=255,128,0>"..( xdesh_infos[ self:GetXDE_TP() +1 ] or "" ).."</color>"
    end
	return t1
end
function ENT:Initialize()
    if CLIENT then return end
	self:SetModel( "models/Items/battery.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
    self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():Wake() self:SetXDE_SC( 100 ) self:SetXDE_RD( 3 )
    self:SetXDE_RS( 2 ) self:SetXDE_TP( 1 ) self:SetXDE_TC( 1 )
    self.XDE_NextUse = CurTime() +0.25
end
function ENT:RefreshData()
    self.XDE_NextUse = 0
    self.XDE_Used = false
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.25
	if !act:IsPlayer() or !act:Alive() or self.XDE_Used then return end
    if act:KeyDown( IN_SPEED ) then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
        return
    end
	if self:GetXDE_TP() > 0 then
		if act.xdeshield then
            local ent = ents.Create( self:GetClass() )
            ent:SetPos( act:WorldSpaceCenter() )
            ent:SetAngles( act:GetAngles() )
            ent:Spawn() ent:Activate()
            ent:GetPhysicsObject():AddVelocity( act:GetAngles():Forward()*32 )
            ent:SetXDE_SC( act.xdeshield[ 1 ] ) ent:SetXDE_RD( act.xdeshield[ 2 ] )
            ent:SetXDE_RS( act.xdeshield[ 3 ] ) ent:SetXDE_TP( act.xdeshield[ 4 ] )
            cleanup.ReplaceEntity( self, ent )
            undo.ReplaceEntity( self, ent )
		end
		xdeshe_PickupNote( act, ( xdesh_langs[ self:GetXDE_TP() +1 ] or "???" ), Vector( 0, 255, 255 ) )
		self.XDE_Used = false  act:EmitSound( "Player.PickupWeapon" ) self:Remove()
		local tab = { self:GetXDE_SC(), self:GetXDE_RD(), self:GetXDE_RS(), self:GetXDE_TP(), self:GetXDE_TC() }
		if act.xdeshield then net.Start( "xdeshe_S2C_Shield" ) net.WriteString( "_" ) net.Send( act ) end
		timer.Create( "["..act:EntIndex().."]xdesh", 0.1, 1, function() if IsValid( act ) and act:Alive() then
			net.Start( "xdeshe_S2C_Shield" ) net.WriteString( util.TableToJSON( tab ) ) net.Send( act )
		end end ) table.insert( xdesh_users, act )
		act.xdeshield = tab  act:SetNWInt( "XDEES_Amount", 0 ) act.xdeshdelay = 0  act.xdeshdelay = CurTime() +tab[ 2 ]  act.xdeshfull = nil
	else
		if !act.xdeshield then
			xdeshe_HintMessage( act, "#xdeshe.ES20", 1, "weapons/ar2/ar2_empty.wav" )
			return
		end
		xdeshe_PickupNote( act, "#xdeshe.ES21", Vector( 255, 0, 0 ) )
		self.XDE_Used = false  act:EmitSound( "AmmoCrate.Open" ) self:Remove()
		net.Start( "xdeshe_S2C_Shield" ) net.WriteString( "_" ) net.Send( act )
		act.xdeshield = nil  act:SetNWInt( "XDEES_Amount", 0 ) act.xdeshdelay = CurTime() +self:GetXDE_RD()
	end
end
function ENT:StartTouch( npc )
	if IsValid( npc ) and npc:IsNPC() and npc:GetNPCState() != NPC_STATE_DEAD and !self.XDE_Used then
		if self:GetXDE_TP() > 0 then
			self.XDE_Used = false  npc:EmitSound( "Player.PickupWeapon" ) self:Remove() table.insert( xdesh_users, npc )
			local tab = { self:GetXDE_SC(), self:GetXDE_RD(), self:GetXDE_RS(), self:GetXDE_TP() }
			npc.xdeshield = tab  npc:SetNWInt( "XDEES_Amount", 0 ) npc.xdeshdelay = CurTime() +tab[ 2 ]  npc.xdeshfull = nil
		elseif npc.xdeshield then
			npc.xdeshield = nil  npc:SetNWInt( "XDEES_Amount", 0 ) npc.xdeshdelay = 0
		end
	end
end
function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed > 300 and "weapon.ImpactHard" or "weapon.ImpactSoft" )
	end
end
function ENT:Think()
	if CLIENT then
        self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
		if self:BeingLookedAtByLocalPlayer() then
			halo.Add( { self }, Color( 0, 255, 255 ), 1, 1, 1 )
		end
        if self.XDE_Seen != self:BeingLookedAtByLocalPlayer() then
            self.XDE_Seen = self:BeingLookedAtByLocalPlayer()  self.XDE_Lerp = SysTime() +0.2
        end
	end
	return true
end
if CLIENT then
    local Mat = Material( "effects/com_shield003a" )
    function ENT:Draw()
        self:DrawModel()
        if self.XDE_Seen or self.XDE_Lerp > SysTime() then
            local ler = math.Clamp( ( self.XDE_Lerp -SysTime() )/0.2, 0, 1 )
            if self.XDE_Seen then ler = 1-ler end
            local pos = self:WorldSpaceCenter():ToScreen() local txt = self:GetOverlayText()
            local mark = markup.Parse( "<color=0,192,255,255><font=xdeshe_Font4>"..txt.."</color></font>", 256 )
            cam.Start2D()
                surface.SetDrawColor( 0, 32, 32, 192*ler )
                surface.DrawRect( pos.x -8 +8, pos.y -8 -ler*mark:GetHeight(), mark:GetWidth() +16, mark:GetHeight() +16 )
                surface.SetDrawColor( 100, 100, 100, 255*ler )
                surface.DrawOutlinedRect( pos.x -8 +8, pos.y -8-ler*mark:GetHeight(), mark:GetWidth() +16, mark:GetHeight() +16, 4 )
                surface.SetDrawColor( 0, 192, 255, 255*ler )
                surface.DrawOutlinedRect( pos.x -8 +8, pos.y -8-ler*mark:GetHeight(), mark:GetWidth() +16, mark:GetHeight() +16, 2 )
                mark:Draw( pos.x +8, pos.y -ler*mark:GetHeight(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255*ler )
            cam.End2D()
        end
        render.SuppressEngineLighting( true )
        render.SetBlend( 1 ) render.MaterialOverride( Mat )
        render.SetColorModulation( 1, 1, 1 )
        self:DrawModel()
        render.SetBlend( 1 ) render.MaterialOverride()
        render.SetColorModulation( 1, 1, 1 )
        render.SuppressEngineLighting( false )
    end
end
if CLIENT then local nam = "xdeshe_supernova"
	local EFFECT = {}
	function EFFECT:Init( data )
		local pos = data:GetOrigin()
		self:SetRenderBounds( -Vector( 1024, 1024, 1024 ), Vector( 1024, 1024, 1024 ) )
        self.EmitAlpha = CurTime() +0.5
        self.Emitter = ParticleEmitter( pos )
        self.EmitNext = 0
        local per = 256*data:GetScale()
        for i=1, 2 do
            local particle = self.Emitter:Add( "particle/warp2_warp", pos )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( 1.5 )
            particle:SetStartSize( 0 )
            particle:SetEndSize( per )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 0, 255, 255 )
            particle:SetLighting( false )
        end
        for i=1, 96 do
            local particle = self.Emitter:Add( "sprites/blueglow2", pos )
            particle:SetVelocity( VectorRand():GetNormalized()*per )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( math.Rand( 1, 3 ) )
            local Size = per/10
            particle:SetStartSize( Size )
            particle:SetEndSize( Size*4 )
            particle:SetStartAlpha( 64 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetGravity( Vector( 0, 0, 32 ) )
            particle:SetAirResistance( per/3 )
            particle:SetLighting( false )
        end
        for i=1, 32 do
            local particle = self.Emitter:Add( "sprites/blueglow2", pos )
            particle:SetVelocity( VectorRand():GetNormalized()*math.Rand( per/2, per ) )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( math.Rand( 1, 2 ) )
            local Size = per/5
            particle:SetStartSize( Size/2 )
            particle:SetEndSize( Size/2 )
            particle:SetStartLength( 0 )
            particle:SetEndLength( Size*3 )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetAirResistance( per/6 )
            particle:SetLighting( false )
        end
		self.Emitter:Finish()
    end
	function EFFECT:Think() return false end
	function EFFECT:Render() return end
	effects.Register( EFFECT, nam )
end
if CLIENT then local nam = "xdeshe_spiked"
	local EFFECT = {}
	function EFFECT:Init( data )
		local pos = data:GetOrigin()
		self:SetRenderBounds( -Vector( 1024, 1024, 1024 ), Vector( 1024, 1024, 1024 ) )
        self.EmitAlpha = CurTime() +0.5
        self.Emitter = ParticleEmitter( pos )
        self.EmitNext = 0
        local per = 128*data:GetScale()
        for i=1, 16 do
            local particle = self.Emitter:Add( "sprites/blueglow2", pos )
            particle:SetVelocity( VectorRand():GetNormalized()*math.Rand( per/4, per/2 ) +data:GetNormal()*per/2 )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( math.Rand( 0.5, 1 ) )
            local Size = per/10
            particle:SetStartSize( Size/4 )
            particle:SetEndSize( Size/4 )
            particle:SetStartLength( 0 )
            particle:SetEndLength( Size*4 )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetAirResistance( per/5 )
            particle:SetLighting( false )
        end
		self.Emitter:Finish()
    end
	function EFFECT:Think() return false end
	function EFFECT:Render() return end
	effects.Register( EFFECT, nam )
end
if CLIENT then local nam = "xdeshe_striker"
	local EFFECT = {}
	function EFFECT:Init( data )
		local pos = data:GetOrigin()
		self:SetRenderBounds( -Vector( 1024, 1024, 1024 ), Vector( 1024, 1024, 1024 ) )
        self.EmitAlpha = CurTime() +0.5
        self.Emitter = ParticleEmitter( pos )
        self.EmitNext = 0
        local per = 64*data:GetScale()
        for i=1, 3 do
            local particle = self.Emitter:Add( "xdeedited/flare", pos )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( 1 )
            particle:SetStartSize( 0 )
            particle:SetEndSize( per )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 0, 192, 255 )
            particle:SetLighting( false )
        end
        for i=1, 1 do
            local particle = self.Emitter:Add( "particle/warp_ripple", pos )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( 0.5 )
            particle:SetStartSize( 0 )
            particle:SetEndSize( per )
            particle:SetStartAlpha( 128 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetLighting( false )
        end
        for i=1, 16 do
            local particle = self.Emitter:Add( "sprites/blueglow2", pos )
            particle:SetVelocity( VectorRand():GetNormalized()*math.Rand( per/4, per/2 ) )
            particle:SetLifeTime( 0 )
            particle:SetDieTime( math.Rand( 0.5, 1 ) )
            local Size = per/10
            particle:SetStartSize( Size/4 )
            particle:SetEndSize( Size/4 )
            particle:SetStartLength( 0 )
            particle:SetEndLength( Size*4 )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )
            particle:SetRoll( math.random( 0, 360 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetAirResistance( per/5 )
            particle:SetLighting( false )
        end
		self.Emitter:Finish()
    end
	function EFFECT:Think() return false end
	function EFFECT:Render() return end
	effects.Register( EFFECT, nam )
end
if true then
	local SENT 			= {}
	SENT.PrintName 		= "Shield Shard"
	SENT.Base 			= "base_gmodentity"
	SENT.Spawnable 		= false
	SENT.RenderGroup 	= RENDERGROUP_BOTH
	SENT.XDE_Used 		= false
    SENT.XDE_Kill       = 0
    SENT.XDE_Delay      = 0
	function SENT:Initialize()
		if !SERVER then return end
		self:SetModel( "models/gibs/scanner_gib02.mdl" )
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetUseType( SIMPLE_USE )
        self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
        self:DrawShadow( false )
		self:PhysWake()
        self:SetModelScale( 0.2, 30 )
        self:SetName( "["..self:EntIndex().."]xdees_shard" )
        self.XDE_Kill = CurTime() +30
        self.XDE_Delay = CurTime() +2
        self:SetTrigger( true )
		xdeshe_NoTool( self )
        local trail = util.SpriteTrail( self, 0, Color( 192, 192, 192, 128 ), false, 16, 0, 1, 0.0625, "sprites/rollermine_shock" )
        trail:SetRenderMode( RENDERMODE_TRANSADD )
	end
    function SENT:Think()
        if SERVER then
            if self.XDE_Kill <= CurTime() and self.XDE_Kill > 0 and !self.XDE_Used then
                self.XDE_Kill = 0  self.XDE_Used = true
                local dis = ents.Create( "env_entity_dissolver" )
                dis:SetKeyValue( "target", self:GetName() )
                dis:SetKeyValue( "dissolvetype", 0 )
                dis:SetOwner( Entity( 0 ) ) dis:Spawn()
                dis:Fire( "Dissolve", self:GetName(), 0 )
                self:DeleteOnRemove( dis )
            end
        end
        self:NextThink( CurTime() +0.1 )
        return true
    end
	function SENT:Use( act )
		if !IsValid( act ) or !act:IsPlayer() or self.XDE_Used or self.XDE_Delay > CurTime() then return end
		if ( act:KeyDown( IN_SPEED ) or !act.xdeshield or act:GetNWInt( "XDEES_Amount" ) >= act.xdeshield[ 1 ] ) and
        !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self ) return
		end self.XDE_Used = true  self:Remove()
        act:SetNWInt( "XDEES_Amount", math.min( act.xdeshield[ 1 ], act:GetNWInt( "XDEES_Amount" ) +math.ceil( act.xdeshield[ 1 ]*0.15 ) ) )
        act:EmitSound( "xdeshe.ShieldCharge" ) act:SetNWFloat( "XDEES_Hit", CurTime() +2 )
        xdeshe_BroadEffect( "ElectricSpark", { Origin = self:GetPos(), Normal = Vector( 0, 0, 1 ), Radius = 1, Magnitude = 2, Scale = 2 } )
        if act:IsPlayer() then xdeshe_PickupNote( act, "Shield Shard", Vector( 0, 255, 255 ) ) end
	end
	function SENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
	function SENT:PhysicsCollide( dat, phy )
		if dat.Speed >= 60 and dat.DeltaTime > 0.2 and !self.XDE_Used then
			self:EmitSound( dat.Speed >= 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft" )
		end
	end
	function SENT:StartTouch( ent )
		if !IsValid( ent ) or !ent.xdeshield or ent:GetNWInt( "XDEES_Amount" ) >= ent.xdeshield[ 1 ] or self.XDE_Delay > CurTime() then return end
        self.XDE_Used = true  self:Remove()
        ent:SetNWInt( "XDEES_Amount", math.min( ent.xdeshield[ 1 ], ent:GetNWInt( "XDEES_Amount" ) +math.ceil( ent.xdeshield[ 1 ]*0.15 ) ) )
        ent:EmitSound( "xdeshe.ShieldCharge" ) ent:SetNWFloat( "XDEES_Hit", CurTime() +2 )
        xdeshe_BroadEffect( "ElectricSpark", { Origin = self:GetPos(), Normal = Vector( 0, 0, 1 ), Radius = 1, Magnitude = 2, Scale = 2 } )
        if ent:IsPlayer() then xdeshe_PickupNote( ent, "Shield Shard", Vector( 0, 255, 255 ) ) end
	end
	function SENT:OnRemove() if self.Emitter then self.Emitter:Finish() end end
	if CLIENT then
        local Mat, Mat2 = xdeshe_OnceMat( "effects/com_shield003a" ), xdeshe_OnceMat( "sprites/light_ignorez" )
		function SENT:Draw()
			self:DrawModel()
            render.SetBlend( 1 ) render.MaterialOverride( Mat )
            render.SetColorModulation( 0, 0.5, 1 )
            self:DrawModel()
            render.SetBlend( 1 ) render.MaterialOverride()
            render.SetColorModulation( 1, 1, 1 )
            render.SetMaterial( Mat2 ) render.DrawSprite( self:GetPos(), 32 +math.sin( SysTime()*2 )*4, 32 +math.sin( SysTime()*2 )*4, Color( 32, 192, 255, 192 ) )
		render.DrawSprite( self:GetPos(), 8 +math.cos( SysTime()*2 )*2, 48 +math.cos( SysTime()*2 )*4, Color( 32, 192, 255, 192 ) )
        end
	end
	scripted_ents.Register( SENT, "sent_she_shield" )
end
