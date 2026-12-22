-- oink.industries
-- lua source: addons/swep_butthurt/lua/weapons/weapon_butthurt/shared.lua
AddCSLuaFile()


SWEP.Author   = "Hds46"
SWEP.PrintName 		= "Butthurt explosion"
SWEP.Contact        = "Workshop"
SWEP.Purpose        = "Awesome SWEP for playing with friends or for admins."
SWEP.Instructions   = "Left Click - Make explosion and force target to fly. \nRight Click - Much stronger flight."
SWEP.Category       = "Other"
SWEP.Spawnable      = true
SWEP.AdminOnly  = false

SWEP.ViewModel			= "models/weapons/v_darocket.mdl"
SWEP.WorldModel			= "models/weapons/w_physics.mdl"

SWEP.ViewModelFlip		= true
SWEP.DrawCrosshair      = true
SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false
SWEP.Slot				= 1
SWEP.SlotPos			= 7
SWEP.ViewModelFOV		= 70

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= true
SWEP.Secondary.Ammo			= "none"

SWEP.HoldType		 = "pistol"

if SERVER then
CreateConVar("bh_ignite","1",{FCVAR_ARCHIVE,FCVAR_REPLICATED,FCVAR_SERVER_CAN_EXECUTE})
util.AddNetworkString( "SendCLMessageBH" )
end
if CLIENT then
killicon.Add("weapon_butthurt","icon/bhicon", Color( 255, 255, 255, 255 ))
SWEP.IconLetter  = "x"
SWEP.WepSelectIcon      = WebMaterial("icon/bhselecticon.png")
SWEP.BounceWeaponIcon   = true

function SWEP:DrawWeaponSelection( x, y, wide, tall, alpha )

	-- Set us up the texture
	surface.SetDrawColor( 255, 255, 255, alpha )
	surface.SetMaterial( self.WepSelectIcon )

	-- Lets get a sin wave to make it bounce
	local fsin = 0

	if ( self.BounceWeaponIcon == true ) then
		fsin = math.sin( CurTime() * 10 ) * 5
	end

	-- Borders
	y = y + 10
	x = x + 10
	wide = wide - 20

	-- Draw that mother
	surface.DrawTexturedRect( x + (fsin), y - (fsin),  wide-fsin*2 , ( wide / 2 ) + (fsin) )

	-- Draw weapon info box
	self:PrintWeaponInfo( x + wide + 20, y + tall * 0.95, alpha )
end

net.Receive( "SendCLMessageBH", function()
local npc = net.ReadEntity()
if IsValid(npc) then
npc:SetNWBool("BHDamaged",true)
timer.Simple(0.02,function()
if IsValid(npc) then
npc:SetNWBool("BHDamaged",false)
end
end)
end
end)
end

function SWEP:Initialize()
	util.PrecacheSound( "weapons/bh/bh_exposion.wav" )
	self:SetWeaponHoldType( self.HoldType )
end

function SWEP:Think()
end


function SWEP:Reload()
end

