-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_luck.lua
local LUCK1_WEPS = { "weapon_crowbar", "weapon_stunstick", "weapon_pistol", "weapon_357", "weapon_bugbait", "weapon_crossbow", "weapon_ar2", "weapon_physcannon", "weapon_shotgun", "weapon_smg1", "weapon_rpg" }
local LUCK2_AMMO = { "item_ammo_357_large", "item_ammo_ar2_large", "item_ammo_ar2_altfire", "item_ammo_crossbow", "item_ammo_pistol_large", "item_rpg_round", "item_box_buckshot", "item_ammo_smg1_large", "item_ammo_smg1_grenade" }

-- Кэш для всех серверных аддонов на оружие (TFA, ArcCW, M9K и т.д.)
local SERVER_WEAPONS_CACHE = {}

local function UpdateWeaponCache()
	SERVER_WEAPONS_CACHE = {}
	for _, v in pairs( weapons.GetList() ) do
		if istable( v ) and v.ClassName and not v.AdminOnly and v.Spawnable then
			-- Исключаем технические инструменты, чтобы падало только реальное оружие
			if v.ClassName ~= "gmod_tool" and v.ClassName ~= "weapon_physgun" and v.ClassName ~= "gmod_camera" then
				table.insert( SERVER_WEAPONS_CACHE, v.ClassName )
			end
		end
	end
end

