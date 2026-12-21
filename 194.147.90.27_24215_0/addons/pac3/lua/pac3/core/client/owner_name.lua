-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/client/owner_name.lua
pac.OwnerNames={
"self",
"viewmodel",
"hands",
"active vehicle",
"active weapon",
"world",
}

local function find_ent(ent,str)
return
 pac.StringFind(ent:GetClass(),str,true)||
(ent.GetName&&pac.StringFind(ent:GetName(),str,true))||
pac.StringFind(ent:GetModel(),str,true)
end

local function check_owner(a,b)
return a:GetOwner()==b||(!b.CPPIGetOwner||b:CPPIGetOwner()==a||b:CPPIGetOwner()==true)
end

local function calc_entity_crc(ent)
local pos=ent:GetPos()
local ang=ent:GetAngles()
local mdl=ent:GetModel():lower():gsub("\\","/")
local x,y,z=math.Round(pos.x/ 10)*10,math.Round(pos.y/ 10)*10,math.Round(pos.z/ 10)*10
 local p,_y,r=math.Round(ang.p/ 10)*10,math.Round(ang.y/ 10)*10,math.Round(ang.r/ 10)*10

 local crc=x .. y .. z .. p .. _y .. r .. mdl

 return pac.Hash(crc)
end

SafeRemoveEntity(pac.WorldEntity)

pac.WorldEntity=NULL

function pac.GetWorldEntity()
if!pac.WorldEntity:IsValid()then
 local ent=pac.CreateEntity("models/error.mdl")

ent:SetPos(Vector(0,0,0))


ent:SetMaterial("materials/null")

ent.IsPACWorldEntity=true

 pac.WorldEntity=ent
 end

 return pac.WorldEntity
end

function pac.HandleOwnerName(owner,name,ent,part,check_func)
local idx=tonumber(name)

if idx then
 ent=Entity(idx)

if ent:IsValid()then
 if owner:IsValid()&&owner.GetViewModel&&ent==owner:GetViewModel()then
 part:SetOwnerName("viewmodel")
return ent
 end

 if owner:IsValid()&&owner.GetHands&&ent==owner:GetHands()then
 part:SetOwnerName("hands")
return ent
 end

 if ent==pac.LocalPlayer then
 part:SetOwnerName("self")
return ent
 end

 if ent.GetPersistent&&ent:GetPersistent()then
 part:SetOwnerName("persist ".. calc_entity_crc(ent))
end

 return ent
 end

 return pac.GetWorldEntity()
end

 if name=="world"||name=="worldspawn"then
 return pac.GetWorldEntity()
end

 if name=="self"then
 return owner
 end

 if owner:IsValid()then
 if name=="active weapon"&&owner.GetActiveWeapon&&owner:GetActiveWeapon():IsValid()then
 return owner:GetActiveWeapon()
end

 if name=="active vehicle"&&owner.GetVehicle&&owner:GetVehicle():IsValid()then
 return owner:GetVehicle()
end

 if name=="hands"&&owner==pac.LocalPlayer&&pac.LocalHands:IsValid()then
 return pac.LocalHands
 end

 if name=="hands"&&owner.GetHands then
 return owner:GetHands()
end

 if name=="viewmodel"&&owner.GetViewModel then
 return owner:GetViewModel()
end

 if IsValid(ent)&&(!check_func||check_func(ent))&&check_owner(ent,owner)&&find_ent(ent,name)then
 return ent
 end

 for _,val in ents.Iterator()do
 if val:IsValid()&&(!check_func||check_func(val))&&check_owner(val,owner)&&find_ent(val,name)then
 return val
 end
 end
 end

 if name:find("persist ",nil,true)then
 local crc=name:match("persist (.+)")
for _,val in ents.Iterator()do
 if val.GetPersistent&&val:GetModel()&&val:GetPersistent()&&crc==calc_entity_crc(val)then
 return val
 end
 end
 end

 return NULL
end
