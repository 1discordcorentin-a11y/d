-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_toasty.lua
SWEP.Author   = "Hds46"
SWEP.PrintName 		= "Toasty"
SWEP.Contact        = ""
SWEP.Purpose        = ""
SWEP.Instructions   = "Left Click to toast(MK4), Right Click to toast(MK2)"
SWEP.Category       = "Other"
SWEP.Spawnable      = true
SWEP.AdminOnly  = false

SWEP.ViewModelFOV = 64
SWEP.AutoSwitchTo 	= true
SWEP.AutoSwitchFrom = false
SWEP.Slot 			= 0
SWEP.SlotPos = 4
SWEP.Weight = 5
SWEP.DrawCrosshair = true
SWEP.DrawAmmo = false

SWEP.ViewModel      = "models/weapons/c_pistol.mdl"
SWEP.WorldModel   = "models/weapons/w_pistol.mdl"

SWEP.Primary.Delay = 1.5
SWEP.Primary.ClipSize	 = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "None"
SWEP.HoldType		 = "normal"

SWEP.UseHands = true

SWEP.Secondary.ClipSize		= 0
SWEP.Secondary.DefaultClip	= 0
SWEP.Secondary.Automatic   	= true
SWEP.Secondary.Ammo         = "None"

game.AddParticles( "particles/toasty.pcf" )
game.AddParticles( "particles/scorpiontoastyfx.pcf" )
game.AddParticles( "particles/firemagic01.pcf" )

PrecacheParticleSystem( "rd_robot_explosion2" )
PrecacheParticleSystem( "spell_fireball_small_red" )
PrecacheParticleSystem( "superrare_burning1" )

