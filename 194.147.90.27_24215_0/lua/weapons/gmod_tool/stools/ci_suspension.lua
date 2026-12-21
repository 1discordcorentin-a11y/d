-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ci_suspension.lua

TOOL.Category="Constraints"
TOOL.Name="Suspension"

do

 language.Add("tool.ci_suspension.name","Suspension")
language.Add("tool.ci_suspension.ropetitle","Rope Controls")
language.Add("tool.ci_suspension.elastictitle","Elastic Controls")
language.Add("tool.ci_suspension.desc","Creates a full elastic suspension with just a few clicks!")
language.Add("tool.ci_suspension.help","Creates a full elastic suspension with just a few clicks!")
language.Add("tool.ci_suspension.left","Left Click: Select the wheel you want to add suspension to.")
language.Add("tool.ci_suspension.left2","Left Click: Click the points you want the ropes to attach to")
language.Add("tool.ci_suspension.right","Right Click: Right click the base to complete the suspension")
language.Add("tool.ci_suspension.reload","Reload: Removes all the entire suspension for the object ( Rope and Elastic )")

language.Add("tool.ci_suspension.stretchonly","StretchOnly: ")
language.Add("tool.ci_suspension.stretchonly.help","If Enabled, the elastics will not act as a spring, If you're making a car with suspension, you may want this disabled!")
language.Add("tool.ci_suspension.xoffset","X Offset:")
language.Add("tool.ci_suspension.yoffset","Y Offset:")
language.Add("tool.ci_suspension.zoffset","Z Offset:")
language.Add("tool.ci_suspension.automode","Auto Mode - ( Not recommended )")
language.Add("tool.ci_suspension.automode.help","If Enabled, Will ignore Elastic input settings and use optimal suspension settings instead.")
language.Add("tool.ci_suspension.credits","Made by AquaRex")
language.Add("tool.ci_suspension.spacer","      ")

end


TOOL.ClientConVar[ "forcelimit"]="0"
TOOL.ClientConVar[ "addlength"]="0"
TOOL.ClientConVar[ "material"]="cable/cable"
TOOL.ClientConVar[ "width"]="1"
TOOL.ClientConVar[ "rigid"]="1"

TOOL.ClientConVar[ "constant"]="70000"
TOOL.ClientConVar[ "damping"]="2500"
TOOL.ClientConVar[ "rdamping"]="2500"


TOOL.ClientConVar[ "stretch_only"]="0"
TOOL.ClientConVar[ "xoffset"]="0"
TOOL.ClientConVar[ "yoffset"]="0"
TOOL.ClientConVar[ "zoffset"]="25"
TOOL.ClientConVar[ "automode"]="0"

TOOL.Information={
{name="left",stage=0},
{name="left2",stage=1},
{name="right",stage=1},
{name="reload"}
}



iNum=iNum


function TOOL:LeftClick(trace)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return end

 if IsValid(trace.Entity)&&trace.Entity:IsWorld()then return end




 iNum=self:NumObjects()

local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

if iNum>0 then

 do


 return true

 end































 else

 self:SetStage(iNum+1)
local colEnt=Color(0,138,255,255)
originalColor=self:GetEnt(1):GetColor()
self:GetEnt(1):SetColor(colEnt)

end

 return true

end



function TOOL:RightClick(trace)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return end




 iNum=self:NumObjects()

local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

if iNum>0 then

 do


 return true

 end





































































 else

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

CPanel:AddControl("Header",{Description="#tool.ci_suspension.help"})

CPanel:AddControl("Header",{Description="#tool.ci_suspension.ropetitle"})

CPanel:AddControl("ComboBox",{MenuButton=1,Folder="suspension",Options={[ "#preset.default"]=ConVarsDefault},CVars=table.GetKeys(ConVarsDefault)})

CPanel:AddControl("Slider",{Label="#tool.forcelimit",Command="ci_suspension_forcelimit",Type="Float",Min=0,Max=1000,Help=true})
CPanel:AddControl("Slider",{Label="#tool.rope.addlength",Command="ci_suspension_addlength",Type="Float",Min=-500,Max=500,Help=true})

CPanel:AddControl("CheckBox",{Label="#tool.rope.rigid",Command="ci_suspension_rigid",Help=true})

CPanel:AddControl("Slider",{Label="#tool.rope.width",Command="ci_suspension_width",Type="Float",Min=0,Max=10})
CPanel:AddControl("RopeMaterial",{Label="#tool.rope.material",ConVar="ci_suspension_material"})


CPanel:AddControl("Header",{Description="#tool.ci_suspension.spacer"})
CPanel:AddControl("Header",{Description="#tool.ci_suspension.spacer"})
CPanel:AddControl("Header",{Description="#tool.ci_suspension.elastictitle"})

CPanel:AddControl("Slider",{Label="#tool.elastic.constant",Command="ci_suspension_constant",Type="Float",Min=0,Max=4000,Help=true})
CPanel:AddControl("Slider",{Label="#tool.elastic.damping",Command="ci_suspension_damping",Type="Float",Min=0,Max=50,Help=true})
CPanel:AddControl("Slider",{Label="#tool.elastic.rdamping",Command="ci_suspension_rdamping",Type="Float",Min=0,Max=1,Help=true})
CPanel:AddControl("CheckBox",{Label="#tool.elastic.stretchonly",Command="ci_suspension_stretch_only",Help=true})




CPanel:AddControl("Slider",{Label="#tool.ci_elastic.xoffset",Command="ci_suspension_xoffset",Type="Float",Min=-500,Max=500})
CPanel:AddControl("Slider",{Label="#tool.ci_elastic.yoffset",Command="ci_suspension_yoffset",Type="Float",Min=-500,Max=500})
CPanel:AddControl("Slider",{Label="#tool.ci_elastic.zoffset",Command="ci_suspension_zoffset",Type="Float",Min=-500,Max=500})

CPanel:AddControl("Header",{Description="#tool.ci_suspension.spacer"})

CPanel:AddControl("CheckBox",{Label="#tool.ci_suspension.automode",Command="ci_suspension_automode",Help=true})

CPanel:AddControl("Header",{Description="#tool.ci_suspension.spacer"})
CPanel:AddControl("Header",{Description="#tool.ci_suspension.spacer"})

CPanel:AddControl("Header",{Description="#tool.ci_suspension.credits"})

end
