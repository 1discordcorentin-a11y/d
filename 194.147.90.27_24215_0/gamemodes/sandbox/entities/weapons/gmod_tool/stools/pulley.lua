-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/pulley.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.pulley.name"

TOOL.ClientConVar[ "width"]="3"
TOOL.ClientConVar[ "forcelimit"]="0"
TOOL.ClientConVar[ "rigid"]="0"
TOOL.ClientConVar[ "material"]="cable/cable"
TOOL.ClientConVar[ "color_r"]="255"
TOOL.ClientConVar[ "color_g"]="255"
TOOL.ClientConVar[ "color_b"]="255"

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1},
{name="left_2",stage=2},
{name="left_3",stage=3},
{name="reload"}
}

function TOOL:LeftClick(trace)




local iNum=self:NumObjects()

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end
 if!IsValid(trace.Entity)&&(iNum==nil||iNum==0||iNum>2)then return false end

 local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

if iNum>2 then

 do return true end













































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

CPanel:Help("#tool.pulley.help")
CPanel:ToolPresets("pulley",ConVarsDefault)

CPanel:NumSlider("#tool.forcelimit","pulley_forcelimit",0,1000)
CPanel:ControlHelp("#tool.forcelimit.help")

CPanel:CheckBox("#tool.pulley.rigid","pulley_rigid")
CPanel:ControlHelp("#tool.pulley.rigid.help")

CPanel:NumSlider("#tool.pulley.width","pulley_width",0,10)

CPanel:RopeSelect("pulley_material")

CPanel:ColorPicker("#tool.pulley.color","pulley_color_r","pulley_color_g","pulley_color_b")

end