local function ExplodeRagdoll(target)
if ((target:IsPlayer() and target:Alive())) then
if (target:GetClass()=="npc_zombie" or
target:GetClass()=="npc_citizen" or
target:GetClass()=="npc_barney" or
target:GetClass()=="npc_metropolice" or
target:GetClass()=="npc_alyx" or
target:GetClass()=="npc_combine_s" or
target:GetClass()=="npc_vortigaunt" or
target:GetClass()=="npc_stalker" or
target:GetClass()=="npc_eli" or
target:GetClass()=="npc_gman" or
target:GetClass()=="npc_monk" or
target:GetClass()=="npc_mossman" or
target:GetClass()=="npc_fastzombie" or
target:GetClass()=="npc_poisonzombie" or
target:GetClass()=="npc_zombie_torso" or
target:GetClass()=="npc_fastzombie_torso" or
target:GetClass()=="npc_magnusson" or
target:GetClass()=="npc_kleiner" or
target:GetClass()=="npc_zombine" or
target:GetClass()=="npc_breen" or
target:IsPlayer()) then
local skeleton = ents.Create("prop_ragdoll")
skeleton:SetModel("models/player/skeleton.mdl")
skeleton:SetAngles(target:GetAngles())
skeleton:SetPos(target:GetPos())
skeleton:Spawn()
skeleton:Activate()
skeleton:SetColor(Color(255,93,0))
skeleton:SetMaterial("models/effects/splode_sheet")
skeleton:Ignite(15,0)
skeleton:EmitSound("mk/scream2.mp3")
timer.Simple(3,function()
if IsValid(skeleton) then
skeleton:EmitSound("mk/toasty.wav")
end
end)
timer.Simple(5,function()
if IsValid(skeleton) then
local effectdata = EffectData()
effectdata:SetOrigin(skeleton:GetPos())
util.Effect( "toasty_explode", effectdata )
if ( IsMounted( "ep2" ) ) then
for i=1,2 do
local vec = Vector(math.random()*25-15, math.random()*25-15, math.random()*25-10):GetNormal()
local gib = ents.Create("prop_ragdoll")
gib:SetModel("models/skeleton/skeleton_arm.mdl")
gib:SetAngles(skeleton:GetAngles())
gib:SetPos(skeleton:GetPos() + Vector(0,0,60) + VectorRand()*30)
gib:Spawn()
gib:SetCollisionGroup( COLLISION_GROUP_WORLD )
gib:GetPhysicsObject():ApplyForceCenter(vec * 2000)
gib:SetColor(Color(255,93,0))
gib:SetMaterial("models/effects/splode_sheet")
if math.random(1,3) == 1 then
gib:Ignite(10,0)
end
gib:Fire("kill", "", 12)
end
for i=1,2 do
local vec = Vector(math.random()*25-15, math.random()*25-15, math.random()*25-10):GetNormal()
local gib = ents.Create("prop_ragdoll")
gib:SetModel("models/skeleton/skeleton_leg.mdl")
gib:SetAngles(skeleton:GetAngles())
gib:SetPos(skeleton:GetPos() + Vector(0,0,60) + VectorRand()*30)
gib:Spawn()
gib:SetCollisionGroup( COLLISION_GROUP_WORLD )
gib:GetPhysicsObject():ApplyForceCenter(vec * 2000)
gib:SetColor(Color(255,93,0))
gib:SetMaterial("models/effects/splode_sheet")
if math.random(1,3) == 1 then
gib:Ignite(10,0)
end
gib:Fire("kill", "", 12)
end
end
local gibamount
if ( IsMounted( "ep2" ) ) then
gibamount = 6
else
gibamount = 12
end
for i=1,gibamount do
local vec = Vector(math.random()*25-15, math.random()*25-15, math.random()*25-10):GetNormal()
local gib = ents.Create("prop_physics")
if math.random(1,2) == 1 then
gib:SetModel("models/gibs/hgibs_rib.mdl")
else
gib:SetModel("models/gibs/hgibs_scapula.mdl")
end
gib:SetAngles(skeleton:GetAngles())
gib:SetPos(skeleton:GetPos() + Vector(0,0,60) + VectorRand()*30)
gib:Spawn()
gib:SetCollisionGroup( COLLISION_GROUP_WORLD )
gib:GetPhysicsObject():ApplyForceCenter(vec * 2000)
gib:SetColor(Color(255,93,0))
gib:SetMaterial("models/effects/splode_sheet")
--gib:Ignite(10,0)
gib:Fire("kill", "", 12)
end
if ( IsMounted( "ep2" ) ) then
local gib = ents.Create("prop_ragdoll")
gib:SetModel("models/skeleton/skeleton_torso.mdl")
gib:SetAngles(skeleton:GetAngles())
gib:SetPos(skeleton:GetPos() + Vector(0,0,60))
gib:Spawn()
gib:SetCollisionGroup( COLLISION_GROUP_WORLD )
gib:GetPhysicsObject():ApplyForceCenter(Vector(0,0,5000))
gib:SetColor(Color(255,93,0))
gib:SetMaterial("models/effects/splode_sheet")
gib:Ignite(10,0)
gib:Fire("kill", "", 12)
end
skeleton:Remove()
end
end)
for i = 0, skeleton:GetPhysicsObjectCount( ) do
local physobj = skeleton:GetPhysicsObjectNum( i )
if (physobj) and IsValid(physobj)then
physobj:EnableMotion(false)
end
end
if target:IsNPC() then
--target:Remove()
elseif target:IsPlayer() then
target:KillSilent()
end
else
for i=1,12 do
local vec = Vector(math.random()*25-15, math.random()*25-15, math.random()*25-10):GetNormal()
local gib = ents.Create("prop_physics")
if math.random(1,2) == 1 then
gib:SetModel("models/gibs/hgibs_rib.mdl")
else
gib:SetModel("models/gibs/hgibs_scapula.mdl")
end
gib:SetAngles(target:GetAngles())
gib:SetPos(target:GetPos() + Vector(0,0,60) + VectorRand()*30)
gib:Spawn()
gib:SetCollisionGroup( COLLISION_GROUP_WORLD )
gib:GetPhysicsObject():ApplyForceCenter(vec * 2000)
gib:SetColor(Color(255,93,0))
gib:SetMaterial("models/effects/splode_sheet")
--gib:Ignite(10,0)
gib:Fire("kill", "", 12)
end
target:EmitSound("mk/scream2.mp3")
target:Remove()
end
end
end