function SWEP:PrimaryAttack(bType)
    if !( self:GetNextPrimaryFire() < CurTime() ) then return end
	self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	self.Owner:SetAnimation( PLAYER_ATTACK1 )
	self.Weapon:EmitSound(Sound("weapons/bh/bh_swosh.wav"),40)
	self.Weapon:SetNextPrimaryFire( CurTime() + 1.4 )
	self.Weapon:SetNextSecondaryFire( CurTime() + 1.4 )

	local trace = self.Owner:GetEyeTrace()

	if IsValid(trace.Entity) and trace.Entity and (trace.Entity:IsNPC() or trace.Entity:IsPlayer()) then
	local target = trace.Entity
	local modelbone
	if target:LookupBone("ValveBiped.Bip01_Spine1") != nil then
	modelbone = target:GetBoneMatrix(target:LookupBone("ValveBiped.Bip01_Spine1"))
	else
	if SERVER then
	self.Owner:PrintMessage( HUD_PRINTTALK, "Sorry,cannot find ValveBiped.Bip01_Spine1 bone." )
	end
	return
	end
	local pos = modelbone:GetTranslation() + Vector(0,0,-20)
	local effectdata = EffectData()
    effectdata:SetStart( pos )
    effectdata:SetOrigin( pos )
    effectdata:SetScale( 4 )
    util.Effect( "butthurt_explosion", effectdata )
	if SERVER then
	target.Damaged = true
	target.DamagedBy = self.Owner
	target.DmgType = bType or false
	net.Start( "SendCLMessageBH" )
    net.WriteEntity( target )
    net.Broadcast()
	timer.Simple(0.02,function()
	if IsValid(target) then
	target.Damaged = false
	target.DamagedBy = NULL
	target.DmgType = nil
	end
	end)
	target:EmitSound(Sound("weapons/bh/bh_exposion.wav"))
	target:SetKeyValue("spawnflags","512")
	if target:IsNPC() and GetConVar("bh_ignite"):GetBool() then
	target:Ignite(20,10)
	end
	util.BlastDamage(self, self.Owner, pos, 150, 1020)
	end
	end
end

function SWEP:SecondaryAttack()
self:PrimaryAttack(true)
end

local function butthurt_flame(ent,ragdoll)
if ent.Damaged and IsValid(ent.DamagedBy) and SERVER then
local modelbone = ragdoll:GetBoneMatrix(ragdoll:LookupBone("ValveBiped.Bip01_Spine1"))
local pos = modelbone:GetTranslation() + Vector(0,0,-20)
local ang = modelbone:GetAngles()
local thruster= MakeThruster( ent.DamagedBy, "models/props_phx2/garbage_metalcan001a.mdl", Angle(0,0,0), pos, 45, 42, 0, 1, "fire", 1, "PhysicsCannister.ThrusterLoop")
constraint.Weld( thruster, ragdoll, 0, 0, 0, true, true )
thruster:SetPos(pos)
thruster:SetMaterial("models/effects/vol_light001.mdl")
thruster.owner = ent.DamagedBy
thruster:SetForce((ent.DmgType == false) and 200 or 1000 )
thruster:AddMul(-1,true)
if GetConVar("bh_ignite"):GetBool() then
ragdoll:Ignite((ent.DmgType == false) and 7 or 20 ,10)
end
timer.Simple((ent.DmgType == false) and 3.5 or 15,function()
if IsValid(thruster) then
thruster:Remove()
end
end)
end
end
hook.Add("CreateEntityRagdoll", "butthurt_flame",butthurt_flame)

