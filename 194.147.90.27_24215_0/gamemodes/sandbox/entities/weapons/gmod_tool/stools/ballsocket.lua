-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/ballsocket.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.ballsocket.name"

TOOL.ClientConVar[ "forcelimit"]="0"

TOOL.ClientConVar[ "nocollide"]="0"

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1},
{name="reload"}
}

function TOOL:LeftClick(trace)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return end




 local iNum=self:NumObjects()
local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

if iNum>0 then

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

function TOOL:Holster()

self:ClearObjects()

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.ballsocket.help")
CPanel:ToolPresets("ballsocket",ConVarsDefault)

CPanel:NumSlider("#tool.forcelimit","ballsocket_forcelimit",0,50000)
CPanel:ControlHelp("#tool.forcelimit.help")




CPanel:CheckBox("#tool.nocollide","ballsocket_nocollide")
CPanel:ControlHelp("#tool.nocollide.help")

end