function SWEP:BurnRagdoll(target)
        if target:GetModel() != nil then
        if target:GetActiveWeapon():IsValid() and IsValid(target:GetActiveWeapon()) then
        weaponnpc2 = target:GetActiveWeapon():GetClass()
        weaponmodel2 = target:GetActiveWeapon():GetModel()
        else
        weaponnpc2 = nil
        weaponmodel2 = nil
        end
        npcskin2 = target:GetSkin()
        npcclass2 = target:GetClass()
        npchealth2 = target:Health()
        npcangle2 = target:GetAngles()
        npcmodel2 = target:GetModel()
        npcmaterial2 = target:GetMaterial()
        npcname2 = target:GetName()
        npccolor2 = target:GetColor()
        local rag2 = ents.Create("prop_ragdoll")
        rag2:SetModel(npcmodel2)
        rag2:SetSkin(npcskin2)
        rag2:SetMaterial(npcmaterial2)
        rag2:SetPos(target:GetPos())
        rag2:SetColor(Color(npccolor2.r,npccolor2.g,npccolor2.b,npccolor2.a))
        rag2:Spawn()
        rag2:SetNWString("NpcClass2",npcclass2)
        if !(weaponnpc2 == nil) then
        rag2:SetNWString("WeaponNpc2",weaponnpc2)
        end
        for i = 0,32 do
        rag2:SetBodygroup(i,target:GetBodygroup(i))
        end
        for i = 0, rag2:GetPhysicsObjectCount( ) do
        local physobj = rag2:GetPhysicsObjectNum( i )
        if (physobj) and IsValid(physobj)then
        local pos, ang = target:GetBonePosition( target:TranslatePhysBoneToBone( i ) )
        physobj:SetPos(pos)
        physobj:SetAngles(ang)
        physobj:EnableMotion(true)
        physobj:ApplyForceCenter((target:GetPos() - self.Owner:GetPos())*5)
        end
        end
        if weaponmodel2 != nil then
        local wep2 = ents.Create("cycler")
        wep2:SetModel( weaponmodel2 )
        wep2:SetParent(rag2)
        wep2:AddEffects( EF_BONEMERGE )
        wep2:Spawn()
        end
        if target:IsNPC() then
        --target:Remove()
        else
        target:KillSilent()
        end
        rag2:Ignite( 20, 5 )
        timer.Create( "ragphys" .. rag2:EntIndex(),0.2,50,function()
        if IsValid(rag2) then
        if !rag2:GetNWBool("NotAlivenpc") then
        local PhysObj = rag2:GetPhysicsObject()
        if PhysObj:IsValid()then
        local mass = PhysObj:GetMass()*3
        PhysObj:ApplyForceOffset((mass * 3 * Vector(math.Rand(-13.5, 15.2), math.Rand(-13.5, 15.2), math.Rand(13.5, 20.2))), (PhysObj:GetPos() + Vector(math.Rand(-82, 82), math.Rand(-82, 82), math.Rand(-82, 82))))
        end
        end
        end
        end)
        timer.Create( "ragcolor" .. rag2:EntIndex(),0.05,400,function()
        if IsValid(rag2) then
        local value = ((rag2:GetNWString("NpcClass2") != "npc_citizen") and 1 or 60)
        if rag2:GetColor().r >= 1 and rag2:GetColor().g >= 1 and rag2:GetColor().b >= 1 then
        rag2:SetColor(Color(rag2:GetColor().r - 1,rag2:GetColor().g - 1,rag2:GetColor().b - 1))
        end
        if rag2:GetColor().r <= value and rag2:GetColor().g <= value and rag2:GetColor().b <= value then
        if rag2:GetNWString("NpcClass2") != "npc_citizen" then
        if rag2:GetNWBool("NotAlivenpc") then
        rag2:SetColor(Color(1,1,1))
        rag2:SetMaterial("models/flesh")
        timer.Remove("ragcolor" .. rag2:EntIndex())
        end
        else
        local ragnew = ents.Create("prop_ragdoll")
        ragnew:SetModel("models/humans/corpse1.mdl")
        ragnew:SetPos(rag2:GetPos())
        ragnew:Spawn()
        ragnew:SetColor(Color(100,100,100))
        timer.Simple(30,function()
        if SERVER and IsValid(ragnew) then
        ragnew:Fire( "FadeAndRemove", "", 0.4)
        end
        end)
        ragnew:Ignite( 10, 5 )
        for i = 0, ragnew:GetPhysicsObjectCount( ) do
        local physobj = ragnew:GetPhysicsObjectNum( i )
        if (physobj) and IsValid(physobj)then
        local pos, ang = rag2:GetBonePosition( rag2:TranslatePhysBoneToBone( i ) )
        physobj:SetPos(pos)
        physobj:SetAngles(ang)
        physobj:EnableMotion(false)
        timer.Simple(0.2,function()
        if IsValid(physobj) then
        physobj:EnableMotion(true)
        end
        end)
        break
        end
        end
        timer.Remove("ragcolor" .. rag2:EntIndex())
        rag2:Remove()
        end
        end
        end
        end)
        timer.Simple(5,function()
        if SERVER and IsValid(rag2) then
        rag2:EmitSound("mk/toasty2.wav")
        end
        end)
        timer.Simple(60,function()
        if SERVER and IsValid(rag2) then
        rag2:Fire( "FadeAndRemove", "", 0.4)
        end
        end)
        end
