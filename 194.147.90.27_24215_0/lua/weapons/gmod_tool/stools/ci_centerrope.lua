-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ci_centerrope.lua

TOOL.Category="Constraints"
TOOL.Name="Rope - Center"

do

 language.Add("tool.ci_centerrope.name","Rope - Center")
language.Add("tool.ci_centerrope.desc","Creates a rope in the center of the first entity, attaching it to the second point")
language.Add("tool.ci_centerrope.help","Creates a rope in the center of the first entity, attaching it to the second point")
language.Add("tool.ci_centerrope.left","Left Click: Select the entity in which the rope will center")
language.Add("tool.ci_centerrope.left_1","Left Click: Select the point where the other end of the rope should connect to")
language.Add("tool.ci_centerrope.reload","Reload: Removes all elastic constraints from entity")

language.Add("tool.ci_centerrope.xoffset","X Offset:")
language.Add("tool.ci_centerrope.yoffset","Y Offset:")
language.Add("tool.ci_centerrope.zoffset","Z Offset:")
language.Add("tool.ci_centerrope.credits","Made by AquaRex")

end

TOOL.ClientConVar[ "forcelimit"]="0"
TOOL.ClientConVar[ "addlength"]="0"
TOOL.ClientConVar[ "material"]="cable/cable"
TOOL.ClientConVar[ "width"]="1"
TOOL.ClientConVar[ "rigid"]="1"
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

 if IsValid(trace.Entity)&&trace.Entity:IsWorld()then return end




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

CPanel:AddControl("Header",{Description="#tool.ci_centerrope.help"})

CPanel:AddControl("ComboBox",{MenuButton=1,Folder="rope",Options={[ "#preset.default"]=ConVarsDefault},CVars=table.GetKeys(ConVarsDefault)})

CPanel:AddControl("Slider",{Label="#tool.forcelimit",Command="ci_centerrope_forcelimit",Type="Float",Min=0,Max=1000,Help=true})
CPanel:AddControl("Slider",{Label="#tool.rope.addlength",Command="ci_centerrope_addlength",Type="Float",Min=-500,Max=500,Help=true})

CPanel:AddControl("CheckBox",{Label="#tool.rope.rigid",Command="ci_centerrope_rigid",Help=true})

CPanel:AddControl("Slider",{Label="#tool.rope.width",Command="ci_centerrope_width",Type="Float",Min=0,Max=10})
CPanel:AddControl("RopeMaterial",{Label="#tool.rope.material",ConVar="ci_centerrope_material"})

CPanel:AddControl("Slider",{Label="#tool.ci_centerrope.xoffset",Command="ci_centerrope_xoffset",Type="Float",Min=-500,Max=500})
CPanel:AddControl("Slider",{Label="#tool.ci_centerrope.yoffset",Command="ci_centerrope_yoffset",Type="Float",Min=-500,Max=500})
CPanel:AddControl("Slider",{Label="#tool.ci_centerrope.zoffset",Command="ci_centerrope_zoffset",Type="Float",Min=-500,Max=500})

CPanel:AddControl("Header",{Description="#tool.ci_centerrope.credits"})

end
