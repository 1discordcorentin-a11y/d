-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/egplib/objects.lua
local EGP=E2Lib.EGP

local objects={}

EGP.Objects=objects

local validEGP
local maxObjects
EGP.HookPostInit(function()
validEGP=EGP.ValidEGP
 maxObjects=EGP.ConVars.MaxObjects
end)




local baseObj={
ID=0,
x=0,
y=0,
angle=0,
r=255,
g=255,
b=255,
a=255,
filtering=TEXFILTER.ANISOTROPIC,
parent=0
}



do
 baseObj.material=false
end





function baseObj:Transmit(_ent,_ply)
EGP.SendPosAng(self)
EGP.SendColor(nil,self)
EGP.SendMaterial(nil,self)
if self.filtering then net.WriteUInt(math.Clamp(self.filtering,0,3),2)end
 net.WriteInt(self.parent,16)
end


function baseObj:Receive()
local tbl={}
EGP.ReceivePosAng(tbl)
EGP.ReceiveColor(nil,tbl,self)
EGP.ReceiveMaterial(nil,tbl)
if self.filtering then tbl.filtering=net.ReadUInt(2)end
 tbl.parent=net.ReadInt(16)
return tbl
end


function baseObj:DataStreamInfo()
return{x=self.x,y=self.y,angle=self.angle,r=self.r,g=self.g,b=self.b,a=self.a,material=self.material,parent=self.parent}
end




function baseObj:Contains(x,y)
return false
end

if false then

 function baseObj:OnRemove()end
end







function baseObj:EditObject(args)
local ret=false
 if args.x||args.y||args.angle then
 ret=self:SetPos(args.x||self.x,args.y||self.y,args.angle||self.angle)
args.x,args.y,args.angle=nil,nil,nil
 end
 for k,v in pairs(args)do
 if self[k]~=nil&&self[k]~=v then
 if CLIENT&&k=="material"&&isstring(v)then
 self[k]=Material(v)
else
 self[k]=v
 end
 ret=true
 end
 end
 return ret
end




function baseObj:Initialize(args)self:EditObject(args)end








function baseObj:SetPos(x,y,angle)
local ret=false
 if x&&self.x~=x then self.x,ret=x,true end
 if y&&self.y~=y then self.y,ret=y,true end
 if angle then
 angle=angle%360
 if self.angle~=angle then self.angle,ret=angle,true end
 end





 return ret
end





function baseObj:Set(k,v)
local kx,ky,ka=k=="x",k=="y",k=="angle"
if kx||ky||ka then
 return self:SetPos(kx&&v||self.x,ky&&v||self.y,ka&&v||self.angle)
end
 if self[k]&&self[k]~=v then
 self[k]=v
 return true
 else
 return false
 end
end

local EGPObject={}
EGPObject.__index=EGPObject
function EGPObject:__tostring()
return "[EGPObject] "..(self.Name||"NULL")
end
function EGPObject:__eq(a,b)
return a&&b&&a.ID==b.ID
end
function EGPObject:IsValid()
return self&&self.ID~=nil
end


EGP.EGPObject=EGPObject
setmetatable(baseObj,EGPObject)
objects.Base=baseObj


local NULL_EGPOBJECT=setmetatable({},EGPObject)

EGP.Objects.NULL_EGPOBJECT=NULL_EGPOBJECT


local function isEGPObject(obj)
return istable(obj)&&getmetatable(obj)==EGPObject
end
EGP.IsEGPObject=isEGPObject




do
 local yielded={}







local function newObject(name,super)
if objects[name]then return objects[name]end

 if!super then super=baseObj end

 local newObj={}

newObj.Name=name
 table.Inherit(newObj,super)

local ID=#objects+1
 newObj.ID=ID

 newObj=setmetatable(newObj,EGPObject)

objects[name]=newObj
 objects[ID]=newObj

 return newObj
 end
 EGP.NewObject=newObject






 function EGP.ObjectInherit(to,from)
local super=objects[from]
if super then
 return newObject(to,super)
else
 error({from})
end
 end

 local FOLDER="entities/gmod_wire_egp/lib/objects/"
local files=file.Find(FOLDER .. "*.lua","LUA")
for _,v in ipairs(files)do
 local p=FOLDER .. v
 local fn=CompileFile(p)
local wrap=function()
local ok,super=pcall(fn)
if ok then
 AddCSLuaFile(p)
