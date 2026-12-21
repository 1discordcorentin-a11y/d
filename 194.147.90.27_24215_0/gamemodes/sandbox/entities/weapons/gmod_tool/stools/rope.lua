-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/rope.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.rope.name"

TOOL.ClientConVar[ "forcelimit"]="0"
TOOL.ClientConVar[ "addlength"]="0"
TOOL.ClientConVar[ "material"]="cable/rope"
TOOL.ClientConVar[ "width"]="2"
TOOL.ClientConVar[ "rigid"]="0"
TOOL.ClientConVar[ "color_r"]="255"
TOOL.ClientConVar[ "color_g"]="255"
TOOL.ClientConVar[ "color_b"]="255"

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1},
{name="right",stage=1},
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

function TOOL:RightClick(trace)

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

CPanel:Help("#tool.rope.help")
CPanel:ToolPresets("rope",ConVarsDefault)

CPanel:NumSlider("#tool.forcelimit","rope_forcelimit",0,1000)
CPanel:ControlHelp("#tool.forcelimit.help")

CPanel:NumSlider("#tool.rope.addlength","rope_addlength",-500,500)
CPanel:ControlHelp("#tool.rope.addlength.help")

CPanel:CheckBox("#tool.rope.rigid","rope_rigid")
CPanel:ControlHelp("#tool.rope.rigid.help")

CPanel:NumSlider("#tool.rope.width","rope_width",0,10)

CPanel:RopeSelect("rope_material")

CPanel:ColorPicker("#tool.rope.color","rope_color_r","rope_color_g","rope_color_b")

end
