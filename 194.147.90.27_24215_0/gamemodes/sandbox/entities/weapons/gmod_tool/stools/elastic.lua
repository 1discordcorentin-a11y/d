-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/elastic.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.elastic.name"

TOOL.ClientConVar[ "constant"]="500"
TOOL.ClientConVar[ "damping"]="3"
TOOL.ClientConVar[ "rdamping"]="0.01"
TOOL.ClientConVar[ "material"]="cable/cable"
TOOL.ClientConVar[ "width"]="2"
TOOL.ClientConVar[ "stretch_only"]="1"
TOOL.ClientConVar[ "color_r"]="255"
TOOL.ClientConVar[ "color_g"]="255"
TOOL.ClientConVar[ "color_b"]="255"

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

CPanel:Help("#tool.elastic.help")
CPanel:ToolPresets("elastic",ConVarsDefault)

CPanel:NumSlider("#tool.elastic.constant","elastic_constant",0,4000)
CPanel:ControlHelp("#tool.elastic.constant.help")

CPanel:NumSlider("#tool.elastic.damping","elastic_damping",0,50)
CPanel:ControlHelp("#tool.elastic.damping.help")

CPanel:NumSlider("#tool.elastic.rdamping","elastic_rdamping",0,1)
CPanel:ControlHelp("#tool.elastic.rdamping.help")

CPanel:CheckBox("#tool.elastic.stretchonly","elastic_stretch_only")
CPanel:ControlHelp("#tool.elastic.stretchonly.help")

CPanel:NumSlider("#tool.elastic.width","elastic_width",0,20)

CPanel:RopeSelect("elastic_material")

CPanel:ColorPicker("#tool.elastic.color","elastic_color_r","elastic_color_g","elastic_color_b")

end