end

hook.Add("PlayerSpawn", "plspawnfixtoasty", function(ply)
if ply.IsToasted then
ply.IsToasted = false
end
end)

function SWEP:Initialize()
    self:SetWeaponHoldType( self.HoldType )
    local effectdata=EffectData()
    effectdata:SetEntity(self)
    util.Effect('ignite_stuff',effectdata)
end

function SWEP:Reload()
end

function SWEP:IgniteFunc(entities)
for k,v in pairs(entities) do
if ((v:IsPlayer() and v:Alive())) and v != self.Owner then
if SERVER then
if !v.IsToasted then
v:Ignite(15,0)
v:EmitSound("mk/scream.wav")
self:BurnRagdoll(v)
v.IsToasted = true
end
end
end
end
end

function SWEP:Think()
if self.Weapon:GetNWBool("Toasty") then
local size = 400
local size2 = 50
local dir = self.Owner:GetAimVector()
local angle = math.cos( math.rad( 1 ) ) -- 15 degrees
local startPos = self.Owner:EyePos()
local entities = ents.FindInCone( startPos, dir, size, 0.97 )
local entities2 = ents.FindInCone( startPos, dir, size2, 0.707 )
self:IgniteFunc(entities)
self:IgniteFunc(entities2)
end
if CLIENT then
if LocalPlayer() == self.Owner and !LocalPlayer():ShouldDrawLocalPlayer() then
if IsValid(LocalPlayer().CSWorldModelScorpion) and LocalPlayer().CSWorldModelScorpion != nil then
LocalPlayer().CSWorldModelScorpion:StopParticlesNamed( "superrare_burning1" )
end
LocalPlayer():StopParticlesNamed( "superrare_burning1" )
LocalPlayer().HasFireParticle = false
end
end
end

function SWEP:SecondaryAttack()
end

function SWEP:PrimaryAttack()
    if ( !self:CanPrimaryAttack() ) then return end
    if CLIENT then return end
    self.Weapon:SetNextPrimaryFire(CurTime() + 15)
    self.Weapon:SetNextSecondaryFire(CurTime() + 15)
    local fireball = ents.Create("toasty_fireball")
    fireball:SetPos(self.Owner:GetShootPos())
    fireball:SetAngles(self.Owner:GetAngles())
    fireball:Spawn()
    fireball:SetOwner(self.Owner)
    fireball:GetPhysicsObject():ApplyForceCenter(self.Owner:GetForward()*7000)
    SafeRemoveEntityDelayed( fireball, 100 )
    self.Owner:EmitSound("mk/fire2.wav")