function ServersidePlyRagdoll(ply)
if ply.Damaged and IsValid(ply.DamagedBy) and SERVER then
    local plyangle = ply:GetAngles()
    if !(ply:GetRagdollEntity()==NULL) and IsValid(ply:GetRagdollEntity()) then
    ply:GetRagdollEntity():Remove()
	local plypos={}
	for i=0, 70 do
		if ply:GetBoneMatrix(i) then
			table.insert(plypos, {i,ply:GetBoneMatrix(i)})
		end
	end
	local serrag=ents.Create("prop_ragdoll")
	serrag:SetPos(ply:GetPos())
	serrag:SetAngles(ply:GetAngles() - Angle(ply:GetAngles().p,0,0))
	serrag:SetModel(ply:GetModel())
	serrag:Spawn()
	serrag:SetCollisionGroup(COLLISION_GROUP_WORLD)
	serrag.IsPlyBHRagdoll = true
	ply.BHRagdoll = serrag
	ply.deathtime = 0
    ply.nextsecond = CurTime() + 1
	if ply.DmgType == false then
	ply.bhtime = CurTime() + 5
	else
	ply.bhtime = CurTime() + 18
	end
	timer.Simple(60,function()
	if IsValid(serrag) then
	serrag:Fire( "FadeAndRemove", "", 0.3)
	end
	end)
	for k,v in pairs(plypos) do
		serrag:SetBoneMatrix(v[1], v[2])
	end
	local force=ply:GetVelocity()

	for i = 0, serrag:GetPhysicsObjectCount() - 1 do

		local Phys = serrag:GetPhysicsObjectNum( i )

		local Pos, Ang = ply:GetBonePosition( ply:TranslatePhysBoneToBone( i ) )

		if ( Pos && Ang ) then

			Phys:SetPos( Pos )
			Phys:SetAngles( Ang )
			Phys:SetVelocity( Vector(0,0,700) )
		end
	end

	ply:SpectateEntity(serrag)
	ply:Spectate(OBS_MODE_CHASE)

	local modelbone = serrag:GetBoneMatrix(serrag:LookupBone("ValveBiped.Bip01_Spine1"))
    local pos = modelbone:GetTranslation() + Vector(0,0,-20)
    local ang = modelbone:GetAngles()
    local thruster= MakeThruster( ply.DamagedBy, "models/props_phx2/garbage_metalcan001a.mdl", Angle(0,0,0), pos, 45, 42, 0, 1, "fire", 1, "PhysicsCannister.ThrusterLoop")
    constraint.Weld( thruster, serrag, 0, 0, 0, true, true )
    thruster:SetPos(pos)
    thruster:SetMaterial("models/effects/vol_light001.mdl")
    thruster.owner = ply.DamagedBy
    thruster:SetForce((ply.DmgType == false) and 400 or 1200 )
    thruster:AddMul(-1,true)
	if GetConVar("bh_ignite"):GetBool() then
    serrag:Ignite((ply.DmgType == false) and 7 or 20 ,10)
	end
    timer.Simple((ply.DmgType == false) and 3.5 or 15,function()
    if IsValid(thruster) then
    thruster:Remove()
    end
    end)
    end
    else
	ply.bhtime = 0
end
end
hook.Add("PlayerDeath","ServersidePlyRagdoll",ServersidePlyRagdoll)

hook.Add("OnNPCKilled","CreateServerSideSideRagdollBH",function(npc,attacker,inflictor)
if npc.Damaged and IsValid(npc.DamagedBy) and SERVER and GetConVarNumber("ai_serverragdolls") == 0 then
		local npcskin2 = npc:GetSkin()
		local npcclass2 = npc:GetClass()
		local npchealth2 = npc:Health()
		local npcangle2 = npc:GetAngles()
		local npcmodel2 = npc:GetModel()
		local npcmaterial2 = npc:GetMaterial()
		local npccolor2 = npc:GetColor()
        local rag = ents.Create("prop_ragdoll")
        rag:SetModel(npcmodel2)
		rag:SetSkin(npcskin2)
		rag:SetMaterial(npcmaterial2)
        rag:SetPos(npc:GetPos())
		rag:SetColor(Color(npccolor2.r,npccolor2.g,npccolor2.b,npccolor2.a))
        rag:Spawn()
        for i = 0,32 do
        rag:SetBodygroup(i,npc:GetBodygroup(i))
        end
        for i = 0, rag:GetPhysicsObjectCount( ) do
        local physobj = rag:GetPhysicsObjectNum( i )
        if (physobj) and IsValid(physobj)then
        local pos, ang = npc:GetBonePosition( npc:TranslatePhysBoneToBone( i ) )
        physobj:SetPos(pos)
        physobj:SetAngles(ang)
        physobj:EnableMotion(true)
		physobj:SetVelocity(Vector(0,0,700))
        end
        end
		timer.Simple(60,function()
	    if IsValid(rag) then
	    rag:Fire( "FadeAndRemove", "", 0.3)
	    end
	    end)
		local modelbone = rag:GetBoneMatrix(rag:LookupBone("ValveBiped.Bip01_Spine1"))
        local pos = modelbone:GetTranslation() + Vector(0,0,-20)
        local ang = modelbone:GetAngles()
        local thruster= MakeThruster( npc.DamagedBy, "models/props_phx2/garbage_metalcan001a.mdl", Angle(0,0,0), pos, 45, 42, 0, 1, "fire", 1, "PhysicsCannister.ThrusterLoop")
        constraint.Weld( thruster, rag, 0, 0, 0, true, true )
        thruster:SetPos(pos)
        thruster:SetMaterial("models/effects/vol_light001.mdl")
        thruster.owner = npc.DamagedBy
        thruster:SetForce((npc.DmgType == false) and 400 or 1200 )
        thruster:AddMul(-1,true)
		if GetConVar("bh_ignite"):GetBool() then
        rag:Ignite((npc.DmgType == false) and 7 or 20 ,10)
		end
        timer.Simple((npc.DmgType == false) and 3.5 or 15,function()
        if IsValid(thruster) then
        thruster:Remove()
        end
        end)
        npc:Remove()
end
end)

