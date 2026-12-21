-- oink.industries
-- lua source: lua/includes/modules/saverestore.lua

local ErrorNoHaltWithStack=ErrorNoHaltWithStack
local type=type
local pairs=pairs
local gmod=gmod
local table=table

























module("saverestore")

local TYPE_NONE=0
local TYPE_FLOAT=1
local TYPE_STRING=2
local TYPE_ENTITY=3
local TYPE_VECTOR=4
local TYPE_TABLE=5
local TYPE_BOOL=6
local TYPE_ANGLE=7

local SaveHooks={}
local RestoreHooks={}
local TableRefs={}
local TableRef=1

function PreSave()

TableRefs={}
TableRef=1

end

function PreRestore()

TableRefs={}
TableRef=1

end





local function GetTypeStr(name,bRead)

if name=="function"then return TYPE_NONE end

 if name=="number"then return TYPE_FLOAT end
 if name=="string"then return TYPE_STRING end
 if name=="Entity"then return TYPE_ENTITY end
 if name=="Vehicle"then return TYPE_ENTITY end
 if name=="NPC"then return TYPE_ENTITY end
 if name=="Player"then return TYPE_ENTITY end
 if name=="Weapon"then return TYPE_ENTITY end
 if name=="Vector"then return TYPE_VECTOR end
 if name=="Angle"then return TYPE_ANGLE end
 if name=="table"then return TYPE_TABLE end
 if name=="boolean"then return TYPE_BOOL end


 if name=="ConVar"then return TYPE_NONE end
 if name=="PhysObj"then return TYPE_NONE end


 if name=="CSoundPatch"then return TYPE_NONE end


 if name=="CTakeDamageInfo"then return TYPE_NONE end
 if name=="CEffectData"then return TYPE_NONE end


 ErrorNoHaltWithStack("Can't "..(bRead&&"read"||"write").. " unknown type ".. name)
return TYPE_NONE

end





local function GetType(var)

return GetTypeStr(type(var))

end






local function IsWritable(k,v)

local itype=GetType(k)
if itype==TYPE_NONE then return false end
 if itype==TYPE_STRING&&k=="SR_Recursion"then return false end

 local itype=GetType(v)
if itype==TYPE_NONE then return false end

 return true

end






function WritableKeysInTable(t)

local i=0

 for k,v in pairs(t)do
 if IsWritable(k,v)then
 i=i+1
 end
 end

 return i

end






function WriteVar(var,save)

local itype=GetType(var)
if itype==TYPE_NONE then return end

 save:StartBlock(type(var))

if itype==TYPE_FLOAT then
 save:WriteFloat(var)
elseif itype==TYPE_BOOL then
 save:WriteBool(var)
elseif itype==TYPE_STRING then
 save:WriteString(var)
elseif itype==TYPE_ENTITY then
 save:WriteEntity(var)
elseif itype==TYPE_ANGLE then
 save:WriteAngle(var)
elseif itype==TYPE_VECTOR then
 save:WriteVector(var)
elseif itype==TYPE_TABLE then
 WriteTable(var,save)
else
 ErrorNoHaltWithStack("Error! Saving unsupported Type: ".. type(var))
end

 save:EndBlock()

end






function ReadVar(restore)

local retval=0
 local typename=restore:StartBlock()

local itype=GetTypeStr(typename,true)

if itype==TYPE_FLOAT then
 retval=restore:ReadFloat()
elseif itype==TYPE_BOOL then
 retval=restore:ReadBool()
elseif itype==TYPE_STRING then
 retval=restore:ReadString()
elseif itype==TYPE_ENTITY then
 retval=restore:ReadEntity()
elseif itype==TYPE_ANGLE then
 retval=restore:ReadAngle()
elseif itype==TYPE_VECTOR then
 retval=restore:ReadVector()
elseif itype==TYPE_TABLE then
 retval=ReadTable(restore)
else
 ErrorNoHaltWithStack("Error! Loading unsupported Type: ".. typename)
end

 restore:EndBlock()

return retval

end





function WriteTable(tab,save)



if tab==nil then

 save:StartBlock("Table")
save:WriteInt(-1)
save:WriteInt(0)
save:EndBlock()

end


 if TableRefs[ tab]then

 save:StartBlock("TableRef")
save:WriteInt(TableRefs[ tab])
save:EndBlock()

return

 end

 TableRefs[ tab]=TableRef

 save:StartBlock("Table")

local iCount=WritableKeysInTable(tab)

save:WriteInt(TableRef)
TableRef=TableRef+1

 save:WriteInt(iCount)

for k,v in pairs(tab)do

 if IsWritable(k,v)then

 WriteVar(k,save)
WriteVar(v,save)

end

 end

 save:EndBlock()

end





function ReadTable(restore)

local name=restore:StartBlock()
local tab={}

if name=="TableRef"then

 local ref=restore:ReadInt()
if!TableRefs[ ref]then
 TableRefs[ ref]={}
restore:EndBlock()
ErrorNoHaltWithStack("Failed to read SaveRestore table!")
return
 end

 tab=TableRefs[ ref]

else

 local iRef=restore:ReadInt()
local iCount=restore:ReadInt()

if TableRefs[ iRef]then
 tab=TableRefs[ iRef]
end

 for i=1,iCount do

 local k=ReadVar(restore)
local v=ReadVar(restore)
tab[ k]=v

 end

 TableRefs[ iRef]=tab

 end

 restore:EndBlock()

return tab

end






function SaveEntity(ent,save)

save:StartBlock("EntityTable")

WriteTable(ent:GetTable(),save)

save:EndBlock()

end





function LoadEntity(ent,restore)

local EntTable=ent:GetTable()

local name=restore:StartBlock()

if name=="EntityTable"then

 table.Merge(EntTable,ReadTable(restore))

end

 restore:EndBlock()

ent:SetTable(EntTable)

end






function AddSaveHook(name,func)

local h={}
h.Name=name
 h.Func=func
 SaveHooks[ name]=h

end






function AddRestoreHook(name,func)

local h={}
h.Name=name
 h.Func=func
 RestoreHooks[ name]=h

end






function SaveGlobal(save)

save:StartBlock("GameMode")
WriteTable(gmod.GetGamemode(),save)
save:EndBlock()

for k,v in pairs(SaveHooks)do

 save:StartBlock(v.Name)

v.Func(save)

save:EndBlock()

end

end






function LoadGlobal(restore)

local name=restore:StartBlock()

if name=="GameMode"then
 table.Merge(gmod.GetGamemode(),ReadTable(restore))
end

 restore:EndBlock()


while name!="EndGlobal"do

 name=restore:StartBlock()

local tab=RestoreHooks[ name]
if tab then

 tab.Func(restore)

end

 restore:EndBlock()

end

end
