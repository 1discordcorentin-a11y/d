-- oink.industries
-- lua source: lua/autorun/ragdollmover_meta.lua





local MAX_EDICT_BITS=13

local TYPE_ENTITY=1
local TYPE_NUMBER=2
local TYPE_VECTOR=3
local TYPE_ANGLE=4
local TYPE_BOOL=5

RAGDOLLMOVER=RAGDOLLMOVER||{}

local shouldCallHook=false
hook.Add("EntityKeyValue","RGMAllowTool",function(ent,key,val)


if key=="gmod_allowtools"&&!string.find(val,"ragdollmover")then
 shouldCallHook=true
 end



 if shouldCallHook&&key~="gmod_allowtools"then
 hook.Run("RGMAllowTool",ent)
shouldCallHook=false
 end
end)



hook.Add("RGMAllowTool","RGMAllowTool",function(ent)

if istable(ent.m_tblToolsAllowed)&&#ent.m_tblToolsAllowed>0 then
 table.insert(ent.m_tblToolsAllowed,"ragdollmover")
end
end)






















































































































































do

local buffer={}

net.Receive("RAGDOLLMOVER_META",function(len)
local count=net.ReadInt(4)

for i=1,count do
 local name=net.ReadString()

local type=net.ReadUInt(3)
local value=nil
 if type==TYPE_ENTITY then
 value={net.ReadUInt(MAX_EDICT_BITS)}
elseif type==TYPE_NUMBER then
 value=net.ReadFloat()
elseif type==TYPE_VECTOR then
 value=net.ReadVector()
elseif type==TYPE_ANGLE then
 value=net.ReadAngle()
elseif type==TYPE_BOOL then
 value=net.ReadBit()==1
 end

 buffer[name]=value
 end
end)

local pl=LocalPlayer()

hook.Remove("Think","rgmClientBuffer")

hook.Add("rgmInit","rgmInit",function()
end)

hook.Add("Think","rgmMetaCheckIfInit",function()
pl=LocalPlayer()

if IsValid(pl)then
 if!RAGDOLLMOVER[pl]then RAGDOLLMOVER[pl]={}end

 hook.Run("rgmInit")

hook.Add("Think","rgmClientBuffer",function()
if IsValid(pl)&&!RAGDOLLMOVER[pl]then RAGDOLLMOVER[pl]={}end

 if next(buffer)then
 for name,value in pairs(buffer)do
 if!istable(value)then
 RAGDOLLMOVER[pl][name]=value
 else
 RAGDOLLMOVER[pl][name]=(Entity(value[1]))
end
 end
 buffer={}
end
 end)

hook.Remove("Think","rgmMetaCheckIfInit")
end
end)

end
