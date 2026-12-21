-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/nocollide.lua

TOOL.Category="Construction"
TOOL.Name="#tool.nocollide.name"

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1},
{name="right"},
{name="reload"}
}

cleanup.Register("nocollide")

function TOOL:LeftClick(trace)

if!IsValid(trace.Entity)then return end
 if trace.Entity:IsPlayer()then return end




 local iNum=self:NumObjects()

local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

do

 if iNum>0 then self:ClearObjects()end
 return true

 end


































end

function TOOL:RightClick(trace)

if!IsValid(trace.Entity)then return end
 if trace.Entity:IsPlayer()then return end

 do return true end













end

function TOOL:Reload(trace)

if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end



end

function TOOL:Holster()

self:ClearObjects()

end

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.nocollide.desc")

end
