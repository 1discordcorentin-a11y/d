-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ci_elastic.lua

TOOL.Category="Constraints"
TOOL.Name="ElasticSuspension"

do

 language.Add("tool.ci_elastic.name","ElasticSuspension")
language.Add("tool.ci_elastic.desc","Creates an elastic in the center of the first entity selected attached to the second")
language.Add("tool.ci_elastic.help","Creates an elastic in the center of the first entity selected attached to the second")
language.Add("tool.ci_elastic.left","Left Click: Select the entity in which the elastic will affect")
language.Add("tool.ci_elastic.left_1","Left Click: Select the entity in which the second elastic point will attach to")
language.Add("tool.ci_elastic.reload","Reload: Removes all elastic constraints from entity")

language.Add("tool.ci_elastic.stretchonly","StretchOnly: ")
language.Add("tool.ci_elastic.stretchonly.help","if enabled, the elastics will not act as a spring, If you're making a car with suspension, you want this disabled!")
language.Add("tool.ci_elastic.xoffset","X Offset:")
language.Add("tool.ci_elastic.yoffset","Y Offset:")
language.Add("tool.ci_elastic.zoffset","Z Offset:")
language.Add("tool.ci_elastic.credits","Made by AquaRex")

end

TOOL.ClientConVar[ "constant"]="500"
TOOL.ClientConVar[ "damping"]="3"
TOOL.ClientConVar[ "rdamping"]="0.01"
TOOL.ClientConVar[ "material"]="cable/cable"
TOOL.ClientConVar[ "width"]="1"
TOOL.ClientConVar[ "stretch_only"]="0"
TOOL.ClientConVar[ "xoffset"]="0"
TOOL.ClientConVar[ "yoffset"]="0"
TOOL.ClientConVar[ "zoffset"]="0"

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

CPanel:AddControl("Header",{Description="#tool.ci_elastic.help"})

CPanel:AddControl("ComboBox",{MenuButton=1,Folder="ci_elastic",Options={[ "#preset.default"]=ConVarsDefault},CVars=table.GetKeys(ConVarsDefault)})

CPanel:AddControl("Slider",{Label="#tool.elastic.constant",Command="ci_elastic_constant",Type="Float",Min=0,Max=4000,Help=true})
CPanel:AddControl("Slider",{Label="#tool.elastic.damping",Command="ci_elastic_damping",Type="Float",Min=0,Max=50,Help=true})
CPanel:AddControl("Slider",{Label="#tool.elastic.rdamping",Command="ci_elastic_rdamping",Type="Float",Min=0,Max=1,Help=true})
CPanel:AddControl("CheckBox",{Label="#tool.ci_elastic.stretchonly",Command="ci_elastic_stretch_only",Help=true})

CPanel:AddControl("Slider",{Label="#tool.elastic.width",Command="ci_elastic_width",Type="Float",Min=0,Max=20})
CPanel:AddControl("RopeMaterial",{Label="#tool.elastic.material",ConVar="ci_elastic_material"})

CPanel:AddControl("Slider",{Label="#tool.ci_elastic.xoffset",Command="ci_elastic_xoffset",Type="Float",Min=-500,Max=500})
CPanel:AddControl("Slider",{Label="#tool.ci_elastic.yoffset",Command="ci_elastic_yoffset",Type="Float",Min=-500,Max=500})
CPanel:AddControl("Slider",{Label="#tool.ci_elastic.zoffset",Command="ci_elastic_zoffset",Type="Float",Min=-500,Max=500})

CPanel:AddControl("Header",{Description="#tool.ci_elastic.credits"})

end