end

function SWEP:Deploy()
   self.Owner:DrawViewModel(false)
   if SERVER then
   self.Owner:EmitSound("mk/deploy.wav")
   self.Owner:SetNWBool("ScorpionToasty",true)
   end
end

function SWEP:DrawWorldModel()
return false
end


function SWEP:Holster()
   if IsValid(self:GetOwner()) then
   self:GetOwner():SetNWBool("ScorpionToasty",false)
   end
   return true
end

function SWEP:OnRemove()
   if IsValid(self:GetOwner()) then
   self:GetOwner():SetNWBool("ScorpionToasty",false)
   end
end

function SWEP:OnDrop()
   if IsValid(self:GetOwner()) then
   self:GetOwner():SetNWBool("ScorpionToasty",false)
   end
end

hook.Add("OnNPCKilled","FlechetteNPC",function(npc,attacker,inflictor)
if IsValid(npc) and IsValid(inflictor) and inflictor:GetClass()=="weapon_wsflechette" and npc.HitByShock then
npc.IsShockedFL = true
end
if IsValid(npc) and IsValid(inflictor) and inflictor:GetClass()=="weapon_wsflechette" and npc.IsOnFireFL then
npc.IsIgnitedFL = true
end
if IsValid(npc) and IsValid(inflictor) and inflictor:GetClass()=="weapon_wsflechette" and npc.HitByDis then
npc.IsDisenregratedFL = true
end
end)

hook.Add("CreateEntityRagdoll","IgniteRAGBy",function(ent,ragdoll)
if IsValid(ent) and IsValid(ragdoll) and ((ent:IsPlayer() and ent.HitByShock)) then
timer.Create("rag_shock" .. ragdoll:EntIndex(),0.2,30,function()
if IsValid(ragdoll) then
ragdoll:EmitSound("Town.d1_town_01_LoudSpark")
local PhysObj = ragdoll:GetPhysicsObject()
if IsValid(PhysObj) then
local mass = PhysObj:GetMass()
PhysObj:ApplyForceOffset((mass * 4 * Vector(math.Rand(-13.5, 15.2), math.Rand(-13.5, 15.2), math.Rand(13.5, 20.2))), (PhysObj:GetPos() + Vector(math.Rand(-82, 82), math.Rand(-82, 82), math.Rand(-82, 82))))
end
local effectdata = EffectData()
effectdata:SetOrigin( ragdoll:GetPos() )
effectdata:SetStart( ragdoll:GetPos() )
effectdata:SetMagnitude(15)
effectdata:SetEntity( ragdoll )
util.Effect( "TeslaHitBoxes", effectdata)
end
end)
end
if IsValid(ent) and IsValid(ragdoll) and ((ent:IsPlayer() and ent.IsOnFireFL)) then
ragdoll:Ignite(8,15)
ragdoll:SetColor(Color(255,255,255))
timer.Create( "ig_rag" .. ragdoll:EntIndex(),0.05,256,function()
if IsValid(ragdoll) then
local PhysObj = ragdoll:GetPhysicsObject()
if IsValid(PhysObj) then
local mass = PhysObj:GetMass()
PhysObj:ApplyForceOffset((mass * 2 * Vector(math.Rand(-13.5, 15.2), math.Rand(-13.5, 15.2), math.Rand(13.5, 20.2))), (PhysObj:GetPos() + Vector(math.Rand(-82, 82), math.Rand(-82, 82), math.Rand(-82, 82))))
end
if ragdoll:GetColor().r >= 1 and ragdoll:GetColor().g >= 1 and ragdoll:GetColor().b >= 1 then
ragdoll:SetColor(Color(ragdoll:GetColor().r - 2,ragdoll:GetColor().g - 2,ragdoll:GetColor().b - 2))
end
if ragdoll:GetColor().r <= 1 and ragdoll:GetColor().g <= 1 and ragdoll:GetColor().b <= 1 then
ragdoll:SetColor(Color(1,1,1))
ragdoll:SetMaterial("models/flesh")
timer.Remove("ig_rag" .. ragdoll:EntIndex())
end
end
end)
end
if IsValid(ent) and IsValid(ragdoll) and ((ent:IsPlayer() and ent.HitByDis)) then
local entnametodissolve = "entname" .. ragdoll:EntIndex()
ragdoll:SetKeyValue("targetname",entnametodissolve)
local dissolver = ents.Create("env_entity_dissolver")
dissolver:SetPos(ragdoll:GetPos())
dissolver:SetKeyValue("target", entnametodissolve)
dissolver:Spawn()
dissolver:SetKeyValue("dissolvetype",3)
dissolver:Fire("Dissolve", entnametodissolve, 0)
dissolver:Fire("kill", "", 0.1)
end
if IsValid(ent) and IsValid(ragdoll) and ent.IsFLHunter then
ragdoll:Fire( "FadeAndRemove", "", 0)
end
end)

