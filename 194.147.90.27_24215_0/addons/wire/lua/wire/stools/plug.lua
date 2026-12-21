-- oink.industries
-- lua source: addons/wire/lua/wire/stools/plug.lua
WireToolSetup.setCategory("Input, Output/Data Transfer")
WireToolSetup.open("plug","Plug","gmod_wire_socket",nil,"Plugs")






do
 language.Add("Tool.wire_plug.name","Plug & Socket Tool (Wire)")
language.Add("Tool.wire_plug.desc","Spawns plugs and sockets for use with the wire system.")
language.Add("sboxlimit_wire_plugs","You've hit the Wire Plugs limit!")
language.Add("sboxlimit_wire_sockets","You've hit the Wire Sockets limit!")
language.Add("undone_wireplug","Undone Wire Plug")
language.Add("undone_wiresocket","Undone Wire Socket")
language.Add("max_wire_plugs","Max Wire Plugs:")

language.Add("Tool_wire_plug_freeze","Freeze the socket.")
language.Add("Tool_wire_plug_array","Use array inputs/outputs instead.")
language.Add("Tool_wire_plug_weldforce","Plug weld force:")
language.Add("Tool_wire_plug_attachrange","Plug attachment detection range:")
language.Add("Tool_wire_plug_drawoutline","Draw the white outline on plugs and sockets.")
language.Add("Tool_wire_plug_drawoutline_tooltip","Disabling this helps you see inside the USB plug model when you set its material to wireframe.")
language.Add("Tool_wire_plug_angleoffset","Spawn angle offset")
TOOL.Information={
{name="left",text="Create/Update Socket"},
{name="right",text="Create/Update ".. TOOL.Name},
{name="reload",text="Increase angle offset by 45 degrees"},
}

WireToolSetup.setToolMenuIcon("icon16/server_connect.png")
end

WireToolSetup.BaseLang()

TOOL.ClientConVar["model"]="models/props_lab/tpplugholder_single.mdl"
TOOL.ClientConVar["array"]=0
TOOL.ClientConVar["weldforce"]=5000
TOOL.ClientConVar["attachrange"]=5
TOOL.ClientConVar["drawoutline"]=1
TOOL.ClientConVar["angleoffset"]=0

local SocketData=list.Get("Wire_Socket_Models")

hook.Add("ModelPlugLuaRefresh","wire_plug_updatemodels",function()
SocketData=list.Get("Wire_Socket_Models")
end)

function TOOL:GetModel()
local model=self:GetClientInfo("model")
if!util.IsValidModel(model)||!util.IsValidProp(model)||!SocketData[ model]then return "models/props_lab/tpplugholder_single.mdl"end
 return model
end

function TOOL:GetAngle(trace)
local ang
 if math.abs(trace.HitNormal.x)<0.001&&math.abs(trace.HitNormal.y)<0.001 then
 ang=Vector(0,0,trace.HitNormal.z):Angle()+(SocketData[self:GetModel()].ang||Angle(0,0,0))
else
 ang=trace.HitNormal:Angle()+(SocketData[self:GetModel()].ang||Angle(0,0,0))
end
 ang:RotateAroundAxis(trace.HitNormal,self:GetClientNumber("angleoffset"))
return ang
end










function TOOL:RightClick(trace)
if!trace then return false end
 if trace.Entity then
 if trace.Entity:IsPlayer()then return false end
 if trace.Entity:GetClass()=="gmod_wire_plug"then
 do return true end


 end
 end
 do return true end


















end





function TOOL:Reload(trace)


do
 RunConsoleCommand("wire_plug_angleoffset",(self:GetClientNumber("angleoffset")+45)%360)
end

 return false
end

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_plug")
ModelPlug_AddToCPanel(panel,"Socket","wire_plug")
panel:CheckBox("#Tool_wire_plug_array","wire_plug_array")
panel:NumSlider("#Tool_wire_plug_weldforce","wire_plug_weldforce",0,100000)
panel:NumSlider("#Tool_wire_plug_attachrange","wire_plug_attachrange",1,100)
panel:CheckBox("#Tool_wire_plug_drawoutline","wire_plug_drawoutline")
panel:NumSlider("#Tool_wire_plug_angleoffset","wire_plug_angleoffset",0,360,0)
end
