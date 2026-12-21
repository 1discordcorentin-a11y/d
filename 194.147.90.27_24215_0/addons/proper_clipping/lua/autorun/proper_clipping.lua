-- oink.industries
-- lua source: addons/proper_clipping/lua/autorun/proper_clipping.lua














ProperClipping=ProperClipping||{
ClippedPhysics={}
}

local cvar_physics=CreateConVar("proper_clipping_max_physics","2",FCVAR_ARCHIVE,"Max physical clips a entity can have",0,8)
local dConstraints=duplicator.ConstraintType
local clippedPhysics=ProperClipping.ClippedPhysics
local class_whitelist={
prop_physics=true
}



do

 local function addHook()
hook.Add("Think","proper_clipping_physics",function()
for ent in pairs(clippedPhysics)do
 if!IsValid(ent)then
 clippedPhysics[ent]=nil
 else
 local physobj=ent:GetPhysicsObject()
if!IsValid(physobj)then
 clippedPhysics[ent]=nil
 else
 physobj:SetPos(ent:GetPos())
physobj:SetAngles(ent:GetAngles())
end
 end
 end
 end)
end

 hook.Add("PhysgunPickup","proper_clipping_physics",function(_,ent)
if!clippedPhysics[ent]then return end
 addHook()
return false
 end)

hook.Add("PhysgunDrop","proper_clipping_physics",function(_,ent)
if!clippedPhysics[ent]then return end
 hook.Remove("Think","proper_clipping_physics")
end)

hook.Add("NetworkEntityCreated","proper_clipping_physics",function(ent)
if ent.PhysicsClipped then
 for _,clip in ipairs(ent.ClipData)do
 if clip.physics then
 ProperClipping.ClipPhysics(ent,clip.norm,clip.dist)
end
 end
 end
 end)
end



local function abovePlane(point,plane,plane_dir)
return plane_dir:Dot(point - plane)>0
end

local function intersection3D(line_start,line_end,plane,plane_dir)
local line=line_end - line_start
 local dot=plane_dir:Dot(line)

if math.abs(dot)<1e-6 then return end

 return line_start+line*(-plane_dir:Dot(line_start - plane)/ dot)
end

local function pushTriangle(result,a,b,c)
local i=#result+1
 result[i]=a
 result[i+1]=b
 result[i+2]=c
end



local function clipTriMesh(vertices,plane,plane_dir)
local result={}


for i=1,#vertices - 2,3 do
 local v1,v2,v3=vertices[i],vertices[i+1],vertices[i+2]
local a1=abovePlane(v1,plane,plane_dir)
local a2=abovePlane(v2,plane,plane_dir)
local a3=abovePlane(v3,plane,plane_dir)
local abovecount=(a1&&1||0)+(a2&&1||0)+(a3&&1||0)

if abovecount==3 then

 pushTriangle(result,v1,v2,v3)
elseif abovecount==2 then


 local va,vb,vc
 if!a1 then va,vb,vc=v2,v3,v1
 elseif!a2 then va,vb,vc=v3,v1,v2
 else va,vb,vc=v1,v2,v3 end

 local pca=intersection3D(vc,va,plane,plane_dir)
local pcb=intersection3D(vc,vb,plane,plane_dir)

if pca&&pcb then
 pushTriangle(result,va,vb,pcb)
pushTriangle(result,va,pcb,pca)
end
 elseif abovecount==1 then


 local va,vb,vc
 if a1 then va,vb,vc=v1,v2,v3
 elseif a2 then va,vb,vc=v2,v3,v1
 else va,vb,vc=v3,v1,v2 end

 local pab=intersection3D(va,vb,plane,plane_dir)
local pac=intersection3D(va,vc,plane,plane_dir)

if pab&&pac then
 pushTriangle(result,va,pab,pac)
end
 end
 end

 return result
end



function ProperClipping.MaxPhysicsClips()
return cvar_physics:GetInt()
end

function ProperClipping.PhysicsClipsLeft(ent)
local physcount=0
 if ent.ClipData then
 for _,clip in ipairs(ent.ClipData)do
 if clip.physics then
 physcount=physcount+1
 end
 end
 end

 local max=cvar_physics:GetInt()
