-- oink.industries
-- lua source: gamemodes/base/gamemode/obj_player_extend.lua

local meta=FindMetaTable("Player")
if!meta then return end









function meta:AddFrozenPhysicsObject(ent,phys)


local tab=self:GetTable()


tab.FrozenPhysicsObjects=tab.FrozenPhysicsObjects||{}


local entry={}
entry.ent=ent
 entry.phys=phys

 table.insert(tab.FrozenPhysicsObjects,entry)

gamemode.Call("PlayerFrozeObject",self,ent,phys)

end

local function PlayerUnfreezeObject(ply,ent,object)


if object:IsMoveable()then return 0 end



 if ent:GetUnFreezable()then return 0 end


 if!gamemode.Call("CanPlayerUnfreeze",ply,ent,object)then return 0 end

 object:EnableMotion(true)
object:Wake()

gamemode.Call("PlayerUnfrozeObject",ply,ent,object)

return 1

end





function meta:PhysgunUnfreeze()


local tab=self:GetTable()
if!tab.FrozenPhysicsObjects then return 0 end


 if tab.LastPhysUnfreeze&&CurTime()- tab.LastPhysUnfreeze<0.25 then
 return self:UnfreezePhysicsObjects()
end

 local tr=self:GetEyeTrace()
if tr.HitNonWorld&&IsValid(tr.Entity)then

 local Ents=constraint.GetAllConstrainedEntities(tr.Entity)
local UnfrozenObjects=0

 for k,ent in pairs(Ents)do

 local objects=ent:GetPhysicsObjectCount()

for i=1,objects do

 local physobject=ent:GetPhysicsObjectNum(i - 1)
UnfrozenObjects=UnfrozenObjects+PlayerUnfreezeObject(self,ent,physobject)

end

 end

 return UnfrozenObjects

 end

 tab.LastPhysUnfreeze=CurTime()
return 0

end





function meta:UnfreezePhysicsObjects()


local tab=self:GetTable()


if!tab.FrozenPhysicsObjects then return 0 end

 local Count=0


 for k,v in pairs(tab.FrozenPhysicsObjects)do



 if isentity(v.ent)&&IsValid(v.ent)then




 if IsValid(v.phys)&&!v.phys:IsMoveable()then


 if v.ent:GetClass()=="prop_vehicle_jeep"||v.ent:GetClass()=="prop_vehicle_apc"then


 local objects=v.ent:GetPhysicsObjectCount()


for i=0,objects - 1 do

 local physobject=v.ent:GetPhysicsObjectNum(i)
PlayerUnfreezeObject(self,v.ent,physobject)

end

 end

 Count=Count+PlayerUnfreezeObject(self,v.ent,v.phys)

end

 end

 end


 tab.FrozenPhysicsObjects=nil

 return Count

end

local g_UniqueIDTable={}




function meta:UniqueIDTable(key)

local id=0


 g_UniqueIDTable[ id]=g_UniqueIDTable[ id]||{}
g_UniqueIDTable[ id][ key]=g_UniqueIDTable[ id][ key]||{}

return g_UniqueIDTable[ id][ key]

end




function meta:GetEyeTrace()
do
 local framenum=FrameNumber()



if self.LastPlayerTrace==framenum then
 return self.PlayerTrace
 end

 self.LastPlayerTrace=framenum
 end

 local tr=util.TraceLine(util.GetPlayerTrace(self))
self.PlayerTrace=tr

 return tr
end





function meta:GetEyeTraceNoCursor()
do
 local framenum=FrameNumber()

if self.LastPlayerAimTrace==framenum then
 return self.PlayerAimTrace
 end

 self.LastPlayerAimTrace=framenum
 end

 local tr=util.TraceLine(util.GetPlayerTrace(self,self:EyeAngles():Forward()))
self.PlayerAimTrace=tr

 return tr
end