local function RemoveCSBHRagdoll(ent,ragdoll)
if ent:GetNWBool("BHDamaged") then
ragdoll:Remove()
end
end
hook.Add("CreateClientsideRagdoll", "RemoveCSBHRagdoll",RemoveCSBHRagdoll)

function plybhrespawn( ply )
    if ply.bhtime == nil or (ply.bhtime != nil and (ply.bhtime < CurTime())) then
	else
	return false
    end
end
hook.Add( "PlayerDeathThink", "plybhrespawn", plybhrespawn)

hook.Add("PlayerSpawn","NoRagodllOnSpawnBH",function(ply)
if IsValid(ply.BHRagdoll) then
ply.BHRagdoll:Remove()
end
end)

function NoRagdollRemoveBH(_, trace, tool)
	local ent = trace.Entity

	if tool == "remover" and ent.IsPlyBHRagdoll then
		return false
	end
end

hook.Add("CanTool", "NoRagdollRemoveBH", NoRagdollRemoveBH)

function NoRagdollPickupBH(ply, ent)
	if ent.IsPlyBHRagdoll then
		return false
	end
end

hook.Add("PhysgunPickup", "NoRagdollPickupBH", NoRagdollPickupBH)


function SWEP:Deploy()
   self:SetNextPrimaryFire( CurTime() + 0.3 )
   self.Weapon:SendWeaponAnim( ACT_VM_DEPLOY )
end


function SWEP:DrawWorldModel()
return false
end

function SWEP:Holster()
return true
end

if CLIENT then
local EFFECT={}

function EFFECT:Init( data )
    self.Origin = data:GetOrigin()
    self.Scale = data:GetScale()
        local em = ParticleEmitter( self.Origin )
            for i=1, 10 do
                local particle = em:Add( "Effects/fire_cloud" .. math.random(1,2), self.Origin )
				    if i == 1 then
					particle:SetVelocity( Vector(0,0,30)*self.Scale)
					else
                    particle:SetVelocity( Vector(math.Rand(-20,20),math.Rand(-20,20),math.Rand(0,20))*self.Scale)
					end
                    particle:SetDieTime(0.3)
                    particle:SetStartAlpha(200)
                    particle:SetEndAlpha(0)
                    particle:SetStartSize(math.random(5*self.Scale,10*self.Scale))
                    particle:SetEndSize( particle:GetStartSize() )
                    particle:SetRoll( math.Rand( -10,10  ) )
                    particle:SetRollDelta(math.Rand( -0.2, 0.2 ))
                    particle:SetColor( 255, 255, 255)
                    particle:SetGravity( Vector( 0, 0, 2 ) )
            end
        em:Finish()
end

function EFFECT:Think( )
return false
end

function EFFECT:Render()
end

effects.Register(EFFECT,"butthurt_explosion")
end
