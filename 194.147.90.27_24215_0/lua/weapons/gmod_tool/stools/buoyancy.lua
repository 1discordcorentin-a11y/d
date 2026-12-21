-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/buoyancy.lua
TOOL.Category="Constraints"
TOOL.Name="Buoyancy"
TOOL.Information={
{name="left"},
{name="right"}
}

TOOL.ClientConVar["ratio"]="0"

local function SetBuoyancy(ply,ent,data)
local phys=ent:GetPhysicsObject()

if phys:IsValid()then
 local ratio=math.Clamp(data.Ratio||100,-1000,1000)/ 100
 ent.BuoyancyRatio=ratio
 phys:SetBuoyancyRatio(ratio)
phys:Wake()

duplicator.StoreEntityModifier(ent,"buoyancy",data)
end
end






















do
 language.Add("tool.buoyancy.name","Buoyancy Tool")
language.Add("tool.buoyancy.desc","Change the buoyancy of an object")
language.Add("tool.buoyancy.left","Apply buoyancy")
language.Add("tool.buoyancy.right","Copy buoyancy")
end

function TOOL:LeftClick(trace)
local ent=trace.Entity
 if!ent:IsValid()then return end





 return true
end

function TOOL:RightClick(trace)
local ent=trace.Entity
 if!ent:IsValid()then return end






 return true
end

local default_convars=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:ToolPresets("buoyancy",default_convars)
panel:NumSlider("Percent","buoyancy_ratio",0,100)
panel:ControlHelp("Buoyancy percent, where 0% is not buoyant at all (like a rock), and 100% is very buoyant (like wood). You can set values larger than 100% for greater effect.")
end