if CLIENT then

    local EFFECT={}
    function EFFECT:Init(data)
        self.Toast=data:GetEntity()
        if IsValid(self.Toast) then
            self.em=ParticleEmitter(self.Toast:GetPos())
        else
            self.Toast=ents.GetAll()[1]
        end
    end

    function EFFECT:Think()
        if IsValid(self.Toast) then
            if self.Toast:GetNWBool("Toasty") and self.Toast.Owner:GetActiveWeapon()==self.Toast then
                local pos
                if LocalPlayer() != self.Toast.Owner then
                pos=self.Toast.Owner:EyePos()
                elseif LocalPlayer() == self.Toast.Owner and LocalPlayer():ShouldDrawLocalPlayer() then
                pos=self.Toast.Owner:EyePos()
                else
                pos=self.Toast.Owner:EyePos() + Vector(0,0,-15)
                end
                local ang=self.Toast.Owner:GetAimVector()
                local fire=self.em:Add("effects/fire_cloud"..math.random(1,2),pos+ang*-5)
                local vel=self.Toast:GetOwner():GetVelocity()
                fire:SetVelocity(ang*900+AngleRand():Forward()*15+vel)
                fire:SetDieTime(0.375)
                fire:SetStartAlpha(255)
                fire:SetStartSize(0)
                fire:SetEndAlpha(0)
                fire:SetEndSize(60)
                --fire:SetColor(math.Rand(0,1)*200,math.Rand(0,1)*200,255)
                fire:SetRoll(math.Rand(-2,2))
                fire:SetRollDelta(math.Rand(-2,2))
                fire:SetCollide(true)
                fire:SetBounce(0.1)
                local fire2=self.em:Add("effects/fire_cloud"..math.random(1,2),pos+ang*5)
                fire2:SetVelocity(ang*900+AngleRand():Forward()*45+vel)
                fire2:SetGravity(Vector(0,0,30))
                fire2:SetDieTime(0.45)
                fire2:SetStartSize(0)
                fire2:SetStartAlpha(255)
                fire2:SetEndSize(45)
                fire2:SetEndAlpha(0)
                fire2:SetRoll(math.Rand(-2,2))
                fire2:SetRollDelta(math.Rand(-2,2))
                fire2:SetCollide(true)
                fire2:SetBounce(0.1)
                local fire3=self.em:Add("effects/fire_embers"..math.random(1,3),pos+ang*-5)
                fire3:SetVelocity(ang*250+AngleRand():Forward()*50+vel)
                fire3:SetDieTime(0.6)
                fire3:SetStartAlpha(0)
                fire3:SetStartSize(5)
                fire3:SetEndAlpha(255)
                fire3:SetEndSize(0)
                local r=math.random(100,255)
                fire3:SetColor(r,r,255)
                fire3:SetRoll(math.Rand(-3,3))
                fire3:SetRollDelta(math.Rand(-3,3))
            end
            return true
        else
            return false
        end
    end

    function EFFECT:Render()

    end

    effects.Register(EFFECT,'ignite_stuff',true)

    local EFFECT={}