local function GetRandomServerWeapon()
	if #SERVER_WEAPONS_CACHE == 0 then UpdateWeaponCache() end
	if #SERVER_WEAPONS_CACHE > 0 then
		return SERVER_WEAPONS_CACHE[ math.random( #SERVER_WEAPONS_CACHE ) ]
	end
	return "weapon_smg1" -- Фолбэк, если серверных паков вдруг нет
end

-- Умная очистка через 30 секунд
local function CleanupEntity( ent )
	timer.Simple( 30, function()
		if IsValid( ent ) then
			-- Не удаляем, если предмет в инвентаре у игрока или его держат физганом
			if ent:IsWeapon() and ( IsValid( ent:GetOwner() ) or IsValid( ent.Owner ) ) then return end
			if ent:IsPlayerHolding() then return end
			ent:Remove()
		end
	end )
end

local POOL = {
	-- 1. Стандартное оружие HL2
	{ "xdeshe.Luck1", Color( 255, 255, 255 ), function( ent )
		local cls, tab = LUCK1_WEPS[ math.random( #LUCK1_WEPS ) ], {}
		for i=1, math.random( 1, 2 ) do
			local wep = ents.Create( cls )
			wep:SetPos( ent:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( -8, 8 ) +ent:GetUp()*8 )
			wep:SetAngles( Angle( 0, math.random( 0, 360 ), 0 ) )
			wep:Spawn()
			wep:Activate()
			table.insert( tab, wep )
			CleanupEntity( wep )
		end
		return tab
	end },
	
	-- 2. Кастомное серверное оружие из паков
	{ "xdeshe.Luck2", Color( 255, 255, 0 ), function( ent )
		local tab = {}
		local cls = GetRandomServerWeapon()
		for i=1, math.random( 1, 2 ) do
			local wep = ents.Create( cls )
			wep:SetPos( ent:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( -8, 8 ) +ent:GetUp()*8 )
			wep:SetAngles( Angle( 0, math.random( 0, 360 ), 0 ) )
			wep:Spawn()
			wep:Activate()
			table.insert( tab, wep )
			CleanupEntity( wep )
		end
		return tab
	end },

	-- 3. Еще больше шансов на серверное оружие
	{ "xdeshe.Luck3", Color( 255, 255, 0 ), function( ent )
		local tab = {}
		local cls = GetRandomServerWeapon()
		for i=1, math.random( 1, 2 ) do
			local wep = ents.Create( cls )
			wep:SetPos( ent:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( -8, 8 ) +ent:GetUp()*8 )
			wep:SetAngles( Angle( 0, math.random( 0, 360 ), 0 ) )
			wep:Spawn()
			wep:Activate()
			table.insert( tab, wep )
			CleanupEntity( wep )
		end
		return tab
	end },

	-- 4. Патроны
	{ "xdeshe.Luck4", Color( 255, 255, 255 ), function( ent )
		local cls, tab = LUCK2_AMMO[ math.random( #LUCK2_AMMO ) ], {}
		for i=1, math.random( 3, 6 ) do
			local wep = ents.Create( cls )
			wep:SetPos( ent:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( -8, 8 ) +ent:GetUp()*8 )
			wep:SetAngles( Angle( 0, math.random( 0, 360 ), 0 ) )
			wep:Spawn()
			wep:Activate()
			table.insert( tab, wep )
			CleanupEntity( wep )
		end
		return tab
	end },

	-- 5. Аптечки
	{ "xdeshe.Luck5", Color( 0, 255, 255 ), function( ent )
		local tab = {}
		for i=1, math.random( 3, 5 ) do
			local wep = ents.Create( math.random( 1, 3 ) == 1 and "item_healthkit" or "item_healthvial" )
			wep:SetPos( ent:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( -8, 8 ) +ent:GetUp()*8 )
			wep:SetAngles( Angle( 0, math.random( 0, 360 ), 0 ) )
			wep:Spawn()
			wep:Activate()
			table.insert( tab, wep )
			CleanupEntity( wep )
		end
		return tab
	end },

	-- 6. Броня (батарейки)
	{ "xdeshe.Luck6", Color( 0, 255, 255 ), function( ent )
		local tab = {}
		for i=1, math.random( 3, 5 ) do
			local wep = ents.Create( "item_battery" )
			wep:SetPos( ent:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( -8, 8 ) +ent:GetUp()*8 )
			wep:SetAngles( Angle( 0, math.random( 0, 360 ), 0 ) )
			wep:Spawn()
			wep:Activate()
			table.insert( tab, wep )
			CleanupEntity( wep )
		end
		return tab
	end }
}

sound.Add( { name = "xdeshe.Luck", channel = CHAN_VOICE, volume = 0.75, level = 75, pitch = { 95, 105 }, sound = { "garrysmod/save_load1.wav", "garrysmod/save_load2.wav", "garrysmod/save_load3.wav", "garrysmod/save_load4.wav" } } )

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_luck"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
ENT.XDE_Broken 		= false

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +tr.HitNormal )
	ent:SetAngles( Angle( 0, 0, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:PhysWake()
	return ent
end

function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/xdeedited/lucky_block.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
end

function ENT:RefreshData() if self.XDE_Broken then self:Remove() return end end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end

function ENT:Use( act )
	if act:IsPlayer() and act:KeyDown( IN_SPEED ) then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
		return
	end
	self:BlockBreak( act )
end

function ENT:BlockBreak( act )
	if self.XDE_Broken then return end self.XDE_Broken = true
	local rid = math.random( 1, #POOL )
	local fun = POOL[ rid ][ 3 ]  self:SetCollisionGroup( COLLISION_GROUP_DEBRIS )
	local ens = fun( self, act )  
	if istable( ens ) and IsValid( act ) and act:IsPlayer() then
		if !act.XDE_Lucky then act.XDE_Lucky = 1 else act.XDE_Lucky = act.XDE_Lucky +1 end
		timer.Create( "["..act:EntIndex().."]xdelb", 60, 1, function()
			if IsValid( act ) then act.XDE_Lucky = nil end
		end )
		undo.Create( "Lucky Block Stuff" )
		for k, v in pairs( ens ) do if !IsValid( v ) then continue end
			cleanup.Add( act, "sents", v ) undo.AddEntity( v )
		end
		undo.SetPlayer( act ) undo.Finish()
	end
	local luk = ( ( act.XDE_Lucky and act.XDE_Lucky%10 == 0 ) and act.XDE_Lucky or 0 )
	xdeshe_BroadEffect( "xdeshe_luckbreak", { Origin = self:WorldSpaceCenter(), Magnitude = rid, Scale = luk } )
	SafeRemoveEntityDelayed( self, 0.1 )
end

function ENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg )
	if !IsValid( dmg:GetAttacker() ) or !dmg:GetAttacker():IsPlayer() then return end
	self:BlockBreak( dmg:GetAttacker() )
end

function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed >= 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft" )
	end
end

if SERVER then return end

function ENT:Draw() self:DrawModel() end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
	if self:BeingLookedAtByLocalPlayer() then
		halo.Add( { self }, HSVToColor( SysTime()*100%360, 1, 1 ), 2, 2, 2 )
	end
	return true
end

if true then local nam = "xdeshe_luckbreak"
	local EFFECT = {}
	function EFFECT:Init( data )
		local pos = data:GetOrigin()
		self.Emitter = ParticleEmitter( pos )
		self.LifeTime = CurTime() +3
		self.LootType = data:GetMagnitude()
		self.Total = data:GetScale()
		self.Entity:SetRenderMode( RENDERMODE_WORLDGLOW )
		self.Entity:SetCollisionGroup( COLLISION_GROUP_DEBRIS )
		self.Entity:PhysicsInitSphere( 4 )
		local phys = self.Entity:GetPhysicsObject()
		local fun = POOL[ self.LootType ]
		if IsValid( phys ) then
			phys:Wake()
			phys:EnableGravity( 0 )
			phys:EnableMotion( true )
			phys:SetDamping( 16, 64 )
			phys:SetVelocity( Angle( 0, math.random( 0, 360 ), 0 ):Forward()*math.random( 0, 1024 ) +Vector( 0, 0, 1556 ) )
		end
		local dlight = DynamicLight( 0 )
		if dlight then
			dlight.pos = pos
			dlight.r = fun[ 2 ].r
			dlight.g = fun[ 2 ].g
			dlight.b = fun[ 2 ].b
			dlight.brightness = 2
			dlight.decay = 1000
			dlight.size = 256
			dlight.dietime = CurTime() +1
		end
		self:SetRenderBounds( -Vector( 128, 128, 128 ), Vector( 128, 128, 128 ) )
		sound.Play( "xdeshe.Luck", pos )
		for i=1, math.random( 24, 32 ) do
			local particle = self.Emitter:Add( "xdeedited/shine1", pos )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*math.random( 96, 256 ) +Vector( 0, 0, 128 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 2, 4 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				local Siz = math.Rand( 2, 4 )
				particle:SetStartSize( Siz )
				particle:SetEndSize( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetRollDelta( math.Rand( -1, 1 ) )
				particle:SetColor( fun[ 2 ].r, fun[ 2 ].g, fun[ 2 ].b )
				particle:SetGravity( Vector( 0, 0, -512 ) )
				particle:SetAirResistance( 32 )
				particle:SetCollide( true )
				particle:SetBounce( math.Rand( 0.5, 1 ) )
			end
		end
		for i=1, 8 do
			local particle = self.Emitter:Add( "xdeedited/cartoon_fuse2", pos )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*144 )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.5, 1 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				local Siz = math.Rand( 9, 18 )
				particle:SetStartSize( Siz )
				particle:SetEndSize( Siz*3 )
				particle:SetColor( fun[ 2 ].r, fun[ 2 ].g, fun[ 2 ].b )
				particle:SetAirResistance( 128 )
				particle:SetCollide( true )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetBounce( 1 )
			end
		end
		for i=1, 4 do
			local particle = self.Emitter:Add( "effects/yellowflare", pos )
			if particle then
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.25, 0.5 ) )
				particle:SetStartAlpha( 128 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 0 )
				particle:SetEndSize( 256 )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetRollDelta( math.Rand( -3, 3 ) )
				particle:SetColor( fun[ 2 ].r, fun[ 2 ].g, fun[ 2 ].b )
			end
		end
		self.Emitter:Finish()
	end
	
	function EFFECT:Think()
		if self.LifeTime < CurTime() then return false end return true
	end
	
	function EFFECT:Render()
		if self.LifeTime < CurTime() or !IsValid( LocalPlayer() ) then return end
		local alp = math.Clamp( ( self.LifeTime -CurTime() )/1, 0, 1 )
		local pos = self:GetPos()  local ang = ( LocalPlayer():EyePos() -pos ):Angle()
		pos, ang = LocalToWorld( Vector( 0, 0, 0 ), Angle( math.sin( SysTime()*5 )*3, 90, 90 ), pos, ang )
		local fun, shi = POOL[ self.LootType ], ( 0.5 +math.abs( math.sin( SysTime()*5 ) )*0.5 )
		
		cam.Start3D2D( pos, ang, 0.1*alp ) cam.IgnoreZ( true )
		draw.SimpleTextOutlined( language.GetPhrase( fun[ 1 ] ), "xdeshe_Font8", 0, 0,
		Color( fun[ 2 ].r*shi, fun[ 2 ].g*shi, fun[ 2 ].b*shi, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp*255 ) )
		if self.Total > 0 then
			draw.SimpleTextOutlined( "x"..self.Total, "xdeshe_Font8", 0, 175,
			Color( fun[ 2 ].r*shi, fun[ 2 ].g*shi, fun[ 2 ].b*shi, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp*255 ) )
		end
		cam.IgnoreZ( false ) cam.End3D2D()
	end
	effects.Register( EFFECT, nam )
end