return physcount<max,max - physcount
end

function ProperClipping.CanAddPhysicsClip(ent,ply)
if!class_whitelist[ent:GetClass()]&&!ent:IsScripted()then return false,-1 end
 if hook.Run("ProperClippingCanPhysicsClip",ent,ply)==false then return false,-1 end
 if!hook.Run("CanTool",ply,{Entity=ent},"proper_clipping_physics")then return false,0 end

 return ProperClipping.PhysicsClipsLeft(ent)
end

function ProperClipping.GetPhysObjData(ent,physobj)
local constraints=SERVER&&constraint.GetTable(ent)||nil




 return{
damping={physobj:GetDamping()},
vol=physobj:GetVolume(),
mass=physobj:GetMass(),
mat=physobj:GetMaterial(),
contents=physobj:GetContents(),
motion=physobj:IsMotionEnabled(),
constraints=constraints
}
end

local constraint_timers={}
function ProperClipping.ApplyPhysObjData(physobj,physdata,keepmass)
physobj:SetDamping(unpack(physdata.damping))
physobj:SetMaterial(physdata.mat)
physobj:SetContents(physdata.contents)



























do
 physobj:EnableMotion(false)
physobj:Sleep()
end
end

function ProperClipping.ClipPhysics(ent,norm,dist,keepmass)
if!class_whitelist[ent:GetClass()]&&!ent:IsScripted()then return end
 if hook.Run("ProperClippingCanPhysicsClip",ent)==false then return end

 local physobj=ent:GetPhysicsObject()

if CLIENT&&!IsValid(physobj)then
 ent:PhysicsInit(SOLID_VPHYSICS)

physobj=ent:GetPhysicsObject()
end

 if!IsValid(physobj)then return end

 local meshes=physobj:GetMeshConvexes()
if!meshes then return end

 ent.PhysicsClipped=true
 ent.OBBCenterOrg=ent.OBBCenterOrg||ent:OBBCenter()


local data=ProperClipping.GetPhysObjData(ent,physobj)


if type(dist)~="table"then
 norm={norm}
dist={dist}
end

 local new={}
for _,convex in ipairs(meshes)do
 local vertices={}
for _,vertex in ipairs(convex)do
 vertices[#vertices+1]=vertex.pos
 end

 new[#new+1]=vertices
 end

 for i=1,#norm do
 local norm=norm[i]
local pos=norm*dist[i]
local new2={}
for _,vertices in ipairs(new)do
 vertices=clipTriMesh(vertices,pos,norm)
if next(vertices)then
 new2[#new2+1]=vertices
 end
 end

 new=new2
 end



 ent.ConstraintSystem=nil


 if!ent:PhysicsInitMultiConvex(new)then return end
 ent:SetMoveType(MOVETYPE_VPHYSICS)
ent:SetSolid(SOLID_VPHYSICS)
ent:EnableCustomCollisions(true)

physobj=ent:GetPhysicsObject()


ProperClipping.ApplyPhysObjData(physobj,data,keepmass)

do
 clippedPhysics[ent]=physobj

 ent:CallOnRemove("proper_clipping",function()
clippedPhysics[ent]=nil
 end)
end

 hook.Run("ProperClippingPhysicsClipped",ent,norm,dist)
end

function ProperClipping.ResetPhysics(ent,keepmass)
if!ent.PhysicsClipped then return end

 ent.PhysicsClipped=nil
 ent.OBBCenterOrg=nil

 local physobj=ent:GetPhysicsObject()
local data=IsValid(physobj)&&ProperClipping.GetPhysObjData(ent,physobj)


ent:SetModel(ent:GetModel())

if!ent:PhysicsInit(SOLID_VPHYSICS)then return end
 ent:SetMoveType(MOVETYPE_VPHYSICS)
ent:EnableCustomCollisions(false)

physobj=ent:GetPhysicsObject()

if data then
 ProperClipping.ApplyPhysObjData(physobj,data,keepmass)
end

 do
 clippedPhysics[ent]=physobj
 end

 hook.Run("ProperClippingPhysicsReset",ent)
end
