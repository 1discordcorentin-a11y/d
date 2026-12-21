-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/motor.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.motor.name"

TOOL.ClientConVar[ "torque"]="500"
TOOL.ClientConVar[ "friction"]="1"
TOOL.ClientConVar[ "nocollide"]="1"
TOOL.ClientConVar[ "forcetime"]="0"
TOOL.ClientConVar[ "fwd"]="45"
TOOL.ClientConVar[ "bwd"]="42"
TOOL.ClientConVar[ "toggle"]="0"
TOOL.ClientConVar[ "forcelimit"]="0"

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1},
{name="reload"}
}

function TOOL:LeftClick(trace)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return end




 local iNum=self:NumObjects()

local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)


if iNum==0&&!IsValid(trace.Entity)then return end


 if iNum==1&&trace.Entity==self:GetEnt(1)then return end

 self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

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

CPanel:Help("#tool.motor.help")
CPanel:ToolPresets("motor",ConVarsDefault)

CPanel:KeyBinder("#tool.motor.numpad1","motor_fwd","#tool.motor.numpad2","motor_bwd")

CPanel:NumSlider("#tool.motor.torque","motor_torque",0,10000)

CPanel:NumSlider("#tool.forcelimit","motor_forcelimit",0,50000)
CPanel:ControlHelp("#tool.forcelimit.help")

CPanel:NumSlider("#tool.hingefriction","motor_friction",0,100)
CPanel:ControlHelp("#tool.hingefriction.help")

CPanel:NumSlider("#tool.motor.forcetime","motor_forcetime",0,120)
CPanel:ControlHelp("#tool.motor.forcetime.help")

CPanel:CheckBox("#tool.nocollide","motor_nocollide")
CPanel:ControlHelp("#tool.nocollide.help")

CPanel:CheckBox("#tool.toggle","motor_toggle")
CPanel:ControlHelp("#tool.toggle.help")

end
