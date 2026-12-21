-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/shared/entity_mutators/size.lua
local MUTATOR={}

MUTATOR.ClassName="size"

function MUTATOR:WriteArguments(multiplier,other)
net.WriteFloat(multiplier)
if other then
 net.WriteBool(true)
net.WriteFloat(other.StandingHullHeight)
net.WriteFloat(other.CrouchingHullHeight)
net.WriteFloat(other.HullWidth)
else
 net.WriteBool(false)
end









 do
 net.WriteBool(false)
end
end

function MUTATOR:ReadArguments()
local multiplier=math.Clamp(net.ReadFloat(),0.1,10)
local other=false
 local hidden_state

 if net.ReadBool()then
 other={}
other.StandingHullHeight=net.ReadFloat()
other.CrouchingHullHeight=net.ReadFloat()
other.HullWidth=net.ReadFloat()
end

 if net.ReadBool()then
 hidden_state=net.ReadTable()
end

 return multiplier,other,hidden_state
end

function MUTATOR:StoreState()
local ent=self.Entity

 return
 1,
false,
{
ViewOffset=ent.GetViewOffset&&ent:GetViewOffset()||nil,
ViewOffsetDucked=ent.GetViewOffsetDucked&&ent:GetViewOffsetDucked()||nil,
StepSize=ent.GetStepSize&&ent:GetStepSize()||nil,
}
end

local functions={
"ViewOffset",
"ViewOffsetDucked",
"StepSize",
}

function MUTATOR:Mutate(multiplier,other,hidden_state)
local ent=self.Entity

 if ent:GetModelScale()~=multiplier then
 ent:SetModelScale(multiplier)
end


 hidden_state=hidden_state||self.original_state[3]

if hidden_state then
 for _,key in ipairs(functions)do
 local original=hidden_state[key]
if original then
 local setter=ent["Set".. key]

if setter then
 setter(ent,original*multiplier)
end
 end
 end
 end

 if ent.SetHull&&ent.SetHullDuck&&ent.ResetHull then
 if other then
 local smin,smax=Vector(),Vector()
local cmin,cmax=Vector(),Vector()

local w=math.Clamp(other.HullWidth||32,1,4096)

smin.x=-w/ 2
 smax.x=w/ 2
 smin.y=-w/ 2
 smax.y=w/ 2

 cmin.x=-w/ 2
 cmax.x=w/ 2
 cmin.y=-w/ 2
 cmax.y=w/ 2

 smin.z=0
 smax.z=math.Clamp(other.StandingHullHeight||72,1,4096)

cmin.z=0
 cmax.z=math.Clamp(other.CrouchingHullHeight||36,1,4096)

ent:SetHull(smin,smax)
ent:SetHullDuck(cmin,cmax)
else
 ent:ResetHull()
end
 end
end

pac.emut.Register(MUTATOR)
