-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/client/parts/projectile.lua
language.Add("pac_projectile","Projectile")

local BUILDER,PART=pac.PartTemplate("base_movable")

PART.ClassName="projectile"
PART.Group='advanced'
PART.Icon='icon16/bomb.png'

BUILDER:StartStorableVars()
BUILDER:GetSet("Speed",1)
BUILDER:GetSet("AddOwnerSpeed",false)
BUILDER:GetSet("Damping",0)
BUILDER:GetSet("Gravity",true)
BUILDER:GetSet("Collisions",true)
BUILDER:GetSet("Sphere",false)
BUILDER:GetSet("Radius",1)
BUILDER:GetSet("DamageRadius",50)
BUILDER:GetSet("LifeTime",5)
BUILDER:GetSet("AimDir",false)
BUILDER:GetSet("Sticky",false)
BUILDER:GetSet("Bounce",0)
BUILDER:GetSet("BulletImpact",false)
BUILDER:GetSet("Damage",0)
BUILDER:GetSet("DamageType","generic",{enums={
generic=0,
crush=1,
bullet=2,
slash=4,
burn=8,
vehicle=16,
fall=32,
blast=64,
club=128,
shock=256,
sonic=512,
energybeam=1024,
nevergib=4096,
alwaysgib=8192,
drown=16384,
paralyze=32768,
nervegas=65536,
poison=131072,
acid=1048576,
airboat=33554432,
blast_surface=134217728,
buckshot=536870912,
direct=268435456,
dissolve=67108864,
drownrecover=524288,
physgun=8388608,
plasma=16777216,
prevent_physics_force=2048,
radiation=262144,
removenoragdoll=4194304,
slowburn=2097152,

explosion=-1,
fire=-1,


dissolve_energy=0,
dissolve_heavy_electrical=1,
dissolve_light_electrical=2,
dissolve_core_effect=3,

heal=-1,
armor=-1,
}
})
BUILDER:GetSet("Spread",0)
BUILDER:GetSet("Delay",0)
BUILDER:GetSet("Maximum",0)
BUILDER:GetSet("Mass",100)
BUILDER:GetSet("Attract",0)
BUILDER:GetSet("AttractMode","projectile_nearest",{enums={
hitpos="hitpos",
hitpos_radius="hitpos_radius",
closest_to_projectile="closest_to_projectile",
closest_to_hitpos="closest_to_hitpos",
}})
BUILDER:GetSet("AttractRadius",200)
BUILDER:GetSetPart("OutfitPart")
BUILDER:GetSet("Physical",false)
BUILDER:GetSet("CollideWithOwner",false)
BUILDER:GetSet("CollideWithSelf",false)
BUILDER:GetSet("RemoveOnCollide",false)
BUILDER:EndStorableVars()

PART.Translucent=false

function PART:OnShow(from_rendering)
if!from_rendering then





 local parents=self:GetParentList()

for i=#parents,1,-1 do
 local part=parents[i]
if part.Draw then
 part:Draw("opaque")
end
 end
 self:Shoot(self:GetDrawPosition())
end
end

function PART:AttachToEntity(ent)
if!self.OutfitPart:IsValid()then return false end

 ent.pac_draw_distance=0

 local tbl=self.OutfitPart:ToTable()

local group=pac.CreatePart("group",self:GetPlayerOwner())
group:SetShowInEditor(false)

local part=pac.CreatePart(tbl.self.ClassName,self:GetPlayerOwner(),tbl,tostring(tbl))
group:AddChild(part)

group:SetOwner(ent)
group.SetOwner=function(s)s.Owner=ent end
 part:SetHide(false)

local id=group.Id
 local owner_id=self:GetPlayerOwnerId()
if owner_id then
 id=id .. owner_id
 end

 ent:CallOnRemove("pac_projectile_".. id,function()group:Remove()end)
group:CallRecursive("Think")

