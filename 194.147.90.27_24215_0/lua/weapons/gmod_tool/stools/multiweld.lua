-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/multiweld.lua
TOOL.Category="Constraints"
TOOL.Name="MultiWeld"
TOOL.Information={
{name="left"},
{name="right"},
{name="reload"}
}

TOOL.ClientConVar["weld"]="1"
TOOL.ClientConVar["forcelimit"]="0"
TOOL.ClientConVar["nocollide"]="0"
TOOL.ClientConVar["scale"]="2"



















do
 language.Add("tool.multiweld.name","MultiWeld")
language.Add("tool.multiweld.desc","Finds the best welding structure to reduce constraints and improve performance")
language.Add("tool.multiweld.left","Add/remove object (hold for fast select)")
language.Add("tool.multiweld.right","Weld selected objects")
language.Add("tool.multiweld.reload","Clear selection")
end

function TOOL:LeftClick(trace)
local ent=trace.Entity
 if!ent:IsValid()||ent:IsPlayer()then return false end

















 return false
end

function TOOL:Think()
local owner=self:GetOwner()

if!owner:KeyDown(IN_ATTACK)then
 self.FastMode=nil
 else
 if self.FastMode then
 if self.FastMode<=CurTime()then
 local trace=owner:GetEyeTrace()
if self.Objects[trace.Entity]||!gamemode.Call("CanTool",owner,trace,"multiweld",self,1)then return end

 self:LeftClick(trace)
end
 else
 self.FastMode=CurTime()+0.5
 end
 end
end

function TOOL:RightClick()
do return false end



















































































end

function TOOL:Reload()





return false
end

function TOOL:Holster()
self:ClearObjects()
end

local default_convars=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:Help("#tool.multiweld.desc")
panel:ToolPresets("multiweld",default_convars)
panel:NumSlider("Scale:","multiweld_scale",0,10)
panel:ControlHelp("Scales the AABB bounds for intersection checks. Higher value = more constraints, 0 = weld all (performance intensive)")
panel:NumSlider("#tool.forcelimit","multiweld_forcelimit",0,1000)
panel:ControlHelp("#tool.forcelimit.help")
panel:CheckBox("#tool.weld.name","multiweld_weld")
panel:ControlHelp("#tool.weld.desc")
panel:CheckBox("#tool.nocollide","multiweld_nocollide")
panel:ControlHelp("#tool.nocollide.help")
end