return
 elseif istable(super)then
 return super[1]
else
 ErrorNoHalt(super .. "\n")
end
 end
 local ret=wrap()
if ret~=nil then
 local t=yielded[ret]
if!t then
 t={}
yielded[ret]=t
 end
 table.insert(t,wrap)
end
 end

 for name,t in pairs(yielded)do
 if objects[name]then
 for _,v in ipairs(t)do
 if yielded[name]then
 v()
end
 end
 else
 ErrorNoHalt("EGP Error: Missing dependency ".. name .. ". "..#t .. " objects will not be loaded.\n")
end
 end
end







local function hasObject(egp,index)
if!validEGP(nil,egp)then return false end
 local renderTable=egp.RenderTable
 if!renderTable||#renderTable==0 then return false end

 if isEGPObject(index)then
 if index.EGP==egp then
 index=index.index
 else
 return false
 end
 end




 for k,v in ipairs(renderTable)do
 if v.index==index then
 return true,k,v
 end
 end
 return false
end
EGP.HasObject=hasObject





function EGP.SetOrder(ent,from,to,dir)
if!ent.RenderTable||#ent.RenderTable==0 then return false end
 dir=dir||0

 if ent.RenderTable[from]then
 to=math.Clamp(math.Round(to||1),1,#ent.RenderTable)

return true
 end
 return false
end

local already_reordered={}
local function performReorder_ex(ent,originIdx,maxn)
local obj=ent.RenderTable[originIdx]
local idx=obj.index
 if obj then

 if already_reordered[idx]then

 return already_reordered[idx]
end


 already_reordered[idx]=originIdx

 if obj.ChangeOrder then
 local target=obj.ChangeOrder.target
 local dir=obj.ChangeOrder.dir

 local targetIdx=0
 if dir==0 then

 targetIdx=target
 else

 local bool,k=hasObject(ent,target)
if bool then

 k=performReorder_ex(ent,k,maxn)||k

 targetIdx=k+dir
 else
 targetIdx=target
 end
 end

 if targetIdx>0 then

 targetIdx=math.Clamp(targetIdx,1,maxn)
if originIdx~=targetIdx then
 local ob=table.remove(ent.RenderTable,originIdx)
table.insert(ent.RenderTable,targetIdx,ob)
end

 obj.ChangeOrder=nil


 already_reordered[idx]=targetIdx

 return targetIdx
 else
 return originIdx
 end
 end
 end
end

function EGP.PerformReorder(ent)

already_reordered={}


local maxn=#ent.RenderTable
 for i,_ in ipairs(ent.RenderTable)do
 performReorder_ex(ent,i,maxn)
end


 already_reordered={}
end











local function create(id,settings,egp)
if!validEGP(nil,egp)then return false,NULL_EGPOBJECT end

 local class=objects[id]
if!class then
 ErrorNoHalt(string.format("Trying to create nonexistant object! Object %s: %s\n",isnumber(id)&&"ID"||"name",
isnumber(id)&&tostring(id)||id))
return false,NULL_EGPOBJECT
 end


 settings.EGP=egp

 local index=settings.index
 settings.index=nil

 local bool,k,obj=hasObject(egp,index)
if bool then

 if obj.ID~=class.ID then
 obj=table.Copy(class)
obj:Initialize(settings)
obj.index=index
 egp.RenderTable[k]=obj
 return true,obj
 else
 return obj:EditObject(settings),obj
 end
 else

 obj=table.Copy(class)
obj:Initialize(settings)
obj.index=index
 table.insert(egp.RenderTable,obj)
return true,obj
 end
end
EGP.Create=create







EGP.HomeScreen={}

local mat
 do mat=Material end


local tbl={
{objects.Box,{x=256,y=256,h=356,w=356,material=mat("expression 2/cog"),r=150,g=34,b=34,a=255}},
{objects.Text,{x=256,y=256,text="EGP 3",font="WireGPU_ConsoleFont",valign=1,halign=1,size=50,r=135,g=135,b=135,a=255}}
}



















for k,v in ipairs(tbl)do
 local obj=table.Copy(v[1])
obj.index=k
 for k2,v2 in pairs(v[2])do
 if obj[k2]~=nil then obj[k2]=v2 end
 end
 table.insert(EGP.HomeScreen,obj)
end