ent.RenderOverride=ent.RenderOverride||function()
if self.AimDir then
 ent:SetRenderAngles(ent:GetVelocity():Angle())
end
 end

 ent.pac_projectile_part=group
 ent.pac_projectile=self

 return true
end

function PART:Shoot(pos,ang)
local physics=self.Physical

 if!physics then
 self.projectiles=self.projectiles||{}

local count=0

 for key,ent in pairs(self.projectiles)do
 if!ent:IsValid()then
 self.projectiles[key]=nil
 else
 count=count+1
 end
 end

 local max=math.min(self.Maximum,100)

if max==0 then
 max=100
 end

 if count>max then
 return
 end

 local function spawn()

if!self:IsValid()then return end

 local ent=pac.CreateEntity("models/props_junk/popcan01a.mdl")
if!ent:IsValid()then return end

 local idx=table.insert(self.projectiles,ent)

ent:AddCallback("PhysicsCollide",function(ent,data)
local phys=ent:GetPhysicsObject()
if self.Bounce>0 then
 timer.Simple(0,function()
if phys:IsValid()then
 phys:SetVelocity(data.OurOldVelocity - 2*(data.HitNormal:Dot(data.OurOldVelocity)*data.HitNormal)*self.Bounce)
end
 end)
elseif self.Sticky then
 phys:SetVelocity(Vector(0,0,0))
phys:EnableMotion(false)
ent.pac_stuck=data.OurOldVelocity
 end

 if self.BulletImpact then
 ent:FireBullets{
Attacker=ent:GetOwner(),
Damage=0,
Force=0,
Num=1,
Src=data.HitPos - data.HitNormal,
Dir=data.HitNormal,
Distance=10,
}
end

 if self.RemoveOnCollide then
 timer.Simple(0.01,function()SafeRemoveEntity(ent)end)
end
 end)

ent:SetOwner(self:GetPlayerOwner(true))
ent:SetPos(pos)
ent:SetAngles(ang)
ent:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)

if self.Sphere then
 ent:PhysicsInitSphere(math.Clamp(self.Radius,1,30))
else
 ent:PhysicsInitBox(Vector(1,1,1)*- math.Clamp(self.Radius,1,30),Vector(1,1,1)*math.Clamp(self.Radius,1,30))
end

 ent.RenderOverride=function()
if!self:IsValid()then
 return
 end

 if!self:GetRootPart():GetOwner():IsValid()then
 timer.Simple(0,function()SafeRemoveEntity(ent)end)
end

 if self.AimDir then
 if ent.pac_stuck then
 ent:SetRenderAngles(ent.pac_stuck:Angle())
else
 local angle=ent:GetVelocity():Angle()
ent:SetRenderAngles(angle)
ent.last_angle=angle
 end
 end
 end

 local phys=ent:GetPhysicsObject()
phys:EnableGravity(self.Gravity)
phys:AddVelocity((ang:Forward()+(VectorRand():Angle():Forward()*self.Spread))*self.Speed*1000)
if self.AddOwnerSpeed&&ent:GetOwner():IsValid()then
 phys:AddVelocity(ent:GetOwner():GetVelocity())
end
 phys:EnableCollisions(self.Collisions)
phys:SetDamping(self.Damping,0)

ent:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)

if self:AttachToEntity(ent)then
 timer.Simple(math.Clamp(self.LifeTime,0,10),function()
if ent:IsValid()then
 if ent.pac_projectile_part&&ent.pac_projectile_part:IsValid()then
 ent.pac_projectile_part:Remove()
end

 timer.Simple(0.5,function()
SafeRemoveEntity(ent)
end)
end
 end)
end
 end

 if self.Delay==0 then
 spawn()
else
 timer.Simple(self.Delay,spawn)
end
 end
end

function PART:OnRemove()
if!self.Physical&&self.projectiles then
 for key,ent in pairs(self.projectiles)do
 SafeRemoveEntity(ent)
end

 self.projectiles={}
end
end








BUILDER:Register()
