-- oink.industries
-- lua source: addons/wire/lua/wire/stools/vthruster.lua
WireToolSetup.setCategory("Physics/Force")
WireToolSetup.open("vthruster","Vector Thruster","gmod_wire_vectorthruster",nil,"Vector Thrusters")

do
 language.Add("Tool.wire_vthruster.name","Vector Thruster Tool (Wire)")
language.Add("Tool.wire_vthruster.desc","Spawns a vector thruster for use with the wire system.")
language.Add("WireVThrusterTool_Mode","Mode:")
language.Add("WireVThrusterTool_Angle","Use Yaw/Pitch Inputs Instead")
language.Add("WireVThrusterTool_LengthIsMul","Use Vector Length for Mul")

TOOL.Information={
{name="left_0",stage=0,text="Create/Update ".. TOOL.Name},
{name="left_1",stage=1,text="Set the Angle, hold Shift to lock to 45 degrees"},
}
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(10)

TOOL.ClientConVar[ "force"]="1500"
TOOL.ClientConVar[ "force_min"]="0"
TOOL.ClientConVar[ "force_max"]="10000"
TOOL.ClientConVar[ "model"]="models/jaanus/wiretool/wiretool_speed.mdl"
TOOL.ClientConVar[ "bidir"]="1"
TOOL.ClientConVar[ "soundname"]=""
TOOL.ClientConVar[ "oweffect"]="fire"
TOOL.ClientConVar[ "uweffect"]="same"
TOOL.ClientConVar[ "owater"]="1"
TOOL.ClientConVar[ "uwater"]="1"
TOOL.ClientConVar[ "mode"]="0"
TOOL.ClientConVar[ "angleinputs"]="0"
TOOL.ClientConVar[ "lengthismul"]="0"









function TOOL:LeftClick(trace)
local numobj=self:NumObjects()

local ply=self:GetOwner()

if numobj==0 then
 if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end



 do return true end


















 else
 do return true end











 end

 return true
end

local degrees=0

function TOOL:Think()
if self:NumObjects()>0 then













 else
 WireToolObj.Think(self)
end
end

 do
 function TOOL:FreezeMovement()
return self:GetStage()==1
 end
end

function TOOL:Holster()
if self:NumObjects()>0&&IsValid(self:GetEnt(2))then
 self:GetEnt(2):Remove()
end
 self:ClearObjects()
end

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_vthruster")
WireDermaExts.ModelSelect(panel,"wire_vthruster_model",list.Get("ThrusterModels"),4,true)

local Effects={
["#No Effects"]="none",

["#Flames"]="fire",
["#Plasma"]="plasma",
["#Smoke"]="smoke",
["#Smoke Random"]="smoke_random",
["#Smoke Do it Youself"]="smoke_diy",
["#Exhaust"]="exhaust",
["#Exhaust Do it Yourself"]="exhaust_diy",
["#Rings"]="rings",
["#Rings Growing"]="rings_grow",
["#Rings Shrinking"]="rings_shrink",
["#Bubbles"]="bubble",
["#Magic"]="magic",
["#Magic Random"]="magic_color",
["#Magic Do It Yourself"]="magic_diy",
["#Colors"]="color",
["#Colors Random"]="color_random",
["#Colors Do It Yourself"]="color_diy",
["#Blood"]="blood",
["#Money"]="money",
["#Sperms"]="sperm",
["#Feathers"]="feather",
["#Candy Cane"]="candy_cane",
["#Goldstar"]="goldstar",
["#Water Small"]="water_small",
["#Water Medium"]="water_medium",
["#Water Big"]="water_big",
["#Water Huge"]="water_huge",
["#Striderblood Small"]="striderblood_small",
["#Striderblood Medium"]="striderblood_medium",
["#Striderblood Big"]="striderblood_big",
["#Striderblood Huge"]="striderblood_huge",
["#More Sparks"]="more_sparks",
["#Spark Fountain"]="spark_fountain",
["#Jetflame"]="jetflame",
["#Jetflame Do It Yourself"]="jetflame_diy",
["#Jetflame Blue"]="jetflame_blue",
["#Jetflame Red"]="jetflame_red",
["#Jetflame Purple"]="jetflame_purple",
["#Comic Balls"]="balls",
["#Comic Balls Random"]="balls_random",
["#Comic Balls Fire Colors"]="balls_firecolors",
["#Souls"]="souls",



["#Fire and Smoke"]="fire_smoke",
["#Fire and Smoke Huge"]="fire_smoke_big",
["#Flamethrower"]="flamethrower",
["#5 Growing Rings"]="rings_grow_rings",
["#Color and Magic"]="color_magic",
}

local CateGoryOW=vgui.Create("DCollapsibleCategory")
CateGoryOW:SetSize(0,50)
CateGoryOW:SetExpanded(0)
CateGoryOW:SetLabel("Overwater Effect List")

local ctrl=vgui.Create("MatSelect",CateGoryOW)
ctrl:SetItemWidth(128)
ctrl:SetItemHeight(128)
ctrl:SetConVar("wire_vthruster_oweffect")
for name,mat in pairs(Effects)do
 ctrl:AddMaterialEx(name,"gui/thrustereffects/"..mat,mat,{wire_vthruster_oweffect=mat})
end

 CateGoryOW:SetContents(ctrl)

panel:AddItem(CateGoryOW)

Effects["#Same as over water"]="same"

local CateGoryUW=vgui.Create("DCollapsibleCategory")
CateGoryUW:SetSize(0,50)
CateGoryUW:SetExpanded(0)
CateGoryUW:SetLabel("Underwater Effect List")

local ctrlUW=vgui.Create("MatSelect",CateGoryUW)
ctrlUW:SetItemWidth(128)
ctrlUW:SetItemHeight(128)
ctrlUW:SetConVar("wire_vthruster_uweffect")
for name,mat in pairs(Effects)do
 ctrlUW:AddMaterialEx(name,"gui/thrustereffects/"..mat,mat,{wire_vthruster_uweffect=mat})
end

 CateGoryUW:SetContents(ctrlUW)

panel:AddItem(CateGoryUW)

local lst={}
for k,v in pairs(list.Get("ThrusterSounds"))do
 lst[k]={}
for k2,v2 in pairs(v)do
 lst[k]["wire_v"..k2]=v2
 end
 end
 panel:AddControl("ListBox",{Label="#Thruster_Sounds",Options=lst})

panel:NumSlider("#WireThrusterTool_force","wire_vthruster_force",1,10000,2)
panel:NumSlider("#WireThrusterTool_force_min","wire_vthruster_force_min",-10000,10000,2):SetTooltip("#WireThrusterTool_force_min.help")
panel:NumSlider("#WireThrusterTool_force_max","wire_vthruster_force_max",-10000,10000,2)
panel:CheckBox("#WireThrusterTool_bidir","wire_vthruster_bidir")
panel:CheckBox("#WireThrusterTool_owater","wire_vthruster_owater")
panel:CheckBox("#WireThrusterTool_uwater","wire_vthruster_uwater")

panel:AddControl("ListBox",{
Label="#WireVThrusterTool_Mode",
Options={
["#XYZ Local"]={wire_vthruster_mode="0"},
["#XYZ World"]={wire_vthruster_mode="1"},
["#XY Local, Z World"]={wire_vthruster_mode="2"},
}
})

panel:CheckBox("#WireVThrusterTool_Angle","wire_vthruster_angleinputs")
panel:CheckBox("#WireVThrusterTool_LengthIsMul","wire_vthruster_lengthismul")
end
