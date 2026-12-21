-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/axis.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.axis.name"

TOOL.ClientConVar[ "forcelimit"]=0
TOOL.ClientConVar[ "torquelimit"]=0
TOOL.ClientConVar[ "hingefriction"]=0
TOOL.ClientConVar[ "nocollide"]=0

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1,op=1},
{name="right",stage=0},
{name="right_1",stage=1,op=2},
{name="reload"}
}

function TOOL:LeftClick(trace)

if self:GetOperation()==2 then return false end

 if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return end



 local iNum=self:NumObjects()


if iNum==0&&!IsValid(trace.Entity)then return false end


 if iNum==0&&trace.Entity:GetClass()=="prop_vehicle_jeep"then return false end
 if iNum==0&&trace.Entity:GetClass()=="prop_vehicle_apc"then return false end




 local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)
self:SetOperation(1)

if iNum>0 then


 do
 self:ClearObjects()
self:ReleaseGhostEntity()

return true
 end
























































 else

 self:StartGhostEntity(trace.Entity)
self:SetStage(iNum+1)

end

 return true

end

function TOOL:RightClick(trace)

if self:GetOperation()==1 then return false end

 if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end

 local iNum=self:NumObjects()


if iNum==0&&!IsValid(trace.Entity)then return false end

 local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)
self:SetOperation(2)

if iNum>0 then


 local ply=self:GetOwner()
do
 self:ClearObjects()

return true
 end














































 else

 self:SetStage(iNum+1)

end

 return true

end

function TOOL:Reload(trace)

if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end



end

function TOOL:Think()

if self:NumObjects()!=1 then return end

 self:UpdateGhostEntity()

end

function TOOL:Holster()

self:ClearObjects()

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.axis.help")
CPanel:ToolPresets("axis",ConVarsDefault)

CPanel:NumSlider("#tool.forcelimit","axis_forcelimit",0,50000)
CPanel:ControlHelp("#tool.forcelimit.help")

CPanel:NumSlider("#tool.torquelimit","axis_torquelimit",0,50000)
CPanel:ControlHelp("#tool.torquelimit.help")

CPanel:NumSlider("#tool.hingefriction","axis_hingefriction",0,200)
CPanel:ControlHelp("#tool.hingefriction.help")

CPanel:CheckBox("#tool.nocollide","axis_nocollide")
CPanel:ControlHelp("#tool.nocollide.help")

end