function EFFECT:Init( data )
    self.Position = data:GetOrigin()
    local Pos = self.Position
    local Norm = Vector(0,0,1)
    Pos = Pos + Norm * 6
    local emitter = ParticleEmitter( Pos )
        for i=1, 16 do
            local particle = emitter:Add( "particles/flamelet"..math.random( 1, 5 ), Pos + Vector(math.random(-20,20),math.random(-20,20),math.random(-30,50)))
                particle:SetVelocity( Vector(math.random(-30,30),math.random(-30,30),math.random(90,120)) )
                particle:SetDieTime( math.Rand( 1.6, 1.8 ) )
                particle:SetStartAlpha( math.Rand( 200, 240 ) )
                particle:SetStartSize( 16 )
                particle:SetEndSize( math.Rand( 48, 64 ) )
                particle:SetRoll( math.Rand( 360, 480 ) )
                particle:SetRollDelta( math.Rand( -1, 1 ) )
                particle:SetColor( math.Rand( 150, 255 ), math.Rand( 100, 150 ), 100 )
            end
        for i=1, 18 do
        local particle = emitter:Add( "particles/smokey", Pos + Vector(math.random(-25,25),math.random(-25,25),math.random(-30,70)))
            particle:SetVelocity( Vector(math.random(-30,30),math.random(-30,30),math.random(35,50)) )
            particle:SetDieTime( math.Rand( 2.4, 2.9 ) )
            particle:SetStartAlpha( math.Rand( 160, 200 ) )
            particle:SetStartSize( 24 )
            particle:SetEndSize( math.Rand( 32, 48 ) )
            particle:SetRoll( math.Rand( 360, 480 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetColor( 20, 20, 20 )
        end
    emitter:Finish()

end


function EFFECT:Think( )
    return false
end

function EFFECT:Render()

end
effects.Register( EFFECT, "toasty_explode" )
end

local fireball = {}
fireball.Type = "anim"
fireball.Base = "base_anim"
fireball.Rendergroup = RENDERGROUP_BOTH

function fireball:Initialize()
if SERVER then
self:SetModel( "models/dav0r/hoverball.mdl" )
self.Entity:PhysicsInit( SOLID_VPHYSICS )
self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
self.Entity:SetSolid( SOLID_VPHYSICS )
self:SetNoDraw(true)
local phys = self.Entity:GetPhysicsObject()
if ( IsValid( phys ) ) then
phys:Wake()
phys:AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
phys:AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
phys:SetMaterial("default_silent")
end
for k,v in pairs(ents.GetAll()) do
if v:GetClass() == self:GetClass() and v != self then
constraint.NoCollide(v,self.Entity,0,0)
end
end
end
ParticleEffectAttach( "spell_fireball_small_red", PATTACH_ABSORIGIN_FOLLOW, self, 1 )
end

function fireball:PhysicsCollide( data, phys )
if self.Hit then return end
self.Hit = true
self:SetNWBool("Hit",true)
local phys = self.Entity:GetPhysicsObject()
if ( IsValid( phys ) ) then
phys:SetMass(1)
phys:SetVelocity(phys:GetVelocity()*0.00001)
end
for k,v in pairs(ents.FindInSphere(self:GetPos(),100)) do
if (v:IsPlayer()) and v != self:GetOwner() then
ExplodeRagdoll(v)
end
end
ParticleEffect( "rd_robot_explosion2", self:GetPos() + Vector(0,0,2),Angle(0,0,0))
self:EmitSound(Sound("mk/explosion.wav"),90)
self:Remove()
end

function fireball:OnRemove()
end

function fireball:Think()
if SERVER then
if self:WaterLevel() > 0 then
SafeRemoveEntity(self)
end
self.Entity:NextThink( CurTime() )
end
return true
end

scripted_ents.Register( fireball, "toasty_fireball", true )

