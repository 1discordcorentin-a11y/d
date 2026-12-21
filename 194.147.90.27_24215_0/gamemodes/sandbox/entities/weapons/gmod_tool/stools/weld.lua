-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/weld.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.weld.name"

TOOL.ClientConVar[ "forcelimit"]="0"
TOOL.ClientConVar[ "nocollide"]="0"

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1,op=2},
{name="right",stage=0},
{name="right_1",stage=1,op=1},
{name="right_2",stage=2,op=1},
{name="reload"}
}

function TOOL:LeftClick(trace)

if self:GetOperation()==1 then return false end
 if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end




 local iNum=self:NumObjects()
local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

do
 if iNum>0 then self:ClearObjects()end
 return true
 end















































end

function TOOL:RightClick(trace)

if self:GetOperation()==2 then return false end


 local iNum=self:NumObjects()
local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)


if iNum<2 then





 if trace.Entity:IsPlayer()then return false end




 end

 if iNum==0 then

 if!IsValid(trace.Entity)then return false end
 if trace.Entity:GetClass()=="prop_vehicle_jeep"then return false end
 if trace.Entity:GetClass()=="prop_vehicle_apc"then return false end

 end

 self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)
self:SetOperation(1)




if iNum==0 then

 self:StartGhostEntity(trace.Entity)
self:SetStage(1)
return true

 end




 if iNum==1 then

 do
 self:ReleaseGhostEntity()
return true
 end






























 end




 if iNum==2 then

 do
 self:ClearObjects()
return true
 end












































 end

end

function TOOL:Think()

if self:NumObjects()<1 then return end

 if self:GetOperation()==1 then








 if self:NumObjects()==1 then

 self:UpdateGhostEntity()
return

 end




















 end

end

function TOOL:Reload(trace)

if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end





end

function TOOL:FreezeMovement()

return self:GetOperation()==1&&self:GetStage()==2

end

function TOOL:Holster()

self:ClearObjects()

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.weld.help")
CPanel:ToolPresets("weld",ConVarsDefault)

CPanel:NumSlider("#tool.forcelimit","weld_forcelimit",0,1000)
CPanel:ControlHelp("#tool.forcelimit.help")

CPanel:CheckBox("#tool.nocollide","weld_nocollide")

end
