-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/nocollideeverything.lua
TOOL.Category="Construction"
TOOL.Name="#tool.nocollideeverything.name"

TOOL.ClientConVar["noshadow"]="0"
TOOL.ClientConVar["noself"]="0"

do
 TOOL.Information={
{name="info"},
{name="left"},
{name="right"},
{name="reload"}
}

language.Add("tool.nocollideeverything.name","No Collide Everything")
language.Add("tool.nocollideeverything.desc","Make an object have no collisions at all")
language.Add("tool.nocollideeverything.0","Hold shift to turn off self-collision on ragdolls")
language.Add("tool.nocollideeverything.left","Turn off collisions with everything but the world")
language.Add("tool.nocollideeverything.right","Turn off collisions with everything including the world")
language.Add("tool.nocollideeverything.reload","Enable collisions")
end


local function canTool(entity)
if!entity
||!entity:IsValid()
||entity:IsPlayer()
||!entity:GetPhysicsObject():IsValid()then
 return false
 else return true end
end


local function applyNoColldeEverything(player,entity,data)
do return end































end
duplicator.RegisterEntityModifier("ncEverything",applyNoColldeEverything)


local function removeNoColldeEverything(entity)
do return end






















end


function TOOL:LeftClick(trace)
do return true end















end


function TOOL:RightClick(trace)
do return true end















end


function TOOL:Reload(trace)
do return true end



end


function TOOL.BuildCPanel(ControlPanel)
ShadowBox=vgui.Create("DCheckBoxLabel",ControlPanel)
ShadowBox:SetPos(10,30)
ShadowBox:SetText("Disable shadow")
ShadowBox:SetConVar("nocollideeverything_noshadow")
ShadowBox:SetValue(0)
ShadowBox:SizeToContents()
end
