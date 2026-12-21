-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/measuringstick.lua
TOOL.Category="Construction"
TOOL.Name="#tool.measuringstick.name"
TOOL.Command=nil
TOOL.ConfigName=""

TOOL.ClientConVar[ "unit"]="u"


do
 language.Add("tool.measuringstick.name","Measuring Stick")
language.Add("tool.measuringstick.desc","Measure the distance between two points")
language.Add("tool.measuringstick.0","Left-Click: Select first point. Right-Click: Measure from object to world.")
language.Add("tool.measuringstick.1","Click on the second point.")
end


local lengths={
["u"]=1/ 0.75,
["mm"]=25.4,
["cm"]=2.54,
["dm"]=0.254,
["m"]=0.0254,
["km"]=0.0000254,
["in"]=1,
["ft"]=1/ 12,
["yd"]=1/ 36,
["mi"]=1/ 63360,
["nmi"]=127/ 9260000
}

local lenstring={
["u"]="units",
["mm"]="millimeters",
["cm"]="centimeters",
["dm"]="decimeters",
["m"]="meters",
["km"]="kilometers",
["in"]="inches",
["ft"]="feet",
["yd"]="yards",
["mi"]="miles",
["nmi"]="nautical miles"
}

function TOOL:LeftClick(trace)
if trace.Entity:IsValid()&&trace.Entity:IsPlayer()then return end
 do return true end




























end

function TOOL:RightClick(trace)
do return true end











































end

function TOOL.BuildCPanel(CPanel)
CPanel:AddControl("Header",{Text="#tool.measuringstick.name",Description="#tool.measuringstick.desc"})
CPanel:AddControl("ComboBox",{
Label="Units",
MenuButton=0,
Options={
["source units"]={measuringstick_unit="u"},
["millimeters"]={measuringstick_unit="mm"},
["centimeters"]={measuringstick_unit="cm"},
["decimeters"]={measuringstick_unit="dm"},
["meters"]={measuringstick_unit="m"},
["kilometers"]={measuringstick_unit="km"},
["inches"]={measuringstick_unit="in"},
["feet"]={measuringstick_unit="ft"},
["yards"]={measuringstick_unit="yd"},
["miles"]={measuringstick_unit="mi"},
["nautical miles"]={measuringstick_unit="nmi"}
}
})
end

local function OverrideCanTool(pl,rt,toolmode)



if toolmode=="measuringstick"then
 return true
 end
end
hook.Add("CanTool","measuringstick_CanTool",OverrideCanTool)
