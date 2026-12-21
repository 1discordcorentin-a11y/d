-- oink.industries
-- lua source: addons/igs/lua/igs/objects/level.lua
IGS.LVL=IGS.LVL||setmetatable({
MAP={},
STORED={}
},{
__call=function(self,...)
return self.Add(...)
end
})



local LVL={}
LVL.__index=LVL

function LVL:SetBonus(fOnReach)
self.bonus=fOnReach
 return self
end

function LVL:SetName(sName)
self.name=sName
 return self
end

function LVL:SetDescription(sDesc)
self.description=sDesc
 return self
end

function LVL:Name()
return self.name
end

function LVL:Description()
return self.description
end

function LVL:LVL()
return self.lvl
end

function LVL:Cost()
return self.cost
end

function LVL:GetNext()
local ilvl,OBJ=next(IGS.LVL.MAP,self.lvl)
return OBJ,ilvl
end







function IGS.LVL.Add(iNeedSum,sName)
local OBJ=setmetatable({
cost=iNeedSum,
name=sName
},LVL)

IGS.LVL.STORED[iNeedSum]=OBJ
 IGS.LVL.Rearrange()

return OBJ
end

function IGS.LVL.Get(iLVL)
return IGS.LVL.MAP[iLVL]
end


function IGS.LVL.GetByCost(iRealCost)
for lvl=1,#IGS.LVL.MAP do
 if!IGS.LVL.MAP[lvl+1]||IGS.LVL.MAP[lvl+1].cost>iRealCost then
 return IGS.LVL.MAP[lvl]
end
 end
end


















function IGS.LVL.Rearrange()
IGS.LVL.MAP={}

local i=0
 for sum in SortedPairs(IGS.LVL.STORED)do


 local OBJ=IGS.LVL.STORED[sum]
i=i+1
 OBJ.lvl=i

 IGS.LVL.MAP[i]=OBJ
 end
end
